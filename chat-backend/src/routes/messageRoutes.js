const router = require('express').Router();
const messageController = require('../controllers/messageController');
const authMiddleware = require('../middleware/authMiddleware');
const multer = require('multer');
const path = require('path');

const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, 'src/uploads');
    },
    filename: (req, file, cb) => {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});

const upload = multer({ storage: storage });

router.post('/', authMiddleware, upload.single('file'), messageController.sendMessage);
router.get('/:chatId', authMiddleware, messageController.getMessages);
router.put('/read/:chatId', authMiddleware, messageController.markAsRead);

module.exports = router;
