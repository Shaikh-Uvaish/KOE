import { Router } from 'express';
import { createSentence } from '../controllers/sentence.controller.js';
import { validateSentenceBody } from '../middleware/validate.js';

const router = Router();
router.post('/sentence', validateSentenceBody, createSentence);
export default router;
