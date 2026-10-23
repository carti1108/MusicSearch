import { readFileSync } from 'node:fs';
import { validateTokens } from './src/validate.js';

const [path] = process.argv.slice(2);
if (!path) {
  console.error('Usage: node validate-cli.js <tokens.json>');
  process.exit(2);
}

const errors = validateTokens(JSON.parse(readFileSync(path, 'utf8')));
if (errors.length > 0) {
  for (const error of errors) console.error(error);
  process.exit(1);
}
console.log(`OK: ${path}`);
