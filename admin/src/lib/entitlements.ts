import { db, type AppRow, type User } from './db';

const split = (raw: unknown) => String(raw ?? '').split(',').map((s) => s.trim()).filter(Boolean);

/** Chuẩn hóa danh sách Custom App của người dùng: bỏ trùng, bỏ mã không tồn tại. */
export function cleanCustomApps(raw: unknown): string {
  const known = new Set(db.list('apps').map((a) => a.id));
  return [...new Set(split(raw))].filter((id) => known.has(id)).join(',');
}

/** Custom App người này được dùng (đang bật). Quản trị viên được dùng tất cả để kiểm thử. */
export function entitledApps(u: User): AppRow[] {
  const on = db.list('apps').filter((a) => a.status === 'published');
  if (u.role === 'admin') return on;
  const ids = new Set(split(u.customApps));
  return on.filter((a) => ids.has(a.id));
}

/** Dạng gửi cho app iOS (khớp CustomAppsCatalog: id = UUID cố định, trackId = app thật bị thay). */
export function appForClient(a: AppRow) {
  return {
    id: a.id, trackId: a.trackId, name: a.name, subtitle: a.subtitle, developer: a.developer, category: a.category, version: a.version,
    testflightJoin: a.testflightJoin, iconURL: a.iconURL, screenshotURLs: a.screenshotURLs.split('\n').map((x) => x.trim()).filter(Boolean),
    description: a.description, whatsNew: a.whatsNew, ageRating: a.ageRating, sizeText: a.sizeText, languageText: a.languageText,
    rating: a.rating, ratingCountText: a.ratingCountText,
  };
}
