import { test } from 'node:test';
import assert from 'node:assert/strict';
import { lockedMinutes, recordFailure, recordSuccess, resetAll } from './ratelimit.ts';

test('khóa sau 5 lần sai, mở sau 15 phút, thành công xóa đếm', () => {
  resetAll();
  const t = 1_000_000;
  for (let i = 0; i < 4; i++) recordFailure('a|1', t);
  assert.equal(lockedMinutes('a|1', t), 0);
  recordFailure('a|1', t);
  assert.equal(lockedMinutes('a|1', t), 15);
  assert.equal(lockedMinutes('a|1', t + 15 * 60000 + 1), 0);
  assert.equal(lockedMinutes('b|1', t), 0);
  recordFailure('c|1', t); recordSuccess('c|1');
  for (let i = 0; i < 4; i++) recordFailure('c|1', t);
  assert.equal(lockedMinutes('c|1', t), 0);
});
