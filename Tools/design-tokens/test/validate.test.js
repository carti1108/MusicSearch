import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { validateTokens } from '../src/validate.js';

const TOKENS_PATH = fileURLToPath(new URL('../../../Docs/design-system/tokens/tokens.json', import.meta.url));
const load = () => structuredClone(JSON.parse(readFileSync(TOKENS_PATH, 'utf8')));

test('draft tokens.json is valid', () => assert.deepEqual(validateTokens(load()), []));

test('reports missing required token', () => {
  const t = load();
  delete t.semantic.color.text.primary;
  assert.ok(validateTokens(t).includes('Missing required token: semantic.color.text.primary'));
});

test('reports unresolved reference', () => {
  const t = load();
  t.semantic.color.text.primary.$value = '{primitive.color.gray.999}';
  assert.ok(validateTokens(t).includes('Unresolved reference {primitive.color.gray.999} at semantic.color.text.primary'));
});

test('reports circular reference', () => {
  const t = load();
  t.semantic.color.border.subtle.$value = '{semantic.color.border.default}';
  t.semantic.color.border.default.$value = '{semantic.color.border.subtle}';
  assert.ok(validateTokens(t).some((e) => e.startsWith('Circular reference at semantic.color.border.')));
});

test('reports low contrast', () => {
  const t = load();
  t.semantic.color.text.secondary.$value = '#3A3A3C';
  assert.ok(validateTokens(t).some((e) =>
    /^Contrast \d+\.\d:1 below 4\.5:1: semantic\.color\.text\.secondary on semantic\.color\.surface\.base$/.test(e)));
});

test('reports translucent color in contrast pair', () => {
  const t = load();
  t.semantic.color.surface.base.$value = '#12121280';
  assert.ok(validateTokens(t).includes('Contrast pair must be opaque: semantic.color.surface.base'));
});

test('reports non-number dimension', () => {
  const t = load();
  t.semantic.space.md.$value = '16px';
  assert.ok(validateTokens(t).includes('Expected number at semantic.space.md'));
});

test('reports missing light value for required color', () => {
  const t = load();
  delete t.semantic.light.color.text.primary;
  assert.ok(validateTokens(t).includes('Missing required token: semantic.light.color.text.primary'));
});

test('reports low contrast in light', () => {
  const t = load();
  t.semantic.light.color.text.secondary.$value = '#D6D6D6';
  assert.ok(validateTokens(t).some((e) =>
    /^Contrast \d+\.\d:1 below 4\.5:1: semantic\.light\.color\.text\.secondary on semantic\.light\.color\.surface\.base$/.test(e)));
});
