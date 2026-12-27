// Owner: Backend Member 3 - Journeys + Reach Safe + Safety Timer
const express = require('express');
const crypto = require('crypto');

const db = require('../db/db');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils/http');
const { isNonEmptyString } = require('../utils/validate');

const router = express.Router();
router.use(requireAuth);

function toJourney(row) {
  return {
    id: row.id,
    from: row.fromPlace,
    to: row.toPlace,
    startedAt: row.startedAt,
    endedAt: row.endedAt || null,
    timerMinutes: row.timerMinutes ?? null,
    status: row.status,
  };
}

// POST /api/journeys
router.post('/journeys', (req, res, next) => {
  const { from, to, timerMinutes } = req.body || {};

  if (!isNonEmptyString(from)) {
    return next(new HttpError(400, 'INVALID_FROM', 'Enter the starting place.'));
  }
  if (!isNonEmptyString(to)) {
    return next(new HttpError(400, 'INVALID_TO', 'Enter the destination.'));
  }
  if (
    timerMinutes !== undefined &&
    timerMinutes !== null &&
    (!Number.isInteger(timerMinutes) || timerMinutes < 1 || timerMinutes > 600)
  ) {
    return next(new HttpError(400, 'INVALID_TIMER', 'timerMinutes must be a whole number from 1 to 600.'));
  }

  const journey = {
    id: crypto.randomUUID(),
    userId: req.userId,
    fromPlace: from.trim(),
    toPlace: to.trim(),
    startedAt: new Date().toISOString(),
    endedAt: null,
    timerMinutes: timerMinutes ?? null,
    status: 'active',
  };

  db.prepare(
    `INSERT INTO journeys (id, userId, fromPlace, toPlace, startedAt, endedAt, timerMinutes, status)
     VALUES (@id, @userId, @fromPlace, @toPlace, @startedAt, @endedAt, @timerMinutes, @status)`
  ).run(journey);

  return res.status(201).json({ journey: toJourney(journey) });
});

// GET /api/journeys
router.get('/journeys', (req, res) => {
  const rows = db
    .prepare('SELECT * FROM journeys WHERE userId = ? ORDER BY startedAt DESC LIMIT 100')
    .all(req.userId);
  return res.json({ journeys: rows.map(toJourney) });
});

// POST /api/journeys/:id/reach-safe
// Marks the journey safe, stops the safety timer and the tracking sharing.
router.post('/journeys/:id/reach-safe', (req, res, next) => {
  const row = db
    .prepare('SELECT * FROM journeys WHERE id = ? AND userId = ?')
    .get(req.params.id, req.userId);

  if (!row) {
    return next(new HttpError(404, 'JOURNEY_NOT_FOUND', 'Journey not found.'));
  }
  if (row.status !== 'active') {
    return next(new HttpError(409, 'JOURNEY_NOT_ACTIVE', 'This journey is already closed.'));
  }

  const now = new Date().toISOString();
  const finish = db.transaction(() => {
    db.prepare("UPDATE journeys SET status = 'ended_safely', endedAt = ? WHERE id = ?").run(
      now,
      row.id
    );
    db.prepare('UPDATE tracking_sessions SET sharing = 0 WHERE journeyId = ? AND userId = ?').run(
      row.id,
      req.userId
    );
    db.prepare(
      `INSERT INTO notifications (id, userId, title, body, read, createdAt)
       VALUES (?, ?, ?, ?, 0, ?)`
    ).run(
      crypto.randomUUID(),
      req.userId,
      'Reached safely',
      `Your guardians were told that you reached ${row.toPlace} safely.`,
      now
    );
  });

  finish();

  const updated = db.prepare('SELECT * FROM journeys WHERE id = ?').get(row.id);
  return res.json({ journey: toJourney(updated) });
});

module.exports = router;
