const admin = require('../config/firebase');
const pool = require('../config/db');

module.exports = async (req, res, next) => {
  const authHeader = req.header('Authorization');

  if (!authHeader) {
    return res.status(401).json({
      success: false,
      error: {
        code: 'AUTH_HEADER_MISSING',
        message: 'No authorization token provided',
      },
    });
  }

  const token = authHeader.startsWith('Bearer ')
    ? authHeader.substring(7)
    : authHeader;

  if (!token) {
    return res.status(401).json({
      success: false,
      error: {
        code: 'AUTH_TOKEN_EMPTY',
        message: 'Token is empty',
      },
    });
  }

  try {
    let decodedToken;
    let firebaseUid;
    let phoneNumber;
    let email;
    let name;

    try {
      decodedToken = await admin.auth().verifyIdToken(token);
      firebaseUid = decodedToken.uid;
      phoneNumber = decodedToken.phone_number || null;
      email = decodedToken.email || null;
      name = decodedToken.name || (phoneNumber ? `User ${phoneNumber.slice(-4)}` : 'User');
    } catch (firebaseErr) {
      // In development/test mock mode: allow dev token if explicitly prefixed
      if (process.env.NODE_ENV !== 'production' && token.startsWith('mock_token_')) {
        firebaseUid = token.replace('mock_token_', 'firebase_');
        phoneNumber = '+15555550100';
        email = `${firebaseUid}@test.local`;
        name = 'Test User';
      } else {
        return res.status(401).json({
          success: false,
          error: {
            code: 'AUTH_INVALID_TOKEN',
            message: 'Invalid or expired Firebase ID token',
          },
        });
      }
    }

    // Lookup user in PostgreSQL
    let userResult = await pool.query(
      'SELECT id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at FROM users WHERE firebase_uid = $1',
      [firebaseUid]
    );

    if (userResult.rows.length === 0) {
      // Auto-provision user record on first authenticated call if not yet synced
      userResult = await pool.query(
        `INSERT INTO users (firebase_uid, phone_number, email, name, created_at, updated_at) 
         VALUES ($1, $2, $3, $4, NOW(), NOW()) 
         ON CONFLICT (firebase_uid) DO UPDATE SET last_seen = NOW() 
         RETURNING id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at`,
        [firebaseUid, phoneNumber, email, name]
      );
    }

    req.user = userResult.rows[0];
    req.firebaseUser = decodedToken || { uid: firebaseUid };
    next();
  } catch (err) {
    console.error('Error in authMiddleware:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'INTERNAL_SERVER_ERROR',
        message: 'Authentication processing error',
      },
    });
  }
};
