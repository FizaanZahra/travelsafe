# TravelSafe Task Board

Status values: `TODO`, `IN PROGRESS`, `BLOCKED`, `READY FOR REVIEW`,
`COMPLETED`.

Update this file (or tell the Team Lead) when the status of a task changes.

## Phase 0–3 baseline

| Task | Owner | Branch | Main files | Status | Dependency |
|------|-------|--------|------------|--------|------------|
| Planning docs + roadmap | Team Lead | develop | `docs/ROADMAP.md` | COMPLETED | none |
| Flutter structure, theme, routes, constants, models | Team Lead | develop | `lib/app/`, `lib/core/constants/`, `lib/models/` | COMPLETED | none |
| Shared widgets (button, card, text field, badge, tile) | Team Lead | develop | `lib/core/widgets/` | COMPLETED | theme |
| Mock data + auth mock service | Team Lead | develop | `lib/core/mock/`, `lib/core/services/` | COMPLETED | models |
| Splash, Login, Register, Guardian Setup, Home, Profile UI | FE1 | frontend/member1 | `features/authentication/`, `features/guardians/`, `features/dashboard/` | COMPLETED (mock) | shared widgets |
| Travel Mode, Safety Timer, Emergency Actions, SOS, Silent Protection, Fake Call UI | FE2 | frontend/member2 | `features/travel_mode/`, `features/emergency/` | COMPLETED (mock) | shared widgets |
| Live Tracking, Evidence Vault, Recording, Journey History, Reach Safe, Volunteers UI | FE3 | frontend/member3 | `features/tracking/`, `features/evidence/`, `features/journey/`, `features/volunteers/` | COMPLETED (mock) | shared widgets |

## Firebase migration (completed)

| Task | Owner | Branch | Main files | Status | Dependency |
|------|-------|--------|------------|--------|------------|
| Switch database/backend to Firebase Auth + Firestore | Lead | develop | `lib/main.dart`, `lib/core/services/`, `firestore.rules`, `lib/core/config/firebase_config.dart` | COMPLETED (code) | Firebase project keys from user |
| Connect all screens to real data (login, register, guardians, dashboard, SOS, silent, timer, journeys, evidence, volunteers, tracking) | Lead + FE1/FE2/FE3 | develop | `lib/features/**` | COMPLETED | service layer |
| Android app id `com.travelsafe.app` + internet permission | Lead | develop | `android/app/` | COMPLETED | none |
| Create Firebase project, enable Email/Password, create Firestore, publish rules, fill `firebase.env.json` | Team Lead (with user) | none | Firebase Console | TODO | Google account |
| Build release app bundle + Play Store upload | Lead | main | `android/`, `docs/PUBLISHING.md` | TODO | Firebase keys, signing key, Play Console |

## Phase 4 – frontend completion

| Task | Owner | Branch | Main files | Status | Dependency |
|------|-------|--------|------------|--------|------------|
| Verify each screen on a phone size, fix overflow and spacing | FE1 | frontend/member1 | their own feature folders | TODO | none |
| Real profile editing (name, phone) with mock save | FE1 | frontend/member1 | `features/dashboard/profile_page.dart` | TODO | none |
| Active call screen after accepting fake call, ringtone/vibration plan | FE2 | frontend/member2 | `features/emergency/` | TODO | none |
| SOS cancel/resolve flow + emergency confirmation screens | FE2 | frontend/member2 | `features/emergency/` | TODO | none |
| Reach Safe journey detail + history detail view | FE3 | frontend/member3 | `features/journey/` | TODO | none |
| Unit tests for `Formatters` and widget tests for shared widgets | Team Lead | develop | `test/` | TODO | none |
| Add API service interfaces (same shape as mock) | BE1 + Team Lead | develop | `lib/core/services/` | TODO | API contract |

## Phase 5 – backend

| Task | Owner | Branch | Main files | Status | Dependency |
|------|-------|--------|------------|--------|------------|
| Decide backend stack + database, write decision in ROADMAP | Team Lead | develop | `docs/ROADMAP.md` | COMPLETED | none |
| Database schema, connection, seed data | Team Lead | develop | `backend/src/db/` | COMPLETED | stack decision |
| Auth + user + guardian APIs | BE1 | develop (backend/member1) | `backend/src/routes/auth.routes.js`, `guardians.routes.js` | COMPLETED | schema |
| Emergency, alerts, notifications, volunteer APIs | BE2 | develop (backend/member2) | `backend/src/routes/emergencies.routes.js`, `notifications.routes.js`, `volunteers.routes.js` | COMPLETED | schema |
| Tracking, journeys, evidence, timer APIs | BE3 | develop (backend/member3) | `backend/src/routes/tracking.routes.js`, `journeys.routes.js`, `evidence.routes.js` | COMPLETED | schema |
| API tests (11 tests, in-memory database) | Team Lead | develop | `backend/tests/api.test.js` | COMPLETED | routes |
| Real SMS / push notifications | BE2 | backend/member2 | `notifications.routes.js` | TODO | SMS or push service |
| Volunteer verification admin tool | BE2 | backend/member2 | backend | TODO | none |
| Evidence retention cleanup job | BE3 | backend/member3 | backend | TODO | none |

## Phase 6–7 – integration

| Task | Owner | Branch | Main files | Status | Dependency |
|------|-------|--------|------------|--------|------------|
| Add API client + token storage (replace mock services) | Lead + BE1 | develop | `lib/core/services/` | TODO | Phase 5 done |
| Replace mock auth with real API | FE1 + BE1 | frontend/member1 | `features/authentication/`, `lib/core/services/auth_service.dart` | TODO | API client |
| Replace mock guardians/journeys with API | FE1/FE3 + BE1/BE3 | their branches | feature files | TODO | API client |
| SOS / Silent Protection call real emergency API | FE2 + BE2 | frontend/member2 | `features/emergency/` | TODO | emergency API |
| Live location + map + permissions | FE3 + BE3 | frontend/member3 | `features/tracking/` | TODO | tracking API |
| Evidence recording + secure upload | FE3 + BE3 | frontend/member3 | `features/evidence/` | TODO | evidence API, permissions |
| Offline SMS + device emergency dialer | FE2 | frontend/member2 | `features/emergency/` | TODO | device packages |

## Phase 8–11

| Task | Owner | Branch | Main files | Status | Dependency |
|------|-------|--------|------------|--------|------------|
| Testing (unit, widget, integration, manual, UAT) | All | develop | `test/` | TODO | features done |
| Security review (secrets, access, storage) | BE1–BE3 + Lead | develop | backend + docs | TODO | backend |
| Final integration + release build | Lead | main via develop | whole project | TODO | all |
| Documentation + presentation | Lead + all | develop | `docs/`, slides | TODO | final build |
