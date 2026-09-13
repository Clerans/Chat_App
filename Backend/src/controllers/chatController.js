const pool = require('../config/db');

exports.createChat = async (req, res) => {
    const { userId } = req.body;
    if (!userId) {
        return res.status(400).send('UserId param not sent with request');
    }

    try {
        // Check if chat exists
        const chat = await pool.query(
            `SELECT c.id, c.created_at
       FROM chats c
       JOIN chat_members cm1 ON c.id = cm1.chat_id
       JOIN chat_members cm2 ON c.id = cm2.chat_id
       WHERE cm1.user_id = $1 AND cm2.user_id = $2`,
            [req.user.id, userId]
        );

        if (chat.rows.length > 0) {
            return res.send(chat.rows[0]);
        }

        // Create new chat
        const newChat = await pool.query(
            'INSERT INTO chats (created_at) VALUES (NOW()) RETURNING *'
        );
        const chatId = newChat.rows[0].id;

        await pool.query(
            'INSERT INTO chat_members (chat_id, user_id) VALUES ($1, $2), ($1, $3)',
            [chatId, req.user.id, userId]
        );

        const fullChat = await pool.query('SELECT * FROM chats WHERE id = $1', [chatId]);
        res.status(200).json(fullChat.rows[0]);

    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.getUserChats = async (req, res) => {
    try {
        const chats = await pool.query(
            `SELECT c.*,
       (SELECT json_agg(json_build_object('id', u.id, 'name', u.name, 'profile_image', u.profile_image))
        FROM chat_members cm
        JOIN users u ON cm.user_id = u.id
        WHERE cm.chat_id = c.id AND u.id != $1) as other_users,
       (SELECT content FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message,
       (SELECT created_at FROM messages m WHERE m.chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message_time,
       (SELECT COUNT(*)::int FROM messages m WHERE m.chat_id = c.id AND m.sender_id != $1 AND m.is_read = FALSE) as unread_count
       FROM chats c
       JOIN chat_members cm ON c.id = cm.chat_id
       WHERE cm.user_id = $1`,
            [req.user.id]
        );
        res.status(200).send(chats.rows);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};
