// Owner: Backend Member 2 - Volunteer Network
const express = require('express');
const crypto = require('crypto');

const db = require('../db/db');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils/http');
const { isValidLat, isValidLng } = require('../utils/validate');

const router = express.Router();
router.use(requireAuth);

function distanceKm(lat1, lng1, lat2, lng2) {
  const earthRadiusKm = 6371;
  const toRad = (degrees) => (degrees * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return 2 * earthRadiusKm * Math.asin(Math.sqrt(a));
}

// GET /api/volunteers/nearby?lat=..&lng=..
// Returns only verified, available volunteers. Name and distance only.
router.get('/volunteers/nearby', (req, res, next) => {
  const lat = Number(req.query.lat);
  const lng = Number(req.query.lng);

  if (!isValidLat(lat) || !isValidLng(lng)) {
    return next(new HttpError(400, 'INVALID_LOCATION', 'Query needs a valid lat and lng.'));
  }

  const rows = db
    .prepare(
      `SELECT v.id AS id, u.fullName AS name, v.lastLat AS lat, v.lastLng AS lng
       FROM volunteers v
       JOIN users u ON u.id = v.userId
       WHERE v.verified = 1 AND v.available = 1 AND v.userId != ? AND v.lastLat IS NOT NULL`
    )
    .all(req.userId);

  const volunteers = rows
    .map((row) => ({
      id: row.id,
      name: row.name,
      distanceKm: Math.round(distanceKm(lat, lng, row.lat, row.lng) * 10) / 10,
      verified: true,
    }))
    .sort((a, b) => a.distanceKm - b.distanceKm)
    .slice(0, 20);

  return res.json({ volunteers });
});

// POST /api/volunteers/availability
// New volunteers start unverified. An admin must verify them (seed data
// already has verified volunteers for testing).
router.post('/volunteers/availability', (req, res, next) => {
  const { available } = req.body || {};
  if (typeof available !== 'boolean') {
    return next(new HttpError(400, 'INVALID_INPUT', 'available must be true or false.'));
  }

  const now = new Date().toISOString();
  const existing = db
    .prepare('SELECT id FROM volunteers WHERE userId = ?')
    .get(req.userId);

  if (existing) {
    db.prepare('UPDATE volunteers SET available = ?, updatedAt = ? WHERE id = ?').run(
      available ? 1 : 0,
      now,
      existing.id
    );
  } else {
    db.prepare(
      `INSERT INTO volunteers (id, userId, verified, available, updatedAt)
       VALUES (?, ?, 0, ?, ?)`
    ).run(crypto.randomUUID(), req.userId, available ? 1 : 0, now);
  }

  return res.json({ available });
});

module.exports = router;
