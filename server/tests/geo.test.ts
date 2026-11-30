import { describe, it, expect } from 'vitest';
import { haversineDistanceMeters, evaluateGeofence } from '../src/utils/geo.js';

describe('haversineDistanceMeters', () => {
  it('returns ~0 for identical coordinates', () => {
    expect(haversineDistanceMeters(9.0, 38.75, 9.0, 38.75)).toBeCloseTo(0, 1);
  });

  it('returns approximate distance between Bole and Mexico branches (~3.4km)', () => {
    const dist = haversineDistanceMeters(8.9806, 38.7578, 9.0107, 38.7613);
    expect(dist).toBeGreaterThan(3000);
    expect(dist).toBeLessThan(4000);
  });
});

describe('evaluateGeofence', () => {
  it('returns ACCEPT when device is clearly inside (d + accuracy <= radius)', () => {
    expect(evaluateGeofence(50, 20, 150)).toBe('ACCEPT');
  });

  it('returns REJECT when device is clearly outside (d - accuracy > radius)', () => {
    expect(evaluateGeofence(250, 20, 150)).toBe('REJECT');
  });

  it('returns UNCERTAIN when device is in the boundary zone', () => {
    expect(evaluateGeofence(160, 30, 150)).toBe('UNCERTAIN');
  });

  it('ACCEPT exactly on boundary', () => {
    expect(evaluateGeofence(130, 20, 150)).toBe('ACCEPT');
  });

  it('REJECT exactly on reject boundary', () => {
    expect(evaluateGeofence(171, 20, 150)).toBe('REJECT');
  });
});
