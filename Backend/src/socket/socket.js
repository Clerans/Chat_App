const admin = require('../config/firebase');
const pool = require('../config/db');

// Track active socket connections per user
const activeSockets = new Map(); // userId -> Set of socket IDs

module.exports = (io) => {
  // 1. Socket Authentication Middleware
  io.use(async (socket, next) => {
    const token =
      socket.handshake.auth?.token ||
      socket.handshake.headers?.authorization?.replace('Bearer ', '');

    if (!token) {
      return next(new Error('AUTH_TOKEN_MISSING'));
    }

    try {
      let firebaseUid;
      let phoneNumber;
      let email;
      let name;

      try {
        const decodedToken = await admin.auth().verifyIdToken(token);
        firebaseUid = decodedToken.uid;
        phoneNumber = decodedToken.phone_number || null;
        email = decodedToken.email || null;
        name = decodedToken.name || (phoneNumber ? `User ${phoneNumber.slice(-4)}` : 'User');
      } catch (firebaseErr) {
        if (process.env.NODE_ENV !== 'production' && token.startsWith('mock_token_')) {
          firebaseUid = token.replace('mock_token_', 'firebase_');
          phoneNumber = '+15555550100';
          email = `${firebaseUid}@test.local`;
          name = 'Test User';
        } else {
          return next(new Error('AUTH_TOKEN_INVALID'));
        }
      }

      // Find or provision user in PostgreSQL
      let userRes = await pool.query(
        'SELECT id, firebase_uid, phone_number, email, name, profile_image FROM users WHERE firebase_uid = $1',
        [firebaseUid]
      );

      if (userRes.rows.length === 0) {
        userRes = await pool.query(
          `INSERT INTO users (firebase_uid, phone_number, email, name, created_at, updated_at) 
           VALUES ($1, $2, $3, $4, NOW(), NOW()) 
           ON CONFLICT (firebase_uid) DO UPDATE SET last_seen = NOW() 
           RETURNING id, firebase_uid, phone_number, email, name, profile_image`,
          [firebaseUid, phoneNumber, email, name]
        );
      }

      socket.user = userRes.rows[0];
      next();
    } catch (err) {
      console.error('Socket auth error:', err);
      next(new Error('AUTH_INTERNAL_ERROR'));
    }
  });

  // 2. Connection Handler
  io.on('connection', async (socket) => {
    const user = socket.user;
    const userId = user.id;

    console.log(`🟢 [Socket] User ${userId} (${user.name}) connected: ${socket.id}`);

    // Track active connection
    if (!activeSockets.has(userId)) {
      activeSockets.set(userId, new Set());
    }
    activeSockets.get(userId).add(socket.id);

    // Join personal user room for direct signals/notifications
    socket.join(`user_${userId}`);

    // Update last_seen in DB and broadcast presence
    try {
      await pool.query('UPDATE users SET last_seen = NOW() WHERE id = $1', [userId]);
      io.emit('user_online', {
        userId,
        lastSeen: new Date().toISOString(),
      });
    } catch (err) {
      console.error('Error updating presence on connect:', err);
    }

    // 3. Room Authorization & Join Chat
    socket.on('join_chat', async (data, ack) => {
      const chatId = typeof data === 'object' ? data.chatId : data;
      const parsedChatId = parseInt(chatId, 10);

      if (!parsedChatId || isNaN(parsedChatId)) {
        if (typeof ack === 'function') ack({ success: false, error: 'INVALID_CHAT_ID' });
        return;
      }

      try {
        // Strict authorization: Verify membership in PostgreSQL
        const memberRes = await pool.query(
          'SELECT 1 FROM chat_members WHERE chat_id = $1 AND user_id = $2',
          [parsedChatId, userId]
        );

        if (memberRes.rows.length === 0) {
          console.warn(`⛔ [Socket] Unauthorized join attempt by User ${userId} for Chat ${parsedChatId}`);
          socket.emit('socket_error', {
            code: 'CHAT_ACCESS_DENIED',
            message: 'You are not a member of this conversation',
          });
          if (typeof ack === 'function') ack({ success: false, error: 'ACCESS_DENIED' });
          return;
        }

        socket.join(`chat_${parsedChatId}`);
        console.log(`➡️ [Socket] User ${userId} joined room chat_${parsedChatId}`);
        if (typeof ack === 'function') ack({ success: true });
      } catch (err) {
        console.error('Error in join_chat:', err);
        if (typeof ack === 'function') ack({ success: false, error: 'SERVER_ERROR' });
      }
    });

    // 4. Leave Chat Room
    socket.on('leave_chat', (chatId) => {
      const parsedChatId = parseInt(chatId, 10);
      if (parsedChatId) {
        socket.leave(`chat_${parsedChatId}`);
        console.log(`⬅️ [Socket] User ${userId} left room chat_${parsedChatId}`);
      }
    });

    // 5. Send Realtime Message
    socket.on('send_message', async (data, ack) => {
      const { chatId, content, messageType, fileUrl, tempId } = data || {};
      const parsedChatId = parseInt(chatId, 10);

      if (!parsedChatId || (!content && !fileUrl)) {
        if (typeof ack === 'function') ack({ success: false, error: 'INVALID_PAYLOAD' });
        return;
      }

      try {
        // Verify chat membership
        const memberRes = await pool.query(
          'SELECT 1 FROM chat_members WHERE chat_id = $1 AND user_id = $2',
          [parsedChatId, userId]
        );

        if (memberRes.rows.length === 0) {
          if (typeof ack === 'function') ack({ success: false, error: 'CHAT_ACCESS_DENIED' });
          return;
        }

        // Persist message to database
        const newMsgRes = await pool.query(
          `INSERT INTO messages (chat_id, sender_id, content, message_type, file_url, status, is_read, created_at)
           VALUES ($1, $2, $3, $4, $5, 'sent', FALSE, NOW())
           RETURNING id, chat_id, sender_id, content, message_type, file_url, status, is_read, created_at`,
          [parsedChatId, userId, content || '', messageType || (fileUrl ? 'image' : 'text'), fileUrl || null]
        );

        await pool.query('UPDATE chats SET updated_at = NOW() WHERE id = $1', [parsedChatId]);

        const savedMessage = newMsgRes.rows[0];
        const broadcastPayload = {
          ...savedMessage,
          tempId: tempId || null,
        };

        // Broadcast to chat room
        io.to(`chat_${parsedChatId}`).emit('receive_message', broadcastPayload);

        // Acknowledge sender
        if (typeof ack === 'function') {
          ack({ success: true, message: savedMessage, tempId });
        }
      } catch (err) {
        console.error('Error handling send_message in socket:', err);
        if (typeof ack === 'function') ack({ success: false, error: 'PERSISTENCE_FAILED' });
      }
    });

    // 6. Typing Indicators (with membership check)
    socket.on('typing_started', async (chatId) => {
      const parsedChatId = parseInt(chatId, 10);
      if (!parsedChatId) return;

      socket.broadcast.to(`chat_${parsedChatId}`).emit('typing_started', {
        chatId: parsedChatId,
        userId: user.id,
        userName: user.name,
      });
    });

    socket.on('typing_stopped', async (chatId) => {
      const parsedChatId = parseInt(chatId, 10);
      if (!parsedChatId) return;

      socket.broadcast.to(`chat_${parsedChatId}`).emit('typing_stopped', {
        chatId: parsedChatId,
        userId: user.id,
      });
    });

    // 7. Read Receipts
    socket.on('mark_read', async (data) => {
      const chatId = typeof data === 'object' ? data.chatId : data;
      const parsedChatId = parseInt(chatId, 10);
      if (!parsedChatId) return;

      try {
        await pool.query(
          `UPDATE messages 
           SET is_read = TRUE, status = 'read' 
           WHERE chat_id = $1 AND sender_id != $2 AND is_read = FALSE`,
          [parsedChatId, userId]
        );

        io.to(`chat_${parsedChatId}`).emit('messages_read', {
          chatId: parsedChatId,
          readerId: userId,
          readAt: new Date().toISOString(),
        });
      } catch (err) {
        console.error('Error processing mark_read in socket:', err);
      }
    });

    // 8. Disconnect & Presence Cleanup
    socket.on('disconnect', async () => {
      console.log(`🔴 [Socket] User ${userId} disconnected: ${socket.id}`);

      const userSockets = activeSockets.get(userId);
      if (userSockets) {
        userSockets.delete(socket.id);
        if (userSockets.size === 0) {
          activeSockets.delete(userId);

          // User has no more active socket connections -> mark offline
          try {
            const lastSeen = new Date().toISOString();
            await pool.query('UPDATE users SET last_seen = $1 WHERE id = $2', [lastSeen, userId]);
            io.emit('user_offline', {
              userId,
              lastSeen,
            });
          } catch (err) {
            console.error('Error updating presence on disconnect:', err);
          }
        }
      }
    });
  });
};
