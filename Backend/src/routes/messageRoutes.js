const router = require('express').Router();
const messageController = require('../controllers/messageController');
const authMiddleware = require('../middleware/authMiddleware');
const upload = require('../middleware/uploadMiddleware');

router.post('/', authMiddleware, upload.single('file'), messageController.sendMessage);
router.get('/:chatId', authMiddleware, messageController.getMessages);
router.put('/read/:chatId', authMiddleware, messageController.markAsRead);

module.exports = router;
