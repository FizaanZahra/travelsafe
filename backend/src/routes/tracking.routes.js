// Owner: Backend Member 3 - Live Tracking
const express = require('express');
const crypto = require('crypto');

const db = require('../db/db');
const config = require('../config');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils/http');
const { isFiniteNumber, isValidLat, isValidLng, isNonEmptyString } = require('../utils/validate');

const router = express.Router();
router.use(requireAuth);

function getOwnedSession(id, userId) {
  const session = db
    .prepare('SELECT * FROM tracking_sessions WHERE id = ? AND userId = ?')
    .get(id, userId);
  if (!session) {
    throw new HttpError(404, 'SESSION_NOT_FOUND', 'Tracking session not found.');
  }
  return session;
}

// POST /api/tracking/sessions
router.post('/tracking/sessions', (req, res, next) => {
  const { journeyId } = req.body || {};

  if (journeyId !== undefined && journeyId !== null) {
    if (!isNonEmptyString(journeyId)) {
      return next(new HttpError(400, 'INVALID_JOURNEY', 'journeyId must be text.'));
    }
    const journey = db
      .prepare('SELECT id FROM journeys WHERE id = ? AND userId = ?')
      .get(journeyId, req.userId);
    if (!journey) {
      return next(new HttpError(404, 'JOURNEY_NOT_FOUND', 'Journey not found.'));
    }
  }

  const sessionId = crypto.randomUUID();
  db.prepare(
    `INSERT INTO tracking_sessions (id, userId, journeyId, sharing, startedAt)
     VALUES (?, ?, ?, 1, ?)`
  ).run(sessionId, req.userId, journeyId || null, new Date().toISOString());

  return res.status(201).json({
    sessionId,
    shareUrl: `${config.publicBaseUrl}/track/${sessionId}`,
  });
});

// POST /api/tracking/sessions/:id/location
router.post('/tracking/sessions/:id/location', (req, res, next) => {
  const { lat, lng, accuracyMeters } = req.body || {};

  if (!isValidLat(lat) || !isValidLng(lng)) {
    return next(new HttpError(400, 'INVALID_LOCATION', 'Location needs a valid lat and lng.'));
  }
  if (accuracyMeters !== undefined && !isFiniteNumber(accuracyMeters)) {
    return next(new HttpError(400, 'INVALID_LOCATION', 'accuracyMeters must be a number.'));
  }

  let session;
  try {
    session = getOwnedSession(req.params.id, req.userId);
  } catch (error) {
    return next(error);
  }

  const now = new Date().toISOString();
  db.prepare(
    `UPDATE tracking_sessions
     SET lastLat = ?, lastLng = ?, lastAccuracyMeters = ?, lastLocationAt = ?
     WHERE id = ?`
  ).run(lat, lng, accuracyMeters ?? null, now, session.id);

  // Keep the active emergency location up to date.
  db.prepare(
    `UPDATE emergencies SET lastLat = ?, lastLng = ?
     WHERE trackingSessionId = ? AND userId = ? AND status = 'active'`
  ).run(lat, lng, session.id, req.userId);

  return res.json({ message: 'Location updated' });
});

// PATCH /api/tracking/sessions/:id  { sharing: true | false }
router.patch('/tracking/sessions/:id', (req, res, next) => {
  const { sharing } = req.body || {};
  if (typeof sharing !== 'boolean') {
    return next(new HttpError(400, 'INVALID_INPUT', 'sharing must be true or false.'));
  }

  let session;
  try {
    session = getOwnedSession(req.params.id, req.userId);
  } catch (error) {
    return next(error);
  }

  db.prepare('UPDATE tracking_sessions SET sharing = ? WHERE id = ?').run(
    sharing ? 1 : 0,
    session.id
  );

  return res.json({ sharing });
});

module.exports = router;
