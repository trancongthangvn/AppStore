import { test } from 'node:test';
import assert from 'node:assert/strict';
import { validateRegister, validateLogin, normalizeEmail } from './validation.ts';

test('register rules', () => {
  assert.equal(validateRegister({ name: 'Hà Khánh', email: 'a@b.co', password: '12345678' }), null);
  assert.equal(validateRegister({ name: 'A', email: '1', password: '1' }), null); // tối giản: 1/1
  assert.match(validateRegister({ name: '', email: 'a@b.co', password: '1' })!, /họ tên/);
  assert.match(validateRegister({ name: 'Hà', email: ' ', password: '1' })!, /email/i);
  assert.match(validateRegister({ name: 'Hà', email: 'a@b.co', password: '' })!, /mật khẩu/i);
});
test('login rules + normalize', () => {
  assert.equal(validateLogin({ email: ' A@B.CO ', password: 'x' }), null);
  assert.equal(normalizeEmail(' A@B.CO '), 'a@b.co');
  assert.ok(validateLogin({ email: 'a@b.co', password: '' }));
  assert.equal(validateLogin({ email: '1', password: '1' }), null);
  assert.ok(validateLogin({ email: '  ', password: '1' }));
});

import { validateNewPassword } from './validation.ts';
test('nhập lại mật khẩu + đổi mật khẩu', () => {
  assert.match(validateRegister({ name: 'Hà', email: 'a@b.co', password: '12345678', confirm: '1234567' })!, /không khớp/);
  assert.equal(validateRegister({ name: 'Hà', email: 'a@b.co', password: '12345678', confirm: '12345678' }), null);
  assert.match(validateNewPassword('', 'abcdefgh')!, /hiện tại/);
  assert.match(validateNewPassword('x', '')!, /mật khẩu mới/);
  assert.match(validateNewPassword('abcdefgh', 'abcdefgh')!, /khác/);
  assert.equal(validateNewPassword('1', 'abcdefgh', 'abcdefgh'), null);
});
