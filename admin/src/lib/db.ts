import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { randomUUID } from 'node:crypto';
import { dirname, join } from 'node:path';
import { randomBytes, scryptSync } from 'node:crypto';
import { catalogApps, catalogMtime } from './catalog';

export type User = { id: string; name: string; email: string; passwordHash: string; role: 'admin' | 'user'; disabled: boolean; createdAt: string; accessFrom?: string; accessUntil?: string; dailyFrom?: string; dailyTo?: string; lastSeenAt?: string; customApps?: string };
export type AppRow = { id: string; trackId: number; name: string; subtitle: string; developer: string; category: string; version: string; testflightJoin: string; iconURL: string; screenshotURLs: string; description: string; whatsNew: string; ageRating: string; sizeText: string; languageText: string; rating: number; ratingCountText: string; status: 'published' | 'hidden'; order: number };
export type Collections = { users: User; apps: AppRow };
export type CollectionName = keyof Collections;
type Data = { [K in CollectionName]: Collections[K][] };

const FILE = process.env.DB_FILE ?? join(process.cwd(), 'data', 'db.json');

function seedHash(password: string) {
  const salt = randomBytes(16).toString('hex');
  return `${salt}:${scryptSync(password, salt, 64).toString('hex')}`;
}

function customRows(): AppRow[] { return catalogApps(); }

function seed(): Data {
  const now = new Date().toISOString();
  const apps = customRows();
  return {
    users: [{ id: randomUUID(), name: 'Quản trị viên', email: process.env.ADMIN_EMAIL ?? 'admin@appstore.local', passwordHash: seedHash(process.env.ADMIN_PASSWORD ?? 'admin12345'), role: 'admin', disabled: false, createdAt: now }],
    apps,
  };
}

let cache: Data | null = null;
let seenCatalog = 0;
/** Đồng bộ: app mới trong danh mục iOS tự thêm vào admin (giữ nguyên chỉnh sửa của admin ở app cũ). */
function syncCatalog(d: Data) {
  const m = catalogMtime();
  if (m === seenCatalog) return;
  seenCatalog = m;
  const have = new Set(d.apps.map((a) => a.id));
  const add = catalogApps().filter((f) => !have.has(f.id));
  if (add.length) { d.apps.push(...add); save(); }
}
function load(): Data {
  if (cache) { syncCatalog(cache); return cache; }
  if (existsSync(/*turbopackIgnore: true*/ FILE)) cache = JSON.parse(readFileSync(/*turbopackIgnore: true*/ FILE, 'utf8')) as Data;
  else { cache = seed(); save(); }
  ensureDemo(cache!);
  return cache!;
}

/** Tài khoản demo cố định: đăng nhập "1" / mật khẩu "1" (quản trị). Thêm nếu chưa có, không đụng tài khoản khác. */
function ensureDemo(d: Data) {
  // Thu gọn: bỏ các bộ sưu tập cũ; nạp lại 13 Custom App nếu dữ liệu còn dạng cũ (chưa có id gốc / trường chi tiết).
  for (const k of ['banners', 'today', 'shelves', 'downloads', 'reviews', 'audit']) delete (d as unknown as Record<string, unknown>)[k];
  const fresh = customRows();
  if (!d.apps.length || d.apps.some((a) => typeof (a as { screenshotURLs?: unknown }).screenshotURLs !== 'string')) { d.apps = fresh; save(); }
  else {
    const have = new Set(d.apps.map((a) => a.id));
    const missing = fresh.filter((f) => !have.has(f.id));
    if (missing.length) { d.apps.push(...missing); save(); }
  }
  if (d.users.some((u) => u.email === '1')) return;
  d.users.push({ id: randomUUID(), name: 'Demo', email: '1', passwordHash: seedHash('1'), role: 'admin', disabled: false, createdAt: new Date().toISOString() });
  save();
}
function save() {
  mkdirSync(dirname(FILE), { recursive: true });
  const tmp = `${FILE}.${process.pid}.tmp`;
  writeFileSync(tmp, JSON.stringify(cache, null, 2));
  renameSync(tmp, FILE);
}

export const db = {
  list<K extends CollectionName>(c: K): Collections[K][] { return load()[c] as Collections[K][]; },
  find<K extends CollectionName>(c: K, id: string): Collections[K] | undefined { return (load()[c] as Collections[K][]).find((r) => r.id === id); },
  insert<K extends CollectionName>(c: K, row: Omit<Collections[K], 'id'>): Collections[K] {
    const full = { ...row, id: randomUUID() } as Collections[K];
    (load()[c] as Collections[K][]).push(full); save(); return full;
  },
  update<K extends CollectionName>(c: K, id: string, patch: Partial<Collections[K]>): Collections[K] | undefined {
    const r = this.find(c, id); if (!r) return undefined;
    Object.assign(r, patch, { id }); save(); return r;
  },
  remove(c: CollectionName, id: string): boolean {
    const arr = load()[c] as { id: string }[]; const i = arr.findIndex((r) => r.id === id);
    if (i < 0) return false; arr.splice(i, 1); save(); return true;
  },
};
