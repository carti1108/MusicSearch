import { test } from 'node:test';
import assert from 'node:assert/strict';
import { swiftName } from '../src/naming.js';

test('camel-cases path', () => assert.equal(swiftName(['text', 'primary']), 'textPrimary'));
test('keeps inner camel case', () => assert.equal(swiftName(['text', 'onAccent']), 'textOnAccent'));
test('treats hyphen and space as boundaries', () => assert.equal(swiftName(['white-alpha', 'card fill']), 'whiteAlphaCardFill'));
test('single segment', () => assert.equal(swiftName(['md']), 'md'));
