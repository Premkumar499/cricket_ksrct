import { Router } from 'express';
import staticContent from '../data/static_content.json';

export const logisticsRouter = Router();
const data = staticContent as Record<string, unknown>;

logisticsRouter.get('/accommodations', (_req, res) => {
  res.json(data.accommodations || []);
});

logisticsRouter.get('/transport', (_req, res) => {
  res.json(data.transport_routes || data.transport || []);
});

logisticsRouter.get('/food', (_req, res) => {
  res.json(data.food_spots || []);
});

logisticsRouter.get('/contacts', (_req, res) => {
  res.json(data.contacts || []);
});

logisticsRouter.get('/tourist-places', (_req, res) => {
  res.json(data.tourist_places || []);
});
