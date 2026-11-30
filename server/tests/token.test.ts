import { describe, it, expect } from 'vitest';
import { hashToken } from '../src/utils/jwt.js';

describe('hashToken', () => {
  it('produces a 64-char hex SHA-256 hash', () => {
    const hash = hashToken('some-raw-token');
    expect(hash).toHaveLength(64);
    expect(hash).toMatch(/^[a-f0-9]+$/);
  });

  it('is deterministic', () => {
    const t = 'test-token-value';
    expect(hashToken(t)).toBe(hashToken(t));
  });

  it('produces different hashes for different inputs', () => {
    expect(hashToken('token-a')).not.toBe(hashToken('token-b'));
  });
});
