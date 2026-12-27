// Owner: Backend Member 2 - Notifications
const express = require('express');
const crypto = require('crypto');

const db = require('../db/db');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth);

function toNotification(row) {
  return {
    id: row.id,
    emergencyId: row.emergencyId || null,
    title: row.title,
    body: row.body,
    read: Boolean(row.read),
    createdAt: row.createdAt,
  };
}

// GET /api/notifications
router.get('/notifications', (req, res) => {
  const rows = db
    .prepare('SELECT * FROM notifications WHERE userId = ? ORDER BY createdAt DESC LIMIT 50')
    .all(req.userId);
  return res.json({ notifications: rows.map(toNotification) });
});

// POST /api/notifications/test
// In this version "sending" means: count the guardians and save an in-app
// notification. Real push/SMS sending is a later phase.
router.post('/notifications/test', (req, res) => {
  const sentTo = db
    .prepare('SELECT COUNT(*) AS count FROM guardians WHERE userId = ?')
    .get(req.userId).count;

  db.prepare(
    `INSERT INTO notifications (id, userId, title, body, read, createdAt)
     VALUES (?, ?, ?, ?, 0, ?)`
  ).run(
    crypto.randomUUID(),
    req.userId,
    'Test alert',
    `Test alert sent to ${sentTo} guardian(s).`,
    new Date().toISOString()
  );

  return res.json({ message: 'Test alert sent', sentTo });
});

module.exports = router;
