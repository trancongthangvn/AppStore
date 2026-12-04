// Khóa tạm khi sai mật khẩu nhiều lần (DKHOA): theo TÀI KHOẢN + IP, trong bộ nhớ tiến trình.
const MAX_FAILS = 5;
const LOCK_MS = 15 * 60 * 1000;
type Entry = { fails: number; lockedUntil: number };
const map = new Map<string, Entry>();

export function lockedMinutes(key: string, now = Date.now()): number {
  const e = map.get(key);
  if (!e || e.lockedUntil <= now) return 0;
  return Math.ceil((e.lockedUntil - now) / 60000);
}

export function recordFailure(key: string, now = Date.now()): void {
  const e = map.get(key) ?? { fails: 0, lockedUntil: 0 };
  e.fails += 1;
  if (e.fails >= MAX_FAILS) { e.lockedUntil = now + LOCK_MS; e.fails = 0; }
  map.set(key, e);
}

export function recordSuccess(key: string): void { map.delete(key); }

export function resetAll(): void { map.clear(); }
