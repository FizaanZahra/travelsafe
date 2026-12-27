// Owner: Backend Member 1 - Authentication + User Management
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');

const db = require('../db/db');
const config = require('../config');
const { requireAuth } = require('../middleware/auth');
const { HttpError, asyncHandler } = require('../utils/http');
const { isNonEmptyString, digitsOnly } = require('../utils/validate');

const router = express.Router();
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function toUser(row) {
  return {
    id: row.id,
    fullName: row.fullName,
    email: row.email,
    phone: row.phone,
  };
}

function makeToken(userId) {
  return jwt.sign({ sub: userId }, config.jwtSecret, {
    expiresIn: config.jwtExpiresIn,
  });
}

// POST /api/auth/register
router.post(
  '/auth/register',
  asyncHandler(async (req, res) => {
    const { fullName, email, phone, password } = req.body || {};

    if (!isNonEmptyString(fullName) || fullName.trim().length < 2) {
      throw new HttpError(400, 'INVALID_NAME', 'Enter your full name.');
    }
    if (typeof email !== 'string' || !EMAIL_PATTERN.test(email.trim())) {
      throw new HttpError(400, 'INVALID_EMAIL', 'Enter a valid email address.');
    }
    if (digitsOnly(phone).length < 10) {
      throw new HttpError(400, 'INVALID_PHONE', 'Enter a phone number with at least 10 digits.');
    }
    if (typeof password !== 'string' || password.length < 6) {
      throw new HttpError(400, 'WEAK_PASSWORD', 'Password must be at least 6 characters.');
    }

    const cleanEmail = email.trim().toLowerCase();
    const existing = db.prepare('SELECT id FROM users WHERE email = ?').get(cleanEmail);
    if (existing) {
      throw new HttpError(409, 'EMAIL_EXISTS', 'An account with this email already exists.');
    }

    const user = {
      id: crypto.randomUUID(),
      fullName: fullName.trim(),
      email: cleanEmail,
      phone: phone.trim(),
      passwordHash: await bcrypt.hash(password, 10),
      createdAt: new Date().toISOString(),
    };

    db.prepare(
      `INSERT INTO users (id, fullName, email, phone, passwordHash, createdAt)
       VALUES (@id, @fullName, @email, @phone, @passwordHash, @createdAt)`
    ).run(user);

    return res.status(201).json({ token: makeToken(user.id), user: toUser(user) });
  })
);

// POST /api/auth/login
router.post(
  '/auth/login',
  asyncHandler(async (req, res) => {
    const { email, password } = req.body || {};

    if (typeof email !== 'string' || typeof password !== 'string') {
      throw new HttpError(400, 'INVALID_INPUT', 'Email and password are required.');
    }

    const row = db
      .prepare('SELECT * FROM users WHERE email = ?')
      .get(email.trim().toLowerCase());

    // Same message for wrong email and wrong password (do not leak which one).
    const passwordOk = row ? await bcrypt.compare(password, row.passwordHash) : false;
    if (!row || !passwordOk) {
      throw new HttpError(401, 'INVALID_CREDENTIALS', 'Wrong email or password.');
    }

    return res.json({ token: makeToken(row.id), user: toUser(row) });
  })
);

// POST /api/auth/logout
router.post('/auth/logout', requireAuth, (req, res) => {
  // Tokens are stateless. The app deletes the token on the device.
  return res.json({ message: 'Logged out' });
});

// GET /api/users/me
router.get('/users/me', requireAuth, (req, res, next) => {
  const row = db.prepare('SELECT * FROM users WHERE id = ?').get(req.userId);
  if (!row) {
    return next(new HttpError(404, 'USER_NOT_FOUND', 'User not found.'));
  }
  return res.json({ user: toUser(row) });
});

module.exports = router;
