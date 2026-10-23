import { existsSync, readFileSync } from 'node:fs';
import { generateSwift, SWIFT_PATH } from './src/generate.js';
import { isUpToDate } from './src/up-to-date.js';

try {
  const generated = await generateSwift();
  const committed = existsSync(SWIFT_PATH) ? readFileSync(SWIFT_PATH, 'utf8') : '';
  if (!isUpToDate(committed, generated)) {
    console.error('DesignTokens.swift is out of date. Run: npm run build');
    process.exit(1);
  }
  console.log('DesignTokens.swift is up to date.');
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
