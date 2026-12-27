# TravelSafe – Women's Smart Travel Safety App

TravelSafe is a Flutter app that helps women stay safe during travel and
emergencies. It has quick, discreet safety features: SOS, Silent Protection,
Fake Call, Travel Mode, Safety Timer, live location sharing, evidence vault,
journey history, Reach Safe, and a nearby volunteer network.

This is a 6-member student project: 3 frontend members and 3 backend members.

## Current status

- Phase 0: planning and docs – done (see `docs/`).
- Phase 1: GitHub + Flutter setup – done.
- Phase 2: shared UI system – done (`lib/app/theme.dart`, `lib/core/widgets/`).
- Phase 3: frontend screens – done.
- Firebase backend: Firebase Authentication + Cloud Firestore – connected
  to all screens.
- Android app id set to `com.travelsafe.app` for publishing.
- The old Node.js + SQLite backend in `backend/` is not used by the app
  any more. It stays in the repo for reference only.

Without Firebase keys the app runs in **demo mode** (sample data in memory,
nothing saved). With `firebase.env.json` it uses the real Firebase project.

## How to run

Requirements: Flutter 3.47 (Dart 3.13) or newer.

```bash
cd flutter_application_1
flutter pub get

# Demo mode (no Firebase keys needed)
flutter run -d chrome

# Real mode (after Firebase setup)
flutter run -d chrome --dart-define-from-file=firebase.env.json

# Android phone or emulator
flutter run --dart-define-from-file=firebase.env.json
```

Checks:

```bash
flutter analyze
flutter test
flutter build web
```

## Setup Firebase (to save data and publish)

Follow [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) step by step.
Short version:

1. Create a Firebase project, add the Android app `com.travelsafe.app`
   and a Web app.
2. Enable Authentication → Email/Password.
3. Create Cloud Firestore and publish [`firestore.rules`](firestore.rules).
4. Copy `firebase.env.example.json` to `firebase.env.json` and fill it.
5. Run with `--dart-define-from-file=firebase.env.json`.

## Publishing the Android app

See [`docs/PUBLISHING.md`](docs/PUBLISHING.md): signing key, release
bundle, Play Console steps.

## Folder structure

```
firestore.rules             # Firestore security rules (paste in Firebase)
firebase.env.example.json   # copy to firebase.env.json and fill
backend/                    # old Node.js + SQLite API (not used any more)
lib/
├── main.dart                 # starts Firebase, chooses backend, runs app
├── app/
│   ├── app.dart              # MaterialApp
│   ├── routes.dart           # all route names and page builders
│   └── theme.dart            # colors, text, buttons, inputs, cards
├── core/
│   ├── config/               # firebase_config.dart (reads dart-define)
│   ├── constants/            # app_colors.dart, app_spacing.dart
│   ├── services/             # backend.dart, firebase_backend.dart, mock_backend.dart
│   ├── widgets/              # shared reusable widgets
│   ├── utils/                # formatters.dart
│   └── mock/                 # sample data for demo mode
├── models/                   # user, guardian, journey, emergency_alert, evidence_item, volunteer
└── features/
    ├── authentication/       # splash, login, register        (FE1)
    ├── guardians/            # guardian setup                 (FE1)
    ├── dashboard/            # home dashboard, profile        (FE1)
    ├── travel_mode/          # travel mode, safety timer      (FE2)
    ├── emergency/            # actions, SOS, silent, fake call(FE2)
    ├── tracking/             # live tracking                  (FE3)
    ├── evidence/             # evidence vault, recording      (FE3)
    ├── journey/              # journey history, reach safe    (FE3)
    └── volunteers/           # nearby volunteers              (FE3)
```

## Team and branches

| Role | Branch | Owns |
|------|--------|------|
| Team Lead / shared files | `develop` | `main.dart`, `app/`, `core/constants/`, `models/`, docs |
| Frontend Member 1 | `frontend/member1` | authentication, guardians, dashboard |
| Frontend Member 2 | `frontend/member2` | travel_mode, emergency |
| Frontend Member 3 | `frontend/member3` | tracking, evidence, journey, volunteers |
| Backend Member 1 | `backend/member1` | auth, users, guardians |
| Backend Member 2 | `backend/member2` | SOS, alerts, notifications, volunteers |
| Backend Member 3 | `backend/member3` | tracking, journey, evidence, timer |

## Docs

- [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) – Firebase project + keys + rules
- [`docs/PUBLISHING.md`](docs/PUBLISHING.md) – Android release + Play Store steps
- [`docs/ROADMAP.md`](docs/ROADMAP.md) – full roadmap, ownership and workflow
- [`docs/DATABASE_DESIGN.md`](docs/DATABASE_DESIGN.md) – Firestore collections and fields
- [`docs/TASK_BOARD.md`](docs/TASK_BOARD.md) – live status of every task
- [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md) – old REST API contract (reference only)

## Important notes

- This is a safety app. Never commit passwords, API keys, tokens or secrets.
- Police and volunteer dispatch cannot be fully implemented without official
  partnerships. The first version alerts guardians, shares location, opens
  the device emergency dialer, sends SMS, and stores evidence.
