# Offline Synchronization Flow

## Local vs Server State Separation

- **Mobile (`AttendanceEventTable.localStatus`)**:
  - `PENDING`: Queued locally, awaiting network transmission.
  - `AWAITING_EVIDENCE`: Event accepted/persisted by `/attendance/sync`, awaiting confirmed upload of required encrypted selfie evidence.
  - `WAITING_FOR_PREVIOUS`: Server rejected temporarily out-of-order sequence (`WAITING_FOR_PREVIOUS_EVENT`).
  - `RETRY_EXHAUSTED`: Retry cap exceeded; awaits manual retry trigger.
  - `SYNCED`: Fully confirmed by server (and selfie evidence uploaded + local file cleaned up when `requiresEvidence = true`).
  - `REJECTED`: Permanently rejected (for example outside branch geofence or invalid context).
- **Backend (`AttendanceOutcome`)**:
  - `ACCEPTED`: Passed server validation, state-machine transition, and geofence (`d + accuracy <= radius`). Consumes `EmployeeDevice.lastSequence`.
  - `LOCATION_UNCERTAIN`: Persisted for supervisor review when GPS accuracy circle overlaps boundary or Android mock-location flag was detected (`MOCK_LOCATION_SUSPECTED`). Atomically consumes `EmployeeDevice.lastSequence`.
  - `REJECTED`: Rejected without advancing `lastSequence`.

## Sync Protocol

```mermaid
sequenceDiagram
  participant App as Mobile App (Drift + SyncCoordinator)
  participant API as Express API (/api/v1/attendance)
  participant DB as PostgreSQL (Prisma)

  App->>App: 1. Persist event (+ encrypted selfie if required) atomically
  App->>API: 2. POST /attendance/sync (batch <= 50, ordered by deviceSequence)
  API->>DB: 3. Atomic transaction: verify sequence + contextToken + geofence
  DB-->>API: 4. Outcome (ACCEPTED / LOCATION_UNCERTAIN / DUPLICATE / REJECTED)
  API-->>App: 5. Per-event results

  alt requiresEvidence == false
    App->>App: Mark SYNCED
  else requiresEvidence == true
    App->>App: Mark AWAITING_EVIDENCE (never SYNCED yet)
    App->>API: 6. POST /attendance/events/:clientEventId/evidence (decrypted JPEG)
    API->>DB: 7. Verify ownership + magic bytes + idempotency
    API-->>App: 8. Upload confirmed (201/200)
    App->>App: 9. Delete local encrypted selfie & mark SYNCED
  end
```

Events requiring selfie evidence preserve their encrypted local image across app restarts, logout, and failed network retries, deleting the local file only after server confirmation.
