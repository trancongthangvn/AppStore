import { COOKIE } from '@/lib/auth';
import { ok } from '@/lib/http';
export async function POST() {
  const res = ok({ ok: true });
  res.cookies.set(COOKIE, '', { httpOnly: true, path: '/', maxAge: 0 });
  return res;
}
