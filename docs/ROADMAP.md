# TravelSafe Development Roadmap

## 1. Project phases

| Phase | Objective | Status |
|-------|-----------|--------|
| 0 | Planning and architecture | Done |
| 1 | GitHub + Flutter project setup | Done |
| 2 | Shared UI system (theme + widgets) | Done |
| 3 | Frontend screens with mock data | Done |
| 4 | Frontend feature completion (validation, flows, states) | Next |
| 5 | Backend development (API + database) | Done |
| 6 | Frontend–backend integration | Planned |
| 7 | Location, notifications, recording, offline SMS | Planned |
| 8 | Testing (unit, widget, integration, manual) | Planned |
| 9 | Security and error handling | Planned |
| 10 | Final integration | Planned |
| 11 | Documentation and presentation | Planned |

## 2. Frontend team division

| Member | Modules | Folders they own |
|--------|---------|------------------|
| FE1 | Splash, Login, Register, Guardian Setup, Home Dashboard, Profile | `features/authentication/`, `features/guardians/`, `features/dashboard/` |
| FE2 | Travel Mode, Safety Timer, SOS, Silent Protection, Fake Call, call flow | `features/travel_mode/`, `features/emergency/` |
| FE3 | Live Tracking, Evidence Vault, Emergency Recording, Journey History, Reach Safe, Nearby Volunteers | `features/tracking/`, `features/evidence/`, `features/journey/`, `features/volunteers/` |

## 3. Backend team division

| Member | Modules |
|--------|---------|
| BE1 | Authentication, user management, guardian management |
| BE2 | SOS API, silent protection API, guardian/police/volunteer alerts, notifications |
| BE3 | Location updates, live tracking, journey history, evidence metadata and storage, Reach Safe status, safety timer logic |

### Backend stack decision (final)

- Backend and database: **Firebase** (Firebase Authentication + Cloud
  Firestore). Decision: use Firebase only, because it is managed, free to
  start, and ready for publishing.
- Login: Firebase Authentication, email + password.
- Data: Firestore collections `users`, `guardians`, `journeys`,
  `emergencies`, `notifications`, `evidence`, `trackingSessions`,
  `volunteers`. Rules in `firestore.rules` (owner-only access).
- Keys: `firebase.env.json` (not in git). See `docs/FIREBASE_SETUP.md`.
- No custom backend server is needed. The Flutter app talks to Firebase
  directly through the service layer in `lib/core/services/`.

Who owns what in the Firebase version:

| Area | Files | Owner |
|------|-------|-------|
| Firebase config + start | `lib/main.dart`, `lib/core/config/firebase_config.dart` | Team Lead |
| Data layer (users, guardians, journeys, emergencies, evidence, volunteers) | `lib/core/services/backend.dart`, `firebase_backend.dart` | BE1 (review BE2/BE3) |
| Security rules | `firestore.rules` | BE1 |
| Models | `lib/models/` | Backend lead |

Note: the old Node.js + SQLite API in `backend/` is kept for reference
only. The app does not call it any more.

## 4. Flutter folder structure

As built in `lib/` (see README). Rules:

- Each feature page is a separate file inside its feature folder.
- Shared UI is in `lib/core/widgets/`.
- Mock data is only in `lib/core/mock/`.
- Models are only in `lib/models/`.
- Route names are only in `lib/app/routes.dart`.
- Theme is only in `lib/app/theme.dart`.

Do not move or rename folders without telling the whole group.

## 5. GitHub branch structure

```
main                      # stable, working versions only
develop                   # integration branch, all features merge here
frontend/member1
frontend/member2
frontend/member3
backend/member1
backend/member2
backend/member3
feature/login             # optional short-lived branches from develop
feature/dashboard
feature/emergency-actions
feature/fake-call
...
```

## 6. Feature ownership

| Feature | Frontend | Backend |
|---------|----------|---------|
| Splash / Login / Register | FE1 | BE1 |
| Guardian Setup | FE1 | BE1 |
| Home Dashboard / Profile | FE1 | BE1 |
| Travel Mode / Safety Timer UI | FE2 | BE3 |
| SOS | FE2 | BE2 |
| Silent Protection | FE2 | BE2 |
| Fake Call | FE2 | none (device only) |
| Live Tracking | FE3 | BE3 |
| Journey History | FE3 | BE3 |
| Evidence Vault / Recording | FE3 | BE3 |
| Reach Safe | FE3 | BE3 |
| Volunteer Network | FE3 | BE2 |
| Notifications | — | BE2 |
| Police / control room status | FE2 (SOS screen) | BE2 (future, needs partnership) |

## 7. Page ownership

| Page | File | Owner |
|------|------|-------|
| Splash | `features/authentication/splash_page.dart` | FE1 |
| Login | `features/authentication/login_page.dart` | FE1 |
| Register | `features/authentication/register_page.dart` | FE1 |
| Guardian Setup | `features/guardians/guardian_setup_page.dart` | FE1 |
| Home Dashboard | `features/dashboard/home_page.dart` | FE1 |
| Profile | `features/dashboard/profile_page.dart` | FE1 |
| Travel Mode | `features/travel_mode/travel_mode_page.dart` | FE2 |
| Safety Timer | `features/travel_mode/safety_timer_page.dart` | FE2 |
| Emergency Actions | `features/emergency/emergency_actions_page.dart` | FE2 |
| SOS Status | `features/emergency/sos_status.dart` | FE2 |
| Silent Protection | `features/emergency/silent_protection.dart` | FE2 |
| Fake Call | `features/emergency/fake_call_page.dart` | FE2 |
| Caller Selection | `features/emergency/caller_selection.dart` | FE2 |
| Incoming Call | `features/emergency/incoming_call.dart` | FE2 |
| Live Tracking | `features/tracking/live_tracking_page.dart` | FE3 |
| Evidence Vault | `features/evidence/evidence_vault_page.dart` | FE3 |
| Emergency Recording | `features/evidence/emergency_recording_page.dart` | FE3 |
| Journey History | `features/journey/journey_history_page.dart` | FE3 |
| Reach Safe | `features/journey/reach_safe_page.dart` | FE3 |
| Nearby Volunteers | `features/volunteers/volunteer_network_page.dart` | FE3 |

## 8. Shared file ownership

| File / folder | Owner | Rule |
|---------------|-------|------|
| `lib/main.dart` | Team Lead | FE/BE members do not edit |
| `lib/app/app.dart`, `lib/app/routes.dart` | Team Lead | Ask the lead to add a route |
| `lib/app/theme.dart`, `lib/core/constants/` | UI Owner (Team Lead for now) | One owner only |
| `lib/core/widgets/` | UI Owner (Team Lead for now) | Others use them, do not edit |
| `lib/core/services/` | Backend Lead (BE1 for now) | One owner only |
| `lib/models/` | Backend Lead (BE1 for now) | Ask before adding fields |
| `docs/` | Team Lead | Others send text to the lead |

How to request a shared file change: tell the group, explain why, get
agreement, make the smallest change, then tell everyone.

## 9. API responsibility

| API group | Backend owner | Frontend user |
|-----------|---------------|---------------|
| `/api/auth/*` | BE1 | FE1 |
| `/api/guardians/*` | BE1 | FE1 |
| `/api/emergencies/*` | BE2 | FE2 |
| `/api/notifications/*` | BE2 | FE3 (status UI) |
| `/api/volunteers/*` | BE2 | FE3 |
| `/api/tracking/*` | BE3 | FE3 |
| `/api/journeys/*` | BE3 | FE3 |
| `/api/evidence/*` | BE3 | FE3 |

Full request and response formats are in `docs/API_CONTRACT.md`.

## 10. Database responsibility

| Collection / table | Owner |
|--------------------|-------|
| `users` | BE1 |
| `guardians` | BE1 |
| `emergencies` | BE2 |
| `notifications` | BE2 |
| `volunteers` | BE2 |
| `journeys` | BE3 |
| `evidence` | BE3 |

Full field list is in `docs/DATABASE_DESIGN.md`. Frontend members never edit
database code.

## 11. Integration order

1. Authentication
2. Guardian Setup
3. Dashboard
4. Travel Mode
5. SOS
6. Silent Protection
7. Fake Call (no backend needed)
8. Live Tracking
9. Journey History
10. Evidence Vault
11. Volunteer Network
12. Reach Safe

Frontend uses mock data until the matching API is ready. Frontend never waits
for backend.

## 12. Testing stages

| Stage | What | Who | When |
|-------|------|-----|------|
| Manual screen test | Open every screen, check navigation and empty states | Each feature owner | Every PR |
| Unit test | Models, formatters, service logic | Backend and model owner | Phase 4–8 |
| Widget test | Single screens and shared widgets | Feature owner | Phase 4–8 |
| Integration test | Frontend + real API | FE + BE pair | Phase 6–7 |
| Manual device test | Permissions, location, recording, SMS | All | Phase 7–8 |
| UAT | Full emergency scenarios | Whole team | Phase 10 |

## 13. Git workflow

```bash
# 1. Start from the latest develop
git checkout develop
git pull origin develop

# 2. Move to your own branch and merge develop into it
git checkout frontend/member1
git merge develop

# 3. Work in small steps
git add <files>
git commit -m "feat: add login validation"
git push origin frontend/member1

# 4. Open a Pull Request on GitHub: frontend/member1 -> develop
#    Title: [Frontend] Add login validation
#    Fill: what changed, files, dependencies, tests, known issues

# 5. After review and merge, the lead merges develop -> main at phase ends
```

Commit message types: `feat:`, `fix:`, `refactor:`, `docs:`, `test:`.
Never use messages like "changes", "updated", "final", "working".

Pull Request checklist: app runs, only your files changed, navigation works,
no conflicts, no secrets.

## 14. Merge conflict prevention strategy

1. One owner per feature folder and per shared file.
2. Create a reusable widget instead of editing someone else's screen.
3. Add every new page route through the Team Lead (one edit to `routes.dart`).
4. Agree on API contract before integration.
5. Use mock data in `lib/core/mock/` until real APIs exist.
6. Keep PRs small (one feature per PR).
7. Pull develop into your branch every working day.
8. Never commit directly to `main` or `develop`.

## 15. Task board

See `docs/TASK_BOARD.md` for the live board of all 6 members.

## 16. Public-ready limits (important)

Direct police alerts and volunteer dispatch need official partnerships and
legal approval. For version 1 the app:

- sends alerts to guardians,
- shares live location,
- opens the device emergency dialer (not an automatic call),
- sends offline SMS with location,
- stores emergency evidence securely.

Never tell users that police were contacted when that is not true.
