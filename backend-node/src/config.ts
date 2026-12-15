import dotenv from 'dotenv';
import path from 'path';

dotenv.config({ path: path.resolve(__dirname, '../.env') });

export const config = {
  port: parseInt(process.env.PORT || '8000', 10),
  nodeEnv: process.env.NODE_ENV || 'development',
  projectName: process.env.PROJECT_NAME || 'SZIU Cricket 2026-27 API',
  apiV1Prefix: process.env.API_V1_PREFIX || '/api/v1',
  databaseUrl: process.env.DATABASE_URL || '',
  jwtSecretKey: process.env.JWT_SECRET_KEY || 'change-this-to-a-32-byte-minimum-random-secret-key-in-production',
  accessTokenExpireMinutes: parseInt(process.env.ACCESS_TOKEN_EXPIRE_MINUTES || '25', 10),
  refreshTokenExpireDays: parseInt(process.env.REFRESH_TOKEN_EXPIRE_DAYS || '7', 10),
  cookieSecure: process.env.COOKIE_SECURE === 'true',
  corsOrigins: (process.env.CORS_ORIGINS || 'http://localhost:5173,http://localhost:3000')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean),
  mediaRoot: path.resolve(process.cwd(), process.env.MEDIA_ROOT || './media'),
  mediaUrlPrefix: process.env.MEDIA_URL_PREFIX || '/media',
  maxUploadBytes: parseInt(process.env.MAX_UPLOAD_BYTES || '5242880', 10),
};
