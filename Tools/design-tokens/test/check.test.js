import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isUpToDate } from '../src/up-to-date.js';

test('identical content is up to date', () => assert.ok(isUpToDate('a\nb\n', 'a\nb\n')));
test('check ignores line-ending differences', () => assert.ok(isUpToDate('a\r\nb\r\n', 'a\nb\n')));
test('content change is out of date', () => assert.ok(!isUpToDate('a\nb\n', 'a\nc\n')));
