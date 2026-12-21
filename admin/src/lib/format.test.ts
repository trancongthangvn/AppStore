import { test } from 'node:test';
import assert from 'node:assert/strict';
import { fold, formatDateTime, formatMoney, relativeTime, vnDay } from './format.ts';

test('fold bỏ dấu và hoa thường', () => {
  assert.equal(fold('Trần Đức'), 'tran duc');
  assert.ok(fold('Tài chính').includes('tai chinh'));
});
test('ngày giờ theo giờ Việt Nam', () => {
  assert.equal(formatDateTime('2026-12-03T17:30:00Z'), '04/12/2026 00:30');
  assert.equal(vnDay('2026-12-03T17:30:00Z'), '2026-12-04');
  assert.equal(formatDateTime('hỏng'), '');
});
test('tiền và thời gian tương đối', () => {
  assert.equal(formatMoney(0), 'Miễn phí');
  assert.match(formatMoney(1250000), /1\.250\.000/);
  const now = Date.parse('2026-12-03T10:00:00Z');
  assert.equal(relativeTime('2026-12-03T09:57:00Z', now), '3 phút trước');
  assert.equal(relativeTime('2026-12-03T10:00:00Z', now), 'vừa xong');
});
