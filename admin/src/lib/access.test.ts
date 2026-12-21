import { test } from 'node:test';
import assert from 'node:assert/strict';
import { accessDenied, validateAccess } from './access.ts';

// 05:00Z = 12:00 giờ VN
const noon = '2026-12-03T05:00:00Z';
test('không giới hạn thì được vào', () => assert.equal(accessDenied({ role: 'user' }, noon), null));
test('quản trị không bị chặn', () => assert.equal(accessDenied({ role: 'admin', accessUntil: '2020-01-01' }, noon), null));
test('hết hạn theo ngày, gồm cả ngày cuối', () => {
  assert.equal(accessDenied({ role: 'user', accessUntil: '2026-12-03' }, noon), null);
  assert.match(accessDenied({ role: 'user', accessUntil: '2026-12-02' }, noon)!, /hết hạn/);
});
test('chưa tới ngày bắt đầu', () => assert.match(accessDenied({ role: 'user', accessFrom: '2026-12-04' }, noon)!, /từ ngày 04\/12\/2026/));
test('khung giờ trong ngày', () => {
  assert.equal(accessDenied({ role: 'user', dailyFrom: '08:00', dailyTo: '22:00' }, noon), null);
  assert.match(accessDenied({ role: 'user', dailyFrom: '13:00', dailyTo: '22:00' }, noon)!, /13:00/);
});
test('khung giờ qua nửa đêm', () => {
  assert.equal(accessDenied({ role: 'user', dailyFrom: '22:00', dailyTo: '06:00' }, '2026-12-03T16:00:00Z'), null); // 23:00 VN
  assert.ok(accessDenied({ role: 'user', dailyFrom: '22:00', dailyTo: '06:00' }, noon));
});
test('kiểm tra dữ liệu nhập', () => {
  assert.equal(validateAccess({}), null);
  assert.ok(validateAccess({ accessUntil: '03/12/2026' }));
  assert.ok(validateAccess({ accessFrom: '2026-12-05', accessUntil: '2026-12-01' }));
  assert.ok(validateAccess({ dailyFrom: '08:00' }));
  assert.equal(validateAccess({ dailyFrom: '08:00', dailyTo: '22:30' }), null);
});
