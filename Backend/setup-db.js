const { Client } = require('pg');
require('dotenv').config();

async function setupDatabase() {
  const isCloud = process.env.DB_SSL === 'true' || Boolean(process.env.DATABASE_URL);
  const clientConfig = process.env.DATABASE_URL
    ? {
        connectionString: process.env.DATABASE_URL,
        ssl: { rejectUnauthorized: false },
      }
    : {
        user: process.env.DB_USER || 'postgres',
        host: process.env.DB_HOST || 'localhost',
        database: process.env.DB_NAME || 'postgres',
        password: process.env.DB_PASSWORD || '',
        port: process.env.DB_PORT || 5432,
        ssl: isCloud ? { rejectUnauthorized: false } : false,
      };

  console.log(`Connecting to PostgreSQL database (${process.env.DB_HOST || 'via DATABASE_URL'})...`);
  const appDbClient = new Client(clientConfig);

  try {
    await appDbClient.connect();
    console.log('Connected to PostgreSQL successfully.');

    // 1. Create users table
    console.log('Checking/creating "users" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        firebase_uid VARCHAR(128) UNIQUE,
        phone_number VARCHAR(32) UNIQUE,
        name VARCHAR(100) NOT NULL DEFAULT 'User',
        email VARCHAR(255) UNIQUE,
        password TEXT,
        profile_image TEXT,
        last_seen TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Ensure columns exist on existing databases
    await appDbClient.query(`
      ALTER TABLE users 
      ADD COLUMN IF NOT EXISTS firebase_uid VARCHAR(128) UNIQUE,
      ADD COLUMN IF NOT EXISTS phone_number VARCHAR(32) UNIQUE,
      ADD COLUMN IF NOT EXISTS last_seen TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
    `);

    // 2. Create chats table
    console.log('Checking/creating "chats" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS chats (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100),
        is_group BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // 3. Create chat_members table
    console.log('Checking/creating "chat_members" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS chat_members (
        chat_id INT REFERENCES chats(id) ON DELETE CASCADE,
        user_id INT REFERENCES users(id) ON DELETE CASCADE,
        joined_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (chat_id, user_id)
      );
    `);

    // 4. Create messages table
    console.log('Checking/creating "messages" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS messages (
        id SERIAL PRIMARY KEY,
        chat_id INT REFERENCES chats(id) ON DELETE CASCADE,
        sender_id INT REFERENCES users(id) ON DELETE CASCADE,
        content TEXT,
        message_type VARCHAR(32) DEFAULT 'text',
        file_url TEXT,
        status VARCHAR(20) DEFAULT 'sent',
        is_read BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Ensure existing databases get missing columns
    await appDbClient.query(`
      ALTER TABLE messages 
      ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'sent',
      ADD COLUMN IF NOT EXISTS is_read BOOLEAN DEFAULT FALSE;
    `);

    // 5. Create indexes
    console.log('Checking/creating indexes...');
    await appDbClient.query(`
      CREATE INDEX IF NOT EXISTS idx_users_firebase_uid ON users(firebase_uid);
      CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone_number);
      CREATE INDEX IF NOT EXISTS idx_chat_members_user ON chat_members(user_id);
      CREATE INDEX IF NOT EXISTS idx_chat_members_chat ON chat_members(chat_id);
      CREATE INDEX IF NOT EXISTS idx_messages_chat_created ON messages(chat_id, created_at DESC);
      CREATE INDEX IF NOT EXISTS idx_messages_sender ON messages(sender_id);
    `);

    console.log('Database tables and indexes verified/created successfully!');
  } catch (error) {
    console.error('Error verifying/creating tables:', error);
    process.exit(1);
  } finally {
    await appDbClient.end();
  }

  console.log('Database setup complete.');
}

setupDatabase();
