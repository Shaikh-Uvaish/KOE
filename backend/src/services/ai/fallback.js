// Simple rule-based sentence used when the AI is unavailable or fails validation.
const QUESTION_WORDS = ['what', 'where', 'when', 'who', 'why', 'how', 'which'];

export function fallbackSentence(words) {
  const text = words
    .map((w) => (w === 'i' ? 'I' : w))
    .join(' ')
    .trim();
  const sentence = text.charAt(0).toUpperCase() + text.slice(1);
  const end = QUESTION_WORDS.includes(words[0]) ? '?' : '.';
  return sentence + end;
}
