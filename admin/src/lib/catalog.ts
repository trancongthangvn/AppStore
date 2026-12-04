import { existsSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import type { AppRow } from './db';

/** Danh mục Custom App của bản dựng iOS: nguồn duy nhất. App mới thêm vào đây tự hiện trong admin. */
const SWIFT = process.env.CATALOG_SWIFT ?? join(process.cwd(), '..', 'Core', 'Store', 'CustomAppsCatalog.swift');
const FALLBACK = join(process.cwd(), 'data', 'custom-apps.json');

const STR = '"((?:[^"\\\\]|\\\\.)*)"';
const un = (s: string) => { try { return JSON.parse(`"${s}"`) as string; } catch { return s; } };
const pick = (b: string, k: string) => { const m = b.match(new RegExp(`\\n\\s+${k}: ${STR}`)); return m ? un(m[1]) : ''; };
const num = (b: string, k: string) => { const m = b.match(new RegExp(`\\n\\s+${k}: ([\\d_.]+)`)); return m ? Number(m[1].replace(/_/g, '')) : 0; };

export function catalogMtime(): number {
  try { return existsSync(/*turbopackIgnore: true*/ SWIFT) ? statSync(/*turbopackIgnore: true*/ SWIFT).mtimeMs : 0; } catch { return 0; }
}

function parseSwift(src: string): AppRow[] {
  const all = src.slice(src.indexOf('static let allPlacements'));
  return all.split('CustomAppPlacement(\n            app: AppItem(').slice(1).map((b, i) => {
    const shots = (b.match(/screenshotURLs: \[([\s\S]*?)\]\.compactMap/) || [])[1] ?? '';
    return {
      id: (b.match(/UUID\(uuidString: "([^"]+)"/) || [])[1] ?? '',
      trackId: num(b, 'trackId'), name: pick(b, 'name'), subtitle: pick(b, 'subtitle'), developer: pick(b, 'developer'), category: pick(b, 'category'),
      iconURL: (b.match(/iconURL: URL\(string: "([^"]*)"/) || [])[1] ?? '',
      screenshotURLs: [...shots.matchAll(/"([^"]+)"/g)].map((m) => m[1]).join('\n'),
      description: pick(b, 'description'), whatsNew: pick(b, 'whatsNew'), ageRating: pick(b, 'ageRating'), sizeText: pick(b, 'sizeText'),
      languageText: pick(b, 'languageText'), rating: num(b, 'rating'), ratingCountText: pick(b, 'ratingCountText'), version: pick(b, 'version'),
      testflightJoin: (b.match(/\.testFlight\(join: "([^"]*)"/) || [])[1] ?? '', status: 'published' as const, order: i,
    };
  }).filter((a) => a.id && a.name);
}

/** Custom App trong bản dựng hiện tại (đọc thẳng Swift; không có thì dùng bản chụp JSON). */
export function catalogApps(): AppRow[] {
  if (catalogMtime()) { const r = parseSwift(readFileSync(/*turbopackIgnore: true*/ SWIFT, 'utf8')); if (r.length) return r; }
  const j = JSON.parse(readFileSync(/*turbopackIgnore: true*/ FALLBACK, 'utf8')) as (Omit<AppRow, 'screenshotURLs' | 'status'> & { screenshotURLs: string[] })[];
  return j.map((c) => ({ ...c, screenshotURLs: c.screenshotURLs.join('\n'), status: 'published' as const }));
}
