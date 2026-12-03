import { AIProvider } from './AIProvider.js';

export class OpenAIProvider extends AIProvider {
  get name() {
    return 'openai';
  }

  async generateSentence() {
    throw new Error('OpenAI provider is not implemented yet');
  }
}
