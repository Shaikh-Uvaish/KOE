import express from 'express';
import cors from 'cors';
import healthRoutes from './routes/health.routes.js';
import sentenceRoutes from './routes/sentence.routes.js';
import { apiLimiter } from './middleware/rateLimit.js';
import { errorHandler, notFound } from './middleware/errorHandler.js';

const app = express();
app.use(cors());
app.use(express.json({ limit: '10kb' }));
app.use('/api/v1', apiLimiter, healthRoutes, sentenceRoutes);
app.use(notFound);
app.use(errorHandler);

export default app;
