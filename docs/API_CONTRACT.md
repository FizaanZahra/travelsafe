# TravelSafe API Contract

Status: **implemented** in `backend/` (Phase 5). The backend tests in
`backend/tests/api.test.js` check these formats. If any format changes,
update this file and tell the frontend owners before Phase 6 integration.

Base URL for local development: `http://127.0.0.1:3000` (Android emulator:
`http://10.0.2.2:3000`).

## Common rules

- Base URL: `/api` (host set later in one config file, never hardcoded in UI).
- Data format: JSON (`Content-Type: application/json`).
- Auth: header `Authorization: Bearer <token>` for every endpoint marked
  "Auth: yes".
- Time format: ISO 8601 UTC, for example `2026-12-27T09:10:00Z`.
- Error response format:

```json
{
  "error": {
    "code": "INVALID_EMAIL",
    "message": "Enter a valid email address."
  }
}
```

- Common status codes: `200` OK, `201` Created, `400` Validation error,
  `401` Not logged in or token expired, `403` Not allowed, `404` Not found,
  `409` Already exists, `429` Too many requests, `500` Server error.

## 1. Authentication (BE1)

### POST /api/auth/register

Auth: no

Request:

```json
{
  "fullName": "Aarohi Sharma",
  "email": "aarohi@example.com",
  "phone": "+919876543210",
  "password": "********"
}
```

Response `201`:

```json
{
  "token": "<jwt>",
  "user": {
    "id": "u001",
    "fullName": "Aarohi Sharma",
    "email": "aarohi@example.com",
    "phone": "+919876543210"
  }
}
```

Errors: `400` missing or weak fields (password minimum 6 characters),
`409` email already exists.

### POST /api/auth/login

Auth: no

Request:

```json
{
  "email": "aarohi@example.com",
  "password": "********"
}
```

Response `200`:

```json
{
  "token": "<jwt>",
  "user": {
    "id": "u001",
    "fullName": "Aarohi Sharma",
    "email": "aarohi@example.com",
    "phone": "+919876543210"
  }
}
```

Errors: `400` validation error, `401` wrong email or password.

### POST /api/auth/logout

Auth: yes. Response `200`: `{ "message": "Logged out" }`.

### GET /api/users/me

Auth: yes. Response `200`: `{ "user": { ...same user object... } }`.

## 2. Guardians (BE1)

### GET /api/guardians

Auth: yes. Response `200`:

```json
{
  "guardians": [
    {
      "id": "g001",
      "name": "Sunita Sharma",
      "relation": "Mother",
      "phone": "+919876511111",
      "verified": true
    }
  ]
}
```

### POST /api/guardians

Auth: yes. Request: `{ "name", "relation", "phone" }`.
Response `201`: `{ "guardian": { ...guardian object... } }`.

### DELETE /api/guardians/{id}

Auth: yes. Response `200`: `{ "message": "Guardian removed" }`.

## 3. Emergency (BE2)

### POST /api/emergencies

Creates a SOS or Silent Protection alert.

Auth: yes. Request:

```json
{
  "type": "sos",
  "location": { "lat": 18.5204, "lng": 73.8567, "accuracyMeters": 12 },
  "startedAt": "2026-12-27T09:10:00Z"
}
```

`type` is `"sos"` or `"silent"`.

Response `201`:

```json
{
  "emergency": {
    "id": "em001",
    "type": "sos",
    "status": "active",
    "startedAt": "2026-12-27T09:10:00Z",
    "guardiansNotified": 2,
    "policeNotified": false,
    "volunteersFound": 0,
    "trackingSessionId": "tr001"
  }
}
```

Note: `policeNotified` stays `false` until a real, approved police
integration exists.

### PATCH /api/emergencies/{id}

Auth: yes. Request: `{ "status": "cancelled" }` or `{ "status": "resolved" }`.
Response `200`: `{ "emergency": { ... } }`.

### GET /api/emergencies/{id}

Auth: yes. Returns the emergency status for the SOS status screen.

Response `200`:

```json
{
  "emergency": { "...": "same object as POST" },
  "statusItems": [
    { "key": "guardians", "label": "Guardians", "status": "notified" },
    { "key": "police", "label": "Police / Control Room", "status": "not_supported" },
    { "key": "location", "label": "Live Location", "status": "sharing" },
    { "key": "volunteers", "label": "Nearby Volunteers", "status": "searching" },
    { "key": "recording", "label": "Evidence Recording", "status": "recording" }
  ]
}
```

## 4. Notifications (BE2)

### GET /api/notifications

Auth: yes. Response `200`: `{ "notifications": [ { "id", "title", "body",
"createdAt", "read" } ] }`.

### POST /api/notifications/test

Auth: yes. Sends a test alert to guardians. Response `200`:
`{ "message": "Test alert sent", "sentTo": 2 }`.

## 5. Volunteers (BE2)

### GET /api/volunteers/nearby?lat=..&lng=..

Auth: yes. Response `200`:

```json
{
  "volunteers": [
    { "id": "v001", "name": "Meera Joshi", "distanceKm": 0.4, "verified": true }
  ]
}
```

Only verified volunteers are returned. Volunteer personal data is kept
minimal (name and distance only).

### POST /api/volunteers/availability

Auth: yes. Request: `{ "available": true }`. Response `200`:
`{ "available": true }`.

## 6. Tracking (BE3)

### POST /api/tracking/sessions

Auth: yes. Request: `{ "journeyId": "j004" }`.
Response `201`: `{ "sessionId": "tr001", "shareUrl": "..." }`.

### POST /api/tracking/sessions/{id}/location

Auth: yes. Request: `{ "lat": 18.5204, "lng": 73.8567, "accuracyMeters": 12 }`.
Response `200`: `{ "message": "Location updated" }`.

### PATCH /api/tracking/sessions/{id}

Auth: yes. Request: `{ "sharing": false }` (pause or resume sharing).
Response `200`: `{ "sharing": false }`.

## 7. Journeys (BE3)

### POST /api/journeys

Start a journey with a safety timer.

Auth: yes. Request:

```json
{
  "from": "Home",
  "to": "Office",
  "timerMinutes": 30
}
```

Response `201`: `{ "journey": { "id": "j004", "status": "active", ... } }`.

### GET /api/journeys

Auth: yes. Response `200`:

```json
{
  "journeys": [
    {
      "id": "j001",
      "from": "Home",
      "to": "Office",
      "startedAt": "2026-12-26T09:10:00Z",
      "endedAt": "2026-12-26T09:42:00Z",
      "status": "ended_safely"
    }
  ]
}
```

Status values: `active`, `ended_safely`, `alert_raised`, `cancelled`.

### POST /api/journeys/{id}/reach-safe

Auth: yes. Marks the journey safe, stops the timer, alerts guardians.
Response `200`: `{ "journey": { "id": "j004", "status": "ended_safely" } }`.

## 8. Evidence (BE3)

### GET /api/evidence

Auth: yes. Response `200`:

```json
{
  "evidence": [
    {
      "id": "e001",
      "title": "Emergency recording",
      "type": "audio",
      "recordedAt": "2026-12-21T20:16:00Z",
      "durationSeconds": 134,
      "status": "stored"
    }
  ]
}
```

### POST /api/evidence

Auth: yes. `Content-Type: multipart/form-data` with fields `file`, `type`
(`audio`, `video`, `location_log`, `alert_log`), `emergencyId` (optional).
Response `201`: `{ "evidence": { ...evidence object... } }`.

### DELETE /api/evidence/{id}

Auth: yes. Deletes the user's own evidence. Response `200`:
`{ "message": "Evidence deleted" }`.

## Frontend mapping (current)

Frontend currently uses mock implementations in `lib/core/mock/` and
`lib/core/services/auth_service.dart`. Replace with API services in Phase 6.
Keep the same model fields so UI code does not change.
