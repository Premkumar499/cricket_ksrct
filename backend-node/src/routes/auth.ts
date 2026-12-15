import { Router } from 'express';
import crypto from 'crypto';
import { z } from 'zod';
import { prisma } from '../db';
import { config } from '../config';
import {
  AuthRequest,
  hashToken,
  requireAuth,
  signAccessToken,
  signRefreshToken,
  verifyPassword,
  verifyToken,
} from '../utils/auth';

export const authRouter = Router();

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

authRouter.post('/login', async (req, res) => {
  const parsed = loginSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(422).json({ detail: parsed.error.flatten() });
  }

  const { email, password } = parsed.data;
  const user = await prisma.user.findUnique({ where: { email: email.toLowerCase() } });
  if (!user || !user.isActive) {
    return res.status(401).json({ detail: 'Invalid email or password' });
  }

  const valid = await verifyPassword(password, user.passwordHash);
  if (!valid) {
    return res.status(401).json({ detail: 'Invalid email or password' });
  }

  const accessToken = signAccessToken(user);
  const refreshToken = signRefreshToken(user);

  await prisma.refreshToken.create({
    data: {
      userId: user.id,
      family_id: crypto.randomUUID(),
      tokenHash: hashToken(refreshToken),
      expiresAt: new Date(Date.now() + config.refreshTokenExpireDays * 24 * 60 * 60 * 1000),
      userAgent: req.headers['user-agent']?.slice(0, 255) || null,
      ipAddress: req.ip || null,
    },
  });

  res.cookie('refresh_token', refreshToken, {
    httpOnly: true,
    secure: config.cookieSecure,
    sameSite: 'lax',
    maxAge: config.refreshTokenExpireDays * 24 * 60 * 60 * 1000,
  });

  res.json({
    access_token: accessToken,
    token_type: 'bearer',
    user: {
      id: user.id,
      email: user.email,
      full_name: user.fullName,
      role: user.role,
      is_active: user.isActive,
    },
  });
});

authRouter.post('/refresh', async (req, res) => {
  const token = req.cookies?.refresh_token || req.body?.refresh_token;
  if (!token) {
    return res.status(401).json({ detail: 'Refresh token missing' });
  }

  try {
    const payload = verifyToken(token);
    if (payload.type !== 'refresh') {
      return res.status(401).json({ detail: 'Invalid token type' });
    }

    const stored = await prisma.refreshToken.findUnique({
      where: { tokenHash: hashToken(token) },
      include: { user: true },
    });

    if (!stored || stored.revokedAt || stored.expiresAt < new Date() || !stored.user.isActive) {
      return res.status(401).json({ detail: 'Refresh token expired or revoked' });
    }

    const accessToken = signAccessToken(stored.user);
    res.json({
      access_token: accessToken,
      token_type: 'bearer',
      user: {
        id: stored.user.id,
        email: stored.user.email,
        full_name: stored.user.fullName,
        role: stored.user.role,
        is_active: stored.user.isActive,
      },
    });
  } catch {
    return res.status(401).json({ detail: 'Invalid refresh token' });
  }
});

authRouter.post('/logout', async (req, res) => {
  const token = req.cookies?.refresh_token;
  if (token) {
    await prisma.refreshToken.updateMany({
      where: { tokenHash: hashToken(token) },
      data: { revokedAt: new Date() },
    });
  }
  res.clearCookie('refresh_token');
  res.json({ message: 'Logged out' });
});

authRouter.get('/me', requireAuth, (req: AuthRequest, res) => {
  res.json({
    id: req.user!.id,
    email: req.user!.email,
    full_name: req.user!.fullName,
    role: req.user!.role,
  });
});
