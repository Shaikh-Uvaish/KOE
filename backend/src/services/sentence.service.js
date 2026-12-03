import { getProvider } from './ai/index.js';
import { validateSentence } from './ai/validator.js';
import { fallbackSentence } from './ai/fallback.js';

export async function buildSentence(rawWords) {
  const words = rawWords.map((w) => w.trim().toLowerCase().replace(/-/g, ' '));

  try {
    const provider = getProvider();
    const sentence = await provider.generateSentence(words);
    const check = validateSentence(sentence, words);
    if (check.valid) {
      return { sentence, provider: provider.name, usedFallback: false };
    }
    console.warn('[sentence] AI output rejected:', check.reason, '->', sentence);
    return {
      sentence: fallbackSentence(words),
      provider: 'fallback',
      usedFallback: true,
      reason: `AI output rejected (${check.reason})`,
    };
  } catch (err) {
    console.error('[sentence] AI error:', err.message);
    return {
      sentence: fallbackSentence(words),
      provider: 'fallback',
      usedFallback: true,
      reason: 'AI unavailable',
    };
  }
}
