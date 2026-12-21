'use client';
import { createContext, useCallback, useContext, useEffect, useRef, useState, type ReactNode } from 'react';

// ---------- Icon ----------
const P: Record<string, string> = {
  home: 'M3 11l9-8 9 8M5 10v10h14V10M10 20v-6h4v6', apps: 'M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z', photo: 'M4 5h16v14H4zM4 15l5-5 4 4 3-3 4 4M15 9h.01',
  today: 'M5 3h14v18H5zM8 8h8M8 12h8M8 16h5', shelf: 'M4 5h16M4 12h16M4 19h16M7 5v0M7 12v0M7 19v0', people: 'M9 11a3 3 0 100-6 3 3 0 000 6zM3 20c0-3 2.7-5 6-5s6 2 6 5M17 6a3 3 0 010 6M21 20c0-2.4-1.5-4-3.5-4.7',
  download: 'M12 4v12M7 11l5 5 5-5M5 20h14', star: 'M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z', log: 'M6 3h12v18H6zM9 8h6M9 12h6M9 16h4',
  search: 'M11 18a7 7 0 100-14 7 7 0 000 14zM20 20l-4-4', plus: 'M12 5v14M5 12h14', close: 'M6 6l12 12M18 6L6 18', chevron: 'M9 6l6 6-6 6', more: 'M5 12h.01M12 12h.01M19 12h.01',
  logout: 'M15 4h4v16h-4M10 8l-4 4 4 4M6 12h10', key: 'M14 10a4 4 0 11-3 3.9L4 21v-3H1M16 8h.01', eye: 'M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12zM12 15a3 3 0 100-6 3 3 0 000 6z',
  eyeoff: 'M3 3l18 18M10.6 6.2A9.6 9.6 0 0112 6c6 0 10 6 10 6a17 17 0 01-3.2 3.8M6.5 7.6C3.9 9.4 2 12 2 12s4 6 10 6c1.4 0 2.700-.3 3.900-.9M9.900 9.900a3 3 0 004.200 4.200',
  trash: 'M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3', export: 'M12 15V4M7 9l5-5 5 5M5 14v6h14v-6', sidebar: 'M3 5h18v14H3zM9 5v14', check: 'M5 12l5 5 9-10', warn: 'M12 4l9 16H3zM12 10v4M12 17h.01',
};
export function Icon({ n }: { n: string }) {
  return <svg className="ic" viewBox="0 0 24 24" aria-hidden="true"><path d={P[n] ?? P.apps} /></svg>;
}

// ---------- Toast ----------
type ToastItem = { id: number; text: string; kind: 'ok' | 'bad'; action?: { label: string; run: () => void } };
const ToastCtx = createContext<(t: Omit<ToastItem, 'id'>) => void>(() => {});
export const useToast = () => useContext(ToastCtx);

// ---------- Confirm ----------
export type ConfirmOpts = { title: string; message?: string; confirmLabel?: string; destructive?: boolean; typed?: string };
const ConfirmCtx = createContext<(o: ConfirmOpts) => Promise<boolean>>(async () => false);
export const useConfirm = () => useContext(ConfirmCtx);

export function UiProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([]);
  const seq = useRef(0);
  const push = useCallback((t: Omit<ToastItem, 'id'>) => {
    const id = ++seq.current;
    setToasts((a) => [...a.slice(-2), { ...t, id }]);
    // Thành công tự tắt; lỗi giữ đến khi người dùng đóng (QTOAST).
    if (t.kind === 'ok') setTimeout(() => setToasts((a) => a.filter((x) => x.id !== id)), t.action ? 8000 : 4500);
  }, []);
  const [dlg, setDlg] = useState<(ConfirmOpts & { resolve: (v: boolean) => void }) | null>(null);
  const ask = useCallback((o: ConfirmOpts) => new Promise<boolean>((resolve) => setDlg({ ...o, resolve })), []);
  const [typed, setTyped] = useState('');
  const close = (v: boolean) => { dlg?.resolve(v); setDlg(null); setTyped(''); };
  useEffect(() => {
    if (!dlg) return;
    const k = (e: KeyboardEvent) => e.key === 'Escape' && close(false);
    window.addEventListener('keydown', k); return () => window.removeEventListener('keydown', k);
  });
  return (
    <ToastCtx.Provider value={push}><ConfirmCtx.Provider value={ask}>
      {children}
      <div className="toasts" role="status" aria-live="polite">
        {toasts.map((t) => (
          <div key={t.id} className="toast">
            <span className={`m ${t.kind === 'bad' ? 'bad' : ''}`}>{t.text}</span>
            {t.action && <button onClick={() => { t.action!.run(); setToasts((a) => a.filter((x) => x.id !== t.id)); }}>{t.action.label}</button>}
            <button aria-label="Đóng" onClick={() => setToasts((a) => a.filter((x) => x.id !== t.id))}>Đóng</button>
          </div>
        ))}
      </div>
      {dlg && (
        <div className="dlg-scrim" onMouseDown={(e) => e.target === e.currentTarget && close(false)}>
          <div className="dlg" role="alertdialog" aria-modal="true" aria-labelledby="dlg-t">
            <h3 id="dlg-t">{dlg.title}</h3>
            {dlg.message && <p>{dlg.message}</p>}
            {dlg.typed && <input autoFocus value={typed} onChange={(e) => setTyped(e.target.value)} placeholder={`Gõ "${dlg.typed}" để xác nhận`} aria-label="Xác nhận" />}
            <div className="acts">
              <button className="btn sec" onClick={() => close(false)}>Hủy</button>
              <button className={`btn ${dlg.destructive ? 'bad solid' : ''}`} disabled={!!dlg.typed && typed.trim().toLowerCase() !== dlg.typed.toLowerCase()} onClick={() => close(true)}>{dlg.confirmLabel ?? 'Đồng ý'}</button>
            </div>
          </div>
        </div>
      )}
    </ConfirmCtx.Provider></ToastCtx.Provider>
  );
}

// ---------- Controls ----------
export function Switch({ checked, onChange, label, disabled }: { checked: boolean; onChange: (v: boolean) => void; label: string; disabled?: boolean }) {
  return <button type="button" role="switch" aria-checked={checked} aria-label={label} disabled={disabled} className="sw" onClick={() => onChange(!checked)} />;
}

export function Segmented({ value, options, onChange, labels }: { value: string; options: string[]; onChange: (v: string) => void; labels?: Record<string, string> }) {
  return <div className="seg" role="group">{options.map((o) => <button key={o} type="button" aria-pressed={value === o} onClick={() => onChange(o)}>{labels?.[o] ?? o}</button>)}</div>;
}

export function Sheet({ title, onClose, left, right, footer, children, canClose }: { title: string; onClose: () => void; left?: ReactNode; right?: ReactNode; footer?: ReactNode; children: ReactNode; canClose?: () => Promise<boolean> }) {
  const tryClose = useCallback(async () => { if (!canClose || (await canClose())) onClose(); }, [canClose, onClose]);
  useEffect(() => {
    const k = (e: KeyboardEvent) => { if (e.key === 'Escape') tryClose(); };
    window.addEventListener('keydown', k);
    const prev = document.body.style.overflow; document.body.style.overflow = 'hidden';
    return () => { window.removeEventListener('keydown', k); document.body.style.overflow = prev; };
  }, [tryClose]);
  return (
    <div className="scrim" onMouseDown={(e) => e.target === e.currentTarget && tryClose()}>
      <div className="sheet" role="dialog" aria-modal="true" aria-label={title}>
        <div className="grab" />
        <div className="sheet-h m">{left ?? <button className="btn sec" onClick={tryClose}>Hủy</button>}<h2>{title}</h2>{right ?? <span style={{ minWidth: 64 }} />}</div>
        <div className="sheet-h d"><h2>{title}</h2><button className="x" aria-label="Đóng" onClick={tryClose}><Icon n="close" /></button></div>
        <div className="sheet-b">{children}</div>
        <div className={`sheet-f${footer ? '' : ' nof'}`}>{footer}
          <span className="dsk">{left ?? <button className="btn sec" onClick={tryClose}>Hủy</button>}{right}</span></div>
      </div>
    </div>
  );
}

// ---------- Select (thay <select> gốc: hộp chọn của hệ điều hành đè lên nút và không theo giao diện) ----------
export type SelOpt = { value: string; label: string };
export function Select({ value, options, onChange, label, id, className = 'sel', onBlur, shown }: { value: string; options: SelOpt[]; onChange: (v: string) => void; label: string; id?: string; className?: string; onBlur?: () => void; shown?: string }) {
  const [open, setOpen] = useState(false);
  const [pos, setPos] = useState<{ left: number; width: number; top?: number; bottom?: number; max: number } | null>(null);
  const [act, setAct] = useState(0);
  const btn = useRef<HTMLButtonElement>(null);
  const list = useRef<HTMLDivElement>(null);
  const cur = options.find((o) => o.value === value) ?? options[0];
  const show = () => {
    const r = btn.current!.getBoundingClientRect();
    const below = window.innerHeight - r.bottom - 12, above = r.top - 12;
    const need = Math.min(320, options.length * 40 + 14);
    const up = below < need && above > below;
    const width = Math.max(r.width, 160);
    setPos({ left: Math.max(8, Math.min(r.left, window.innerWidth - width - 8)), width, max: Math.min(320, up ? above : below), ...(up ? { bottom: window.innerHeight - r.top + 6 } : { top: r.bottom + 6 }) });
    setAct(Math.max(0, options.findIndex((o) => o.value === value)));
    setOpen(true);
  };
  const close = (refocus = true) => { setOpen(false); onBlur?.(); if (refocus) btn.current?.focus(); };
  const pick = (v: string) => { onChange(v); close(); };
  useEffect(() => { if (open) list.current?.querySelector<HTMLElement>('[data-act="1"]')?.scrollIntoView({ block: 'nearest' }); }, [open, act]);
  useEffect(() => {
    if (!open) return;
    const k = (e: KeyboardEvent) => {
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); close(); }
      else if (e.key === 'ArrowDown') { e.preventDefault(); setAct((a) => Math.min(options.length - 1, a + 1)); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); setAct((a) => Math.max(0, a - 1)); }
      else if (e.key === 'Enter') { e.preventDefault(); pick(options[act].value); }
      else if (e.key === 'Tab') close(false);
    };
    const away = () => close(false);
    window.addEventListener('keydown', k, true); window.addEventListener('resize', away); window.addEventListener('scroll', away, true);
    return () => { window.removeEventListener('keydown', k, true); window.removeEventListener('resize', away); window.removeEventListener('scroll', away, true); };
  });
  return (
    <>
      <button ref={btn} id={id} type="button" className={`${className} sel-b`} aria-label={label} aria-haspopup="listbox" aria-expanded={open} onClick={() => (open ? close() : show())}>
        <span>{shown ?? cur?.label}</span>
      </button>
      {open && pos && (<>
        <div className="pop-bg sel-bg" onClick={() => close()} />
        <div ref={list} className="sel-pop" role="listbox" aria-label={label} style={{ left: pos.left, minWidth: pos.width, maxHeight: pos.max, top: pos.top, bottom: pos.bottom }}>
          {options.map((o, i) => (
            <div key={o.value} role="option" aria-selected={o.value === value} data-act={i === act ? '1' : undefined} className={`sel-o${i === act ? ' act' : ''}`} onMouseEnter={() => setAct(i)} onClick={() => pick(o.value)}>
              <span className="sel-ck">{o.value === value && <Icon n="check" />}</span>{o.label}
            </div>
          ))}
        </div>
      </>)}
    </>
  );
}
