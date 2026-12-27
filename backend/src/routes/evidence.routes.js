// Owner: Backend Member 3 - Evidence Vault
const express = require('express');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const multer = require('multer');

const db = require('../db/db');
const config = require('../config');
const { requireAuth } = require('../middleware/auth');
const { HttpError } = require('../utils/http');

const router = express.Router();
router.use(requireAuth);

const ALLOWED_TYPES = ['audio', 'video', 'location_log', 'alert_log'];
const RETENTION_DAYS = 30;

const uploadDir = path.resolve(config.uploadDir);
fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, callback) => callback(null, uploadDir),
  filename: (req, file, callback) => {
    const ext = path.extname(file.originalname || '').slice(0, 10);
    callback(null, `${crypto.randomUUID()}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 50 * 1024 * 1024 }, // 50 MB
});

function toEvidence(row) {
  return {
    id: row.id,
    title: row.title,
    type: row.type,
    recordedAt: row.recordedAt,
    durationSeconds: row.durationSeconds ?? null,
    status: row.status,
  };
}

function defaultTitle(type) {
  switch (type) {
    case 'audio':
      return 'Emergency recording';
    case 'video':
      return 'Emergency video';
    case 'location_log':
      return 'Location trail';
    default:
      return 'Alert log';
  }
}

// GET /api/evidence
router.get('/evidence', (req, res) => {
  const rows = db
    .prepare(
      "SELECT * FROM evidence WHERE userId = ? AND status = 'stored' ORDER BY recordedAt DESC LIMIT 100"
    )
    .all(req.userId);
  return res.json({ evidence: rows.map(toEvidence) });
});

// POST /api/evidence  (multipart/form-data: file, type, title?, emergencyId?, durationSeconds?)
router.post('/evidence', upload.single('file'), (req, res, next) => {
  const removeUploadedFile = () => {
    if (req.file) {
      fs.rm(req.file.path, { force: true }, () => {});
    }
  };

  const { type, title, emergencyId, durationSeconds } = req.body || {};

  if (!req.file) {
    return next(new HttpError(400, 'FILE_REQUIRED', 'Attach a file in the "file" field.'));
  }
  if (!ALLOWED_TYPES.includes(type)) {
    removeUploadedFile();
    return next(
      new HttpError(400, 'INVALID_TYPE', 'type must be audio, video, location_log or alert_log.')
    );
  }
  if (emergencyId) {
    const emergency = db
      .prepare('SELECT id FROM emergencies WHERE id = ? AND userId = ?')
      .get(emergencyId, req.userId);
    if (!emergency) {
      removeUploadedFile();
      return next(new HttpError(404, 'EMERGENCY_NOT_FOUND', 'Emergency not found.'));
    }
  }
  if (durationSeconds !== undefined && durationSeconds !== '' && !Number.isFinite(Number(durationSeconds))) {
    removeUploadedFile();
    return next(new HttpError(400, 'INVALID_DURATION', 'durationSeconds must be a number.'));
  }

  const now = new Date();
  const expiresAt = new Date(now.getTime() + RETENTION_DAYS * 24 * 60 * 60 * 1000);

  const evidence = {
    id: crypto.randomUUID(),
    userId: req.userId,
    emergencyId: emergencyId || null,
    title: (title && title.trim()) || defaultTitle(type),
    type,
    storagePath: req.file.filename,
    recordedAt: now.toISOString(),
    durationSeconds:
      durationSeconds !== undefined && durationSeconds !== ''
        ? Math.round(Number(durationSeconds))
        : null,
    status: 'stored',
    expiresAt: expiresAt.toISOString(),
  };

  db.prepare(
    `INSERT INTO evidence
       (id, userId, emergencyId, title, type, storagePath, recordedAt, durationSeconds, status, expiresAt)
     VALUES
       (@id, @userId, @emergencyId, @title, @type, @storagePath, @recordedAt, @durationSeconds, @status, @expiresAt)`
  ).run(evidence);

  return res.status(201).json({ evidence: toEvidence(evidence) });
});

// DELETE /api/evidence/:id
router.delete('/evidence/:id', (req, res, next) => {
  const row = db
    .prepare("SELECT * FROM evidence WHERE id = ? AND userId = ? AND status = 'stored'")
    .get(req.params.id, req.userId);

  if (!row) {
    return next(new HttpError(404, 'EVIDENCE_NOT_FOUND', 'Evidence not found.'));
  }

  const filePath = path.join(uploadDir, path.basename(row.storagePath));
  try {
    fs.rmSync(filePath, { force: true });
  } catch (error) {
    // The database row is still marked deleted below.
  }

  db.prepare("UPDATE evidence SET status = 'deleted' WHERE id = ?").run(row.id);
  return res.json({ message: 'Evidence deleted' });
});

module.exports = router;
