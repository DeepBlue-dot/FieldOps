# Attendance Selfie Evidence Retention & Deletion Controls

**Current Status:** No pre-existing retention or automated purge policy exists in the FieldOps backend (`server/`) or schema (`server/prisma/schema.prisma`). No retention window has been invented.

## Required Production Controls Before General Deployment

Before enabling `requireSelfie = true` on production branches, organization administrators and infrastructure owners must define and enforce:

1. **Configurable Retention Window (Policy-Driven):**
   - Add an organization/jurisdiction-configurable TTL (for example `evidenceRetentionDays` on `Organization` or `BranchPolicyVersion`) aligned with local labor and data-protection law.
2. **Scheduled Automated Purge Job:**
   - Run a periodic background cleanup worker that deletes expired `AttendanceEvidence` rows and their corresponding private storage objects (`EvidenceStorageProvider.delete(storageKey)`), logging deletion timestamps without logging image payloads.
3. **Audit-Safe Metadata Decoupling:**
   - Retain `AttendanceEvent` compliance outcome metadata (`outcome`, `reasonCode`, `occurredAt`) after evidence image expiry when statutory payroll audit retention differs from biometric/photo retention.
4. **Right-to-Erasure & Offboarding Deletion Hook:**
   - Provide an authenticated administrative deletion workflow when an employee is deprovisioned or submits a lawful erasure request, cascading deletion to both `attendance_evidence` rows and underlying private files.
5. **Durable Private Object Storage:**
   - Replace `LocalPrivateEvidenceStorage` (`private_uploads/evidence`) with encrypted private object storage (e.g., S3/GCS with bucket-level encryption, private IAM-only access, and lifecycle expiration rules) before scaling across multiple API instances or ephemeral containers.
