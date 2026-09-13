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
        name VARCHAR(100),
        email VARCHAR(255) UNIQUE NOT NULL,
        password TEXT NOT NULL,
        profile_image TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // 2. Create chats table
    console.log('Checking/creating "chats" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS chats (
        id SERIAL PRIMARY KEY,
        is_group BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // 3. Create chat_members table
    console.log('Checking/creating "chat_members" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS chat_members (
        chat_id INT REFERENCES chats(id) ON DELETE CASCADE,
        user_id INT REFERENCES users(id) ON DELETE CASCADE,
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
        message_type TEXT DEFAULT 'text',
        file_url TEXT,
        is_read BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Ensure existing databases get the is_read column
    await appDbClient.query(`
      ALTER TABLE messages ADD COLUMN IF NOT EXISTS is_read BOOLEAN DEFAULT FALSE;
    `);

    // 5. Create otp_verifications table
    console.log('Checking/creating "otp_verifications" table...');
    await appDbClient.query(`
      CREATE TABLE IF NOT EXISTS otp_verifications (
        id SERIAL PRIMARY KEY,
        email VARCHAR(255) NOT NULL,
        code VARCHAR(6) NOT NULL,
        expires_at TIMESTAMP NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    console.log('Database tables verified/created successfully!');
  } catch (error) {
    console.error('Error verifying/creating tables:', error);
    process.exit(1);
  } finally {
    await appDbClient.end();
  }

  console.log('Database setup complete.');
}

setupDatabase();
