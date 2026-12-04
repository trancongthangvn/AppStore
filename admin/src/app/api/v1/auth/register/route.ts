import { db } from '@/lib/db';
import { COOKIE, hashPassword, publicUser, signToken } from '@/lib/auth';
import { body, fail, ok } from '@/lib/http';
import { normalizeEmail, validateRegister } from '@/lib/validation';

export async function POST(req: Request) {
  const b = await body<{ name: string; email: string; password: string; confirm: string; remember: boolean }>(req);
  const err = validateRegister(b);
  if (err) return fail(err);
  const email = normalizeEmail(b.email!);
  if (db.list('users').some((u) => u.email === email)) return fail('Email này đã được đăng ký.', 409);
  const user = db.insert('users', { name: b.name!.trim(), email, passwordHash: hashPassword(b.password!), role: 'user', disabled: false, createdAt: new Date().toISOString() });
  const token = signToken(user.id);
  const res = ok({ token, user: publicUser(user) }, 201);
  res.cookies.set(COOKIE, token, { httpOnly: true, sameSite: 'lax', path: '/', ...(b.remember === false ? {} : { maxAge: 30 * 24 * 3600 }) });
  return res;
}
