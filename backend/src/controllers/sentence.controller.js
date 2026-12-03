import { buildSentence } from '../services/sentence.service.js';

export async function createSentence(req, res, next) {
  try {
    const result = await buildSentence(req.body.words);
    res.json(result);
  } catch (err) {
    next(err);
  }
}
