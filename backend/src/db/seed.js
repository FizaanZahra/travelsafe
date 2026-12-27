// Fills the database with demo data. Run: npm run seed
// This deletes all existing rows first. Do not run it on real data.
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env') });

const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const db = require('./db');

const now = new Date().toISOString();

function daysAgo(days, hours, minutes) {
  const date = new Date();
  date.setDate(date.getDate() - days);
  date.setHours(hours, minutes, 0, 0);
  return date.toISOString();
}

async function seed() {
  const demoEmail = 'aarohi@example.com';
  const demoPassword =
    process.env.DEMO_PASSWORD && process.env.DEMO_PASSWORD.length >= 6
      ? process.env.DEMO_PASSWORD
      : crypto.randomBytes(9).toString('base64url');

  const randomPasswordHash = await bcrypt.hash(crypto.randomUUID(), 10);
  const demoPasswordHash = await bcrypt.hash(demoPassword, 10);

  const wipe = db.transaction(() => {
    db.exec('DELETE FROM evidence');
    db.exec('DELETE FROM notifications');
    db.exec('DELETE FROM tracking_sessions');
    db.exec('DELETE FROM emergencies');
    db.exec('DELETE FROM journeys');
    db.exec('DELETE FROM guardians');
    db.exec('DELETE FROM volunteers');
    db.exec('DELETE FROM users');
  });
  wipe();

  const insertUser = db.prepare(
    `INSERT INTO users (id, fullName, email, phone, passwordHash, createdAt)
     VALUES (?, ?, ?, ?, ?, ?)`
  );

  // Demo user (FE1 / app screens use these details).
  insertUser.run(
    'u001',
    'Aarohi Sharma',
    demoEmail,
    '+91 98765 43210',
    demoPasswordHash,
    now
  );

  // Guardians of the demo user.
  const insertGuardian = db.prepare(
    `INSERT INTO guardians (id, userId, name, relation, phone, verified, createdAt)
     VALUES (?, ?, ?, ?, ?, ?, ?)`
  );
  insertGuardian.run('g001', 'u001', 'Sunita Sharma', 'Mother', '+91 98765 11111', 1, now);
  insertGuardian.run('g002', 'u001', 'Rakesh Sharma', 'Father', '+91 98765 22222', 1, now);
  insertGuardian.run('g003', 'u001', 'Priya Nair', 'Friend', '+91 98765 33333', 0, now);

  // Verified volunteers near Pune (cannot log in: random password).
  const insertVolunteer = db.prepare(
    `INSERT INTO volunteers (id, userId, verified, available, lastLat, lastLng, updatedAt)
     VALUES (?, ?, 1, 1, ?, ?, ?)`
  );
  const volunteers = [
    ['v001', 'u101', 'Meera Joshi', 18.5236, 73.8580],
    ['v002', 'u102', 'Kavya Deshmukh', 18.5285, 73.8500],
    ['v003', 'u103', 'Neha Patil', 18.5100, 73.8650],
    ['v004', 'u104', 'Ritu Verma', 18.5400, 73.8300],
  ];
  for (const [id, userId, name, lat, lng] of volunteers) {
    insertUser.run(userId, name, `${userId}@volunteers.example`, '+91 90000 00000', randomPasswordHash, now);
    insertVolunteer.run(id, userId, lat, lng, now);
  }

  // Journey history + one active journey.
  const insertJourney = db.prepare(
    `INSERT INTO journeys (id, userId, fromPlace, toPlace, startedAt, endedAt, timerMinutes, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
  );
  insertJourney.run('j001', 'u001', 'Home', 'Office', daysAgo(1, 9, 10), daysAgo(1, 9, 42), 45, 'ended_safely');
  insertJourney.run('j002', 'u001', 'College', 'Metro Station', daysAgo(3, 17, 30), daysAgo(3, 18, 5), 40, 'ended_safely');
  insertJourney.run('j003', 'u001', 'Metro Station', 'Home', daysAgo(6, 20, 15), daysAgo(6, 20, 50), 30, 'alert_raised');
  insertJourney.run('j004', 'u001', 'Home', 'Office', daysAgo(0, 9, 5), null, 30, 'active');

  // Sample evidence rows. Real files are added through POST /api/evidence.
  const insertEvidence = db.prepare(
    `INSERT INTO evidence (id, userId, emergencyId, title, type, storagePath, recordedAt, durationSeconds, status, expiresAt)
     VALUES (?, ?, NULL, ?, ?, ?, ?, ?, 'stored', ?)`
  );
  const expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString();
  insertEvidence.run('e001', 'u001', 'Emergency recording', 'audio', 'seed/e001', daysAgo(6, 20, 16), 134, expiresAt);
  insertEvidence.run('e002', 'u001', 'Location trail', 'location_log', 'seed/e002', daysAgo(6, 20, 15), 480, expiresAt);
  insertEvidence.run('e003', 'u001', 'SOS alert snapshot', 'alert_log', 'seed/e003', daysAgo(9, 19, 2), 45, expiresAt);

  // One sample notification.
  db.prepare(
    `INSERT INTO notifications (id, userId, title, body, read, createdAt)
     VALUES (?, 'u001', ?, ?, 0, ?)`
  ).run('n001', 'Welcome to TravelSafe', 'Your guardians were added.', now);

  console.log('Seed complete.');
  console.log(`Demo login: ${demoEmail}`);
  console.log(`Demo password: ${demoPassword}`);
  console.log('3 guardians, 4 verified volunteers, 4 journeys, 3 evidence rows added.');
}

seed()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Seed failed:', error);
    process.exit(1);
  });
