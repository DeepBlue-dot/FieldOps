# Database Schema

FieldOps stores authoritative server state in **PostgreSQL 17** via **Prisma 7** (`server/prisma/schema.prisma`) and offline mobile state in **Drift / SQLite** (`mobile/lib/core/database/app_database.dart`, `schemaVersion = 4`).

## PostgreSQL Tables (`server/prisma/schema.prisma`)

| Table | Purpose |
| --- | --- |
| `organizations` | Multi-tenant organizations (`code`, `name`, `timezone`, `status`) |
| `branches` | Physical work locations owned by an organization |
| `branch_policy_versions` | Versioned geofence coordinates, `geofence_radius_m`, `max_gps_accuracy_m`, `require_selfie`, and effective window |
| `work_schedules` / `work_schedule_versions` / `work_schedule_days` | Versioned shift schedules and grace windows |
| `employees` | Employee identities scoped uniquely by `(organization_id, employee_number)` with Argon2 password hashes |
| `employee_devices` | Registered installations (`[employee_id, installation_id]`) tracking monotonic `last_sequence` |
| `refresh_sessions` | Refresh token hashes with family rotation and revocation metadata |
| `attendance_sessions` | Daily attendance summary per `(employee_id, work_date)` locked to `device_id` |
| `attendance_events` | Immutable event log (`client_event_id`, `device_sequence`, coordinates, location integrity metadata, `outcome`, `reason_code`) |
| `attendance_evidence` | Private selfie evidence metadata (`event_id`, `client_event_id`, `storage_key`, `mime_type`, `size_bytes`, `sha256`, `captured_at`) |

## Mobile Drift Tables (`schemaVersion = 4`)

- `cached_employees`: Cached employee profile snapshot.
- `cached_branch_policies`: Versioned policy cache including `organization_id` and `require_selfie`.
- `cached_schedule_versions`: Shift schedule cache.
- `cached_attendance_contexts`: Account-scoped context references (`jti`, `server_time_offset_ms`, `expires_at`); JWT strings themselves reside in `FlutterSecureStorage`.
- `device_metadata`: Account-scoped atomic sequence keys (`next_device_sequence_<organizationId>_<employeeId>`).
- `attendance_events`: Offline queue (`PENDING`, `AWAITING_EVIDENCE`, `WAITING_FOR_PREVIOUS`, `RETRY_EXHAUSTED`, `SYNCED`, `REJECTED`), retry backoff metadata, and location evidence fields.
- `attendance_evidence`: Pending/uploaded encrypted local selfie metadata scoped to `(organization_id, employee_id, client_event_id)`.
