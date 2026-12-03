// Checks that the AI output uses only the input words plus harmless function words.
const FUNCTION_WORDS = new Set([
  'a', 'an', 'the', 'some', 'any', 'to', 'of', 'in', 'on', 'at', 'for', 'with',
  'and', 'or', 'but', 'is', 'am', 'are', 'was', 'were', 'be', 'been', 'being',
  'do', 'does', 'did', 'have', 'has', 'had', 'will', 'would', 'can', 'could',
  'should', 'may', 'might', 'it', 'this', 'that', 'there', 'here', 'now',
]);

// Pronoun forms are allowed only when the related pronoun is in the input.
const RELATED = {
  i: ["me", "my", "mine", "i'm", "i'll", "i'd", "i've"],
  you: ['your', 'yours', "you're", "you'll", "you'd", "you've"],
  he: ['him', 'his', "he's"],
  she: ['her', 'hers', "she's"],
  we: ['us', 'our', 'ours', "we're"],
  they: ['them', 'their', 'theirs', "they're"],
};

const IRREGULAR = {
  go: ['went', 'gone'],
  eat: ['ate', 'eaten'],
  drink: ['drank', 'drunk'],
  see: ['saw', 'seen'],
  come: ['came'],
  give: ['gave', 'given'],
  take: ['took', 'taken'],
  have: ['had'],
  is: ['are', 'am'],
};

const tokenize = (text) =>
  text.toLowerCase().replace(/[\u2019]/g, "'").match(/[a-z]+(?:'[a-z]+)?/g) || [];

function matchesWord(token, word) {
  if (token === word) return true;
  const stem = word.slice(0, Math.max(2, word.length - 1));
  if (token.startsWith(stem) && Math.abs(token.length - word.length) <= 4) return true;
  if ((IRREGULAR[word] || []).includes(token)) return true;
  return (RELATED[word] || []).includes(token);
}

export function validateSentence(sentence, inputWords) {
  if (!sentence) return { valid: false, reason: 'empty output' };
  if (sentence.includes('\n')) return { valid: false, reason: 'multiple lines' };

  const words = inputWords.flatMap(tokenize);
  const tokens = tokenize(sentence);
  if (tokens.length === 0) return { valid: false, reason: 'no words in output' };

  for (const token of tokens) {
    const ok =
      FUNCTION_WORDS.has(token) || words.some((w) => matchesWord(token, w));
    if (!ok) return { valid: false, reason: `unexpected word: "${token}"` };
  }
  for (const w of words) {
    if (!tokens.some((t) => matchesWord(t, w))) {
      return { valid: false, reason: `missing word: "${w}"` };
    }
  }
  return { valid: true };
}
