// Khung thời gian truy cập của khách: từ ngày, đến ngày (gồm cả ngày đó) và giờ được dùng mỗi ngày, tính theo giờ Việt Nam.
// Quản trị viên không bị giới hạn để không tự khóa mình.
import { vnDay } from './format.ts';

export type AccessWindow = { role?: string; accessFrom?: string; accessUntil?: string; dailyFrom?: string; dailyTo?: string };

const DATE = /^\d{4}-\d{2}-\d{2}$/;
const TIME = /^([01]\d|2[0-3]):[0-5]\d$/;
const fmtDay = (d: string) => `${d.slice(8)}/${d.slice(5, 7)}/${d.slice(0, 4)}`;

export function vnTime(iso: string): string {
  const p = Object.fromEntries(new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Ho_Chi_Minh', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(new Date(iso)).map((x) => [x.type, x.value]));
  return `${p.hour}:${p.minute}`;
}

/** Trả về lý do bị chặn, hoặc null nếu được vào. */
export function accessDenied(u: AccessWindow, nowIso = new Date().toISOString()): string | null {
  if (u.role === 'admin') return null;
  const day = vnDay(nowIso), time = vnTime(nowIso);
  if (u.accessFrom && day < u.accessFrom) return `Tài khoản chỉ được dùng từ ngày ${fmtDay(u.accessFrom)}.`;
  if (u.accessUntil && day > u.accessUntil) return `Tài khoản đã hết hạn truy cập từ ngày ${fmtDay(u.accessUntil)}. Liên hệ quản trị viên để gia hạn.`;
  const a = u.dailyFrom, b = u.dailyTo;
  if (a && b && a !== b) {
    const inside = a < b ? time >= a && time < b : time >= a || time < b; // a > b: qua nửa đêm
    if (!inside) return `Tài khoản chỉ được dùng trong khung giờ ${a} – ${b} mỗi ngày.`;
  }
  return null;
}

/** Kiểm tra dữ liệu quản trị nhập; trả về lỗi đầu tiên. */
export function validateAccess(p: Record<string, unknown>): string | null {
  const s = (k: string) => String(p[k] ?? '').trim();
  for (const [k, label] of [['accessFrom', 'Dùng từ ngày'], ['accessUntil', 'Hết hạn ngày']] as const) if (s(k) && !DATE.test(s(k))) return `${label} không hợp lệ.`;
  for (const [k, label] of [['dailyFrom', 'Giờ bắt đầu'], ['dailyTo', 'Giờ kết thúc']] as const) if (s(k) && !TIME.test(s(k))) return `${label} không hợp lệ.`;
  if (s('accessFrom') && s('accessUntil') && s('accessUntil') < s('accessFrom')) return 'Ngày hết hạn phải sau ngày bắt đầu.';
  if (!!s('dailyFrom') !== !!s('dailyTo')) return 'Nhập đủ cả giờ bắt đầu và giờ kết thúc, hoặc để trống cả hai.';
  return null;
}
