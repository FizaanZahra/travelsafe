// Owner: Backend Member 2 - Emergency + Alert System
const express = require('express');
const crypto = require('crypto');

const db = require('../db/db');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils/http');
const { isFiniteNumber, isIsoDate, isValidLat, isValidLng } = require('../utils/validate');

const router = express.Router();
router.use(requireAuth);

function toEmergency(row) {
  return {
    id: row.id,
    type: row.type,
    status: row.status,
    startedAt: row.startedAt,
    endedAt: row.endedAt || null,
    lastLocation:
      row.lastLat != null && row.lastLng != null
        ? { lat: row.lastLat, lng: row.lastLng }
        : null,
    guardiansNotified: row.guardiansNotified,
    policeNotified: Boolean(row.policeNotified),
    volunteersFound: row.volunteersFound,
    trackingSessionId: row.trackingSessionId || null,
  };
}

function buildStatusItems(emergency) {
  const active = emergency.status === 'active';
  return [
    {
      key: 'guardians',
      label: 'Guardians',
      status: emergency.guardiansNotified > 0 ? 'notified' : 'pending',
    },
    {
      key: 'police',
      label: 'Police / Control Room',
      status: 'not_supported',
    },
    {
      key: 'location',
      label: 'Live Location',
      status: active && emergency.trackingSessionId ? 'sharing' : 'stopped',
    },
    {
      key: 'volunteers',
      label: 'Nearby Volunteers',
      status: emergency.volunteersFound > 0 ? 'alerted' : 'searching',
    },
    {
      key: 'recording',
      label: 'Evidence Recording',
      status: active && emergency.type === 'sos' ? 'recording' : 'off',
    },
  ];
}

// POST /api/emergencies
router.post('/emergencies', (req, res, next) => {
  const { type, location, startedAt } = req.body || {};

  if (type !== 'sos' && type !== 'silent') {
    return next(new HttpError(400, 'INVALID_TYPE', 'Type must be "sos" or "silent".'));
  }
  if (startedAt !== undefined && !isIsoDate(startedAt)) {
    return next(new HttpError(400, 'INVALID_STARTED_AT', 'startedAt must be an ISO date.'));
  }

  let lat = null;
  let lng = null;
  if (location !== undefined && location !== null) {
    if (!isValidLat(location.lat) || !isValidLng(location.lng)) {
      return next(new HttpError(400, 'INVALID_LOCATION', 'Location needs a valid lat and lng.'));
    }
    if (location.accuracyMeters !== undefined && !isFiniteNumber(location.accuracyMeters)) {
      return next(new HttpError(400, 'INVALID_LOCATION', 'accuracyMeters must be a number.'));
    }
    lat = location.lat;
    lng = location.lng;
  }

  const now = new Date().toISOString();
  const emergencyId = crypto.randomUUID();
  const sessionId = crypto.randomUUID();

  const guardianCount = db
    .prepare('SELECT COUNT(*) AS count FROM guardians WHERE userId = ?')
    .get(req.userId).count;
  const volunteerCount = db
    .prepare(
      'SELECT COUNT(*) AS count FROM volunteers WHERE verified = 1 AND available = 1 AND userId != ?'
    )
    .get(req.userId).count;

  const createEmergency = db.transaction(() => {
    db.prepare(
      `INSERT INTO tracking_sessions (id, userId, emergencyId, sharing, startedAt, lastLat, lastLng, lastLocationAt)
       VALUES (?, ?, ?, 1, ?, ?, ?, ?)`
    ).run(sessionId, req.userId, emergencyId, now, lat, lng, lat != null ? now : null);

    db.prepare(
      `INSERT INTO emergencies
         (id, userId, type, status, startedAt, lastLat, lastLng, guardiansNotified,
          policeNotified, volunteersFound, trackingSessionId)
       VALUES (?, ?, ?, 'active', ?, ?, ?, ?, 0, ?, ?)`
    ).run(
      emergencyId,
      req.userId,
      type,
      startedAt || now,
      lat,
      lng,
      guardianCount,
      volunteerCount,
      sessionId
    );

    db.prepare(
      `INSERT INTO notifications (id, userId, emergencyId, title, body, read, createdAt)
       VALUES (?, ?, ?, ?, ?, 0, ?)`
    ).run(
      crypto.randomUUID(),
      req.userId,
      emergencyId,
      type === 'sos' ? 'SOS alert sent' : 'Silent Protection alert sent',
      `Your guardians were notified (${guardianCount}).`,
      now
    );
  });

  createEmergency();

  const row = db.prepare('SELECT * FROM emergencies WHERE id = ?').get(emergencyId);
  return res.status(201).json({ emergency: toEmergency(row) });
});

// GET /api/emergencies/:id
router.get('/emergencies/:id', (req, res, next) => {
  const row = db
    .prepare('SELECT * FROM emergencies WHERE id = ? AND userId = ?')
    .get(req.params.id, req.userId);

  if (!row) {
    return next(new HttpError(404, 'EMERGENCY_NOT_FOUND', 'Emergency not found.'));
  }

  const emergency = toEmergency(row);
  return res.json({ emergency, statusItems: buildStatusItems(emergency) });
});

// PATCH /api/emergencies/:id
router.patch('/emergencies/:id', (req, res, next) => {
  const { status } = req.body || {};
  if (status !== 'cancelled' && status !== 'resolved') {
    return next(new HttpError(400, 'INVALID_STATUS', 'Status must be "cancelled" or "resolved".'));
  }

  const row = db
    .prepare('SELECT * FROM emergencies WHERE id = ? AND userId = ?')
    .get(req.params.id, req.userId);

  if (!row) {
    return next(new HttpError(404, 'EMERGENCY_NOT_FOUND', 'Emergency not found.'));
  }
  if (row.status !== 'active') {
    return next(new HttpError(409, 'EMERGENCY_CLOSED', 'This emergency is already closed.'));
  }

  const now = new Date().toISOString();
  const close = db.transaction(() => {
    db.prepare('UPDATE emergencies SET status = ?, endedAt = ? WHERE id = ?').run(
      status,
      now,
      row.id
    );
    db.prepare(
      'UPDATE tracking_sessions SET sharing = 0 WHERE emergencyId = ? AND userId = ?'
    ).run(row.id, req.userId);
    db.prepare(
      `INSERT INTO notifications (id, userId, emergencyId, title, body, read, createdAt)
       VALUES (?, ?, ?, ?, ?, 0, ?)`
    ).run(
      crypto.randomUUID(),
      req.userId,
      row.id,
      status === 'cancelled' ? 'Emergency cancelled' : 'Emergency resolved',
      'Location sharing for this emergency stopped.',
      now
    );
  });

  close();

  const updated = db.prepare('SELECT * FROM emergencies WHERE id = ?').get(row.id);
  return res.json({ emergency: toEmergency(updated) });
});

module.exports = router;
