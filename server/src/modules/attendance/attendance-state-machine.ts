// Attendance State Machine
// Valid transitions per session state

export const SessionState = {
  NOT_STARTED: 'NOT_STARTED',
  WORKING: 'WORKING',
  ON_BREAK: 'ON_BREAK',
  COMPLETED: 'COMPLETED',
} as const;

export type SessionState = (typeof SessionState)[keyof typeof SessionState];

export const EventType = {
  CLOCK_IN: 'CLOCK_IN',
  CLOCK_OUT: 'CLOCK_OUT',
  BREAK_START: 'BREAK_START',
  BREAK_END: 'BREAK_END',
} as const;

export type EventType = (typeof EventType)[keyof typeof EventType];

// Allowed transitions: state -> allowed event types
const TRANSITIONS: Record<SessionState, EventType[]> = {
  NOT_STARTED: ['CLOCK_IN'],
  WORKING: ['BREAK_START', 'CLOCK_OUT'],
  ON_BREAK: ['BREAK_END'],
  COMPLETED: [],
};

export function validateTransition(
  currentState: SessionState,
  eventType: EventType,
): { valid: true } | { valid: false; reasonCode: string } {
  const allowed = TRANSITIONS[currentState];
  if (allowed.includes(eventType)) return { valid: true };
  return {
    valid: false,
    reasonCode: 'INVALID_TRANSITION',
  };
}

export function nextState(currentState: SessionState, eventType: EventType): SessionState {
  switch (eventType) {
    case 'CLOCK_IN': return 'WORKING';
    case 'BREAK_START': return 'ON_BREAK';
    case 'BREAK_END': return 'WORKING';
    case 'CLOCK_OUT': return 'COMPLETED';
    default: return currentState;
  }
}

/** Derive current state from list of ACCEPTED events sorted by occurredAt asc */
export function deriveStateFromEvents(
  events: Array<{ eventType: string; occurredAt: Date }>,
): SessionState {
  const sorted = [...events].sort((a, b) => a.occurredAt.getTime() - b.occurredAt.getTime());
  let state: SessionState = 'NOT_STARTED';
  for (const event of sorted) {
    const et = event.eventType as EventType;
    const result = validateTransition(state, et);
    if (result.valid) {
      state = nextState(state, et);
    }
  }
  return state;
}

/** Compute work duration and break duration in seconds from accepted events */
export function computeSessionDurations(events: Array<{ eventType: string; occurredAt: Date }>) {
  const sorted = [...events].sort((a, b) => a.occurredAt.getTime() - b.occurredAt.getTime());

  let workingMs = 0;
  let breakMs = 0;
  let clockInTime: number | null = null;
  let breakStartTime: number | null = null;
  let lastWorkingStart: number | null = null;

  for (const ev of sorted) {
    const t = ev.occurredAt.getTime();
    switch (ev.eventType) {
      case 'CLOCK_IN':
        clockInTime = t;
        lastWorkingStart = t;
        break;
      case 'BREAK_START':
        if (lastWorkingStart !== null) workingMs += t - lastWorkingStart;
        breakStartTime = t;
        lastWorkingStart = null;
        break;
      case 'BREAK_END':
        if (breakStartTime !== null) breakMs += t - breakStartTime;
        lastWorkingStart = t;
        breakStartTime = null;
        break;
      case 'CLOCK_OUT':
        if (lastWorkingStart !== null) workingMs += t - lastWorkingStart;
        lastWorkingStart = null;
        break;
    }
  }

  return {
    clockInAt: clockInTime ? new Date(clockInTime) : null,
    workingSeconds: Math.floor(workingMs / 1000),
    breakSeconds: Math.floor(breakMs / 1000),
  };
}
