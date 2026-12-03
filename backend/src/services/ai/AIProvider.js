// Every AI provider implements this single method.
export class AIProvider {
  get name() {
    throw new Error('name not implemented');
  }

  // words: recognized sign words, e.g. ["i","want","water"]
  // returns: Promise<string> with one English sentence
  async generateSentence(words) {
    throw new Error('generateSentence not implemented');
  }
}
