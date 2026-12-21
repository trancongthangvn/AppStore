import { sessionUser } from '@/lib/auth';
import { accessDenied } from '@/lib/access';
import { appForClient, entitledApps } from '@/lib/entitlements';
import { fail, ok } from '@/lib/http';

/** Custom App người dùng hiện tại được dùng (kèm thông tin chi tiết admin đã chỉnh). 401/403 như /auth/me. */
export async function GET() {
  const u = await sessionUser();
  if (!u) return fail('Chưa đăng nhập.', 401);
  const why = accessDenied(u);
  if (why) return fail(why, 403);
  return ok({ apps: entitledApps(u).map(appForClient) });
}
