const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

// Test settings must be set before the app is loaded.
process.env.JWT_SECRET = 'test-secret-do-not-use-in-production';
process.env.DB_PATH = ':memory:';
process.env.UPLOAD_DIR = fs.mkdtempSync(path.join(os.tmpdir(), 'travelsafe-uploads-'));
process.env.PUBLIC_BASE_URL = 'http://localhost:3000';

const createApp = require('../src/app');

let server;
let baseUrl;

before(async () => {
  server = createApp().listen(0, '127.0.0.1');
  await once(server, 'listening');
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

after(() => {
  server.close();
  fs.rmSync(process.env.UPLOAD_DIR, { recursive: true, force: true });
});

async function api(method, route, { token, body } = {}) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body !== undefined) headers['Content-Type'] = 'application/json';

  const response = await fetch(`${baseUrl}${route}`, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });

  const text = await response.text();
  let data = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch (error) {
    data = text;
  }
  return { status: response.status, data };
}

let token;

test('health check works', async () => {
  const res = await api('GET', '/health');
  assert.equal(res.status, 200);
  assert.equal(res.data.status, 'ok');
});

test('register validates input and creates an account', async () => {
  const bad = await api('POST', '/api/auth/register', {
    body: { fullName: 'A', email: 'wrong', phone: '123', password: '123' },
  });
  assert.equal(bad.status, 400);

  const created = await api('POST', '/api/auth/register', {
    body: {
      fullName: 'Aarohi Sharma',
      email: 'Aarohi@Example.com',
      phone: '+91 98765 43210',
      password: 'secret123',
    },
  });
  assert.equal(created.status, 201);
  assert.ok(created.data.token);
  assert.equal(created.data.user.email, 'aarohi@example.com');
  assert.equal(created.data.user.passwordHash, undefined);

  const duplicate = await api('POST', '/api/auth/register', {
    body: {
      fullName: 'Aarohi Sharma',
      email: 'aarohi@example.com',
      phone: '+91 98765 43210',
      password: 'secret123',
    },
  });
  assert.equal(duplicate.status, 409);
  assert.equal(duplicate.data.error.code, 'EMAIL_EXISTS');
});

test('login, me and logout', async () => {
  const wrong = await api('POST', '/api/auth/login', {
    body: { email: 'aarohi@example.com', password: 'wrong-password' },
  });
  assert.equal(wrong.status, 401);

  const login = await api('POST', '/api/auth/login', {
    body: { email: 'aarohi@example.com', password: 'secret123' },
  });
  assert.equal(login.status, 200);
  token = login.data.token;

  const noToken = await api('GET', '/api/users/me');
  assert.equal(noToken.status, 401);

  const me = await api('GET', '/api/users/me', { token });
  assert.equal(me.status, 200);
  assert.equal(me.data.user.fullName, 'Aarohi Sharma');

  const logout = await api('POST', '/api/auth/logout', { token });
  assert.equal(logout.status, 200);
});

test('guardians can be added, listed and removed', async () => {
  const empty = await api('GET', '/api/guardians', { token });
  assert.equal(empty.status, 200);
  assert.deepEqual(empty.data.guardians, []);

  const added = await api('POST', '/api/guardians', {
    token,
    body: { name: 'Sunita Sharma', relation: 'Mother', phone: '+91 98765 11111' },
  });
  assert.equal(added.status, 201);
  assert.equal(added.data.guardian.verified, false);

  const id = added.data.guardian.id;
  const list = await api('GET', '/api/guardians', { token });
  assert.equal(list.data.guardians.length, 1);

  const removed = await api('DELETE', `/api/guardians/${id}`, { token });
  assert.equal(removed.status, 200);

  const removedAgain = await api('DELETE', `/api/guardians/${id}`, { token });
  assert.equal(removedAgain.status, 404);
});

test('emergency SOS flow, status items and cancel', async () => {
  await api('POST', '/api/guardians', {
    token,
    body: { name: 'Sunita Sharma', relation: 'Mother', phone: '+91 98765 11111' },
  });

  const created = await api('POST', '/api/emergencies', {
    token,
    body: {
      type: 'sos',
      location: { lat: 18.5204, lng: 73.8567, accuracyMeters: 12 },
    },
  });
  assert.equal(created.status, 201);

  const emergency = created.data.emergency;
  assert.equal(emergency.status, 'active');
  assert.equal(emergency.guardiansNotified, 1);
  assert.equal(emergency.policeNotified, false);
  assert.ok(emergency.trackingSessionId);

  const status = await api('GET', `/api/emergencies/${emergency.id}`, { token });
  assert.equal(status.status, 200);
  assert.equal(status.data.statusItems.length, 5);
  const police = status.data.statusItems.find((item) => item.key === 'police');
  assert.equal(police.status, 'not_supported');

  const silent = await api('POST', '/api/emergencies', {
    token,
    body: { type: 'silent' },
  });
  assert.equal(silent.status, 201);
  assert.equal(silent.data.emergency.type, 'silent');

  const cancelled = await api('PATCH', `/api/emergencies/${emergency.id}`, {
    token,
    body: { status: 'cancelled' },
  });
  assert.equal(cancelled.status, 200);
  assert.equal(cancelled.data.emergency.status, 'cancelled');
  assert.ok(cancelled.data.emergency.endedAt);

  const closedAgain = await api('PATCH', `/api/emergencies/${emergency.id}`, {
    token,
    body: { status: 'resolved' },
  });
  assert.equal(closedAgain.status, 409);

  const badType = await api('POST', '/api/emergencies', {
    token,
    body: { type: 'other' },
  });
  assert.equal(badType.status, 400);
});

test('notifications: list and test alert', async () => {
  const testAlert = await api('POST', '/api/notifications/test', { token });
  assert.equal(testAlert.status, 200);
  assert.equal(testAlert.data.sentTo, 1);

  const list = await api('GET', '/api/notifications', { token });
  assert.equal(list.status, 200);
  assert.ok(list.data.notifications.length >= 1);
});

test('volunteers: availability, nearby search and validation', async () => {
  const bad = await api('POST', '/api/volunteers/availability', {
    token,
    body: { available: 'yes' },
  });
  assert.equal(bad.status, 400);

  const available = await api('POST', '/api/volunteers/availability', {
    token,
    body: { available: true },
  });
  assert.equal(available.status, 200);
  assert.equal(available.data.available, true);

  const badQuery = await api('GET', '/api/volunteers/nearby?lat=abc&lng=73.85', { token });
  assert.equal(badQuery.status, 400);

  const nearby = await api('GET', '/api/volunteers/nearby?lat=18.5204&lng=73.8567', { token });
  assert.equal(nearby.status, 200);
  assert.ok(Array.isArray(nearby.data.volunteers));
});

test('journey: create, reach safe, list, tracking session', async () => {
  const created = await api('POST', '/api/journeys', {
    token,
    body: { from: 'Home', to: 'Office', timerMinutes: 30 },
  });
  assert.equal(created.status, 201);
  const journey = created.data.journey;
  assert.equal(journey.status, 'active');
  assert.equal(journey.from, 'Home');

  const session = await api('POST', '/api/tracking/sessions', {
    token,
    body: { journeyId: journey.id },
  });
  assert.equal(session.status, 201);
  const sessionId = session.data.sessionId;
  assert.ok(session.data.shareUrl.includes(sessionId));

  const location = await api('POST', `/api/tracking/sessions/${sessionId}/location`, {
    token,
    body: { lat: 18.5204, lng: 73.8567, accuracyMeters: 12 },
  });
  assert.equal(location.status, 200);

  const paused = await api('PATCH', `/api/tracking/sessions/${sessionId}`, {
    token,
    body: { sharing: false },
  });
  assert.equal(paused.status, 200);
  assert.equal(paused.data.sharing, false);

  const reached = await api('POST', `/api/journeys/${journey.id}/reach-safe`, { token });
  assert.equal(reached.status, 200);
  assert.equal(reached.data.journey.status, 'ended_safely');
  assert.ok(reached.data.journey.endedAt);

  const reachedAgain = await api('POST', `/api/journeys/${journey.id}/reach-safe`, { token });
  assert.equal(reachedAgain.status, 409);

  const list = await api('GET', '/api/journeys', { token });
  assert.equal(list.status, 200);
  assert.equal(list.data.journeys.length, 1);

  const badLocation = await api('POST', `/api/tracking/sessions/${sessionId}/location`, {
    token,
    body: { lat: 999, lng: 73.8567 },
  });
  assert.equal(badLocation.status, 400);
});

test('evidence: upload, list, delete', async () => {
  const form = new FormData();
  form.append('file', new Blob(['sample audio bytes'], { type: 'audio/webm' }), 'sample.webm');
  form.append('type', 'audio');
  form.append('durationSeconds', '134');

  const uploadResponse = await fetch(`${baseUrl}/api/evidence`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}` },
    body: form,
  });
  const uploaded = await uploadResponse.json();
  assert.equal(uploadResponse.status, 201);
  assert.equal(uploaded.evidence.type, 'audio');
  assert.equal(uploaded.evidence.durationSeconds, 134);
  assert.equal(uploaded.evidence.status, 'stored');

  const list = await api('GET', '/api/evidence', { token });
  assert.equal(list.status, 200);
  assert.equal(list.data.evidence.length, 1);

  const removed = await api('DELETE', `/api/evidence/${uploaded.evidence.id}`, { token });
  assert.equal(removed.status, 200);

  const listAfter = await api('GET', '/api/evidence', { token });
  assert.equal(listAfter.data.evidence.length, 0);

  const badTypeForm = new FormData();
  badTypeForm.append('file', new Blob(['x']), 'x.bin');
  badTypeForm.append('type', 'unknown');
  const badUpload = await fetch(`${baseUrl}/api/evidence`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}` },
    body: badTypeForm,
  });
  assert.equal(badUpload.status, 400);
});

test('unknown route returns 404 and invalid JSON returns 400', async () => {
  const notFound = await api('GET', '/does-not-exist');
  assert.equal(notFound.status, 404);

  const apiNotFound = await api('GET', '/api/does-not-exist', { token });
  assert.equal(apiNotFound.status, 404);

  const badJson = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: '{bad json',
  });
  assert.equal(badJson.status, 400);
  const data = await badJson.json();
  assert.equal(data.error.code, 'INVALID_JSON');
});

test('another user cannot read or change data they do not own', async () => {
  const second = await api('POST', '/api/auth/register', {
    body: {
      fullName: 'Other User',
      email: 'other@example.com',
      phone: '+91 90000 12345',
      password: 'secret456',
    },
  });
  const otherToken = second.data.token;

  const journeys = await api('GET', '/api/journeys', { token: otherToken });
  assert.equal(journeys.data.journeys.length, 0);

  const emergencies = await api('GET', '/api/emergencies/not-my-id', { token: otherToken });
  assert.equal(emergencies.status, 404);
});
