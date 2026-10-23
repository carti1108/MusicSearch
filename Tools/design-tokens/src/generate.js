import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import StyleDictionary from 'style-dictionary';
import { formatSwift } from './swift-format.js';
import { validateTokens } from './validate.js';

const fromTool = (relative) => fileURLToPath(new URL(`../${relative}`, import.meta.url));

export const TOKENS_PATH = fromTool('../../Docs/design-system/tokens/tokens.json');
export const SWIFT_PATH = fromTool('../../MusicSearch/Core/DesignSystem/Sources/Tokens/Generated/DesignTokens.swift');
const TEXT_STYLES = JSON.parse(readFileSync(fromTool('config/ios-text-styles.json'), 'utf8'));

// Validates a token file (tokens.json by default) and returns the Swift source generated from it.
// Throws with every validation error when the tokens are invalid.
export async function generateSwift(tokensPath = TOKENS_PATH) {
  const errors = validateTokens(JSON.parse(readFileSync(tokensPath, 'utf8')));
  if (errors.length > 0) {
    throw new Error(`Invalid tokens:\n${errors.join('\n')}`);
  }

  const sd = new StyleDictionary({
    source: [tokensPath],
    log: { verbosity: 'silent' },
    hooks: {
      formats: {
        'swift/ds-tokens': ({ dictionary }) => formatSwift(dictionary.allTokens, TEXT_STYLES),
      },
    },
    platforms: {
      ios: { files: [{ destination: 'DesignTokens.swift', format: 'swift/ds-tokens' }] },
    },
  });
  const [file] = await sd.formatPlatform('ios');
  return file.output;
}
