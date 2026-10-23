import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';
import { generateSwift, SWIFT_PATH } from './src/generate.js';

try {
  const output = await generateSwift();
  mkdirSync(dirname(SWIFT_PATH), { recursive: true });
  writeFileSync(SWIFT_PATH, output);
  console.log(`Wrote ${SWIFT_PATH}`);
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
