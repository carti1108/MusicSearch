import { test } from 'node:test';
import assert from 'node:assert/strict';
import { contrastRatio } from '../src/contrast.js';

const round2 = (n) => Math.round(n * 100) / 100;

test('white on black is 21:1', () => assert.equal(round2(contrastRatio('#FFFFFF', '#000000')), 21));
test('#777777 on white is 4.48:1', () => assert.equal(round2(contrastRatio('#777777', '#FFFFFF')), 4.48));
test('order does not matter', () => assert.equal(contrastRatio('#121212', '#9C9CA1'), contrastRatio('#9C9CA1', '#121212')));
test('rejects non 6-digit hex', () => assert.throws(() => contrastRatio('#FFFFFF80', '#000000'), /6-digit hex/));
