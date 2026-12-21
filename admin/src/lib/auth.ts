import { createHmac, randomBytes, scryptSync, timingSafeEqual } from 'node:crypto';
import { cookies, headers } from 'next/headers';
import { db, type User } from './db';
import { accessDenied } from './access';

export const COOKIE = 'as_session';
const TTL_MS = 30 * 24 * 3600 * 1000;
const SECRET = process.env.AUTH_SECRET ?? 'dev-only-secret-change-me';

export function hashPassword(password: string): string {
  const salt = randomBytes(16).toString('hex');
  return `${salt}:${scryptSync(password, salt, 64).toString('hex')}`;
}

export function verifyPassword(password: string, stored: string): boolean {
  const [salt, hash] = stored.split(':');
  if (!salt || !hash) return false;
  const a = Buffer.from(hash, 'hex');
  const b = scryptSync(password, salt, 64);
  return a.length === b.length && timingSafeEqual(a, b);
}

const b64 = (s: string) => Buffer.from(s).toString('base64url');
const sign = (p: string) => createHmac('sha256', SECRET).update(p).digest('base64url');

export function signToken(userId: string, now = Date.now()): string {
  const payload = b64(JSON.stringify({ sub: userId, exp: now + TTL_MS }));
  return `${payload}.${sign(payload)}`;
}

export function verifyToken(token: string, now = Date.now()): string | null {
  const [payload, sig] = token.split('.');
  if (!payload || !sig) return null;
  const expected = sign(payload);
  if (sig.length !== expected.length || !timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) return null;
  try {
    const { sub, exp } = JSON.parse(Buffer.from(payload, 'base64url').toString());
    return exp > now ? sub : null;
  } catch { return null; }
}

export function publicUser(u: User) {
  return { id: u.id, name: u.name, email: u.email, role: u.role, createdAt: u.createdAt, accessUntil: u.accessUntil ?? '', dailyFrom: u.dailyFrom ?? '', dailyTo: u.dailyTo ?? '' };
}

/** Người dùng theo token (Bearer cho app iOS, cookie cho web), chưa kiểm tra khung thời gian. */
export async function sessionUser(): Promise<User | null> {
  const bearer = (await headers()).get('authorization')?.replace(/^Bearer\s+/i, '');
  const token = bearer || (await cookies()).get(COOKIE)?.value;
  if (!token) return null;
  const id = verifyToken(token);
  if (!id) return null;
  const u = db.find('users', id);
  return u && !u.disabled ? u : null;
}

/** Người dùng hiện tại, chỉ khi còn trong khung thời gian truy cập. Ghi lần truy cập cuối (tối đa 1 phút/lần). */
export async function currentUser(): Promise<User | null> {
  const u = await sessionUser();
  if (!u || accessDenied(u)) return null;
  if (!u.lastSeenAt || Date.now() - Date.parse(u.lastSeenAt) > 60_000) db.update('users', u.id, { lastSeenAt: new Date().toISOString() });
  return u;
}

export async function requireAdmin(): Promise<User | null> {
  const u = await currentUser();
  return u && u.role === 'admin' ? u : null;
}
