import { describe, it, expect } from 'vitest';
import {
  validateTransition,
  nextState,
  deriveStateFromEvents,
  computeSessionDurations,
} from '../src/modules/attendance/attendance-state-machine.js';

describe('validateTransition', () => {
  it('allows CLOCK_IN from NOT_STARTED', () => {
    expect(validateTransition('NOT_STARTED', 'CLOCK_IN').valid).toBe(true);
  });

  it('rejects CLOCK_OUT from NOT_STARTED', () => {
    expect(validateTransition('NOT_STARTED', 'CLOCK_OUT').valid).toBe(false);
  });

  it('allows BREAK_START from WORKING', () => {
    expect(validateTransition('WORKING', 'BREAK_START').valid).toBe(true);
  });

  it('allows CLOCK_OUT from WORKING', () => {
    expect(validateTransition('WORKING', 'CLOCK_OUT').valid).toBe(true);
  });

  it('rejects CLOCK_IN from WORKING', () => {
    expect(validateTransition('WORKING', 'CLOCK_IN').valid).toBe(false);
  });

  it('allows BREAK_END from ON_BREAK', () => {
    expect(validateTransition('ON_BREAK', 'BREAK_END').valid).toBe(true);
  });

  it('rejects CLOCK_OUT from ON_BREAK', () => {
    expect(validateTransition('ON_BREAK', 'CLOCK_OUT').valid).toBe(false);
  });

  it('rejects all events from COMPLETED', () => {
    expect(validateTransition('COMPLETED', 'CLOCK_IN').valid).toBe(false);
    expect(validateTransition('COMPLETED', 'CLOCK_OUT').valid).toBe(false);
    expect(validateTransition('COMPLETED', 'BREAK_START').valid).toBe(false);
    expect(validateTransition('COMPLETED', 'BREAK_END').valid).toBe(false);
  });
});

describe('deriveStateFromEvents', () => {
  const makeEvent = (type: string, minuteOffset: number) => ({
    eventType: type,
    occurredAt: new Date(Date.now() + minuteOffset * 60000),
  });

  it('returns NOT_STARTED for empty events', () => {
    expect(deriveStateFromEvents([])).toBe('NOT_STARTED');
  });

  it('returns WORKING after CLOCK_IN', () => {
    expect(deriveStateFromEvents([makeEvent('CLOCK_IN', 0)])).toBe('WORKING');
  });

  it('returns ON_BREAK after CLOCK_IN + BREAK_START', () => {
    expect(deriveStateFromEvents([makeEvent('CLOCK_IN', 0), makeEvent('BREAK_START', 60)])).toBe('ON_BREAK');
  });

  it('returns WORKING after full break cycle', () => {
    expect(deriveStateFromEvents([
      makeEvent('CLOCK_IN', 0),
      makeEvent('BREAK_START', 60),
      makeEvent('BREAK_END', 90),
    ])).toBe('WORKING');
  });

  it('returns COMPLETED after CLOCK_OUT', () => {
    expect(deriveStateFromEvents([
      makeEvent('CLOCK_IN', 0),
      makeEvent('CLOCK_OUT', 480),
    ])).toBe('COMPLETED');
  });
});

describe('computeSessionDurations', () => {
  const base = new Date('2026-01-01T08:30:00Z').getTime();
  const makeEvent = (type: string, offsetMinutes: number) => ({
    eventType: type,
    occurredAt: new Date(base + offsetMinutes * 60000),
  });

  it('computes working time for a simple day', () => {
    const events = [makeEvent('CLOCK_IN', 0), makeEvent('CLOCK_OUT', 480)];
    const { workingSeconds, breakSeconds } = computeSessionDurations(events);
    expect(workingSeconds).toBe(480 * 60);
    expect(breakSeconds).toBe(0);
  });

  it('subtracts break time correctly', () => {
    const events = [
      makeEvent('CLOCK_IN', 0),
      makeEvent('BREAK_START', 120),
      makeEvent('BREAK_END', 180),
      makeEvent('CLOCK_OUT', 480),
    ];
    const { workingSeconds, breakSeconds } = computeSessionDurations(events);
    expect(breakSeconds).toBe(60 * 60);
    expect(workingSeconds).toBe(420 * 60);
  });
});
