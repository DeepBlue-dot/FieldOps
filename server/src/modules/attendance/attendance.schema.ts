import { z } from 'zod';

export const syncEventSchema = z.object({
  clientEventId: z.string().uuid('clientEventId must be a valid UUID'),
  deviceSequence: z.number().int().positive(),
  eventType: z.enum(['CLOCK_IN', 'CLOCK_OUT', 'BREAK_START', 'BREAK_END']),
  occurredAt: z.string().datetime({ offset: true }),
  latitude: z
    .number()
    .min(-90)
    .max(90)
    .refine((v) => Number.isFinite(v), 'latitude must be finite')
    .nullable()
    .optional(),
  longitude: z
    .number()
    .min(-180)
    .max(180)
    .refine((v) => Number.isFinite(v), 'longitude must be finite')
    .nullable()
    .optional(),
  accuracyM: z
    .number()
    .min(0)
    .max(100000)
    .refine((v) => Number.isFinite(v), 'accuracyM must be finite')
    .nullable()
    .optional(),
  locationTimestamp: z.string().datetime({ offset: true }).nullable().optional(),
  platform: z.enum(['ANDROID', 'IOS', 'OTHER']).nullable().optional(),
  mockLocationStatus: z
    .enum(['DETECTED', 'NOT_DETECTED', 'UNSUPPORTED', 'UNAVAILABLE'])
    .nullable()
    .optional(),
  geofenceOutcome: z.enum(['ACCEPT', 'UNCERTAIN', 'REJECT']).nullable().optional(),
  verificationStatus: z
    .enum(['PASSED', 'UNCERTAIN', 'FAILED', 'UNAVAILABLE'])
    .nullable()
    .optional(),
  contextToken: z.string().min(1),
});

export const syncSchema = z.object({
  events: z.array(syncEventSchema).min(1).max(50),
});

export const historyQuerySchema = z.object({
  from: z.string().optional(),
  to: z.string().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  cursor: z.string().optional(),
});

export type SyncInput = z.infer<typeof syncSchema>;
export type SyncEventInput = z.infer<typeof syncEventSchema>;
