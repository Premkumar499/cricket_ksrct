import { Router } from 'express';
import staticContent from '../data/static_content.json';

export const contentRouter = Router();
const data = staticContent as Record<string, unknown>;

contentRouter.get('/rules', (_req, res) => {
  res.json(data.rule_sections || data.rules || []);
});

contentRouter.get('/quick-links', (_req, res) => {
  res.json(data.quick_links || []);
});

contentRouter.get('/all', (_req, res) => {
  res.json(data);
});
