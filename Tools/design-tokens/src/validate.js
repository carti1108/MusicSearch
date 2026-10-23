import { contrastRatio } from './contrast.js';
import { CONTRAST_PAIRS, REQUIRED_TOKENS } from './required-tokens.js';

const REFERENCE = /^\{([^}]+)\}$/;

// Flattens a DTCG tree into Map<"a.b.c", token> (tokens are objects with $value).
export function flattenTokens(tree, prefix = [], out = new Map()) {
  for (const [key, node] of Object.entries(tree)) {
    if (key.startsWith('$') || node === null || typeof node !== 'object') continue;
    const path = [...prefix, key];
    if ('$value' in node) {
      out.set(path.join('.'), node);
    } else {
      flattenTokens(node, path, out);
    }
  }
  return out;
}

// Follows {references} to a literal value. Returns { value } or { error }.
function resolve(tokens, path) {
  const seen = new Set();
  let current = path;
  for (;;) {
    if (seen.has(current)) return { error: `Circular reference at ${path}` };
    seen.add(current);
    const value = tokens.get(current).$value;
    const match = typeof value === 'string' ? value.match(REFERENCE) : null;
    if (!match) return { value };
    if (!tokens.has(match[1])) return { error: `Unresolved reference ${value} at ${current}` };
    current = match[1];
  }
}

function checkContrast(resolved, { fg, bg, min }) {
  const colors = [fg, bg].map((path) => ({ path, hex: resolved.get(path) }));
  if (colors.some(({ hex }) => typeof hex !== 'string')) return [];

  const translucent = colors.filter(({ hex }) => hex.length === 9 && hex.slice(7).toUpperCase() !== 'FF');
  if (translucent.length > 0) {
    return translucent.map(({ path }) => `Contrast pair must be opaque: ${path}`);
  }

  const ratio = contrastRatio(colors[0].hex.slice(0, 7), colors[1].hex.slice(0, 7));
  if (ratio >= min) return [];
  const shown = (Math.floor(ratio * 10) / 10).toFixed(1);
  return [`Contrast ${shown}:1 below ${min}:1: ${fg} on ${bg}`];
}

export function validateTokens(tree) {
  const tokens = flattenTokens(tree);
  const errors = [];

  for (const path of REQUIRED_TOKENS) {
    if (!tokens.has(path)) errors.push(`Missing required token: ${path}`);
  }

  const resolved = new Map();
  for (const path of tokens.keys()) {
    const result = resolve(tokens, path);
    if (result.error) {
      if (!errors.includes(result.error)) errors.push(result.error);
      continue;
    }
    resolved.set(path, result.value);
    if (tokens.get(path).$type === 'number' && typeof result.value !== 'number') {
      errors.push(`Expected number at ${path}`);
    }
  }

  for (const contrastPair of CONTRAST_PAIRS) {
    for (const error of checkContrast(resolved, contrastPair)) {
      if (!errors.includes(error)) errors.push(error);
    }
  }

  return errors;
}
