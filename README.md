<div align="center">

# CampusPulse

### Multi-Role University Noticeboard, Society Governance & Event Management Ecosystem

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Next.js](https://img.shields.io/badge/Next.js-16-000000?style=for-the-badge&logo=nextdotjs&logoColor=white)](https://nextjs.org)
[![Express.js](https://img.shields.io/badge/Express-5-404D59?style=for-the-badge&logo=express&logoColor=white)](https://expressjs.com)
[![TypeScript](https://img.shields.io/badge/TypeScript-Strict-3178C6?style=for-the-badge&logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Neon-336791?style=for-the-badge&logo=postgresql&logoColor=white)](https://neon.tech)
[![Prisma](https://img.shields.io/badge/Prisma-ORM-2D3748?style=for-the-badge&logo=prisma&logoColor=white)](https://www.prisma.io)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Admin-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)

**Project Code:** `MOB-10 (Product Edition)` • **Track:** Mobile App Development • **Author:** [Muhammad Talha](https://github.com/itsme-talha)

</div>

---

## Overview

**CampusPulse** is a full-stack, role-segregated university event and noticeboard platform designed to replace scattered WhatsApp announcements and physical bulletin boards with a verified digital ecosystem.

It unifies three dedicated layers on a single relational backend:
- **Flutter Mobile App ([`/mobile`](./mobile/README.md))** — One unified mobile app that dynamically routes users based on their PostgreSQL role (`STUDENT` vs. `COORDINATOR`), styled with a custom **Tactile 3D UI** theme.
- **Next.js Super Admin Web Portal ([`/admin`](./admin/README.md))** — Exclusive desktop governance console restricted strictly to `ADMIN` accounts for managing departments, official societies, coordinator provisioning, urgent pinned notices, student moderation, and immutable audit logs.
- **Node.js + Express + Prisma API ([`/backend`](./backend/README.md))** — Centralized TypeScript REST API backed by **Neon PostgreSQL (10 normalized tables)** and **Firebase Authentication**, enforcing RBAC, Zod schema validation, atomic seat reservations, FIFO waitlists, and on-site QR check-ins.

---

## Live Deployment

| Component | Platform | Live Link |
| :--- | :--- | :--- |
| **Super Admin Portal** | Vercel | [campuspulse-ecosystem.vercel.app/login](https://campuspulse-ecosystem.vercel.app/login) |
| **Backend REST API** | Render | [campuspulse-ecosystem.onrender.com/health](https://campuspulse-ecosystem.onrender.com/health) |
| **Android Mobile App** | GitHub Releases | [Download Release APK](https://github.com/itsme-talha/campuspulse-ecosystem/releases) |

> **Note:** The backend runs on Render's free tier and spins down after 15 minutes of inactivity. The first request after idle time may take ~30–50 seconds to wake up the server.

---

## System Architecture

```text
┌─────────────────────────────┐         ┌────────────────────────────────┐
│   Flutter Mobile App        │         │  Next.js Super Admin Portal    │
│   (Students & Coordinators) │         │  (Exclusive ADMIN Governance)  │
│   • Tactile 3D UI           │         │  • Departments & Societies     │
│   • QR Pass & Live Scanner  │         │  • Coordinator Provisioning    │
└──────────────┬──────────────┘         └───────────────┬────────────────┘
               │ Firebase JWT (Bearer Token)            │
               └───────────────────┬────────────────────┘
                                   ▼
                 ┌───────────────────────────────────┐
                 │  Express + TypeScript REST API    │
                 │  • Firebase Admin Verification    │
                 │  • RBAC & IDOR Ownership Guards   │
                 │  • Zod Validation & Rate Limiting │
                 └─────────┬───────────────┬─────────┘
                           ▼               ▼
              ┌───────────────────┐ ┌────────────────────┐
              │  Neon PostgreSQL  │ │   Firebase Auth    │
              │  (10 Tables / 3NF │ │   & Admin SDK      │
              │   via Prisma ORM) │ │   (Identity / JWT) │
              └───────────────────┘ └────────────────────┘
```

---

## Screenshots

### Super Admin Web Portal (Next.js)

<table>
  <tr>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/c5f7f3ce-fe70-4cd9-bffd-b6c91b6209f4" alt="Admin Portal View 1" width="100%" />
    </td>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/482651a7-12a3-4ab9-90aa-c0c41dca05c4" alt="Admin Portal View 2" width="100%" />
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/1f7baecc-a35a-4a4a-8f52-69007066ca6f" alt="Admin Portal View 3" width="100%" />
    </td>
    <td width="50%" align="center">
      <img src="https://github.com/user-attachments/assets/3b1c4f7c-4cac-4639-8b98-505f84824d11" alt="Admin Portal View 4" width="100%" />
    </td>
  </tr>
</table>

### Mobile Application (Flutter — Student & Coordinator Flows)

<table>
  <tr>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/141c03e8-9630-4069-972e-9e37e3d078fb" alt="Mobile Screen 1" width="240" />
    </td>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/4366437a-9497-4ffc-9f9a-005a8f47e87e" alt="Mobile Screen 2" width="240" />
    </td>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/764f27e8-57b4-4750-b8cd-0b4475a05d29" alt="Mobile Screen 3" width="240" />
    </td>
  </tr>
  <tr>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/64d6bd88-fafc-469b-b55d-cefcee519cb7" alt="Mobile Screen 4" width="240" />
    </td>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/ea5ab0b8-c425-4adc-b7cf-d8a4c025a6d2" alt="Mobile Screen 5" width="240" />
    </td>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/858ffe63-846e-4b9b-af5d-c1207c56ab9e" alt="Mobile Screen 6" width="240" />
    </td>
  </tr>
  <tr>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/965f9dc4-5123-4ccc-b1ed-e6c060204b19" alt="Mobile Screen 7" width="240" />
    </td>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/ac7c7db8-0503-4d48-bbc9-a2a33880c8cf" alt="Mobile Screen 8" width="240" />
    </td>
    <td width="33%" align="center">
      <img src="https://github.com/user-attachments/assets/edd991d8-2a1d-4b2a-89b3-956855f8f1af" alt="Mobile Screen 9" width="240" />
    </td>
  </tr>
</table>

---

## Key Features & Role Workflows

### 1. Student Experience (Flutter Mobile App)
- **Branded Splash & Role Gatekeeper:** Pulsing CampusPulse splash screen syncs Firebase Auth state with PostgreSQL (`POST /api/auth/sync`) and automatically routes active users to their role shell while blocking suspended accounts.
- **Academic Onboarding & Recovery:** First-time student signup captures full name, university roll number, department, and semester; includes Firebase password reset flow.
- **Explore Feed:** Real-time search, **Department Filter Chips** (`All Depts`, `My Dept`, individual department codes), **Category Pills** (`WORKSHOP`, `SEMINAR`, `COMPETITION`, `SPORTS`, `NOTICE`), and a horizontal **Pinned / Urgent Notices Carousel**.
- **Atomic RSVP, FIFO Waitlist & Digital QR Pass:** One-tap RSVP executes an atomic Prisma transaction to reserve a seat and generate a unique scannable QR ticket (`qr_flutter`). When capacity fills, students join a FIFO waitlist and are automatically promoted with an in-app notification if a confirmed attendee cancels.
- **My Hub & Bookmarks:** Dedicated tabs for upcoming/attended QR passes and saved bookmarks.
- **Societies Directory & Public Profiles:** Browse official university societies with department tags, verified badges, coordinator rosters, and society-filtered event feeds.
- **Live Updates, Event Q&A & Notifications:** Read official coordinator broadcasts, ask public event questions, and track alerts in the in-app Notification Center.

### 2. Society Coordinator Experience (Flutter Mobile App)
- **Coordinator Command Dashboard:** Live KPI cards (`Active Events`, `Total Events`, `Total RSVPs`), status filters (`ALL`, `UPCOMING`, `COMPLETED`, `CANCELLED`), and dedicated **My Events**, **Scan**, and **Profile** tabs.
- **Create & Edit Events:** Validated forms with Date/Time pickers, RSVP deadlines, optional seat limits, target department scoping, banner image URLs, and live event status management (`UPCOMING`, `ONGOING`, `COMPLETED`, `CANCELLED`).
- **On-Site QR Gate Check-In Scanner:** Built-in camera scanner (`mobile_scanner`) with flashlight toggle, haptic feedback, and manual ticket code entry. Automatically validates ticket ownership and blocks duplicate scans or unconfirmed tickets.
- **Attendee Roster, Broadcasts & Q&A Moderation:** Live Going / Checked-In / Waitlist counters, searchable attendee list (by name, roll number, or ticket code), live announcement broadcasts, and official Q&A replies.

### 3. Super Admin Governance (Next.js Web Portal)
- **Admin-Only Gate (`/login`):** Verifies Firebase credentials and enforces `role === 'ADMIN'` via backend middleware—rejects student and coordinator logins.
- **Analytics Dashboard (`/dashboard`):** System-wide KPIs covering students, active societies, events, RSVPs, and recent audit activity.
- **Academic Departments (`/departments`):** Create and manage university department codes and names.
- **Society Registry (`/societies`):** Register official campus societies, assign parent departments, and toggle active status.
- **Coordinator Provisioning (`/coordinators`):** Provision official Coordinator accounts simultaneously in **Firebase Auth (Admin SDK)** and **PostgreSQL**, linked strictly to their assigned society—eliminating unauthorized self-signup.
- **Global Event Moderation (`/events`):** Pin/unpin urgent campus-wide notices to the student carousel and moderate or remove policy-violating events.
- **Student Directory & Immutable Audit Trail (`/students`, `/audit-logs`):** Suspend/restore user accounts and review every administrative action with timestamps and JSON metadata.

---

## Tech Stack

| Layer | Technology | Key Packages / Tools |
| :--- | :--- | :--- |
| **Mobile App** | Flutter (Dart, Material 3) | `provider`, `dio`, `firebase_core`, `firebase_auth`, `mobile_scanner`, `qr_flutter`, `intl`, `flutter_launcher_icons` |
| **Admin Portal** | Next.js 16 (App Router) | React 19, TypeScript, Tailwind CSS 4, `axios`, `firebase`, `lucide-react` |
| **Backend API** | Node.js + Express 5 | TypeScript, Prisma ORM 6, `zod`, `firebase-admin`, `helmet`, `cors`, `express-rate-limit` |
| **Database** | PostgreSQL | Neon Serverless PostgreSQL (10 normalized tables in 3NF) |
| **Authentication** | Firebase Auth & Admin SDK | Email/Password Auth, JWT verification middleware, Admin provisioning |

---

## Database Schema (10 Normalized Tables)

```text
[departments] 1 ────< N [users] 1 ────< N [events]
      │                   │                 ├──< N [rsvps] >──────── N [users]
      │ 1                 │ 1               ├──< N [bookmarks] >──── N [users]
      ▼                   ▼                 ├──< N [event_updates]
[societies] 1 ──────< N [events]            └──< N [event_questions]
      │
      └────── 1:N ──────> [users] (COORDINATOR)

[users] 1 ──────────< N [notifications]
[users (ADMIN)] 1 ──< N [audit_logs]
```

| # | Table | Purpose |
| :---: | :--- | :--- |
| 1 | `departments` | Academic departments (`code`, `name`, `is_active`) |
| 2 | `societies` | Registered university societies scoped to a department or campus-wide |
| 3 | `users` | Unified accounts (`STUDENT`, `COORDINATOR`, `ADMIN`) mapped to `firebase_uid` |
| 4 | `events` | Society events/notices with category, dates, capacity, `rsvp_count`, `is_pinned`, and `status` |
| 5 | `rsvps` | Student registrations with unique `ticket_code`, `status` (`GOING`, `WAITLISTED`, `ATTENDED`, `CANCELLED`), and `checked_in_at` |
| 6 | `bookmarks` | Saved events per student (`@@unique([user_id, event_id])`) |
| 7 | `event_updates` | Coordinator live announcements linked to an event |
| 8 | `event_questions` | Public student Q&A threads with official coordinator replies |
| 9 | `notifications` | Per-user in-app notification history (`EVENT_UPDATE`, `WAITLIST_PROMOTED`, `REMINDER`, `SYSTEM`) |
| 10 | `audit_logs` | Immutable JSONB audit trail of all Super Admin actions |

---

## REST API Overview

| Method & Endpoint | Role / Access | Description |
| :--- | :--- | :--- |
| `GET /health` | Public | Server health check endpoint |
| `POST /api/auth/sync` | Firebase JWT | Syncs Firebase user with PostgreSQL, enforces `is_active`, returns role profile |
| `GET /api/auth/departments` | Public / Auth | Lists active academic departments for onboarding and filters |
| `GET /api/societies` | Authenticated | Lists active campus societies with event counts |
| `GET /api/societies/:id` | Authenticated | Fetches society public profile, coordinators, and hosted events |
| `GET /api/events` | Authenticated | Lists events ordered by pinned priority & start date with user RSVP/bookmark flags |
| `GET /api/events/:id` | Authenticated | Full event details, live updates, Q&A thread, and student's ticket pass |
| `GET /api/events/my/coordinator` | `COORDINATOR` | Lists events belonging to the coordinator's assigned society |
| `POST /api/events` | `COORDINATOR` | Publishes a new event bound strictly to `req.user.society_id` |
| `PATCH /api/events/:id` | `COORDINATOR` (Owner) | Updates event details, capacity, banner, or status |
| `DELETE /api/events/:id` | `COORDINATOR` (Owner) | Removes an owned event |
| `POST /api/events/:id/rsvp` | `STUDENT` | Atomic transaction: creates `GOING` pass or `WAITLISTED` entry |
| `DELETE /api/events/:id/rsvp` | `STUDENT` | Cancels RSVP and auto-promotes the #1 waitlisted student |
| `POST /api/events/:id/bookmark` | `STUDENT` | Toggles event bookmark |
| `GET /api/events/:id/attendees` | `COORDINATOR` (Owner) | Returns event attendee roster and check-in statuses |
| `POST /api/events/:id/check-in` | `COORDINATOR` (Owner) | Validates `ticket_code` and marks attendee `ATTENDED` |
| `POST /api/events/:id/updates` | `COORDINATOR` (Owner) | Broadcasts live event updates and creates attendee notifications |
| `POST /api/events/:id/questions` | `STUDENT` | Posts a public question on an event |
| `PATCH /api/events/:id/questions/:qid` | `COORDINATOR` (Owner) | Posts or updates the official answer to a student question |
| `GET /api/users/me/rsvps` | `STUDENT` | Fetches current student's tickets and waitlist entries |
| `GET /api/users/me/bookmarks` | `STUDENT` | Fetches current student's bookmarked events |
| `GET /api/users/me/notifications` | Authenticated | Lists user's in-app notifications (`PATCH .../read-all` to mark read) |
| `/api/admin/*` | `ADMIN` Only | Governance endpoints for departments, societies, coordinators, event pinning, student suspension, analytics, and audit logs |

---

## Security & Engineering Guardrails

- **Strict JWT & Active-Status Enforcement:** Every protected route verifies Firebase ID tokens via Firebase Admin SDK and checks PostgreSQL `is_active === true` before granting access.
- **IDOR & Ownership Protection:** Coordinators cannot forge a `society_id` in request payloads; the backend injects `req.user.society_id` from the verified session and validates ownership on edit, delete, attendee listing, broadcast, Q&A reply, and QR check-in routes.
- **Race-Condition-Safe Seat Capacity:** Concurrent RSVPs run inside Prisma interactive `$transaction` blocks to guarantee confirmed counts never exceed `max_capacity`.
- **Schema Validation & Rate Limiting:** All request payloads are validated through strict Zod schemas alongside Helmet headers and Express rate limiting.
- **Zero-Secret VCS Hygiene:** All `.env` and `.env.local` files are excluded via `.gitignore`.

---

## Repository Structure

```text
campuspulse-ecosystem/
├── backend/                  # Express + TypeScript + Prisma REST API (see backend/README.md)
│   ├── prisma/               # PostgreSQL schema, migrations & seed script
│   └── src/
│       ├── config/           # Firebase Admin & Prisma client setup
│       ├── controllers/      # Route handlers & business logic
│       ├── middleware/       # Firebase JWT auth, RBAC & error handling
│       ├── routes/           # Modular Express routers
│       ├── validators/       # Zod input validation schemas
│       └── server.ts         # Express entry point
├── admin/                    # Next.js 16 Super Admin Web Portal (see admin/README.md)
│   └── src/                  # App Router pages (7 governance modules) & API client
├── mobile/                   # Flutter Mobile App — Student & Coordinator (see mobile/README.md)
│   ├── assets/               # Branded CampusPulse app logo
│   └── lib/
│       ├── core/             # API config, Dio client & Tactile 3D theme
│       ├── models/           # User, Event, RSVP, Society models
│       ├── providers/        # Auth state & Firebase session sync
│       ├── screens/          # Auth, Splash, Student & Coordinator screens
│       └── widgets/          # Reusable Tactile 3D UI components
└── README.md
```

---

## Local Setup & Running the Ecosystem

### Prerequisites
- **Node.js** `v20+` & **npm**
- **Flutter SDK** `3.x` & Android Studio / physical Android device
- **PostgreSQL** database (e.g., [Neon](https://neon.tech))
- **Firebase Project** (Email/Password Auth enabled + Admin Service Account + `google-services.json`)

### 1. Clone the Repository
```bash
git clone [https://github.com/itsme-talha/campuspulse-ecosystem.git](https://github.com/itsme-talha/campuspulse-ecosystem.git)
cd campuspulse-ecosystem
```

### 2. Backend API (`/backend`)
Create `backend/.env`:
```env
PORT=5500
NODE_ENV=development
DATABASE_URL="postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=require"
FIREBASE_PROJECT_ID="your-firebase-project-id"
FIREBASE_CLIENT_EMAIL="firebase-adminsdk-xxxx@your-project.iam.gserviceaccount.com"
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
```

Install dependencies, sync Prisma, seed initial data, and start the server:
```bash
cd backend
npm install
npx prisma generate
npx prisma migrate deploy
npm run prisma:seed
npm run dev
```
Verify at `http://localhost:5500/health`.

### 3. Super Admin Web Portal (`/admin`)
Create `admin/.env.local`:
```env
NEXT_PUBLIC_API_URL=http://localhost:5500/api
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your_project.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id
```

Install and launch:
```bash
cd admin
npm install
npm run dev
```
Open `http://localhost:3000/login` and sign in with your seeded `ADMIN` account.

### 4. Flutter Mobile App (`/mobile`)
1. Place your Android Firebase config at `mobile/android/app/google-services.json`.
2. Configure your API base URL in `mobile/lib/core/api_config.dart`.
3. For local USB testing on a physical Android device, forward port `5500` via ADB:
   ```bash
   adb reverse tcp:5500 tcp:5500
   ```
4. Install packages and run:
   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```

---

## Production Deployment Architecture

| Component | Platform | Root Directory | Build / Start |
| :--- | :--- | :--- | :--- |
| **PostgreSQL Database** | Neon | — | Managed Serverless Postgres |
| **Backend REST API** | Render | `backend` | Build: `npm install --include=dev && npx prisma generate && npm run build` • Start: `npm start` (`node dist/src/server.js`) |
| **Super Admin Portal** | Vercel | `admin` | Framework: Next.js (`NEXT_PUBLIC_API_URL` → `https://campuspulse-ecosystem.onrender.com/api`) |
| **Android Mobile App** | GitHub Releases | `mobile` | `flutter build apk --release` |

---

## Author

**Muhammad Talha** — [@itsme-talha](https://github.com/itsme-talha)  
**CampusPulse (`MOB-10`)** • Multi-Role University Event & Noticeboard Ecosystem
