# FieldOps Architecture

## System Overview

FieldOps is an offline-first mobile employee attendance platform split into a Flutter Android client and an Express 5 REST backend backed by Prisma 7 and PostgreSQL 17.

```mermaid
flowchart LR
  Mobile["Flutter Mobile App\n(BLoC + Drift SQLite + SecureStorage\nGeolocator + LocalAuth + Camera)"]
  API["Express 5 API (Node 22 / TypeScript)\n(Zod + Argon2 + JOSE JWT + Prisma 7)"]
  DB[("PostgreSQL 17\n(organizations, branches, policies,\nwork_schedules, employees, devices,\nrefresh_sessions, attendance_sessions,\nattendance_events, attendance_evidence)")]
  PrivStore[("Private Evidence Storage\n(local disk dev provider)")]

  Mobile <-->|"REST / JSON + Raw Image Binary\n(JWT Access + Context Tokens)"| API
  API <--> DB
  API <--> PrivStore
```

## Key Architectural Guarantees

1. **Offline-First Persistence & Account Isolation**:
   - Mobile persists attendance events in Drift/SQLite (`schemaVersion = 4`) scoped by `(organizationId, employeeId)` with transactional per-account monotonic `deviceSequence` counters.
   - Logging out revokes/clears active session credentials and cached employee profile JSON while preserving unsynchronized offline events, pending selfie evidence, and account-scoped encryption keys.
2. **Modular Feature & Core Layers (Mobile)**:
   - `core/`: configuration, connectivity (`connectivity_plus`), Dio client + single-flight token refresh `AuthInterceptor` + session cancellation, GoRouter, Drift database, `FlutterSecureStorage`, location integrity (`LocationService`, `GeofenceCalculator`, `LocationIntegrityValidator`), `BiometricAuthenticator` (`local_auth`), `CameraProvider` (`camera`), `EvidenceStorageService` (EXIF stripping + AES-256-GCM encryption), `RetryPolicy`, and `SyncCoordinator`.
   - `features/`: `auth`, `attendance`, `dashboard`, and `profile` following domain/data/presentation separation with BLoC/Cubit and UseCases.
3. **Server-Authoritative Validation (Backend)**:
   - Express 5 backend (`auth`, `employees`, `branches`, `attendance`) re-validates coordinates, numeric accuracy, signed `contextToken` policy/schedule snapshots, state-machine transitions, and Haversine geofence verdicts (`ACCEPTED`, `LOCATION_UNCERTAIN`, `REJECTED`), never treating client verification flags as trusted proof.
   - Selfie evidence is stored outside static directories behind authenticated owner-scoped endpoints (`/api/v1/attendance/events/:clientEventId/evidence`).
