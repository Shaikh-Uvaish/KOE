import { GoogleGenAI } from '@google/genai';
import { AIProvider } from './AIProvider.js';
import { SYSTEM_INSTRUCTION, buildUserPrompt } from './prompt.js';

export class GeminiProvider extends AIProvider {
  constructor({ apiKey, model }) {
    super();
    if (!apiKey) throw new Error('GEMINI_API_KEY is missing in backend/.env');
    this.model = model;
    this.client = new GoogleGenAI({ apiKey });
  }

  get name() {
    return 'gemini';
  }

  async generateSentence(words) {
    const response = await this.client.models.generateContent({
      model: this.model,
      contents: buildUserPrompt(words),
      config: { systemInstruction: SYSTEM_INSTRUCTION, temperature: 0.2 },
    });
    return (response.text || '').trim();
  }
}
