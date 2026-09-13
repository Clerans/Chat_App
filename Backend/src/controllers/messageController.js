const pool = require('../config/db');

exports.sendMessage = async (req, res) => {
    const { chatId, content, messageType } = req.body;
    const fileUrl = req.file ? `/uploads/${req.file.filename}` : null;
    const resolvedType = messageType || (fileUrl ? 'image' : 'text');

    try {
        const newMessage = await pool.query(
            'INSERT INTO messages (chat_id, sender_id, content, message_type, file_url, created_at) VALUES ($1, $2, $3, $4, $5, NOW()) RETURNING *',
            [chatId, req.user.id, content, resolvedType, fileUrl]
        );

        res.json(newMessage.rows[0]);
    } catch (err) {
        console.error("Error in sendMessage:", err);
        res.status(500).send('Server Error: ' + err.message);
    }
};

exports.getMessages = async (req, res) => {
    const { chatId } = req.params;

    try {
        const messages = await pool.query(
            'SELECT * FROM messages WHERE chat_id = $1 ORDER BY created_at ASC',
            [chatId]
        );
        res.json(messages.rows);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.markAsRead = async (req, res) => {
    const { chatId } = req.params;

    try {
        await pool.query(
            'UPDATE messages SET is_read = TRUE WHERE chat_id = $1 AND sender_id != $2 AND is_read = FALSE',
            [chatId, req.user.id]
        );
        res.json({ success: true, msg: 'Messages marked as read' });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};
