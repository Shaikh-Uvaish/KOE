import app from './app.js';
import { config } from './config/env.js';

app.listen(config.port, () => {
  console.log(`Backend running on http://localhost:${config.port}`);
  console.log(`AI provider: ${config.aiProvider} (${config.geminiModel})`);
  if (!config.geminiApiKey) console.warn('WARNING: GEMINI_API_KEY is empty. Fallback only.');
});
