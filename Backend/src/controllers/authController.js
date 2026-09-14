const pool = require('../config/db');

/**
 * Sync user profile between Firebase and PostgreSQL
 * Idempotent: ensures user exists and updates fields if provided
 */
exports.syncUser = async (req, res) => {
  const { name, phoneNumber, email, profileImage } = req.body;
  const firebaseUid = req.firebaseUser.uid;

  try {
    const existing = await pool.query(
      'SELECT id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at FROM users WHERE firebase_uid = $1',
      [firebaseUid]
    );

    let user;
    if (existing.rows.length === 0) {
      const insertResult = await pool.query(
        `INSERT INTO users (firebase_uid, phone_number, email, name, profile_image, created_at, updated_at)
         VALUES ($1, $2, $3, $4, $5, NOW(), NOW())
         RETURNING id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at`,
        [
          firebaseUid,
          phoneNumber || req.user?.phone_number || null,
          email || req.user?.email || null,
          name || req.user?.name || 'User',
          profileImage || null,
        ]
      );
      user = insertResult.rows[0];
    } else {
      user = existing.rows[0];
      const updates = [];
      const values = [firebaseUid];
      let paramIndex = 2;

      if (name && name !== user.name) {
        updates.push(`name = $${paramIndex++}`);
        values.push(name);
      }
      if (phoneNumber && phoneNumber !== user.phone_number) {
        updates.push(`phone_number = $${paramIndex++}`);
        values.push(phoneNumber);
      }
      if (email && email !== user.email) {
        updates.push(`email = $${paramIndex++}`);
        values.push(email);
      }
      if (profileImage && profileImage !== user.profile_image) {
        updates.push(`profile_image = $${paramIndex++}`);
        values.push(profileImage);
      }

      if (updates.length > 0) {
        updates.push('updated_at = NOW()');
        const updateQuery = `UPDATE users SET ${updates.join(', ')} WHERE firebase_uid = $1 RETURNING id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at`;
        const updateResult = await pool.query(updateQuery, values);
        user = updateResult.rows[0];
      }
    }

    res.status(200).json({
      success: true,
      user,
    });
  } catch (err) {
    console.error('Error in syncUser:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'SYNC_ERROR',
        message: 'Failed to synchronize user profile',
      },
    });
  }
};

/**
 * Get current authenticated user profile
 */
exports.getCurrentUser = async (req, res) => {
  try {
    const userResult = await pool.query(
      'SELECT id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at FROM users WHERE id = $1',
      [req.user.id]
    );

    if (userResult.rows.length === 0) {
      return res.status(404).json({
        success: false,
        error: {
          code: 'USER_NOT_FOUND',
          message: 'User profile not found',
        },
      });
    }

    res.status(200).json({
      success: true,
      user: userResult.rows[0],
    });
  } catch (err) {
    console.error('Error in getCurrentUser:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'SERVER_ERROR',
        message: 'Failed to fetch user profile',
      },
    });
  }
};

/**
 * Get all other contacts/users in the system
 */
exports.getUsers = async (req, res) => {
  try {
    const users = await pool.query(
      'SELECT id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at FROM users WHERE id != $1 ORDER BY name ASC',
      [req.user.id]
    );
    res.status(200).json({
      success: true,
      users: users.rows,
    });
  } catch (err) {
    console.error('Error in getUsers:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'SERVER_ERROR',
        message: 'Failed to fetch users',
      },
    });
  }
};

/**
 * Update user display name or profile image
 */
exports.updateProfile = async (req, res) => {
  const { name } = req.body;
  const profileImage = req.file ? `/uploads/${req.file.filename}` : null;

  try {
    let result;
    if (profileImage && name) {
      result = await pool.query(
        'UPDATE users SET name = $1, profile_image = $2, updated_at = NOW() WHERE id = $3 RETURNING id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at',
        [name, profileImage, req.user.id]
      );
    } else if (profileImage) {
      result = await pool.query(
        'UPDATE users SET profile_image = $1, updated_at = NOW() WHERE id = $2 RETURNING id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at',
        [profileImage, req.user.id]
      );
    } else if (name) {
      result = await pool.query(
        'UPDATE users SET name = $1, updated_at = NOW() WHERE id = $2 RETURNING id, firebase_uid, phone_number, email, name, profile_image, last_seen, created_at',
        [name, req.user.id]
      );
    } else {
      return res.status(400).json({
        success: false,
        error: {
          code: 'NO_UPDATES',
          message: 'No profile updates provided',
        },
      });
    }

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        error: {
          code: 'USER_NOT_FOUND',
          message: 'User not found',
        },
      });
    }

    res.status(200).json({
      success: true,
      user: result.rows[0],
    });
  } catch (err) {
    console.error('Error in updateProfile:', err);
    res.status(500).json({
      success: false,
      error: {
        code: 'SERVER_ERROR',
        message: 'Failed to update profile',
      },
    });
  }
};
