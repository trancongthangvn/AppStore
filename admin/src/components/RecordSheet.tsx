'use client';
import { useEffect, useMemo, useState } from 'react';
import type { Field, Resource } from '@/lib/schema';
import { formatDateTime, formatMoney, fold } from '@/lib/format';
import { Segmented, Select, Sheet, Switch, useConfirm } from './ui';

export type Row = Record<string, unknown> & { id: string };
type AppOpt = { id: string; name: string; developer: string; trackId?: number | null };

let appCache: AppOpt[] | null = null;
async function loadApps(): Promise<AppOpt[]> {
  if (appCache) return appCache;
  const r = await fetch('/api/admin/apps');
  if (!r.ok) return [];
  appCache = ((await r.json()) as AppOpt[]).sort((a, b) => a.name.localeCompare(b.name, 'vi'));
  return appCache;
}
export const resetAppCache = () => { appCache = null; };

export default function RecordSheet({ resource, row, onClose, onSaved, onDelete }: { resource: Resource; row: Row | null; onClose: () => void; onSaved: (saved: Row, isNew: boolean) => void; onDelete?: (row: Row) => void }) {
  const confirm = useConfirm();
  const readOnly = !resource.canEdit;
  const editable = useMemo(() => resource.fields.filter((f) => !f.readonly || readOnly), [resource, readOnly]);
  const initial = useMemo<Record<string, unknown>>(() => ({ ...resource.defaults, ...(row ?? {}) }), [resource, row]);
  const [v, setV] = useState(initial);
  const [errs, setErrs] = useState<Record<string, string>>({});
  const [apiErr, setApiErr] = useState('');
  const [busy, setBusy] = useState(false);
  const [apps, setApps] = useState<AppOpt[]>([]);
  const needApps = resource.fields.some((f) => f.type === 'appRef' || f.type === 'appRefs');
  useEffect(() => { if (needApps) loadApps().then(setApps); }, [needApps]);
  const dirty = JSON.stringify(v) !== JSON.stringify(initial);

  const check = (f: Field, val: unknown): string => {
    if (f.required && !String(val ?? '').trim()) return `Vui lòng nhập: ${f.label}.`;
    if (f.key === 'password' && !row && String(val ?? '').length < 8) return 'Mật khẩu cần ít nhất 8 ký tự.';
    if (f.key === 'password' && row && val && String(val).length < 8) return 'Mật khẩu cần ít nhất 8 ký tự.';
    return '';
  };
  const validateAll = () => { const e: Record<string, string> = {}; for (const f of editable) { const m = check(f, v[f.key]); if (m) e[f.key] = m; } setErrs(e); return Object.keys(e).length === 0; };

  async function save(e?: React.FormEvent) {
    e?.preventDefault();
    if (readOnly || busy || !validateAll()) return;
    setBusy(true); setApiErr('');
    const payload: Record<string, unknown> = {};
    for (const f of editable) {
      let x = v[f.key];
      if (f.type === 'number') x = x === '' || x == null ? (f.key === 'trackId' ? null : 0) : Number(x);
      if (f.type === 'money') x = Number(x) || 0;
      if (f.type === 'password' && !x) continue;
      payload[f.key] = x;
    }
    const res = await fetch(row ? `/api/admin/${resource.name}/${row.id}` : `/api/admin/${resource.name}`, { method: row ? 'PATCH' : 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(payload) }).catch(() => null);
    setBusy(false);
    if (!res) return setApiErr('Mất kết nối. Dữ liệu bạn nhập vẫn còn, hãy thử lưu lại.');
    if (!res.ok) return setApiErr((await res.json().catch(() => ({}))).error ?? 'Không lưu được.');
    onSaved((await res.json()) as Row, !row);
  }

  useEffect(() => {
    const k = (e: KeyboardEvent) => { if ((e.metaKey || e.ctrlKey) && e.key === 'Enter') save(); };
    window.addEventListener('keydown', k); return () => window.removeEventListener('keydown', k);
  });

  const canClose = async () => !dirty || (await confirm({ title: 'Bỏ thay đổi?', message: 'Các thay đổi chưa lưu sẽ mất.', confirmLabel: 'Bỏ thay đổi', destructive: true }));
  const set = (k: string, x: unknown) => { setV((p) => ({ ...p, [k]: x })); if (errs[k]) setErrs((p) => ({ ...p, [k]: '' })); };

  const title = row ? String(row[resource.titleKey] ?? resource.singular) : `Thêm ${resource.singular}`;
  return (
    <Sheet title={title} onClose={onClose} canClose={canClose}
      right={readOnly ? <button className="btn" onClick={onClose}>Xong</button> : <button className="btn" form="rec-form" disabled={busy || (!!row && !dirty)}>{busy ? 'Đang lưu…' : 'Lưu'}</button>}
      left={readOnly ? <span style={{ minWidth: 64 }} /> : undefined}
      footer={row && onDelete && resource.canEdit && resource.name !== 'apps' ? <button className="btn bad" style={{ flex: 1 }} onClick={() => onDelete(row)}>Xóa {resource.singular}</button> : undefined}>
      <form id="rec-form" onSubmit={save} noValidate>
        <div className="form-g">
          {editable.filter((f) => !f.group).map((f) => (
            <FieldRow key={f.key} f={f} value={v[f.key]} onChange={(x) => set(f.key, x)} onBlur={() => { const m = check(f, v[f.key]); if (m) setErrs((p) => ({ ...p, [f.key]: m })); }} error={errs[f.key]} apps={apps} readOnly={readOnly || !!f.readonly} />
          ))}
        </div>
        {[...new Set(editable.filter((f) => f.group).map((f) => f.group!))].map((g) => (
          <div key={g}>
            <h3 className="sec-h">{g}</h3>
            <div className={`form-g${g === 'Giới hạn truy cập' ? ' pairs' : ''}`}>
              {editable.filter((f) => f.group === g).map((f) => (
                <FieldRow key={f.key} f={f} value={v[f.key]} onChange={(x) => set(f.key, x)} onBlur={() => { const m = check(f, v[f.key]); if (m) setErrs((p) => ({ ...p, [f.key]: m })); }} error={errs[f.key]} apps={apps} readOnly={readOnly || !!f.readonly} />
              ))}
            </div>
          </div>
        ))}
        {apiErr && <p className="msg bad" role="alert">{apiErr}</p>}
      </form>
    </Sheet>
  );
}

function FieldRow({ f, value, onChange, onBlur, error, apps, readOnly }: { f: Field; value: unknown; onChange: (v: unknown) => void; onBlur: () => void; error?: string; apps: AppOpt[]; readOnly: boolean }) {
  const id = `f-${f.key}`;
  const [q, setQ] = useState('');
  if (f.type === 'bool') {
    return <div className="fld row"><div><div className="lab">{f.label}</div></div><Switch checked={!!value} onChange={onChange} label={f.label} disabled={readOnly} /></div>;
  }
  const label = <label htmlFor={id}>{f.label}{f.required && <span className="req"> *</span>}</label>;
  let input;
  if (readOnly) {
    const txt = f.type === 'datetime' ? formatDateTime(String(value ?? '')) : f.type === 'money' ? formatMoney(Number(value) || 0) : f.labels?.[String(value)] ?? String(value ?? '');
    input = <div style={{ padding: '4px 0', whiteSpace: 'pre-wrap', overflowWrap: 'anywhere' }}>{txt || '—'}</div>;
  } else if (f.type === 'textarea') input = <textarea id={id} value={String(value ?? '')} onChange={(e) => onChange(e.target.value)} onBlur={onBlur} />;
  else if (f.type === 'select') {
    const opts = f.options ?? [];
    input = opts.length <= 3
      ? <Segmented value={String(value)} options={opts} labels={f.labels} onChange={onChange} />
      : <Select id={id} label={f.label} value={String(value ?? '')} onChange={onChange} onBlur={onBlur} className="sel full" options={opts.map((o) => ({ value: o, label: f.labels?.[o] ?? o }))} />;
  } else if (f.type === 'appRef') {
    const known = apps.some((a) => a.id === value);
    input = <Select id={id} label={f.label} value={String(value ?? '')} onChange={onChange} onBlur={onBlur} className="sel full" options={[{ value: '', label: 'Chọn ứng dụng…' }, ...(!!value && !known && apps.length > 0 ? [{ value: String(value), label: `Mã ${String(value)} (không có trong danh sách)` }] : []), ...apps.map((a) => ({ value: a.id, label: `${a.name} · ${a.developer}` }))]} />;
  } else if (f.type === 'appRefs') {
    const sel = new Set(String(value ?? '').split(',').map((s) => s.trim()).filter(Boolean));
    const ids = new Set(apps.map((a) => a.id));
    const extra = [...sel].filter((x) => !ids.has(x));
    const list = apps.filter((a) => !q || fold(`${a.name} ${a.developer}`).includes(fold(q)));
    const toggle = (aid: string) => { const n = new Set(sel); if (n.has(aid)) n.delete(aid); else n.add(aid); onChange([...n].join(', ')); };
    input = <>
      <div style={{ padding: '4px 0', fontWeight: 500 }}>{sel.size} ứng dụng đã chọn</div>
      <input className="pick-s" placeholder="Tìm ứng dụng…" value={q} onChange={(e) => setQ(e.target.value)} aria-label="Tìm ứng dụng" />
      <div className="pick" role="group" aria-label={f.label}>
        {list.map((a) => <label key={a.id}><input type="checkbox" className="chk" checked={sel.has(a.id)} onChange={() => toggle(a.id)} />{a.name}<small>{a.developer}</small></label>)}
        {extra.map((x) => <label key={x}><input type="checkbox" className="chk" checked onChange={() => toggle(x)} />Mã {x}<small>không có trong danh sách</small></label>)}
        {list.length === 0 && <div className="empty-s" style={{ padding: 16 }}>Không có ứng dụng khớp.</div>}
      </div></>;
  } else input = <input id={id} type={f.type === 'number' || f.type === 'money' ? 'number' : f.type === 'password' ? 'password' : f.type === 'date' ? 'date' : f.type === 'time' ? 'time' : 'text'} inputMode={f.type === 'number' || f.type === 'money' ? 'decimal' : undefined}
      autoComplete={f.type === 'password' ? 'new-password' : 'off'} placeholder={f.type === 'password' ? 'Để trống nếu không đổi' : ''} value={String(value ?? '')} onChange={(e) => onChange(e.target.value)} onBlur={onBlur} />;
  return <div className={`fld ${error ? 'bad' : ''}`}>{f.type === 'select' && (f.options?.length ?? 9) <= 3 ? <span className="lab">{f.label}</span> : label}{input}{error && <div className="err" role="alert">{error}</div>}</div>;
}
