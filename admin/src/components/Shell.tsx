'use client';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { useEffect, useRef, useState, type ReactNode } from 'react';
import { GROUPS, RESOURCES } from '@/lib/schema';
import { APP_BUILD, APP_VERSION } from '@/lib/version';
import { validateNewPassword } from '@/lib/validation';
import { Icon, Sheet, UiProvider, useToast } from './ui';

type Me = { name: string; email: string; role: string };
const initials = (n: string) => n.trim().split(/\s+/).slice(-2).map((p) => p[0]?.toUpperCase() ?? '').join('') || '?';

export default function Shell({ me, children }: { me: Me; children: ReactNode }) {
  return <UiProvider><Frame me={me}>{children}</Frame></UiProvider>;
}

function Frame({ me, children }: { me: Me; children: ReactNode }) {
  const path = usePathname();
  const router = useRouter();
  const toast = useToast();
  const [rail, setRail] = useState(false);
  const [menu, setMenu] = useState<null | { x: number; y: number; above: boolean }>(null);
  const [more, setMore] = useState(false);
  const [pw, setPw] = useState(false);
  useEffect(() => { setRail(localStorage.getItem('as.rail') === '1'); }, []);
  useEffect(() => { setMore(false); setMenu(null); }, [path]);
  const toggleRail = (v: boolean) => { setRail(v); localStorage.setItem('as.rail', v ? '1' : '0'); };
  const logout = async () => { await fetch('/api/v1/auth/logout', { method: 'POST' }); router.replace('/login'); router.refresh(); };
  const isOn = (href: string) => (href === '/' ? path === '/' : path === href);
  const openMenu = (e: React.MouseEvent<HTMLElement>, above: boolean) => {
    const r = e.currentTarget.getBoundingClientRect();
    setMenu({ x: Math.min(r.left, window.innerWidth - 256), y: above ? window.innerHeight - r.top + 8 : r.bottom + 8, above });
  };
  const tabs = [...['apps', 'users'].map((n) => { const r = RESOURCES.find((x) => x.name === n)!; return { href: `/${r.name}`, label: r.title, icon: r.icon }; })];

  return (
    <div className={`app ${rail ? 'rail' : ''}`}>
      <aside className="side" aria-label="Điều hướng">
        <div className="side-top"><div className="logo">A</div><span className="brand">App Store Admin</span>
          <button className="collapse" aria-label="Thu gọn thanh bên" onClick={() => toggleRail(true)}><Icon n="sidebar" /></button></div>
        <button className="rail-open" aria-label="Mở rộng thanh bên" onClick={() => toggleRail(false)}><Icon n="sidebar" /></button>
        <div className="side-scroll">
          {GROUPS.map((g) => (
            <div className="grp" key={g}><div className="grp-t">{g}</div>
              {RESOURCES.filter((r) => r.group === g).map((r) => (
                <Link key={r.name} className="nav-i" href={`/${r.name}`} aria-current={isOn(`/${r.name}`) ? 'page' : undefined} title={r.title}><Icon n={r.icon} /><span>{r.title}</span></Link>
              ))}
            </div>
          ))}
        </div>
        <div className="side-bot">
          <button className="me" onClick={(e) => openMenu(e, true)} aria-haspopup="menu" title={me.name}><span className="avatar">{initials(me.name)}</span><span className="me-t"><b>{me.name}</b><span>{me.role === 'admin' ? 'Quản trị viên' : 'Người dùng'}</span></span></button>
          <div className="side-foot">{APP_VERSION} · {APP_BUILD}<br />Hỗ trợ: liên hệ quản trị hệ thống</div>
        </div>
      </aside>

      <div>
        <header className="topbar"><div className="logo">A</div><span className="brand">App Store Admin</span>
          <button className="avatar" style={{ border: 0 }} aria-label="Tài khoản" aria-haspopup="menu" onClick={(e) => openMenu(e, false)}>{initials(me.name)}</button></header>
        <main className="main"><div className="page">{children}</div></main>
      </div>

      <nav className="tabbar" aria-label="Điều hướng nhanh">
        {tabs.map((t) => <Link key={t.href} href={t.href} aria-current={isOn(t.href) ? 'page' : undefined}><Icon n={t.icon} />{t.label}</Link>)}
        <button onClick={() => setMore(true)}><Icon n="more" />Thêm</button>
      </nav>

      {menu && (<><div className="pop-bg" onClick={() => setMenu(null)} />
        <div className="pop" role="menu" style={menu.above ? { left: Math.max(8, menu.x), bottom: menu.y } : { left: Math.max(8, menu.x), top: menu.y }}>
          <div className="who"><b>{me.name}</b><span>{me.email}</span></div>
          <button role="menuitem" onClick={() => { setMenu(null); setPw(true); }}><Icon n="key" />Đổi mật khẩu</button>
          <button role="menuitem" className="danger" onClick={logout}><Icon n="logout" />Đăng xuất</button>
        </div></>)}

      {more && (
        <Sheet title="Thêm" onClose={() => setMore(false)} left={<span style={{ minWidth: 64 }} />} right={<button className="btn" onClick={() => setMore(false)}>Xong</button>}>
          {GROUPS.map((g) => (
            <div key={g}><div className="grp-t" style={{ padding: '0 4px 6px' }}>{g}</div>
              <div className="form-g">{RESOURCES.filter((r) => r.group === g).map((r) => (
                <Link key={r.name} href={`/${r.name}`} className="nav-i" style={{ height: 48, borderRadius: 0, borderTop: '1px solid var(--line)' }}><Icon n={r.icon} /><span>{r.title}</span></Link>))}</div></div>
          ))}
          <div className="side-foot" style={{ textAlign: 'center' }}>{APP_VERSION} · {APP_BUILD} · Hỗ trợ: liên hệ quản trị hệ thống</div>
        </Sheet>
      )}
      {pw && <PasswordSheet onClose={() => setPw(false)} onDone={() => { setPw(false); toast({ kind: 'ok', text: 'Đã đổi mật khẩu.' }); }} />}
    </div>
  );
}

function PasswordSheet({ onClose, onDone }: { onClose: () => void; onDone: () => void }) {
  const [v, setV] = useState({ current: '', next: '', confirm: '' });
  const [show, setShow] = useState(false);
  const [err, setErr] = useState('');
  const [busy, setBusy] = useState(false);
  const first = useRef<HTMLInputElement>(null);
  useEffect(() => first.current?.focus(), []);
  async function save(e?: React.FormEvent) {
    e?.preventDefault();
    const m = validateNewPassword(v.current, v.next, v.confirm);
    if (m) return setErr(m);
    setBusy(true); setErr('');
    const r = await fetch('/api/v1/auth/password', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ current: v.current, next: v.next }) });
    setBusy(false);
    if (!r.ok) return setErr((await r.json().catch(() => ({}))).error ?? 'Không đổi được mật khẩu.');
    onDone();
  }
  const f = (k: keyof typeof v, label: string, ref?: React.Ref<HTMLInputElement>, auto?: string) => (
    <div className="fld"><label htmlFor={`pw-${k}`}>{label}</label><input id={`pw-${k}`} ref={ref} type={show ? 'text' : 'password'} value={v[k]} autoComplete={auto} onChange={(e) => setV({ ...v, [k]: e.target.value })} /></div>
  );
  return (
    <Sheet title="Đổi mật khẩu" onClose={onClose} right={<button className="btn" form="pw-form" disabled={busy}>{busy ? 'Đang lưu…' : 'Lưu'}</button>}>
      <form id="pw-form" onSubmit={save}>
        <div className="form-g">{f('current', 'Mật khẩu hiện tại', first, 'current-password')}{f('next', 'Mật khẩu mới', undefined, 'new-password')}{f('confirm', 'Nhập lại mật khẩu mới', undefined, 'new-password')}
          <div className="fld row"><div className="lab">Hiện mật khẩu</div><button type="button" role="switch" aria-checked={show} aria-label="Hiện mật khẩu" className="sw" onClick={() => setShow(!show)} /></div></div>
        {err && <p className="msg bad" role="alert">{err}</p>}
        <p className="msg" style={{ color: 'var(--text2)' }}>Tối thiểu 8 ký tự. Bạn vẫn đăng nhập trên thiết bị này sau khi đổi.</p>
      </form>
    </Sheet>
  );
}
