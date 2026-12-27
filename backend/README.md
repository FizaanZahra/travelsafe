# TravelSafe Backend

REST API for the TravelSafe app. Built with Node.js, Express and SQLite.

## Why this stack

- Node.js + Express: easy to learn, many free guides.
- SQLite: one file database, no server or cloud account needed. Good for a
  student project. Tables can move to PostgreSQL or MySQL later.
- Login uses JWT tokens. Passwords are stored as bcrypt hashes only.

## Folder structure

```
backend/
├── package.json
├── .env.example          # copy to .env (never commit .env)
├── src/
│   ├── server.js         # starts the server
│   ├── app.js            # Express app (shared file)
│   ├── config.js         # reads .env (shared file)
│   ├── db/
│   │   ├── db.js         # database connection (shared file)
│   │   ├── schema.sql    # all tables + indexes
│   │   └── seed.js       # demo data for testing
│   ├── middleware/
│   │   ├── auth.js       # JWT check (shared file)
│   │   └── error.js      # error format (shared file)
│   ├── utils/            # small helpers (shared)
│   └── routes/           # one file per module (owned per member)
│       ├── index.js
│       ├── auth.routes.js          # BE1
│       ├── guardians.routes.js     # BE1
│       ├── emergencies.routes.js   # BE2
│       ├── notifications.routes.js # BE2
│       ├── volunteers.routes.js    # BE2
│       ├── tracking.routes.js      # BE3
│       ├── journeys.routes.js      # BE3
│       └── evidence.routes.js      # BE3
├── tests/api.test.js     # API tests (node:test, no extra package)
└── uploads/              # uploaded evidence files (not in git)
```

## Setup (first time)

```bash
cd backend
npm install
cp .env.example .env
```

Open `.env` and set `JWT_SECRET` to a long random text. For example, run
`node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`
and paste the output.

## Run

```bash
npm run seed     # optional: add demo data (prints demo email + password)
npm start        # or: npm run dev  (auto restart on file change)
```

The API runs at `http://127.0.0.1:3000`. Test it: open
`http://127.0.0.1:3000/health`.

To test from an Android emulator or a phone on the same Wi-Fi, set
`HOST=0.0.0.0` in `.env`. Android emulator uses `http://10.0.2.2:3000`.

## Test

```bash
npm test
```

Tests use a separate in-memory database. They do not touch your data.

## API

See [`../docs/API_CONTRACT.md`](../docs/API_CONTRACT.md) for every endpoint,
request body, response body and error code.

Protected routes need the header `Authorization: Bearer <token>`.

## What is simulated (not real yet)

- Guardian, police and volunteer "alerts" only save in-app notification rows.
  No real SMS, push, or police message is sent.
- `policeNotified` is always `false`. Police integration is not supported.
- Volunteer verification has no admin tool yet. Seed data has verified
  volunteers.
- Evidence files are stored on the server disk in `uploads/`. Use private
  storage and encryption before real use.
- Retention: evidence rows get `expiresAt` = 30 days after upload. A cleanup
  job is not added yet.

## Security notes

- Never commit `.env`. `.gitignore` already blocks it, `data/` and `uploads/`.
- Do not log passwords or tokens.
- Every query checks `userId`, so one user cannot read another user's data.
