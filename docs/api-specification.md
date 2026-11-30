# API Specification

Base URL (local development / Docker): `http://localhost:3000/api/v1`

## Health Endpoints

| Method & Path | Auth | Purpose |
| --- | --- | --- |
| `GET /health/live` | None | Liveness probe returning `{ "status": "ok" }` |
| `GET /health/ready` | None | Database readiness probe executing `SELECT 1` via Prisma |

## Versioned API Endpoints (`/api/v1`)

| Group | Method & Path | Auth | Purpose |
| --- | --- | --- | --- |
| Auth | `POST /api/v1/auth/login` | None | Authenticate employee within organization, register/update device, issue access + refresh tokens |
| Auth | `POST /api/v1/auth/refresh` | None | Rotate refresh token family with reuse detection |
| Auth | `POST /api/v1/auth/logout` | Bearer | Revoke refresh session for current employee/device |
| Employees | `GET /api/v1/employees/me` | Bearer | Retrieve authenticated employee profile, organization, branch, and schedule |
| Branches | `GET /api/v1/branches/my` | Bearer | Retrieve assigned branch details and active branch policy coordinates/radii |
| Attendance | `GET /api/v1/attendance/context` | Bearer | Issue signed `contextToken`, active `policy` (including `requireSelfie`), `schedule`, and `serverTime` |
| Attendance | `GET /api/v1/attendance/today` | Bearer | Retrieve today's session summary and accepted/uncertain events |
| Attendance | `GET /api/v1/attendance/history` | Bearer | Cursor-paginated historical attendance sessions |
| Attendance | `POST /api/v1/attendance/sync` | Bearer | Batch-sync up to 50 ordered attendance events with idempotent `(deviceId, clientEventId)` handling |
| Attendance | `POST /api/v1/attendance/events/:clientEventId/evidence` | Bearer | Upload JPEG/PNG selfie evidence for an owned attendance event (magic-byte + MIME + 2 MB limit, idempotent duplicates) |
| Attendance | `GET /api/v1/attendance/events/:clientEventId/evidence` | Bearer | Retrieve owner-scoped private selfie evidence (`Cache-Control: no-store`) |
