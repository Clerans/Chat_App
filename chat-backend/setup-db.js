const { Client } = require('pg');
require('dotenv').config();

async function setupDatabase() {
  const dbUser = process.env.DB_USER || 'postgres';
  const dbHost = process.env.DB_HOST || 'localhost';
  const dbPassword = process.env.DB_PASSWORD || '';
  const dbPort = process.env.DB_PORT || 5432;
  const dbName = process.env.DB_NAME || 'chatapp';

  console.log(`Connecting to PostgreSQL at ${dbHost}:${dbPort} as user "${dbUser}" to check for database "${dbName}"...`);

  // First connection: connect to 'postgres' system database to check/create the target database
  const client = new Client({
    user: dbUser,
    host: dbHost,
    database: 'postgres', // connect to default db
    password: dbPassword,
    port: dbPort,
  });

  try {
    await client.connect();
    console.log('Connected to PostgreSQL system database.');

    // Check if the database exists
    const checkDbResult = await client.query(
      `SELECT 1 FROM pg_database WHERE datname = $1`,
      [dbName]
    );

    if (checkDbResult.rowCount === 0) {
      console.log(`Database "${dbName}" does not exist. Creating database...`);
      // CREATE DATABASE cannot be run inside a transaction block, pg library handles this fine if run directly
      await client.query(`CREATE DATABASE "${dbName}"`);
      console.log(`Database "${dbName}" created successfully!`);
    } else {
      console.log(`Database "${dbName}" already exists.`);
    }
  } catch (error) {
    console.error('Error during database checking/creation:', error);
    process.exit(1);
  } finally {
    await client.end();
  }

  console.log(`Connecting to the database "${dbName}" to verify/create tables...`);

  // Second connection: connect to the newly created/existing 'chatapp' database to run DDL
  const appDbClient = new Client({
    user: dbUser,
    host: dbHost,
    database: dbName,
    password: dbPassword,
    port: dbPort,
  });

  try {
    await appDbClient.connect();
    console.log(`Connected to "${dbName}" database.`);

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
