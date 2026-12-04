import { db } from '@/lib/db';
import { currentUser, hashPassword, verifyPassword } from '@/lib/auth';
import { body, fail, ok } from '@/lib/http';
import { validateNewPassword } from '@/lib/validation';

export async function POST(req: Request) {
  const user = await currentUser();
  if (!user) return fail('Chưa đăng nhập.', 401);
  const { current, next } = await body<{ current: string; next: string }>(req);
  const err = validateNewPassword(current ?? '', next ?? '');
  if (err) return fail(err);
  if (!verifyPassword(current!, user.passwordHash)) return fail('Mật khẩu hiện tại không đúng.', 403);
  db.update('users', user.id, { passwordHash: hashPassword(next!) });
  return ok({ ok: true });
}
