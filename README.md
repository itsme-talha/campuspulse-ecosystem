# CampusPulse — University Noticeboard & Event Management Ecosystem

**Developer:** Muhammad Talha  
**Internship ID:** `ZYNVEX-CERT-2261`  
**Tech Stack:** Node.js, Express.js, TypeScript, PostgreSQL (Neon), Prisma ORM, Firebase Auth & FCM, Next.js 16 (Admin Portal), Flutter (Mobile App)

---

## Overview

**CampusPulse** is an enterprise-grade, multi-role university event management and official noticeboard platform engineered to replace fragmented WhatsApp groups and physical noticeboards. It connects **Students**, **Society Coordinators**, and **Super Admins** through a shared REST API, real-time push notifications, atomic RSVP seat locking with FIFO waitlists, and QR-based on-site event attendance.

---

## Monorepo Project Structure

```text
campuspulse-ecosystem/
├── backend/                  # Node.js + Express + TypeScript REST API
│   ├── prisma/
│   │   ├── migrations/       # PostgreSQL schema migrations
│   │   ├── schema.prisma     # Normalized 10-table relational database schema
│   │   └── seed.ts           # Initial departments & Super Admin seeding script
│   └── src/
│       ├── config/           # Prisma client & Firebase Admin SDK initialization
│       ├── validators/       # Zod request validation schemas
│       ├── services/         # Core business logic (Atomic RSVP, FIFO Waitlist, Provisioning)
│       ├── controllers/      # HTTP request/response handlers
│       ├── middleware/       # Firebase JWT verification & RBAC guards
│       ├── routes/           # Modular REST API route definitions
│       ├── utils/            # Immutable audit logger & FCM notification dispatcher
│       └── server.ts         # Express server entry point
│
├── admin/                    # Next.js 16 Super Admin Governance Web Portal
│   └── src/
│       ├── app/              # App Router pages (Login, Dashboard, Departments, Societies, Coordinators, Events, Students, Audit Logs)
│       ├── components/       # Tactile 3D AdminShell & UI components
│       ├── context/          # Firebase Auth & Super Admin role verification context
│       └── lib/              # Axios Bearer token interceptor & Firebase client config
│
├── mobile/                   # Flutter Mobile App (Student & Society Coordinator Roles - Module 2)
└── README.md
```

---

## Module 1 Progress — Architecture, Database & Governance Portal (Completed)

### 1. Normalized 10-Table PostgreSQL Schema (Neon + Prisma ORM)
Designed, migrated, and seeded a full relational database schema supporting strict referential integrity and role-based workflows:
1. **`departments`** — University academic faculties (`CS`, `SE`, `EE`, `BBA`, `MATH`, etc.) with active/archive status.
2. **`societies`** — Official student societies linked to parent departments.
3. **`users`** — Unified identity table storing `firebaseUid`, `role` (`STUDENT`, `COORDINATOR`, `ADMIN`), roll number, semester, FCM token, and suspension state (`isActive`).
4. **`events`** — Society-hosted workshops, seminars, hackathons, and urgent pinned notices with capacity limits and live RSVP counters.
5. **`rsvps`** — Atomic registration records (`GOING`, `WAITLISTED`, `ATTENDED`, `CANCELLED`), FIFO waitlist positions, unique QR ticket codes (`CP-XXXXXXXX`), and check-in timestamps.
6. **`bookmarks`** — Student saved events for quick access.
7. **`event_updates`** — Real-time coordinator announcements broadcast to registered attendees.
8. **`event_questions`** — Structured pre-event student Q&A threads with official coordinator answers.
9. **`notifications`** — Persistent in-app notification history paired with Firebase Cloud Messaging (FCM).
10. **`audit_logs`** — Immutable security trail logging every Super Admin governance action with actor ID, metadata, and IP address.

### 2. Layered Backend REST API & Security
* **Clean Layered Architecture:** Separated into `routes` -> `validators` (Zod) -> `controllers` -> `services` -> `Prisma ORM`.
* **Authentication & RBAC:** Firebase Admin SDK JWT verification (`verifyFirebaseToken`, `requireAuth`, `requireRole`) with automatic account sync (`/api/auth/sync`) and IDOR ownership checks.
* **Atomic Concurrency Control:** Implemented Prisma `$transaction` blocks for seat registration, preventing overbooking and automatically promoting the #1 waitlisted student when a confirmed attendee cancels.

### 3. Next.js Super Admin Web Portal
* Built a Tactile 3D Material UI governance console (`#B8D8D8`, `#7A9E9F`, `#4F6367`) with client-side form validation.
* Implemented live executive analytics, department management, society registration, one-click Firebase + PostgreSQL coordinator provisioning, event pinning/moderation, student suspension controls, and an audit trail viewer.

---

## Super Admin Portal Preview

<img width="2548" height="1183" alt="Admin Console Preview 1" src="https://github.com/user-attachments/assets/a029eb86-0118-407c-aec5-44809690c1a8" />

<img width="2539" height="1176" alt="Admin Console Preview 2" src="https://github.com/user-attachments/assets/84542ed4-39aa-4480-a990-18d15c4e6845" />

<img width="2517" height="1168" alt="Admin Console Preview 3" src="https://github.com/user-attachments/assets/5d1e1a64-6852-4b21-9c58-c245b04d7fa2" />

<img width="2507" height="1173" alt="Admin Console Preview 4" src="https://github.com/user-attachments/assets/b64b688a-dde5-4119-968a-0e9ffed3c4bf" />

---

## Local Setup & Running Instructions

### Prerequisites
* Node.js (v20+)
* PostgreSQL database URL (Neon)
* Firebase project with Email/Password Authentication enabled

### 1. Backend API Setup
```bash
cd backend
npm install
# Configure .env with DATABASE_URL, PORT, and Firebase Admin credentials
npx prisma migrate dev
npx prisma db seed
npm run dev
```
The API server runs at `http://localhost:5000` (Health check: `GET /health`).

### 2. Super Admin Web Portal Setup
```bash
cd admin
npm install
# Configure .env.local with NEXT_PUBLIC_API_URL and Firebase Web SDK keys
npm run dev
```
The Admin Console runs at `http://localhost:3000`.

---

## Upcoming Roadmap (Module 2)
* **Flutter Mobile App (`mobile/`):** Dual-role mobile application for Students (Campus Feed, Filters, Atomic RSVP, Digital QR Ticket Pass, Bookmarks, Q&A) and Society Coordinators (Event Creation, Live Broadcasts, On-Site Camera QR Check-In Scanner).
