import { writeFileSync } from 'node:fs';
import { TOKENS_PATH } from './src/generate.js';
import { importTokens, readExport } from './src/import.js';
import { validateTokens } from './src/validate.js';

const [exportDir] = process.argv.slice(2);
if (!exportDir) {
  console.error('Usage: npm run import -- <Tokens Studio export folder>');
  process.exit(2);
}

try {
  const tokens = importTokens(readExport(exportDir));
  const errors = validateTokens(tokens);
  if (errors.length > 0) {
    for (const error of errors) console.error(error);
    process.exit(1);
  }
  writeFileSync(TOKENS_PATH, JSON.stringify(tokens, null, 2) + '\n');
  console.log(`Wrote ${TOKENS_PATH}`);
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
