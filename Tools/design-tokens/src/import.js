// Converts a Tokens Studio (W3C DTCG) export of the Figma variables into the
// repository's tokens.json shape: { primitive, semantic }, sorted keys,
// collection-qualified references, normalized colors and numbers.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const COLLECTIONS = ['primitive', 'semantic'];
const REFERENCE = /^\{([^}]+)\}$/;
const HEX_COLOR = /^#([0-9A-Fa-f]{6})([0-9A-Fa-f]{2})?$/;
const NUMBER_DECIMALS = 1000;
// Tokens Studio $type → tokens.json $type.
const TYPES = { color: 'color', number: 'number', fontWeights: 'number', text: 'fontFamily' };

const collectionOf = (setName) => setName.split('/')[0];

// Reads "<collection>/<mode>.json" sets listed in $metadata.json; other sets (e.g. "global") are ignored.
export function readExport(dir) {
  const { tokenSetOrder } = JSON.parse(readFileSync(join(dir, '$metadata.json'), 'utf8'));
  return tokenSetOrder
    .filter((name) => COLLECTIONS.includes(collectionOf(name)))
    .map((name) => ({ name, tokens: JSON.parse(readFileSync(join(dir, `${name}.json`), 'utf8')) }));
}

function tokenPaths(tree, prefix = [], out = new Set()) {
  for (const [key, node] of Object.entries(tree)) {
    if (key.startsWith('$') || node === null || typeof node !== 'object') continue;
    if ('$value' in node) out.add([...prefix, key].join('.'));
    else tokenPaths(node, [...prefix, key], out);
  }
  return out;
}

function qualifyReference(reference, path, pathsByCollection) {
  const target = reference.match(REFERENCE)[1];
  const owners = COLLECTIONS.filter((collection) => pathsByCollection[collection].has(target));
  if (owners.length === 0) throw new Error(`Unknown reference ${reference} at ${path}`);
  if (owners.length > 1) throw new Error(`Ambiguous reference ${reference} at ${path} (in ${owners.join(', ')})`);
  return `{${owners[0]}.${target}}`;
}

function normalizeLiteral(type, value, path) {
  if (type === 'color') {
    const match = typeof value === 'string' ? value.match(HEX_COLOR) : null;
    if (!match) throw new Error(`Expected hex color at ${path}, got ${JSON.stringify(value)}`);
    const alpha = match[2]?.toUpperCase();
    return `#${match[1].toUpperCase()}${alpha && alpha !== 'FF' ? alpha : ''}`;
  }
  if (type === 'number') {
    const number = Number(value);
    if (!Number.isFinite(number)) throw new Error(`Expected number at ${path}, got ${JSON.stringify(value)}`);
    return Math.round(number * NUMBER_DECIMALS) / NUMBER_DECIMALS;
  }
  return value;
}

function normalizeToken(token, path, pathsByCollection) {
  const type = TYPES[token.$type];
  if (!type) throw new Error(`Unsupported $type "${token.$type}" at ${path}`);
  const isReference = typeof token.$value === 'string' && REFERENCE.test(token.$value);
  const value = isReference
    ? qualifyReference(token.$value, path, pathsByCollection)
    : normalizeLiteral(type, token.$value, path);
  return { $type: type, $value: value };
}

function normalizeTree(tree, prefix, pathsByCollection) {
  const keys = Object.keys(tree).filter((key) => !key.startsWith('$')).sort();
  return Object.fromEntries(keys.map((key) => {
    const node = tree[key];
    const path = `${prefix}.${key}`;
    return [key, '$value' in node ? normalizeToken(node, path, pathsByCollection) : normalizeTree(node, path, pathsByCollection)];
  }));
}

export function importTokens(sets) {
  const byCollection = {};
  for (const collection of COLLECTIONS) {
    const matches = sets.filter((set) => collectionOf(set.name) === collection);
    if (matches.length !== 1) {
      throw new Error(`Expected exactly one exported set for collection "${collection}", found ${matches.length}`);
    }
    byCollection[collection] = matches[0].tokens;
  }

  const pathsByCollection = Object.fromEntries(
    COLLECTIONS.map((collection) => [collection, tokenPaths(byCollection[collection])]));
  return Object.fromEntries(
    COLLECTIONS.map((collection) => [collection, normalizeTree(byCollection[collection], collection, pathsByCollection)]));
}
