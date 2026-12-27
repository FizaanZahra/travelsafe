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
- Phase 3: frontend screens with mock data – done.
- Phase 5: backend API + database (Node.js + Express + SQLite) – done.
- Phase 4 (frontend polish) and Phase 6 (connect the app to the API) are next.

The app screens still use sample data from `lib/core/mock/`. The backend
API is ready in `backend/`, but the app is not connected to it yet.

## How to run

Requirements: Flutter 3.47 (Dart 3.13) or newer.

```bash
cd flutter_application_1
flutter pub get
flutter run -d chrome      # easy on Windows
flutter run                # Android phone or emulator (needs Android SDK)
```

Checks:

```bash
flutter analyze
flutter test
flutter build web
```

## Run the backend

```bash
cd backend
npm install
cp .env.example .env   # then set JWT_SECRET in .env
npm run seed           # optional demo data; prints demo email + password
npm start              # API at http://127.0.0.1:3000
npm test               # API tests
```

See [`backend/README.md`](backend/README.md) for details.

## Folder structure

```
backend/                    # Node.js + Express + SQLite API (separate team)
lib/
├── main.dart                 # entry point only
├── app/
│   ├── app.dart              # MaterialApp
│   ├── routes.dart           # all route names and page builders
│   └── theme.dart            # colors, text, buttons, inputs, cards
├── core/
│   ├── constants/            # app_colors.dart, app_spacing.dart
│   ├── services/             # auth_service.dart (mock now, API later)
│   ├── widgets/              # shared reusable widgets
│   ├── utils/                # formatters.dart
│   └── mock/                 # mock_user, mock_guardians, mock_journey, ...
├── models/                   # user, guardian, journey, evidence_item, volunteer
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

- [`docs/ROADMAP.md`](docs/ROADMAP.md) – full roadmap, ownership and workflow
- [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md) – API contract (agreed format)
- [`docs/DATABASE_DESIGN.md`](docs/DATABASE_DESIGN.md) – collections and fields
- [`docs/TASK_BOARD.md`](docs/TASK_BOARD.md) – live status of every task

## Important notes

- This is a safety app. Never commit passwords, API keys, tokens or secrets.
- Police and volunteer dispatch cannot be fully implemented without official
  partnerships. The first version alerts guardians, shares location, opens
  the device emergency dialer, sends SMS, and stores evidence.
