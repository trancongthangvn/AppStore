import { publicUser, sessionUser } from '@/lib/auth';
import { accessDenied } from '@/lib/access';
import { db } from '@/lib/db';
import { fail, ok } from '@/lib/http';
export async function GET() {
  const u = await sessionUser();
  if (!u) return fail('Chưa đăng nhập.', 401);
  const why = accessDenied(u);
  if (why) return fail(why, 403);
  if (!u.lastSeenAt || Date.now() - Date.parse(u.lastSeenAt) > 60_000) db.update('users', u.id, { lastSeenAt: new Date().toISOString() });
  return ok({ user: publicUser(u) });
}
