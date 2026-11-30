// Vitest global setup — provides required env vars for unit tests
// that import src/config/env.ts
process.env.NODE_ENV = 'test';
process.env.PORT = '3001';
process.env.DATABASE_URL = 'postgresql://test:test@localhost:5432/test';
process.env.ACCESS_TOKEN_SECRET = 'test_access_secret_at_least_32_characters_long!';
process.env.ATTENDANCE_CONTEXT_SECRET = 'test_context_secret_at_least_32_chars_long!!';
process.env.ACCESS_TOKEN_TTL_SECONDS = '600';
process.env.REFRESH_TOKEN_TTL_DAYS = '30';
process.env.ATTENDANCE_CONTEXT_TTL_HOURS = '24';
process.env.API_ISSUER = 'fieldops-api';
process.env.API_AUDIENCE = 'fieldops-api';
process.env.CORS_ORIGINS = '*';
process.env.LOG_LEVEL = 'error';
