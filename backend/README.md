# CampusPulse — Backend REST API

Centralized **Node.js + Express 5 + TypeScript** REST API powering both the Flutter Mobile App and Next.js Super Admin Portal, backed by **Neon PostgreSQL (10 normalized tables via Prisma ORM)** and **Firebase Admin SDK**.

> For full architecture, database schema, REST endpoints, and screenshots, see the [Root README](../README.md).

## Live Deployment

- **Health Check:** [https://campuspulse-ecosystem.onrender.com/health](https://campuspulse-ecosystem.onrender.com/health)
- **API Base URL:** `https://campuspulse-ecosystem.onrender.com/api`

## Core Capabilities

- **Auth & RBAC:** Firebase JWT verification, active-user checks, and strict role guards (`STUDENT`, `COORDINATOR`, `ADMIN`).
- **Atomic Seat Management:** Prisma `$transaction`-backed RSVPs with capacity enforcement and FIFO waitlist auto-promotion.
- **QR Check-In & Ownership Guards:** IDOR-safe coordinator routes for event CRUD, attendee rosters, broadcasts, Q&A replies, and gate ticket scanning.
- **Governance & Audit Trail:** Super Admin endpoints for departments, societies, coordinator provisioning, event pinning, and immutable JSONB audit logs.

## Environment Variables

Create `backend/.env` with the following keys:

```env
PORT=5500
NODE_ENV=development
DATABASE_URL="postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=require"
FIREBASE_PROJECT_ID="campuspulse-65318"
FIREBASE_CLIENT_EMAIL="firebase-adminsdk-xxxx@campuspulse-65318.iam.gserviceaccount.com"
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
```

## Run Locally

```bash
cd backend
npm install
npx prisma generate
npx prisma migrate deploy
npm run prisma:seed
npm run dev
```

Verify at [http://localhost:5500/health](http://localhost:5500/health).

## Production Deployment (Render)

- **Root Directory:** `backend`
- **Branch:** `master`
- **Build Command:** `npm install --include=dev && npx prisma generate && npm run build`
- **Start Command:** `npm start` (`node dist/src/server.js`)
- **Note:** Do not manually set `PORT` on Render; it is injected automatically.
