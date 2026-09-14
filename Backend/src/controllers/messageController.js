const pool = require('../config/db');

/**
 * Check if a user is a member of a specific chat
 */
async function isChatMember(chatId, userId) {
  const result = await pool.query(
    'SELECT 1 FROM chat_members WHERE chat_id = $1 AND user_id = $2',
    [chatId, userId]
  );
  return result.rows.length > 0;
}

/**
 * Send a message (text or file attachment)
 */
exports.sendMessage = async (req, res) => {
  const chatId = parseInt(req.body.chatId, 10);
  const content = req.body.content ? req.body.content.trim() : '';
  const fileUrl = req.file ? `/uploads/${req.file.filename}` : null;
  const messageType = req.body.messageType || (fileUrl ? 'image' : 'text');
  const currentUserId = req.user.id;

  if (!chatId || isNaN(chatId)) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'INVALID_CHAT_ID',
        message: 'A valid chatId is required',
      },
    });
  }

  if (!content && !fileUrl) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'EMPTY_MESSAGE',
        message: 'Message content or file attachment is required',
      },
    });
  }

  try {
    // 1. Authorization: Verify caller is a member of the chat
    const member = await isChatMember(chatId, currentUserId);
    if (!member) {
      return res.status(403).json({
        success: false,
        error: {
          code: 'CHAT_ACCESS_DENIED',
          message: 'You are not a member of this chat conversation',
        },
      });
    }

    // 2. Persist message with server-derived sender identity
    const newMessage = await pool.query(
      `INSERT INTO messages (chat_id, sender_id, content, message_type, file_url, status, is_read, created_at)
       VALUES ($1, $2, $3, $4, $5, 'sent', FALSE, NOW())
       RETURNING id, chat_id, sender_id, content, message_type, file_url, status, is_read, created_at`,
      [chatId, currentUserId, content, messageType, fileUrl]
    );

    // 3. Update chat's updated_at timestamp
    await pool.query('UPDATE chats SET updated_at = NOW() WHERE id = $1', [chatId]);

    res.status(201).json({
      success: true,
      message: newMessage.rows[0],
    });
  } catch (err) {
    console.error('Error in sendMessage:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'MESSAGE_SEND_FAILED',
        message: 'Failed to send message',
      },
    });
  }
};

/**
 * Get messages with cursor-based pagination
 */
exports.getMessages = async (req, res) => {
  const chatId = parseInt(req.params.chatId, 10);
  const currentUserId = req.user.id;
  const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 30, 1), 100);
  const before = req.query.before; // ISO timestamp or integer ID cursor

  if (!chatId || isNaN(chatId)) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'INVALID_CHAT_ID',
        message: 'A valid chatId is required',
      },
    });
  }

  try {
    // 1. Authorization: Verify caller is a member
    const member = await isChatMember(chatId, currentUserId);
    if (!member) {
      return res.status(403).json({
        success: false,
        error: {
          code: 'CHAT_ACCESS_DENIED',
          message: 'You are not authorized to view messages in this chat',
        },
      });
    }

    // 2. Cursor pagination query
    let query;
    let params;

    if (before) {
      query = `
        SELECT id, chat_id, sender_id, content, message_type, file_url, status, is_read, created_at
        FROM messages
        WHERE chat_id = $1 AND created_at < $2
        ORDER BY created_at DESC
        LIMIT $3
      `;
      params = [chatId, before, limit + 1];
    } else {
      query = `
        SELECT id, chat_id, sender_id, content, message_type, file_url, status, is_read, created_at
        FROM messages
        WHERE chat_id = $1
        ORDER BY created_at DESC
        LIMIT $2
      `;
      params = [chatId, limit + 1];
    }

    const result = await pool.query(query, params);
    const hasMore = result.rows.length > limit;
    const messages = hasMore ? result.rows.slice(0, limit) : result.rows;

    // Reverse to return in chronological order (oldest first in window)
    messages.reverse();

    const nextCursor = messages.length > 0 ? messages[0].created_at : null;

    res.status(200).json({
      success: true,
      messages,
      pagination: {
        limit,
        hasMore,
        nextCursor,
      },
    });
  } catch (err) {
    console.error('Error in getMessages:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'FETCH_MESSAGES_FAILED',
        message: 'Failed to retrieve messages',
      },
    });
  }
};

/**
 * Mark messages as read by the recipient
 */
exports.markAsRead = async (req, res) => {
  const chatId = parseInt(req.params.chatId, 10);
  const currentUserId = req.user.id;

  if (!chatId || isNaN(chatId)) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'INVALID_CHAT_ID',
        message: 'A valid chatId is required',
      },
    });
  }

  try {
    const member = await isChatMember(chatId, currentUserId);
    if (!member) {
      return res.status(403).json({
        success: false,
        error: {
          code: 'CHAT_ACCESS_DENIED',
          message: 'You are not a member of this chat',
        },
      });
    }

    const updateRes = await pool.query(
      `UPDATE messages 
       SET is_read = TRUE, status = 'read' 
       WHERE chat_id = $1 AND sender_id != $2 AND is_read = FALSE
       RETURNING id`,
      [chatId, currentUserId]
    );

    res.status(200).json({
      success: true,
      readCount: updateRes.rowCount,
      message: 'Messages marked as read',
    });
  } catch (err) {
    console.error('Error in markAsRead:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'MARK_READ_FAILED',
        message: 'Failed to mark messages as read',
      },
    });
  }
};
