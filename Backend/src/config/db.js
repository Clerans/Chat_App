const { Pool } = require('pg');
require('dotenv').config();

const isProductionOrCloud = process.env.DB_SSL === 'true' || Boolean(process.env.DATABASE_URL);

const pool = new Pool(
    process.env.DATABASE_URL
        ? {
            connectionString: process.env.DATABASE_URL,
            ssl: { rejectUnauthorized: false },
        }
        : {
            user: process.env.DB_USER,
            host: process.env.DB_HOST,
            database: process.env.DB_NAME,
            password: process.env.DB_PASSWORD,
            port: process.env.DB_PORT,
            ssl: isProductionOrCloud ? { rejectUnauthorized: false } : false,
        }
);

module.exports = pool;

