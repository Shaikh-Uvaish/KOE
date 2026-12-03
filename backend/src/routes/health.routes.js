import { Router } from 'express';
import { config } from '../config/env.js';

const router = Router();
router.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    provider: config.aiProvider,
    model: config.geminiModel,
    hasApiKey: Boolean(config.geminiApiKey),
  });
});
export default router;
