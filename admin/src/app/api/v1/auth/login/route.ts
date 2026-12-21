import { db } from '@/lib/db';
import { COOKIE, publicUser, signToken, verifyPassword } from '@/lib/auth';
import { body, fail, ok } from '@/lib/http';
import { lockedMinutes, recordFailure, recordSuccess } from '@/lib/ratelimit';
import { accessDenied } from '@/lib/access';
import { LOGIN_FAILED, normalizeEmail, validateLogin } from '@/lib/validation';

export async function POST(req: Request) {
  const b = await body<{ email: string; password: string; remember: boolean }>(req);
  const err = validateLogin(b);
  if (err) return fail(err);
  const email = normalizeEmail(b.email!);
  const key = `${email}|${req.headers.get('x-forwarded-for') ?? 'local'}`;
  const wait = lockedMinutes(key);
  if (wait > 0) return fail(`Sai mật khẩu quá nhiều lần. Thử lại sau ${wait} phút hoặc liên hệ quản trị viên.`, 429);
  const user = db.list('users').find((u) => u.email === email);
  if (!user || !verifyPassword(b.password!, user.passwordHash)) { recordFailure(key); return fail(LOGIN_FAILED, 401); }
  recordSuccess(key);
  if (user.disabled) return fail('Tài khoản đã bị khóa. Liên hệ quản trị viên.', 403);
  const why = accessDenied(user);
  if (why) return fail(why, 403);
  const token = signToken(user.id);
  const res = ok({ token, user: publicUser(user) });
  // "Ghi nhớ đăng nhập" (mặc định bật): giữ 30 ngày; tắt = cookie phiên, mất khi đóng trình duyệt.
  res.cookies.set(COOKIE, token, { httpOnly: true, sameSite: 'lax', path: '/', ...(b.remember === false ? {} : { maxAge: 30 * 24 * 3600 }) });
  return res;
}
