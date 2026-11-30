import { randomUUID } from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';

export interface EvidenceStorageProvider {
  save(params: {
    organizationId: string;
    employeeId: string;
    extension: string;
    data: Buffer;
  }): Promise<string>;
  read(storageKey: string): Promise<Buffer>;
  delete(storageKey: string): Promise<void>;
}

function sanitizeSegment(segment: string): string {
  const clean = segment.replace(/[^a-zA-Z0-9_-]/g, '_');
  return clean.length > 0 ? clean : 'unknown';
}

/**
 * Private filesystem evidence storage located outside any public static roots.
 * Generates random server-side UUID filenames and prevents directory traversal.
 *
 * NOTE: Local disk storage is intended for development/single-host deployment;
 * production multi-instance deployments should swap this provider for durable
 * encrypted object storage (e.g. S3/GCS with private bucket ACLs).
 */
export class LocalPrivateEvidenceStorage implements EvidenceStorageProvider {
  private readonly rootDir: string;

  constructor(rootDir?: string) {
    this.rootDir = path.resolve(
      rootDir ?? process.env.EVIDENCE_STORAGE_DIR ?? path.join(process.cwd(), 'private_uploads', 'evidence'),
    );
  }

  private resolveSafePath(storageKey: string): string {
    const resolved = path.resolve(this.rootDir, storageKey);
    const rootWithSep = this.rootDir.endsWith(path.sep) ? this.rootDir : `${this.rootDir}${path.sep}`;
    if (!resolved.startsWith(rootWithSep)) {
      throw new Error('Invalid evidence storage key path');
    }
    return resolved;
  }

  async save(params: {
    organizationId: string;
    employeeId: string;
    extension: string;
    data: Buffer;
  }): Promise<string> {
    const orgSeg = sanitizeSegment(params.organizationId);
    const empSeg = sanitizeSegment(params.employeeId);
    const safeExt = params.extension.replace(/[^a-z0-9]/gi, '').toLowerCase() || 'bin';
    const fileName = `${randomUUID()}.${safeExt}`;
    const storageKey = path.posix.join(orgSeg, empSeg, fileName);

    const targetPath = this.resolveSafePath(storageKey);
    await fs.mkdir(path.dirname(targetPath), { recursive: true });
    await fs.writeFile(targetPath, params.data);
    return storageKey;
  }

  async read(storageKey: string): Promise<Buffer> {
    const targetPath = this.resolveSafePath(storageKey);
    return fs.readFile(targetPath);
  }

  async delete(storageKey: string): Promise<void> {
    const targetPath = this.resolveSafePath(storageKey);
    await fs.rm(targetPath, { force: true });
  }
}

export const defaultEvidenceStorage = new LocalPrivateEvidenceStorage();
