'use client';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { usePathname, useRouter, useSearchParams } from 'next/navigation';
import type { Field, Resource, Stat, Tone } from '@/lib/schema';
import { fold, formatDateTime, formatMoney, relativeTime, vnDay } from '@/lib/format';
import RecordSheet, { resetAppCache, type Row } from './RecordSheet';
import { Icon, Select, useConfirm, useToast } from './ui';

const SIZES = [20, 50, 100];
const empty = (x: unknown) => x === '' || x === null || x === undefined;

function matchStat(r: Row, s: Stat): boolean {
  if (!s.key) return true;
  const x = r[s.key];
  if (s.today) return typeof x === 'string' && vnDay(x) === vnDay(new Date().toISOString());
  if (s.lte !== undefined) return Number(x) <= s.lte;
  if (s.notEmpty) return !empty(x);
  if (s.equals === '') return empty(x);
  return x === s.equals;
}

function cmp(a: unknown, b: unknown): number {
  if (typeof a === 'number' && typeof b === 'number') return a - b;
  if (typeof a === 'boolean' && typeof b === 'boolean') return Number(a) - Number(b);
  return String(a ?? '').localeCompare(String(b ?? ''), 'vi', { numeric: true, sensitivity: 'base' });
}

function Cell({ f, r, rs }: { f: Field; r: Row; rs: Resource }) {
  const v = f.shownAs ? r[f.shownAs] : r[f.key];
  if (f.type === 'bool') return v ? <span className="pill ok">Có</span> : <span className="plain">Không</span>;
  if (f.type === 'select') { const k = String(v ?? ''), lab = f.labels?.[k] ?? k; return f.tone?.[k] && f.tone[k] !== 'muted' ? <span className={`pill ${f.tone[k]}`}>{lab}</span> : <span className="plain">{lab}</span>; }
  if (f.type === 'datetime' && empty(v)) return <span className="sub">Chưa có</span>;
  if (f.type === 'datetime') return <span title={formatDateTime(String(v))}>{relativeTime(String(v))}</span>;
  if (f.type === 'date') return <>{empty(v) ? '' : String(v).split('-').reverse().join('/')}</>;
  if (f.type === 'money') return <>{formatMoney(Number(v) || 0)}</>;
  if (f.type === 'appRef') return empty(v) ? <span className="pill warn">Chưa gắn app</span> : <>{String(v)}</>;
  if (f.type === 'appRefs') return Number(v) < 0 ? <span className="plain">Tất cả (quản trị)</span> : Number(v) === 0 ? <span className="plain">Chỉ app thật</span> : <>{Number(v)} ứng dụng</>;
  if (f.key === rs.titleKey && rs.subKey && r[rs.subKey]) return <><b title={String(v)}>{String(v ?? '')}</b><span className="sub">{String(r[rs.subKey])}</span></>;
  return <span title={String(v ?? '')}>{String(v ?? '')}</span>;
}

export default function DataView({ resource }: { resource: Resource }) {
  const router = useRouter(); const path = usePathname(); const sp = useSearchParams();
  const toast = useToast(); const confirm = useConfirm();
  const [rows, setRows] = useState<Row[] | null>(null);
  const [error, setError] = useState<{ msg: string; code: number } | null>(null);
  const [editing, setEditing] = useState<Row | 'new' | null>(null);
  const [sel, setSel] = useState<Set<string>>(new Set());
  const allCols = resource.fields.filter((f) => f.list);
  // Bề rộng khung bảng; cột phụ (pri 3 rồi pri 2) tự ẩn khi không đủ chỗ cho phần còn lại, nên bảng không cần thanh trượt.
  const roRef = useRef<ResizeObserver | null>(null);
  const [twW, setTwW] = useState(0);
  const twRef = useCallback((el: HTMLDivElement | null) => {
    roRef.current?.disconnect(); roRef.current = null;
    if (!el) return;
    const ro = new ResizeObserver(() => setTwW(el.clientWidth)); ro.observe(el); setTwW(el.clientWidth); roRef.current = ro;
  }, []);
  const { cols, compact } = useMemo(() => {
    const need = (l: Field[]) => l.reduce((n, f) => n + (f.weight ?? 2) * 52, resource.canEdit ? 44 : 0);
    let l = allCols;
    while (twW > 0 && need(l) > twW) {
      const d = [...l].reverse().sort((a, b) => (b.pri ?? 0) - (a.pri ?? 0))[0];
      if (!d.pri) break;
      l = l.filter((f) => f !== d);
    }
    // Hẹp tới mức cột chính cũng không đủ chỗ: chuyển sang dạng thẻ thay vì cắt chữ hay thêm thanh trượt.
    return { cols: l, compact: twW > 0 && need(l) > twW };
  }, [allCols, twW, resource.canEdit]);

  // Trạng thái bảng nằm trong URL: F5 / chia sẻ link không mất tìm kiếm, lọc, sắp xếp, trang.
  const q = sp.get('q') ?? '';
  const stat = Number(sp.get('the') ?? 0) || 0;
  const [sk, sd] = (sp.get('sx') ?? `${resource.defaultSort.key}:${resource.defaultSort.dir}`).split(':');
  const size = SIZES.includes(Number(sp.get('kt'))) ? Number(sp.get('kt')) : 20;
  const page = Math.max(1, Number(sp.get('trang') ?? 1) || 1);
  const filters = Object.fromEntries(resource.filters.map((k) => [k, sp.get(`f.${k}`) ?? '']));
  const setParams = useCallback((patch: Record<string, string | null>) => {
    const n = new URLSearchParams(sp.toString());
    for (const [k, val] of Object.entries(patch)) { if (val === null || val === '') n.delete(k); else n.set(k, val); }
    if (!('trang' in patch)) n.delete('trang');
    router.replace(n.size ? `${path}?${n}` : path, { scroll: false });
  }, [sp, router, path]);

  const [qLocal, setQLocal] = useState(q);
  useEffect(() => setQLocal(q), [q]);
  useEffect(() => { const t = setTimeout(() => { if (qLocal !== q) setParams({ q: qLocal }); }, 300); return () => clearTimeout(t); }, [qLocal, q, setParams]);

  const load = useCallback(async () => {
    setError(null);
    const r = await fetch(`/api/admin/${resource.name}`).catch(() => null);
    if (!r) return setError({ msg: 'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.', code: 0 });
    if (r.status === 401) { router.replace(`/login?ve=${encodeURIComponent(path)}`); return; }
    if (r.status === 403) return setError({ msg: 'Bạn không có quyền xem mục này. Liên hệ quản trị viên.', code: 403 });
    if (!r.ok) return setError({ msg: 'Máy chủ gặp lỗi. Thử lại sau ít phút.', code: r.status });
    setRows(await r.json());
  }, [resource.name, router, path]);
  useEffect(() => { setRows(null); setSel(new Set()); load(); }, [load]);

  const options = useMemo(() => Object.fromEntries(resource.filters.map((k) => {
    const f = resource.fields.find((x) => x.key === k)!;
    const opts = f.type === 'bool' ? ['true', 'false'] : f.options ?? [...new Set((rows ?? []).map((r) => String(r[k] ?? '')).filter(Boolean))].sort((a, b) => a.localeCompare(b, 'vi'));
    return [k, { f, opts }];
  })), [resource, rows]);

  const counts = useMemo(() => resource.stats.map((s) => (rows ?? []).filter((r) => matchStat(r, s)).length), [resource, rows]);
  const filtered = useMemo(() => {
    const st = resource.stats[stat] ?? resource.stats[0];
    const needle = fold(q.trim());
    const out = (rows ?? []).filter((r) => matchStat(r, st)
      && resource.filters.every((k) => !filters[k] || String(r[k]) === filters[k])
      && (!needle || allCols.some((f) => fold(String((f.shownAs ? r[f.shownAs] : r[f.key]) ?? '')).includes(needle) || (resource.subKey && fold(String(r[resource.subKey] ?? '')).includes(needle)))));
    const dir = sd === 'desc' ? -1 : 1;
    return out.sort((a, b) => dir * cmp(a[sk], b[sk]));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [rows, q, stat, sk, sd, JSON.stringify(filters)]);
  const pages = Math.max(1, Math.ceil(filtered.length / size));
  const cur = Math.min(page, pages);
  const view = filtered.slice((cur - 1) * size, cur * size);
  const anyFilter = !!q || stat > 0 || Object.values(filters).some(Boolean);
  const clearAll = () => { setQLocal(''); router.replace(path, { scroll: false }); };

  const exportCsv = (list: Row[]) => {
    const esc = (x: unknown) => `"${String(x ?? '').replace(/"/g, '""')}"`;
    const fs = resource.fields.filter((f) => f.type !== 'password');
    const lines = [fs.map((f) => esc(f.label)).join(',')];
    for (const r of list) lines.push(fs.map((f) => esc(f.type === 'datetime' ? formatDateTime(String(r[f.key])) : f.shownAs && f.type !== 'appRefs' ? r[f.shownAs] : f.labels?.[String(r[f.key])] ?? r[f.key])).join(','));
    const url = URL.createObjectURL(new Blob(['﻿' + lines.join('\r\n')], { type: 'text/csv;charset=utf-8' }));
    const a = document.createElement('a'); a.href = url; a.download = `${resource.name}-${vnDay(new Date().toISOString())}.csv`; a.click(); URL.revokeObjectURL(url);
  };

  async function removeOne(r: Row, fromSheet = false) {
    const ok = await confirm({ title: `Xóa ${resource.singular} “${String(r[resource.titleKey] ?? '')}”?`, message: resource.name === 'users' ? 'Người dùng sẽ không đăng nhập được nữa. Không thể hoàn tác.' : 'Mục này sẽ biến mất khỏi app ở lần mở tiếp theo.', confirmLabel: 'Xóa', destructive: true });
    if (!ok) return;
    const res = await fetch(`/api/admin/${resource.name}/${r.id}`, { method: 'DELETE' }).catch(() => null);
    if (!res || !res.ok) return toast({ kind: 'bad', text: res ? (await res.json().catch(() => ({}))).error ?? 'Không xóa được.' : 'Mất kết nối, chưa xóa được.' });
    if (fromSheet) setEditing(null);
    setRows((p) => (p ?? []).filter((x) => x.id !== r.id)); resetAppCache();
    const undoable = resource.canCreate && resource.name !== 'users';
    toast({ kind: 'ok', text: `Đã xóa ${resource.singular}.`, action: undoable ? { label: 'Hoàn tác', run: async () => {
      const { id: _i, appName: _a, appCount: _c, ...rest } = r; void _i; void _a; void _c;
      const back = await fetch(`/api/admin/${resource.name}`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(rest) });
      if (back.ok) { toast({ kind: 'ok', text: 'Đã hoàn tác.' }); load(); } else toast({ kind: 'bad', text: 'Không hoàn tác được.' });
    } } : undefined });
  }

  async function removeMany() {
    const list = (rows ?? []).filter((r) => sel.has(r.id));
    const ok = await confirm({ title: `Xóa ${list.length} ${resource.singular}?`, message: 'Không thể hoàn tác thao tác xóa nhiều mục.', confirmLabel: `Xóa ${list.length} mục`, destructive: true, typed: 'xóa' });
    if (!ok) return;
    let fail = 0, lastErr = '';
    for (const r of list) {
      const res = await fetch(`/api/admin/${resource.name}/${r.id}`, { method: 'DELETE' }).catch(() => null);
      if (!res || !res.ok) { fail++; lastErr = res ? (await res.json().catch(() => ({}))).error ?? '' : 'Mất kết nối'; }
    }
    setSel(new Set()); resetAppCache(); await load();
    toast(fail ? { kind: 'bad', text: `Đã xóa ${list.length - fail}/${list.length}. ${lastErr}` } : { kind: 'ok', text: `Đã xóa ${list.length} ${resource.singular}.` });
  }

  const sortBy = (k: string) => setParams({ sx: `${k}:${sk === k && sd === 'asc' ? 'desc' : 'asc'}` });
  const wsum = cols.reduce((n, f) => n + (f.weight ?? 2), 0);
  const allOnPage = view.length > 0 && view.every((r) => sel.has(r.id));
  const select = resource.canEdit;
  const open = (r: Row) => setEditing(r);
  const primary = allCols.find((f) => f.key === resource.titleKey) ?? allCols[0];
  const pills = allCols.filter((f) => f.type === 'select' || f.type === 'bool').slice(0, 3);

  return (
    <>
      <div className="head"><div><h1>{resource.title}</h1></div><div className="sp" />
        {resource.canCreate && <button className="btn" onClick={() => setEditing('new')}><Icon n="plus" />Thêm {resource.singular}</button>}</div>

      <div className="stats" role="group" aria-label="Lọc nhanh">
        {resource.stats.map((s, i) => (
          <button key={s.label} className={`stat ${s.tone ?? ''}`} aria-pressed={stat === i} onClick={() => setParams({ the: i === stat || i === 0 ? null : String(i) })}>
            <span className="n">{rows ? counts[i] : '–'}</span><span className="l">{s.label}</span></button>))}
      </div>

      <div className="tool">
        <div className="search"><Icon n="search" /><input type="search" value={qLocal} onChange={(e) => setQLocal(e.target.value)} placeholder={`Tìm ${resource.singular}…`} aria-label="Tìm kiếm" />
          {qLocal && <button className="x" aria-label="Xóa tìm kiếm" onClick={() => setQLocal('')}><Icon n="close" /></button>}</div>
        {resource.filters.map((k) => { const { f, opts } = options[k]; return (
          <Select key={k} label={f.label} value={filters[k]} shown={filters[k] ? `${f.label}: ${f.type === 'bool' ? (filters[k] === 'true' ? 'Có' : 'Không') : f.labels?.[filters[k]] ?? filters[k]}` : f.label} onChange={(v) => setParams({ [`f.${k}`]: v })}
            options={[{ value: '', label: 'Tất cả' }, ...opts.map((o) => ({ value: o, label: f.type === 'bool' ? (o === 'true' ? 'Có' : 'Không') : f.labels?.[o] ?? o }))]} />); })}
        {anyFilter && <button className="btn sec" onClick={clearAll}>Xóa lọc</button>}
        <span className="count" aria-live="polite">{rows ? `${filtered.length}/${rows.length}` : ''}</span><span style={{ flex: 1 }} />
        <button className="btn sec" onClick={() => exportCsv(filtered)} disabled={!filtered.length}><Icon n="export" />Xuất CSV</button>
      </div>

      {select && sel.size > 0 && (
        <div className="bulk" role="region" aria-label="Thao tác hàng loạt"><b>Đã chọn {sel.size}</b><span style={{ flex: 1 }} />
          <button className="btn sec" onClick={() => exportCsv((rows ?? []).filter((r) => sel.has(r.id)))}><Icon n="export" />Xuất</button>
          {resource.name !== 'apps' && <button className="btn bad" onClick={removeMany}><Icon n="trash" />Xóa</button>}
          <button className="btn sec" onClick={() => setSel(new Set())}>Bỏ chọn</button></div>)}

      {error ? (
        <div className="state" role="alert"><h3>{error.code === 403 ? 'Không có quyền' : 'Không tải được dữ liệu'}</h3><p>{error.msg}</p>{error.code !== 403 && <button className="btn" onClick={load}>Thử lại</button>}</div>
      ) : !rows ? (
        <div className="tw" aria-busy="true"><table className="dt"><tbody>{Array.from({ length: 8 }, (_, i) => <tr key={i}><td><span className="sk" style={{ width: `${40 + (i * 7) % 40}%` }} /></td></tr>)}</tbody></table></div>
      ) : filtered.length === 0 ? (
        <div className="state"><h3>{anyFilter ? 'Không có kết quả' : 'Chưa có dữ liệu'}</h3><p>{anyFilter ? 'Không có mục nào khớp bộ lọc hiện tại.' : resource.emptyText}</p>
          {anyFilter ? <button className="btn" onClick={clearAll}>Xóa lọc</button> : resource.canCreate && <button className="btn" onClick={() => setEditing('new')}><Icon n="plus" />Thêm {resource.singular}</button>}</div>
      ) : (
        <div ref={twRef} className={compact ? 'as-cards' : ''}>
          <div className="tw"><table className="dt">
            <colgroup>{select && <col style={{ width: 44 }} />}{cols.map((f) => <col key={f.key} style={{ width: `${((f.weight ?? 2) / wsum) * (twW > 0 ? (twW - (select ? 44 : 0)) / twW : 1) * 100}%` }} />)}</colgroup>
            <thead><tr>{select && <th><input type="checkbox" className="chk" aria-label="Chọn tất cả trên trang" checked={allOnPage} onChange={() => setSel((p) => { const n = new Set(p); view.forEach((r) => (allOnPage ? n.delete(r.id) : n.add(r.id))); return n; })} /></th>}
              {cols.map((f) => <th key={f.key} className={`${f.align === 'center' ? 'c' : f.align === 'right' ? 'r' : ''}${f.pri ? ` p${f.pri}` : ''}`} aria-sort={sk === f.key ? (sd === 'asc' ? 'ascending' : 'descending') : 'none'}>
                <button onClick={() => sortBy(f.key)}>{f.label}{sk === f.key ? (sd === 'asc' ? ' ↑' : ' ↓') : ''}</button></th>)}</tr></thead>
            <tbody>{view.map((r) => (
              <tr key={r.id} aria-selected={sel.has(r.id)} onClick={() => open(r)} tabIndex={0} onKeyDown={(e) => { if (e.key === 'Enter') open(r); }}>
                {select && <td onClick={(e) => e.stopPropagation()}><input type="checkbox" className="chk" aria-label={`Chọn ${String(r[resource.titleKey] ?? '')}`} checked={sel.has(r.id)} onChange={() => setSel((p) => { const n = new Set(p); if (n.has(r.id)) n.delete(r.id); else n.add(r.id); return n; })} /></td>}
                {cols.map((f) => <td key={f.key} className={`${f.align === 'center' ? 'c' : f.align === 'right' ? 'r' : ''}${f.pri ? ` p${f.pri}` : ''}`}><Cell f={f} r={r} rs={resource} /></td>)}</tr>))}</tbody></table></div>

          <div className="cards">{view.map((r) => (
            <button key={r.id} className="rc" onClick={() => open(r)}><b>{String(r[primary.shownAs ?? primary.key] ?? '')}</b><span className="s">{resource.subKey ? String(r[resource.subKey] ?? '') : ''}</span>
              <span className="p">{pills.map((f) => f.type === 'bool' ? (r[f.key] ? <span key={f.key} className="pill ok">{f.label}</span> : null) : <Cell key={f.key} f={f} r={r} rs={resource} />)}</span></button>))}</div>

          <div className="foot"><span>{(cur - 1) * size + 1}–{Math.min(cur * size, filtered.length)} / {filtered.length}</span><span className="sp" />
            <span className="pgsz">Hiển thị <Select label="Số dòng mỗi trang" value={String(size)} onChange={(v) => setParams({ kt: v })} options={SIZES.map((x) => ({ value: String(x), label: String(x) }))} /></span>
            <button className="btn sec icon" aria-label="Trang trước" disabled={cur <= 1} onClick={() => setParams({ trang: String(cur - 1) })} style={{ transform: 'scaleX(-1)' }}><Icon n="chevron" /></button>
            <span>Trang {cur}/{pages}</span>
            <button className="btn sec icon" aria-label="Trang sau" disabled={cur >= pages} onClick={() => setParams({ trang: String(cur + 1) })}><Icon n="chevron" /></button></div>
        </div>
      )}

      {editing && (
        <RecordSheet resource={resource} row={editing === 'new' ? null : editing} onClose={() => setEditing(null)} onDelete={(r) => removeOne(r, true)}
          onSaved={(saved, isNew) => { setEditing(null); resetAppCache(); load(); toast({ kind: 'ok', text: isNew ? `Đã thêm ${resource.singular}.` : 'Đã lưu thay đổi.' }); void saved; }} />)}
    </>
  );
}
