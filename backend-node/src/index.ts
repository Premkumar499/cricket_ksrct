import express, { NextFunction, Request, Response } from 'express';
import cors from 'cors';
import cookieParser from 'cookie-parser';
import helmet from 'helmet';
import compression from 'compression';
import { config } from './config';
import { prisma } from './db';
import { healthRouter } from './routes/health';
import { authRouter } from './routes/auth';
import { usersRouter } from './routes/users';
import { tournamentsRouter } from './routes/tournaments';
import { teamsRouter } from './routes/teams';
import { venuesRouter } from './routes/venues';
import { matchesRouter } from './routes/matches';
import { announcementsRouter } from './routes/announcements';
import { galleryRouter } from './routes/gallery';
import { logisticsRouter } from './routes/logistics';
import { contentRouter } from './routes/content';
import { feedbackRouter } from './routes/feedback';
import { eventsRouter } from './routes/events';
import { auditRouter } from './routes/audit';

const app = express();

app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
app.use(compression());
app.use(
  cors({
    origin: config.corsOrigins,
    credentials: true,
    methods: ['GET', 'POST', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Authorization', 'Content-Type', 'Idempotency-Key', 'If-None-Match', 'X-Request-ID'],
    exposedHeaders: ['ETag', 'Retry-After', 'X-Request-ID'],
  })
);
app.use(express.json({ limit: '20mb' }));
app.use(cookieParser());

// Health routes
app.use(healthRouter);

// API v1 routes
const v1 = express.Router();
v1.use('/auth', authRouter);
v1.use('/users', usersRouter);
v1.use('/tournaments', tournamentsRouter);
v1.use('/teams', teamsRouter);
v1.use('/venues', venuesRouter);
v1.use('/matches', matchesRouter);
v1.use('/announcements', announcementsRouter);
v1.use('/gallery', galleryRouter);
v1.use('/logistics', logisticsRouter);
v1.use('/content', contentRouter);
v1.use('/feedback', feedbackRouter);
v1.use('/events', eventsRouter);
v1.use('/audit', auditRouter);

app.use(config.apiV1Prefix, v1);

// Static media serving
app.use(config.mediaUrlPrefix, express.static(config.mediaRoot));

// Global error handler
app.use((err: Error, _req: Request, res: Response, _next: NextFunction) => {
  console.error('[Unhandled Error]', err);
  res.status(500).json({ detail: 'Internal server error' });
});

const server = app.listen(config.port, '0.0.0.0', () => {
  console.log(`🚀 ${config.projectName} (Node.js) listening on port ${config.port}`);
});

const shutdown = async () => {
  console.log('Shutting down gracefully...');
  server.close(async () => {
    await prisma.$disconnect();
    process.exit(0);
  });
};

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);
