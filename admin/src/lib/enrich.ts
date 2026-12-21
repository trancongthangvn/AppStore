import { db, type CollectionName } from './db';
import { vnDay } from './format';

type Row = Record<string, unknown>;
const strip = (row: Row): Row => { const { passwordHash: _p, ...rest } = row; return rest; };

/** Bản ghi gửi cho trang quản trị: bỏ băm mật khẩu, thêm tên đọc được (app, người dùng) để bảng không hiện mã. */
export function listFor(collection: CollectionName): Row[] {
  return db.list(collection).map((r) => {
    const row = strip(r as unknown as Row);
    if (collection === 'users') {
      const u = r as unknown as { role: string; accessFrom?: string; accessUntil?: string; dailyFrom?: string; dailyTo?: string };
      const day = vnDay(new Date().toISOString());
      row.accessState = u.role === 'admin' ? 'open' : u.accessUntil && day > u.accessUntil ? 'expired' : u.accessFrom && day < u.accessFrom ? 'upcoming' : u.accessUntil || u.accessFrom || (u.dailyFrom && u.dailyTo) ? 'limited' : 'open';
    }
    if (collection === 'users') row.customCount = row.role === 'admin' ? -1 : String(row.customApps ?? '').split(',').filter(Boolean).length;
    return row;
  });
}

export { strip };
