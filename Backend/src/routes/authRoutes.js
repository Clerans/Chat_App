const router = require('express').Router();
const authController = require('../controllers/authController');
const authMiddleware = require('../middleware/authMiddleware');
const upload = require('../middleware/uploadMiddleware');

// Public route test or health
router.get('/health', (req, res) => res.json({ status: 'ok' }));

// Authenticated Firebase routes
router.post('/sync', authMiddleware, authController.syncUser);
router.get('/me', authMiddleware, authController.getCurrentUser);
router.get('/users', authMiddleware, authController.getUsers);
router.put('/profile', authMiddleware, upload.single('profile_image'), authController.updateProfile);

module.exports = router;
