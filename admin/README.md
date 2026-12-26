# CampusPulse — Super Admin Web Portal

Exclusive governance console for the **CampusPulse** ecosystem, built with **Next.js 16 (App Router)**, **React 19**, **TypeScript**, and **Tailwind CSS 4**. Access is restricted strictly to verified `ADMIN` accounts via Firebase Authentication and backend RBAC enforcement.

> For full architecture, database schema, API documentation, and screenshots, see the [Root README](../README.md).

## Live Deployment

- **Admin Portal:** [https://campuspulse-ecosystem.vercel.app/login](https://campuspulse-ecosystem.vercel.app/login)
- **Backend API Health:** [https://campuspulse-ecosystem.onrender.com/health](https://campuspulse-ecosystem.onrender.com/health)

## Modules

- **Executive Overview (`/dashboard`)** — Live platform KPIs, departmental distribution, and recent audit activity.
- **Departments (`/departments`)** — Academic department registry and status management.
- **Societies Registry (`/societies`)** — Register and manage official campus societies.
- **Coordinators (`/coordinators`)** — Provision coordinator accounts atomically across Firebase Auth and PostgreSQL.
- **Global Events (`/events`)** — Pin urgent campus-wide notices and moderate society events.
- **Students Directory (`/students`)** — View registered students and suspend/restore account access.
- **Audit Trail (`/audit-logs`)** — Immutable log of all administrative actions.

## Environment Variables

Create `admin/.env.local` with the following keys:

```env
NEXT_PUBLIC_API_URL=[https://campuspulse-ecosystem.onrender.com/api](https://campuspulse-ecosystem.onrender.com/api)
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your_project.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id
```

> For local backend development, set `NEXT_PUBLIC_API_URL=http://localhost:5500/api`.

## Run Locally

```bash
cd admin
npm install
npm run dev
```

Open [http://localhost:3000/login](http://localhost:3000/login) and sign in with a seeded `ADMIN` account.

## Production Deployment (Vercel)

- **Root Directory:** `admin`
- **Framework Preset:** Next.js
- **Branch:** `master`
- **Note:** Add your production Vercel domain under **Firebase Console → Authentication → Settings → Authorized domains**, and configure `NEXT_PUBLIC_API_URL` as a **Config** variable ending with `/api`.
