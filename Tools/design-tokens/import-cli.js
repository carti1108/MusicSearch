import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { generateSwift, TOKENS_PATH } from './src/generate.js';
import { importTokens, readExport } from './src/import.js';
import { validateTokens } from './src/validate.js';

const [exportDir] = process.argv.slice(2);
if (!exportDir) {
  console.error('Usage: npm run import -- <Tokens Studio export folder>');
  process.exit(2);
}

// Generates Swift from a temporary copy first, so tokens.json is only replaced
// when `npm run build` will accept it.
async function assertGeneratesSwift(json) {
  const dir = mkdtempSync(join(tmpdir(), 'design-tokens-'));
  try {
    const path = join(dir, 'tokens.json');
    writeFileSync(path, json);
    await generateSwift(path);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

try {
  const tokens = importTokens(readExport(exportDir));
  const errors = validateTokens(tokens);
  if (errors.length > 0) {
    for (const error of errors) console.error(error);
    process.exit(1);
  }
  const json = JSON.stringify(tokens, null, 2) + '\n';
  await assertGeneratesSwift(json);
  writeFileSync(TOKENS_PATH, json);
  console.log(`Wrote ${TOKENS_PATH}`);
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
