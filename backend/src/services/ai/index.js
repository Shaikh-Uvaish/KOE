import { config } from '../../config/env.js';
import { GeminiProvider } from './GeminiProvider.js';
import { OpenAIProvider } from './OpenAIProvider.js';

let provider;

// Switching AI later = change AI_PROVIDER in .env. The Flutter app is untouched.
export function getProvider() {
  if (provider) return provider;
  switch (config.aiProvider) {
    case 'gemini':
      provider = new GeminiProvider({
        apiKey: config.geminiApiKey,
        model: config.geminiModel,
      });
      break;
    case 'openai':
      provider = new OpenAIProvider();
      break;
    default:
      throw new Error(`Unknown AI_PROVIDER: ${config.aiProvider}`);
  }
  return provider;
}
