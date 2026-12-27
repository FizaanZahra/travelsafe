// Owner: Backend Member 1 - Guardian information
const express = require('express');
const crypto = require('crypto');

const db = require('../db/db');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils/http');
const { isNonEmptyString, digitsOnly } = require('../utils/validate');

const router = express.Router();
router.use(requireAuth);

function toGuardian(row) {
  return {
    id: row.id,
    name: row.name,
    relation: row.relation,
    phone: row.phone,
    verified: Boolean(row.verified),
  };
}

// GET /api/guardians
router.get('/guardians', (req, res) => {
  const rows = db
    .prepare('SELECT * FROM guardians WHERE userId = ? ORDER BY createdAt ASC')
    .all(req.userId);
  return res.json({ guardians: rows.map(toGuardian) });
});

// POST /api/guardians
router.post('/guardians', (req, res, next) => {
  const { name, relation, phone } = req.body || {};

  if (!isNonEmptyString(name) || name.trim().length < 2) {
    return next(new HttpError(400, 'INVALID_NAME', 'Enter the guardian name.'));
  }
  if (!isNonEmptyString(relation)) {
    return next(new HttpError(400, 'INVALID_RELATION', 'Enter the relation, for example Mother.'));
  }
  if (digitsOnly(phone).length < 10) {
    return next(new HttpError(400, 'INVALID_PHONE', 'Enter a phone number with at least 10 digits.'));
  }

  const guardian = {
    id: crypto.randomUUID(),
    userId: req.userId,
    name: name.trim(),
    relation: relation.trim(),
    phone: phone.trim(),
    verified: 0,
    createdAt: new Date().toISOString(),
  };

  db.prepare(
    `INSERT INTO guardians (id, userId, name, relation, phone, verified, createdAt)
     VALUES (@id, @userId, @name, @relation, @phone, @verified, @createdAt)`
  ).run(guardian);

  return res.status(201).json({ guardian: toGuardian(guardian) });
});

// DELETE /api/guardians/:id
router.delete('/guardians/:id', (req, res, next) => {
  const result = db
    .prepare('DELETE FROM guardians WHERE id = ? AND userId = ?')
    .run(req.params.id, req.userId);

  if (result.changes === 0) {
    return next(new HttpError(404, 'GUARDIAN_NOT_FOUND', 'Guardian not found.'));
  }
  return res.json({ message: 'Guardian removed' });
});

module.exports = router;
