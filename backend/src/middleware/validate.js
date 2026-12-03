import { z } from 'zod';

const bodySchema = z.object({
  words: z
    .array(z.string().trim().min(1).max(30).regex(/^[A-Za-z' -]+$/))
    .min(1)
    .max(12),
});

export function validateSentenceBody(req, res, next) {
  const result = bodySchema.safeParse(req.body);
  if (!result.success) {
    return res.status(400).json({
      error: 'Invalid request. Send { "words": ["I", "WANT", "WATER"] } (1-12 English words).',
    });
  }
  req.body = result.data;
  next();
}
