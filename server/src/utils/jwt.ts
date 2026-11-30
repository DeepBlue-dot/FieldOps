import { createHash, randomBytes } from 'node:crypto';
import { SignJWT, jwtVerify, type JWTPayload } from 'jose';
import { env } from '../config/env.js';

// ── Secrets (TextEncoder once) ────────────────────────────────────────────────
const accessSecret = new TextEncoder().encode(env.ACCESS_TOKEN_SECRET);
const contextSecret = new TextEncoder().encode(env.ATTENDANCE_CONTEXT_SECRET);

// ── Access Token Claims ───────────────────────────────────────────────────────
export interface AccessTokenPayload {
  sub: string;    // employee UUID
  org: string;    // organization UUID
  sid: string;    // attendance session context (not used yet, placeholder "")
  did: string;    // device UUID
  jti: string;
  iss: string;
  aud: string;
  iat: number;
  exp: number;
}

export async function signAccessToken(payload: Omit<AccessTokenPayload, 'jti' | 'iss' | 'aud' | 'iat' | 'exp'>): Promise<string> {
  return new SignJWT({ sub: payload.sub, org: payload.org, sid: payload.sid, did: payload.did })
    .setProtectedHeader({ alg: 'HS256' })
    .setJti(randomBytes(16).toString('hex'))
    .setIssuedAt()
    .setIssuer(env.API_ISSUER)
    .setAudience(env.API_AUDIENCE)
    .setExpirationTime(`${env.ACCESS_TOKEN_TTL_SECONDS}s`)
    .sign(accessSecret);
}

export async function verifyAccessToken(token: string): Promise<AccessTokenPayload> {
  const { payload } = await jwtVerify(token, accessSecret, {
    issuer: env.API_ISSUER,
    audience: env.API_AUDIENCE,
  });
  return payload as unknown as AccessTokenPayload;
}

// ── Context Token Claims ──────────────────────────────────────────────────────
export interface ContextTokenPayload {
  sub: string;
  org: string;
  branch: string;
  policyVersionId: string;
  policyHash: string;
  scheduleVersionId: string;
  iss?: string;
  aud?: string;
  jti?: string;
  iat?: number;
  exp?: number;
}

export async function signContextToken(claims: Pick<ContextTokenPayload, 'sub' | 'org' | 'branch' | 'policyVersionId' | 'policyHash' | 'scheduleVersionId'>): Promise<{ token: string; jti: string; expiresAt: Date }> {
  const jti = randomBytes(16).toString('hex');
  const ttlMs = env.ATTENDANCE_CONTEXT_TTL_HOURS * 60 * 60 * 1000;
  const expiresAt = new Date(Date.now() + ttlMs);

  const token = await new SignJWT({
    org: claims.org,
    branch: claims.branch,
    policyVersionId: claims.policyVersionId,
    policyHash: claims.policyHash,
    scheduleVersionId: claims.scheduleVersionId,
  })
    .setProtectedHeader({ alg: 'HS256' })
    .setSubject(claims.sub)
    .setJti(jti)
    .setIssuedAt()
    .setIssuer(env.API_ISSUER)
    .setAudience('fieldops-offline-attendance')
    .setExpirationTime(`${env.ATTENDANCE_CONTEXT_TTL_HOURS}h`)
    .sign(contextSecret);

  return { token, jti, expiresAt };
}

export async function verifyContextToken(token: string, occurredAt: Date): Promise<ContextTokenPayload> {
  const { payload } = await jwtVerify(token, contextSecret, {
    issuer: env.API_ISSUER,
    audience: 'fieldops-offline-attendance',
    // We use clockTolerance for the initial structural verification
    clockTolerance: 0,
  });

  // Validate that occurredAt falls within the token's validity window
  const iat = payload.iat! * 1000;
  const exp = payload.exp! * 1000;
  const ts = occurredAt.getTime();

  if (ts < iat || ts > exp) {
    const err = new Error('Context token not valid for event timestamp');
    (err as NodeJS.ErrnoException).code = 'CONTEXT_TOKEN_INVALID_FOR_EVENT';
    throw err;
  }

  return payload as unknown as ContextTokenPayload;
}

// ── Opaque Refresh Token ──────────────────────────────────────────────────────
export function generateRefreshToken(): string {
  return randomBytes(32).toString('hex');
}

export function hashToken(token: string): string {
  return createHash('sha256').update(token).digest('hex');
}
