import { db, type CollectionName } from '@/lib/db';
import { hashPassword, requireAdmin } from '@/lib/auth';
import { strip } from '@/lib/enrich';
import { body, fail, ok } from '@/lib/http';
import { resourceByName } from '@/lib/schema';
import { normalizeEmail } from '@/lib/validation';
import { validateAccess } from '@/lib/access';
import { cleanCustomApps } from '@/lib/entitlements';

type P = { params: Promise<{ collection: string; id: string }> };

export async function PATCH(req: Request, { params }: P) {
  const admin = await requireAdmin();
  if (!admin) return fail('Bạn không có quyền thực hiện thao tác này.', 403);
  const { collection, id } = await params;
  const res = resourceByName(collection);
  if (!res || !res.canEdit) return fail('Không tìm thấy.', 404);
  const before = db.find(collection as CollectionName, id);
  if (!before) return fail('Không tìm thấy.', 404);
  const b = (await body<Record<string, unknown>>(req)) as Record<string, unknown>;
  const patch: Record<string, unknown> = { ...b };
  delete patch.id; delete patch.createdAt; delete patch.passwordHash;
  if (collection === 'apps') { delete patch.trackId; if (patch.status !== 'published' && patch.status !== 'hidden') delete patch.status; }
  for (const f of res.fields) if (f.required && f.key in patch && !String(patch[f.key] ?? '').trim()) return fail(`Vui lòng nhập: ${f.label}.`);
  if (collection === 'users') {
    if (id === admin.id && (b.disabled === true || b.role === 'user')) return fail('Không thể tự khóa hoặc hạ quyền chính mình.');
    if (typeof b.password === 'string' && b.password) {
      if (b.password.length < 8) return fail('Mật khẩu cần ít nhất 8 ký tự.');
      patch.passwordHash = hashPassword(b.password);
    }
    delete patch.password; delete patch.lastSeenAt;
    if ('customApps' in patch) patch.customApps = cleanCustomApps(patch.customApps);
    const bad = validateAccess({ ...(before as unknown as Record<string, unknown>), ...patch });
    if (bad) return fail(bad);
    if (typeof patch.email === 'string') {
      patch.email = normalizeEmail(patch.email);
      if (db.list('users').some((u) => u.email === patch.email && u.id !== id)) return fail('Email này đã được đăng ký.', 409);
    }
  }
  const r = db.update(collection as CollectionName, id, patch as never);
  if (!r) return fail('Không tìm thấy.', 404);
  return ok(strip(r as unknown as Record<string, unknown>));
}

export async function DELETE(_: Request, { params }: P) {
  const admin = await requireAdmin();
  if (!admin) return fail('Bạn không có quyền thực hiện thao tác này.', 403);
  const { collection, id } = await params;
  const res = resourceByName(collection);
  if (!res || !res.canEdit) return fail('Không tìm thấy.', 404);
  const row = db.find(collection as CollectionName, id) as unknown as Record<string, unknown> | undefined;
  if (!row) return fail('Không tìm thấy.', 404);
  if (collection === 'users' && id === admin.id) return fail('Không thể xóa chính mình.');
  if (collection === 'apps') return fail('Không xóa được Custom App. Hãy chuyển sang Đang tắt.');
  db.remove(collection as CollectionName, id);
  return ok({ ok: true });
}
