import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import crypto from 'crypto';
import { Request, Response, NextFunction } from 'express';
import { config } from '../config';
import { prisma } from '../db';

export interface JwtPayload {
  sub: string;
  email: string;
  role: string;
  type: 'access' | 'refresh';
}

export async function hashPassword(password: string): Promise<string> {
  return bcrypt.hash(password, 12);
}

export async function verifyPassword(password: string, hash: string): Promise<boolean> {
  return bcrypt.compare(password, hash);
}

export function hashToken(token: string): string {
  return crypto.createHash('sha256').update(token).digest('hex');
}

export function signAccessToken(user: { id: string; email: string; role: string }): string {
  return jwt.sign(
    { sub: user.id, email: user.email, role: user.role, type: 'access' },
    config.jwtSecretKey,
    { expiresIn: `${config.accessTokenExpireMinutes}m` }
  );
}

export function signRefreshToken(user: { id: string; email: string; role: string }): string {
  return jwt.sign(
    { sub: user.id, email: user.email, role: user.role, type: 'refresh' },
    config.jwtSecretKey,
    { expiresIn: `${config.refreshTokenExpireDays}d` }
  );
}

export function verifyToken(token: string): JwtPayload {
  return jwt.verify(token, config.jwtSecretKey) as JwtPayload;
}

export interface AuthRequest extends Request {
  user?: {
    id: string;
    email: string;
    role: string;
    fullName: string;
  };
}

export async function requireAuth(req: AuthRequest, res: Response, next: NextFunction) {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader?.startsWith('Bearer ')
      ? authHeader.slice(7)
      : req.cookies?.access_token;

    if (!token) {
      return res.status(401).json({ detail: 'Not authenticated' });
    }

    const payload = verifyToken(token);
    if (payload.type !== 'access') {
      return res.status(401).json({ detail: 'Invalid token type' });
    }

    const user = await prisma.user.findUnique({
      where: { id: payload.sub },
      select: { id: true, email: true, role: true, fullName: true, isActive: true },
    });

    if (!user || !user.isActive) {
      return res.status(401).json({ detail: 'User not found or inactive' });
    }

    req.user = user;
    next();
  } catch {
    return res.status(401).json({ detail: 'Invalid or expired token' });
  }
}

export function requireRole(...roles: string[]) {
  const allowed = roles.map((r) => r.toLowerCase());
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    if (!req.user) {
      return res.status(401).json({ detail: 'Not authenticated' });
    }
    const userRole = req.user.role.toLowerCase();
    if (userRole === 'super_admin' || allowed.includes(userRole)) {
      return next();
    }
    return res.status(403).json({ detail: 'Insufficient permissions' });
  };
}
