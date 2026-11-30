# FieldOps

Offline-first employee attendance and workforce management monorepo built with **Flutter**, **Express 5 (TypeScript)**, **Prisma 7**, and **PostgreSQL 17**.

---

## 1. Project Overview

FieldOps enables field and branch employees to record verified attendance events (`CLOCK_IN`, `BREAK_START`, `BREAK_END`, `CLOCK_OUT`) reliably across intermittent or offline mobile connectivity, while enforcing server-authoritative validation, account isolation, and security controls.

## Mobile App Screenshots

| Login | Home Dashboard | Attendance | Profile |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/login.jpg" alt="FieldOps Login" width="200" /> | <img src="docs/images/home-dashboard.jpg" alt="FieldOps Home Dashboard" width="200" /> | <img src="docs/images/attendance.jpg" alt="FieldOps Attendance" width="200" /> | <img src="docs/images/profile.jpg" alt="FieldOps Profile" width="200" /> |

## Prebuilt Android APK

A compiled universal release APK is included in the repository for direct installation on Android devices:

- **Download**: [releases/fieldops-android.apk](releases/fieldops-android.apk) (`64.1 MB`)
- **SHA-256**: `589D55D5D9ECBEAFE266492B750D82DD695A93EA06D4968B67379408571495D6`
- **Install via ADB (USB)**:
  ```bash
  adb install -r releases/fieldops-android.apk
  adb reverse tcp:3000 tcp:3000
  ```
  *(When testing against a local backend on your PC via USB, `adb reverse tcp:3000 tcp:3000` forwards `http://localhost:3000/api/v1` from the phone to the backend.)*

## 2. Problem Being Solved

Field teams often work in areas with unstable cellular coverage or share company handsets across shifts. Naive attendance apps fail when offline, lose shift order on retries, risk cross-account data leakage when switching employees on one device, or blindly trust client-reported GPS coordinates. FieldOps addresses these with:

- Offline-first local Drift persistence paired with monotonic per-account device sequences.
- Multi-factor location integrity checks (`GeofenceCalculator` + mock-location signal reporting + staleness + movement plausibility) re-verified authoritatively by the backend.
- Hardware/OS device presence checks (`local_auth`) and policy-gated encrypted selfie evidence capture (`camera` + AES-256-GCM local storage).

## 3. Verified Core Capabilities

- **Authentication & Device Sessions**: Organization-scoped employee login, JWT access tokens, rotating refresh tokens with reuse detection, single-flight Dio `AuthInterceptor` refresh with request cancellation on logout.
- **Offline Attendance & Geofencing**: Local-first attendance event recording with three-state Haversine geofencing (`ACCEPT`, `UNCERTAIN`, `REJECT`) and signed offline `contextToken` snapshots.
- **Location Integrity & Mock-Location Detection**: Android `Position.isMocked` signal reporting (`MockLocationStatus`), coordinate validity checks, timestamp freshness, accuracy limits, and accuracy-aware movement checks. Mock-location detection flags attempts (`MOCK_LOCATION_SUSPECTED` / `LOCATION_UNCERTAIN`) rather than auto-approving or silently discarding evidence.
- **Biometric / Device-Credential Verification**: Hardened `LocalAuthBiometricAuthenticator` handling unavailable hardware, unenrolled biometrics, user cancellation, temporary/permanent lockouts, and platform errors with no silent bypass. *(Note: `local_auth` confirms local device presence/unlock and does not identify a specific employee.)*
- **Policy-Gated Selfie Evidence**: Optional branch-policy selfie verification (`requireSelfie`) using Flutter's `camera` plugin (front camera only, audio disabled), EXIF/GPS metadata stripping, JPEG resize/compression, AES-256-GCM encrypted private local storage scoped by `(organizationId, employeeId)`, and authenticated server-side private upload.
- **Multi-User Isolation & Reliable Sync**: `(organizationId, employeeId)` scoped sequences, context tokens, sync epochs, exponential backoff with jitter (`RetryPolicy`), persistent retry metadata across restarts, and `AWAITING_EVIDENCE` tracking until selfie upload succeeds.

## 4. Architecture Overview

```mermaid
flowchart TB
  subgraph Mobile["Flutter Mobile (mobile/)"]
    UI["Pages & BLoCs\n(AuthCubit, AttendanceBloc, SelfieCapturePage)"]
    UC["Domain UseCases & State Machine\n(ClockIn/Out, BreakStart/End)"]
    Core["Core Services\n(LocationIntegrity, BiometricAuth, CameraProvider,\nEvidenceStorage AES-GCM, SyncCoordinator)"]
    Drift[("Drift / SQLite v4\n+ FlutterSecureStorage")]
  end

  subgraph Backend["Express 5 API (server/)"]
    Auth["Auth Module\n(Argon2 + JWT + Refresh Rotation)"]
    Sync["Attendance Sync & Context\n(Haversine Geofence + Sequence Check)"]
    Evd["Private Evidence API\n(MIME + Magic-Byte + Ownership Check)"]
    PG[("PostgreSQL 17 + Prisma 7")]
    PrivDisk[("Private Uploads Directory\n(Dev Local Provider)")]
  end

  UI --> UC --> Core --> Drift
  Core <-->|"HTTPS / JSON + Binary Image"| Auth & Sync & Evd
  Auth & Sync & Evd <--> PG
  Evd <--> PrivDisk
```

See [docs/architecture.md](docs/architecture.md) and [docs/synchronization-flow.md](docs/synchronization-flow.md) for sequence and data-flow diagrams.

## 5. Technology Stack

- **Mobile**: Flutter (Dart SDK `>=3.4.0 <4.0.0`), `flutter_bloc`, `equatable`, `get_it`, `go_router`, `dio`, `drift` / `drift_flutter` / `sqlite3_flutter_libs`, `flutter_secure_storage`, `geolocator`, `local_auth`, `camera`, `image`, `encrypt`, `crypto`, `connectivity_plus`, `mocktail`.
- **Backend**: Node.js 22, Express 5, TypeScript, Prisma 7 (`@prisma/adapter-pg`), PostgreSQL 17, `zod`, `argon2`, `jose`, `helmet`, `express-rate-limit`, `pino`, `vitest`, `supertest`.
- **Tooling**: Docker Compose, ESLint, Vitest, Flutter Test.

## 6. Repository Structure

```text
.
├── .env.example                 # Sanitized environment variable template
├── .editorconfig                # Cross-editor formatting defaults
├── .gitignore                   # Secret, build, DB, and private-upload exclusions
├── compose.yaml                 # PostgreSQL 17 + Express API containers
├── docs/                        # Architecture, API, schema, and sync documentation
├── mobile/                      # Flutter application
│   ├── android/                 # Android configuration (CAMERA, location, biometrics)
│   ├── docs/                    # Future iOS permission checklist
│   ├── lib/
│   │   ├── core/                # Config, camera, connectivity, DB, DI, location, network, security, storage, sync
│   │   ├── features/            # auth, attendance, dashboard, profile
│   │   └── shared/              # Theme and reusable UI widgets
│   ├── test/                    # Unit, database migration, BLoC, and widget tests
│   └── integration_test/        # End-to-end Flutter test harness
└── server/                      # Express 5 + Prisma backend
    ├── docs/                    # Evidence retention policy documentation
    ├── prisma/                  # Prisma schema and demo seed script
    ├── src/                     # Config, middleware, modules (auth, branches, employees, attendance), utils
    └── tests/                   # Vitest unit & Supertest API tests
```

## 7. Flutter Setup

```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

- **Android Emulator** connects to `http://10.0.2.2:3000/api/v1` by default (`AppConfig.devBaseUrl`).
- **Physical Android Device (USB)** via ADB port forwarding:
  ```bash
  adb reverse tcp:3000 tcp:3000
  flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
  ```
- **Target Platform Note**: Android implementation is present (`mobile/android/`). An `ios/` project directory is **not** present; see [mobile/docs/IOS_NATIVE_CONFIGURATION.md](mobile/docs/IOS_NATIVE_CONFIGURATION.md) for future iOS permission keys.

## 8. Backend Setup

```bash
cd server
npm install
npx prisma generate
npm run dev
```

For production TypeScript compilation:

```bash
cd server
npm run build
npm start
```

## 9. PostgreSQL and Docker Compose Setup

```bash
cp .env.example .env
# Edit .env with strong random local secrets before starting
docker compose up -d --build
```

Services started by `compose.yaml`:
- `db` (`postgres:17-alpine`) on port `5432` with healthcheck
- `api` (Express 5 + `tsx watch`) on port `3000`

Verify health endpoints:
- `GET http://localhost:3000/health/live`
- `GET http://localhost:3000/health/ready`

## 10. Environment Configuration

Copy `.env.example` to `.env` (never commit `.env` files). Key variables validated in `server/src/config/env.ts`:

- `NODE_ENV`, `PORT`, `LOG_LEVEL`, `CORS_ORIGINS`
- `DATABASE_URL` (plus `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` for Compose)
- `ACCESS_TOKEN_SECRET`, `ATTENDANCE_CONTEXT_SECRET` (distinct strings, `>= 32` chars)
- `ACCESS_TOKEN_TTL_SECONDS`, `REFRESH_TOKEN_TTL_DAYS`, `ATTENDANCE_CONTEXT_TTL_HOURS`
- `API_ISSUER`, `API_AUDIENCE`
- `EVIDENCE_STORAGE_DIR` (optional; defaults to `server/private_uploads/evidence`)

## 11. Database Migration Instructions

From `server/` (with PostgreSQL running and `DATABASE_URL` configured):

```bash
npx prisma validate
npx prisma generate
npx prisma migrate dev --name init
npx prisma db seed
```

When running inside Docker Compose:

```bash
docker compose exec api npx prisma migrate dev --name init
docker compose exec api npx prisma db seed
```

Demo seed credentials (`server/prisma/seed.ts`):
- Organization Code: `fieldops-demo`
- Employee Number: `EMP-001` (Abebe Bikila, Bole Branch) — see `server/prisma/seed.ts` for other seeded demo users and password.

## 12. Running Automated Tests

**Mobile (`mobile/`)**:
```bash
flutter analyze --no-fatal-infos
flutter test
flutter test --coverage
```

**Backend (`server/`)**:
```bash
npx prisma validate
npm run build
npm test
npm run lint
```

*Note: Backend `vitest` suites mock Prisma clients for isolated unit and Supertest route testing without requiring a live PostgreSQL instance.*

## 13. API & Technical Documentation

- [Architecture Overview](docs/architecture.md)
- [API Specification](docs/api-specification.md)
- [Database Schema](docs/database-schema.md)
- [Offline Synchronization Flow](docs/synchronization-flow.md)
- [Evidence Retention Controls](server/docs/EVIDENCE_RETENTION.md)
- [Future iOS Permission Requirements](mobile/docs/IOS_NATIVE_CONFIGURATION.md)

## 14. Offline Synchronization Explanation

1. Attendance events are written first to local Drift/SQLite with a client UUIDv4 (`clientEventId`), monotonic account-scoped `deviceSequence`, signed offline `contextToken`, and optional encrypted selfie record (`PENDING`).
2. `SyncCoordinator` runs single-flight foreground, connectivity-restore, app-resume, and exponential-backoff timer syncs in batches of up to 50 events ordered by `deviceSequence`.
3. Events without required selfie evidence become `SYNCED` immediately upon `ACCEPTED`, `LOCATION_UNCERTAIN`, or `DUPLICATE` responses.
4. Events with `requiresEvidence = true` move to `AWAITING_EVIDENCE` until `POST /api/v1/attendance/events/:clientEventId/evidence` confirms receipt, at which point local encrypted image files are deleted and the event becomes `SYNCED`.

## 15. Security Considerations

- **Multi-User Isolation**: Tokens, context JWTs, AES-GCM encryption keys, device sequences, and Drift queries are isolated per `(organizationId, employeeId)` alongside `SyncCoordinator` session epochs and logout cancellation tokens.
- **Selfie Privacy**: Selfies are never saved to public galleries; EXIF/GPS metadata is stripped on re-encode; payloads are encrypted on device with AES-256-GCM bound to `(organizationId, employeeId)` AAD; backend validates magic bytes + MIME + ownership and serves bytes outside static routes with `Cache-Control: no-store`.
- **Non-Goals / Safeguards**: No biometric/facial recognition or liveness detection is performed; client mock-location flags do not represent conclusive fraud proof; server recomputes geofence decisions independently.

## 16. Current Implementation Status

- **Implemented & Unit/Widget Tested**: Auth flow, token refresh/rotation, offline Drift v4 persistence, multi-user isolation, location integrity + mock detection checks, hardened biometric handling, front-camera UI + lifecycle tests, AES-256-GCM evidence storage, backend evidence upload/retrieval API, and ordered evidence sync.
- **Not Yet Configured / Deferred**: No iOS Runner project (`mobile/ios/` absent); backend local filesystem evidence storage (`LocalPrivateEvidenceStorage`) requires replacing with durable private object storage and scheduled retention purge jobs before production deployment; physical Android device QA (camera, GPS mock signal, fingerprint) must be verified separately on target hardware.

## 17. Future Roadmap

- Durable encrypted cloud object storage (`EvidenceStorageProvider` implementation for S3/GCS) and automated retention/erasure jobs (`server/docs/EVIDENCE_RETENTION.md`).
- Database-backed backend integration test suite against live PostgreSQL 17.
- iOS Runner configuration (`mobile/docs/IOS_NATIVE_CONFIGURATION.md`) and CI/CD pipelines.

---

## License

No `LICENSE` file is currently included in this repository. Repository owners should choose and add an explicit license prior to public or third-party distribution.
