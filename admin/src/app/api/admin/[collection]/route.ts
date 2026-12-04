import { validateAccess } from '@/lib/access';
import { db } from '@/lib/db';
import { hashPassword, requireAdmin } from '@/lib/auth';
import { listFor, strip } from '@/lib/enrich';
import { body, fail, ok } from '@/lib/http';
import { resourceByName } from '@/lib/schema';
import { cleanCustomApps } from '@/lib/entitlements';
import { normalizeEmail, validateRegister } from '@/lib/validation';

export async function GET(_: Request, { params }: { params: Promise<{ collection: string }> }) {
  if (!(await requireAdmin())) return fail('Bạn không có quyền xem mục này.', 403);
  const { collection } = await params;
  if (!resourceByName(collection)) return fail('Không tìm thấy.', 404);
  return ok(listFor(collection as 'apps'));
}

export async function POST(req: Request, { params }: { params: Promise<{ collection: string }> }) {
  if (!(await requireAdmin())) return fail('Bạn không có quyền thực hiện thao tác này.', 403);
  const { collection } = await params;
  const res = resourceByName(collection);
  if (!res || !res.canCreate) return fail('Không tìm thấy.', 404);
  const b = (await body<Record<string, unknown>>(req)) as Record<string, unknown>;
  if (collection === 'users') {
    const bad = validateAccess(b);
    if (bad) return fail(bad);
    const err = validateRegister({ name: String(b.name ?? ''), email: String(b.email ?? ''), password: String(b.password ?? '') });
    if (err) return fail(err);
    const email = normalizeEmail(String(b.email));
    if (db.list('users').some((u) => u.email === email)) return fail('Email này đã được đăng ký.', 409);
    const u = db.insert('users', { name: String(b.name).trim(), email, passwordHash: hashPassword(String(b.password)), role: b.role === 'admin' ? 'admin' : 'user', disabled: !!b.disabled, createdAt: new Date().toISOString(), accessFrom: String(b.accessFrom ?? ''), accessUntil: String(b.accessUntil ?? ''), dailyFrom: String(b.dailyFrom ?? ''), dailyTo: String(b.dailyTo ?? ''), customApps: cleanCustomApps(b.customApps) });
    return ok(strip(u as unknown as Record<string, unknown>), 201);
  }
  return fail('Không tìm thấy.', 404);
}
