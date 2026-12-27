const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });

function required(name) {
  const value = process.env[name];
  if (!value || value.trim() === '') {
    throw new Error(
      `Missing environment variable ${name}. Copy backend/.env.example to ` +
        'backend/.env and fill it.'
    );
  }
  return value;
}

function readPort() {
  const value = Number(process.env.PORT);
  if (!Number.isInteger(value) || value < 1 || value > 65535) {
    return 3000;
  }
  return value;
}

module.exports = {
  port: readPort(),
  host: process.env.HOST || '127.0.0.1',
  jwtSecret: required('JWT_SECRET'),
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '7d',
  dbPath: process.env.DB_PATH || path.join(__dirname, '../data/travelsafe.sqlite'),
  uploadDir: process.env.UPLOAD_DIR || path.join(__dirname, '../uploads'),
  publicBaseUrl: process.env.PUBLIC_BASE_URL || 'http://localhost:3000',
};
