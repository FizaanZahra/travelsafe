-- TravelSafe database schema (SQLite)
-- Field names match the API JSON and docs/DATABASE_DESIGN.md.

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  fullName TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT NOT NULL,
  passwordHash TEXT NOT NULL,
  createdAt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS guardians (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  relation TEXT NOT NULL,
  phone TEXT NOT NULL,
  verified INTEGER NOT NULL DEFAULT 0,
  createdAt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS emergencies (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('sos', 'silent')),
  status TEXT NOT NULL CHECK (status IN ('active', 'cancelled', 'resolved')),
  startedAt TEXT NOT NULL,
  endedAt TEXT,
  lastLat REAL,
  lastLng REAL,
  guardiansNotified INTEGER NOT NULL DEFAULT 0,
  policeNotified INTEGER NOT NULL DEFAULT 0,
  volunteersFound INTEGER NOT NULL DEFAULT 0,
  trackingSessionId TEXT
);

CREATE TABLE IF NOT EXISTS notifications (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  emergencyId TEXT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  read INTEGER NOT NULL DEFAULT 0,
  createdAt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS volunteers (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  verified INTEGER NOT NULL DEFAULT 0,
  available INTEGER NOT NULL DEFAULT 0,
  lastLat REAL,
  lastLng REAL,
  updatedAt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS tracking_sessions (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  journeyId TEXT,
  emergencyId TEXT,
  sharing INTEGER NOT NULL DEFAULT 1,
  startedAt TEXT NOT NULL,
  lastLat REAL,
  lastLng REAL,
  lastAccuracyMeters REAL,
  lastLocationAt TEXT
);

CREATE TABLE IF NOT EXISTS journeys (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  fromPlace TEXT NOT NULL,
  toPlace TEXT NOT NULL,
  startedAt TEXT NOT NULL,
  endedAt TEXT,
  timerMinutes INTEGER,
  status TEXT NOT NULL CHECK (status IN ('active', 'ended_safely', 'alert_raised', 'cancelled'))
);

CREATE TABLE IF NOT EXISTS evidence (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  emergencyId TEXT,
  title TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('audio', 'video', 'location_log', 'alert_log')),
  storagePath TEXT NOT NULL,
  recordedAt TEXT NOT NULL,
  durationSeconds INTEGER,
  status TEXT NOT NULL DEFAULT 'stored' CHECK (status IN ('stored', 'deleted')),
  expiresAt TEXT
);

CREATE INDEX IF NOT EXISTS idx_guardians_user ON guardians(userId);
CREATE INDEX IF NOT EXISTS idx_emergencies_user_started ON emergencies(userId, startedAt);
CREATE INDEX IF NOT EXISTS idx_journeys_user_started ON journeys(userId, startedAt);
CREATE INDEX IF NOT EXISTS idx_evidence_user_recorded ON evidence(userId, recordedAt);
CREATE INDEX IF NOT EXISTS idx_notifications_user_created ON notifications(userId, createdAt);
CREATE INDEX IF NOT EXISTS idx_volunteers_available ON volunteers(available, verified);
CREATE INDEX IF NOT EXISTS idx_tracking_user ON tracking_sessions(userId);
