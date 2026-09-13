const pool = require('../config/db');

/**
 * Create or retrieve an existing direct (1-to-1) chat
 */
exports.createChat = async (req, res) => {
  const targetUserId = parseInt(req.body.userId, 10);
  const currentUserId = req.user.id;

  if (!targetUserId || isNaN(targetUserId)) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'INVALID_USER_ID',
        message: 'A valid target userId is required',
      },
    });
  }

  if (targetUserId === currentUserId) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'SELF_CHAT_NOT_ALLOWED',
        message: 'Cannot create a direct chat with yourself',
      },
    });
  }

  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Verify target user exists
    const targetUserRes = await client.query('SELECT id, name, profile_image FROM users WHERE id = $1', [targetUserId]);
    if (targetUserRes.rows.length === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({
        success: false,
        error: {
          code: 'USER_NOT_FOUND',
          message: 'Target user does not exist',
        },
      });
    }

    // Check if 1-to-1 chat already exists between these 2 users
    const existingChat = await client.query(
      `SELECT c.id, c.is_group, c.created_at, c.updated_at
       FROM chats c
       JOIN chat_members cm1 ON c.id = cm1.chat_id AND cm1.user_id = $1
       JOIN chat_members cm2 ON c.id = cm2.chat_id AND cm2.user_id = $2
       WHERE c.is_group = FALSE
       LIMIT 1`,
      [currentUserId, targetUserId]
    );

    let chatId;

    if (existingChat.rows.length > 0) {
      chatId = existingChat.rows[0].id;
    } else {
      // Create new chat
      const newChatRes = await client.query(
        'INSERT INTO chats (is_group, created_at, updated_at) VALUES (FALSE, NOW(), NOW()) RETURNING id'
      );
      chatId = newChatRes.rows[0].id;

      // Insert both members
      await client.query(
        'INSERT INTO chat_members (chat_id, user_id, joined_at) VALUES ($1, $2, NOW()), ($1, $3, NOW())',
        [chatId, currentUserId, targetUserId]
      );
    }

    await client.query('COMMIT');

    // Fetch full chat representation
    const fullChatRes = await pool.query(
      `SELECT c.id, c.is_group, c.created_at, c.updated_at,
        (SELECT json_agg(json_build_object('id', u.id, 'name', u.name, 'profile_image', u.profile_image, 'phone_number', u.phone_number, 'last_seen', u.last_seen))
         FROM chat_members cm
         JOIN users u ON cm.user_id = u.id
         WHERE cm.chat_id = c.id AND u.id != $1) as other_users,
        (SELECT content FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message,
        (SELECT created_at FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message_time,
        (SELECT status FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message_status,
        (SELECT COUNT(*)::int FROM messages m WHERE m.chat_id = c.id AND m.sender_id != $1 AND m.is_read = FALSE) as unread_count
       FROM chats c
       WHERE c.id = $2`,
      [currentUserId, chatId]
    );

    res.status(200).json({
      success: true,
      chat: fullChatRes.rows[0],
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Error in createChat:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'CHAT_CREATION_FAILED',
        message: 'Could not create or retrieve chat',
      },
    });
  } finally {
    client.release();
  }
};

/**
 * Get all chats for the authenticated user
 */
exports.getUserChats = async (req, res) => {
  const currentUserId = req.user.id;

  try {
    const chats = await pool.query(
      `SELECT c.id, c.name, c.is_group, c.created_at, c.updated_at,
        (SELECT json_agg(json_build_object('id', u.id, 'name', u.name, 'profile_image', u.profile_image, 'phone_number', u.phone_number, 'last_seen', u.last_seen))
         FROM chat_members cm
         JOIN users u ON cm.user_id = u.id
         WHERE cm.chat_id = c.id AND u.id != $1) as other_users,
        (SELECT content FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message,
        (SELECT message_type FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message_type,
        (SELECT created_at FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message_time,
        (SELECT status FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message_status,
        (SELECT COUNT(*)::int FROM messages m WHERE m.chat_id = c.id AND m.sender_id != $1 AND m.is_read = FALSE) as unread_count
       FROM chats c
       JOIN chat_members cm ON c.id = cm.chat_id
       WHERE cm.user_id = $1
       ORDER BY 
         COALESCE((SELECT created_at FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1), c.updated_at) DESC`,
      [currentUserId]
    );

    res.status(200).json({
      success: true,
      chats: chats.rows,
    });
  } catch (err) {
    console.error('Error in getUserChats:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'FETCH_CHATS_FAILED',
        message: 'Failed to retrieve conversations',
      },
    });
  }
};
