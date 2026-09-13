const pool = require('../config/db');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

exports.register = async (req, res) => {
    const { name, email, password } = req.body;

    try {
        // Check if user exists
        const user = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
        if (user.rows.length > 0) {
            return res.status(401).json({ msg: 'User already exists' });
        }

        // Hash password
        const salt = await bcrypt.genSalt(10);
        const bcryptPassword = await bcrypt.hash(password, salt);

        // Insert user
        const newUser = await pool.query(
            'INSERT INTO users (name, email, password, created_at) VALUES ($1, $2, $3, NOW()) RETURNING *',
            [name, email, bcryptPassword]
        );

        // Generate JWT
        const payload = {
            user: {
                id: newUser.rows[0].id,
            },
        };

        jwt.sign(
            payload,
            process.env.JWT_SECRET,
            { expiresIn: '7d' },
            (err, token) => {
                if (err) throw err;
                res.json({ token, user: newUser.rows[0] });
            }
        );
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.login = async (req, res) => {
    const { email, password } = req.body;

    try {
        // Check if user exists
        const user = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
        if (user.rows.length === 0) {
            return res.status(401).json({ msg: 'Invalid Credential' });
        }

        // Verify password
        const validPassword = await bcrypt.compare(password, user.rows[0].password);
        if (!validPassword) {
            return res.status(401).json({ msg: 'Invalid Credential' });
        }

        // Generate JWT
        const payload = {
            user: {
                id: user.rows[0].id,
            },
        };

        jwt.sign(
            payload,
            process.env.JWT_SECRET,
            { expiresIn: '7d' },
            (err, token) => {
                if (err) throw err;
                res.json({ token, user: user.rows[0] });
            }
        );
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.getUsers = async (req, res) => {
    try {
        const users = await pool.query('SELECT id, name, email, profile_image, created_at FROM users WHERE id != $1', [req.user.id]);
        res.json(users.rows);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.updateProfile = async (req, res) => {
    const { name } = req.body;
    const profileImage = req.file ? `/uploads/${req.file.filename}` : null;

    try {
        let result;
        if (profileImage && name) {
            result = await pool.query(
                'UPDATE users SET name = $1, profile_image = $2 WHERE id = $3 RETURNING id, name, email, profile_image, created_at',
                [name, profileImage, req.user.id]
            );
        } else if (profileImage) {
            result = await pool.query(
                'UPDATE users SET profile_image = $1 WHERE id = $2 RETURNING id, name, email, profile_image, created_at',
                [profileImage, req.user.id]
            );
        } else if (name) {
            result = await pool.query(
                'UPDATE users SET name = $1 WHERE id = $2 RETURNING id, name, email, profile_image, created_at',
                [name, req.user.id]
            );
        } else {
            return res.status(400).json({ msg: 'Nothing to update' });
        }

        if (result.rows.length === 0) {
            return res.status(404).json({ msg: 'User not found' });
        }

        res.json(result.rows[0]);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.sendOTP = async (req, res) => {
    const { email } = req.body;
    if (!email) {
        return res.status(400).json({ msg: 'Email is required' });
    }

    try {
        const code = Math.floor(100000 + Math.random() * 900000).toString();
        const expiresAt = new Date(Date.now() + 5 * 60 * 1000); // 5 minutes expiration

        await pool.query(
            'INSERT INTO otp_verifications (email, code, expires_at) VALUES ($1, $2, $3)',
            [email, code, expiresAt]
        );

        console.log(`\n=======================================\n[OTP SERVICE] CODE FOR ${email}: ${code}\n=======================================\n`);

        // We return the code in response to make it easy for testing, alongside logging it
        res.json({ success: true, msg: 'OTP sent successfully', code });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};

exports.verifyOTP = async (req, res) => {
    const { email, code } = req.body;
    if (!email || !code) {
        return res.status(400).json({ msg: 'Email and code are required' });
    }

    try {
        const result = await pool.query(
            'SELECT * FROM otp_verifications WHERE email = $1 AND expires_at > NOW() ORDER BY created_at DESC LIMIT 1',
            [email]
        );

        if (result.rows.length === 0) {
            return res.status(400).json({ valid: false, msg: 'OTP has expired or does not exist' });
        }

        const latestOTP = result.rows[0];
        if (latestOTP.code !== code) {
            return res.status(400).json({ valid: false, msg: 'Invalid verification code' });
        }

        // OTP is valid. Clean up all OTPs for this email to prevent reuse.
        await pool.query('DELETE FROM otp_verifications WHERE email = $1', [email]);

        res.json({ valid: true, msg: 'OTP verified successfully' });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
};
