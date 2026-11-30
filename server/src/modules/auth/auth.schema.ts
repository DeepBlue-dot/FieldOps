import { z } from 'zod';

export const loginSchema = z.object({
  organizationCode: z.string().min(1).max(64),
  employeeId: z.string().min(1).max(64),
  password: z.string().min(1),
  deviceInstallationId: z.string().uuid('deviceInstallationId must be a valid UUID'),
  platform: z.enum(['ANDROID', 'IOS']),
  appVersion: z.string().min(1).max(32),
});

export const refreshSchema = z.object({
  refreshToken: z.string().min(1),
});

export const logoutSchema = z.object({
  refreshToken: z.string().min(1),
});

export type LoginInput = z.infer<typeof loginSchema>;
export type RefreshInput = z.infer<typeof refreshSchema>;
export type LogoutInput = z.infer<typeof logoutSchema>;
