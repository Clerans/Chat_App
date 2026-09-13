const pool = require('../config/db');

async function runMigration() {
  console.log('Running 001_firebase_auth_migration...');
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // 1. Ensure users table has firebase_uid and phone_number columns
    await client.query(`
      ALTER TABLE users 
      ADD COLUMN IF NOT EXISTS firebase_uid VARCHAR(128) UNIQUE,
      ADD COLUMN IF NOT EXISTS phone_number VARCHAR(32) UNIQUE,
      ADD COLUMN IF NOT EXISTS last_seen TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
    `);

    // 2. Make password and email nullable for users authenticating via Firebase Phone
    await client.query(`
      ALTER TABLE users 
      ALTER COLUMN password DROP NOT NULL,
      ALTER COLUMN email DROP NOT NULL;
    `);

    // 3. Ensure chats table has updated_at and name
    await client.query(`
      ALTER TABLE chats 
      ADD COLUMN IF NOT EXISTS name VARCHAR(100),
      ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
    `);

    // 4. Ensure chat_members has joined_at
    await client.query(`
      ALTER TABLE chat_members
      ADD COLUMN IF NOT EXISTS joined_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
    `);

    // 5. Ensure messages table has status column
    await client.query(`
      ALTER TABLE messages 
      ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'sent',
      ADD COLUMN IF NOT EXISTS is_read BOOLEAN DEFAULT FALSE;
    `);

    // 6. Create performance and lookup indexes
    await client.query(`
      CREATE INDEX IF NOT EXISTS idx_users_firebase_uid ON users(firebase_uid);
      CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone_number);
      CREATE INDEX IF NOT EXISTS idx_chat_members_user ON chat_members(user_id);
      CREATE INDEX IF NOT EXISTS idx_chat_members_chat ON chat_members(chat_id);
      CREATE INDEX IF NOT EXISTS idx_messages_chat_created ON messages(chat_id, created_at DESC);
      CREATE INDEX IF NOT EXISTS idx_messages_sender ON messages(sender_id);
    `);

    await client.query('COMMIT');
    console.log('001_firebase_auth_migration completed successfully.');
  } catch (error) {
    await client.query('ROLLBACK');
    console.error('Migration failed:', error);
    throw error;
  } finally {
    client.release();
  }
}

if (require.main === module) {
  runMigration().then(() => process.exit(0)).catch(() => process.exit(1));
}

module.exports = runMigration;
