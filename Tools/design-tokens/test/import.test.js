import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { importTokens, readExport } from '../src/import.js';

const TOOL_DIR = fileURLToPath(new URL('..', import.meta.url));
const FIXTURE_DIR = fileURLToPath(new URL('./fixtures/figma-export', import.meta.url));
const TOKENS_PATH = fileURLToPath(new URL('../../../Docs/design-system/tokens/tokens.json', import.meta.url));

const loadFixtures = () => structuredClone(readExport(FIXTURE_DIR));
const serialize = (tokens) => JSON.stringify(tokens, null, 2) + '\n';

// Navigates a Tokens Studio set by collection name and Figma-style slash path.
const tokenAt = (sets, collection, slashPath) => {
  const set = sets.find((s) => s.name.split('/')[0] === collection);
  const segments = slashPath.split('/');
  const parent = segments.slice(0, -1).reduce((node, key) => node[key], set.tokens);
  return { parent, key: segments.at(-1) };
};
const setValue = (sets, collection, slashPath, value) => {
  const { parent, key } = tokenAt(sets, collection, slashPath);
  parent[key].$value = value;
};
const removeVariable = (sets, collection, slashPath) => {
  const { parent, key } = tokenAt(sets, collection, slashPath);
  delete parent[key];
};
const writeTemp = (sets) => {
  const dir = mkdtempSync(join(tmpdir(), 'figma-export-'));
  writeFileSync(join(dir, '$metadata.json'), JSON.stringify({ tokenSetOrder: sets.map((s) => s.name) }));
  for (const { name, tokens } of sets) {
    mkdirSync(join(dir, name.split('/')[0]), { recursive: true });
    writeFileSync(join(dir, `${name}.json`), JSON.stringify(tokens));
  }
  return dir;
};

test('reads collection sets in metadata order and skips empty sets', () =>
  assert.deepEqual(readExport(FIXTURE_DIR).map((s) => s.name), ['primitive/dark', 'semantic/dark']));

test('round trip is byte-identical', () =>
  assert.equal(serialize(importTokens(loadFixtures())), readFileSync(TOKENS_PATH, 'utf8').replace(/\r\n/g, '\n')));

test('qualifies references with their collection', () =>
  assert.equal(importTokens(loadFixtures()).semantic.color.text.primary.$value, '{primitive.color.gray.1000}'));

test('maps fontWeights to number and text to fontFamily', () => {
  const style = importTokens(loadFixtures()).semantic.typography.title.md;
  assert.deepEqual(style.fontWeight, { $type: 'number', $value: 600 });
  assert.deepEqual(style.fontFamily, { $type: 'fontFamily', $value: 'SF Pro' });
});

test('drops Figma extensions', () =>
  assert.ok(!('$extensions' in importTokens(loadFixtures()).semantic.space.md)));

test('normalizes float noise', () => {
  const ex = loadFixtures();
  setValue(ex, 'semantic', 'space/md', 16.0000001);
  assert.equal(importTokens(ex).semantic.space.md.$value, 16);
});

test('normalizes color case and opaque alpha', () => {
  const ex = loadFixtures();
  setValue(ex, 'primitive', 'color/gray/100', '#121212ff');
  assert.equal(importTokens(ex).primitive.color.gray['100'].$value, '#121212');
});

test('rejects a reference that no collection defines', () => {
  const ex = loadFixtures();
  setValue(ex, 'semantic', 'color/text/primary', '{color.gray.999}');
  assert.throws(() => importTokens(ex), /Unknown reference \{color\.gray\.999\} at semantic\.color\.text\.primary/);
});

test('import fails when a required token disappears', () => {
  const ex = loadFixtures();
  removeVariable(ex, 'semantic', 'color/text/primary');
  const before = statSync(TOKENS_PATH).mtimeMs;
  const r = spawnSync('node', ['import-cli.js', writeTemp(ex)], { cwd: TOOL_DIR, encoding: 'utf8' });
  assert.equal(r.status, 1);
  assert.match(r.stderr, /Missing required token: semantic\.color\.text\.primary/);
  assert.equal(statSync(TOKENS_PATH).mtimeMs, before);
});

test('import fails when the tokens cannot generate Swift', () => {
  const ex = loadFixtures();
  setValue(ex, 'semantic', 'typography/title/md/fontFamily', 'Inter');
  const before = statSync(TOKENS_PATH).mtimeMs;
  const r = spawnSync('node', ['import-cli.js', writeTemp(ex)], { cwd: TOOL_DIR, encoding: 'utf8' });
  assert.equal(r.status, 1);
  assert.match(r.stderr, /Unsupported fontFamily "Inter" at typography\.title\.md/);
  assert.equal(statSync(TOKENS_PATH).mtimeMs, before);
});
