# TravelSafe Database Design

Database: **SQLite** (file `backend/data/travelsafe.sqlite`). The tables are
created by `backend/src/db/schema.sql`. Table names are the same as the
collection names below, and column names match the API JSON.

This document lists the tables, fields and rules. The backend team owns
every table.

Security rules for all collections:

- A user can read and write only their own data.
- Location and evidence are private by default. Only the owner and the
  guardians chosen by the owner can access live location.
- Never store plain passwords. Store password hashes only (backend handles it).
- Delete evidence on user request. Define a retention period for emergency
  records (for example 30 days) and delete after that.
- Log who accessed evidence and when.

## collections

### users (owner: BE1)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | primary id |
| fullName | string | yes | |
| email | string | yes | unique, index |
| phone | string | yes | |
| passwordHash | string | yes | never returned by any API |
| createdAt | timestamp | yes | |

### guardians (owner: BE1)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | |
| userId | string | yes | index, links to users.id |
| name | string | yes | |
| relation | string | yes | Mother, Father, Friend, Guardian |
| phone | string | yes | |
| verified | bool | yes | default false |
| createdAt | timestamp | yes | |

### emergencies (owner: BE2)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | |
| userId | string | yes | index |
| type | string | yes | `sos` or `silent` |
| status | string | yes | `active`, `cancelled`, `resolved` |
| startedAt | timestamp | yes | |
| endedAt | timestamp | no | |
| lastLocation | {lat, lng} | no | |
| guardiansNotified | number | yes | default 0 |
| policeNotified | bool | yes | default false |
| volunteersFound | number | yes | default 0 |
| trackingSessionId | string | no | links to tracking sessions |

### notifications (owner: BE2)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | |
| userId | string | yes | index |
| emergencyId | string | no | |
| title | string | yes | |
| body | string | yes | keep location details out of push text |
| read | bool | yes | default false |
| createdAt | timestamp | yes | |

### volunteers (owner: BE2)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | |
| userId | string | yes | unique |
| verified | bool | yes | default false |
| available | bool | yes | default false |
| lastLocation | {lat, lng} | no | used only for nearby search |
| updatedAt | timestamp | yes | |

### tracking_sessions (owner: BE3)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | also used in the share link |
| userId | string | yes | index |
| journeyId | string | no | links to journeys.id |
| emergencyId | string | no | links to emergencies.id |
| sharing | bool | yes | default true; false stops sharing |
| startedAt | timestamp | yes | |
| lastLat, lastLng | number | no | last shared location |
| lastAccuracyMeters | number | no | |
| lastLocationAt | timestamp | no | |

### journeys (owner: BE3)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | |
| userId | string | yes | index |
| from | string | yes | |
| to | string | yes | |
| startedAt | timestamp | yes | |
| endedAt | timestamp | no | |
| timerMinutes | number | no | safety timer |
| status | string | yes | `active`, `ended_safely`, `alert_raised`, `cancelled` |

### evidence (owner: BE3)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| id | string | yes | |
| userId | string | yes | index |
| emergencyId | string | no | |
| title | string | yes | |
| type | string | yes | `audio`, `video`, `location_log`, `alert_log` |
| storagePath | string | yes | private storage only, never public |
| recordedAt | timestamp | yes | |
| durationSeconds | number | no | |
| status | string | yes | `stored`, `deleted` |
| expiresAt | timestamp | no | retention rule |

## Relationships

- users 1 – many guardians
- users 1 – many journeys
- users 1 – many emergencies
- emergencies 1 – many evidence
- users 1 – 1 volunteers record
- users 1 – many notifications

## Indexes

- users.email (unique)
- guardians.userId
- emergencies.userId + startedAt
- journeys.userId + startedAt
- evidence.userId + recordedAt
- notifications.userId + createdAt
- volunteers.available + lastLocation (for nearby search)
