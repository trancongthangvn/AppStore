'use client';
import { Suspense, useState } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import { validateLogin, validateRegister } from '@/lib/validation';
import { APP_BUILD, APP_VERSION } from '@/lib/version';
import { Icon } from '@/components/ui';

export default function LoginPage() {
  return <Suspense><LoginForm /></Suspense>;
}

const safeNext = (v: string | null) => (v && v.startsWith('/') && !v.startsWith('//') ? v : '/');

function LoginForm() {
  const router = useRouter();
  const sp = useSearchParams();
  const [mode, setMode] = useState<'login' | 'register'>('login');
  const [f, setF] = useState({ name: '', email: '', password: '', confirm: '' });
  const [remember, setRemember] = useState(true);
  const [show, setShow] = useState(false);
  const [caps, setCaps] = useState(false);
  const [err, setErr] = useState(sp.get('denied') ? 'Tài khoản này không có quyền quản trị.' : sp.get('ve') ? 'Phiên đăng nhập đã hết hạn. Đăng nhập lại để tiếp tục.' : '');
  const [info, setInfo] = useState('');
  const [busy, setBusy] = useState(false);
  const [forgot, setForgot] = useState(false);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    if (busy) return;
    setErr(''); setInfo(''); setForgot(false);
    const v = mode === 'login' ? validateLogin(f) : validateRegister(f);
    if (v) return setErr(v);
    setBusy(true);
    const r = await fetch(`/api/v1/auth/${mode}`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ ...f, remember }) }).catch(() => null);
    setBusy(false);
    if (!r) return setErr('Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.');
    const data = await r.json().catch(() => ({}));
    if (!r.ok) return setErr(data.error ?? 'Có lỗi xảy ra, thử lại sau.'); // giữ nguyên email đã nhập
    if (data.user.role !== 'admin') {
      await fetch('/api/v1/auth/logout', { method: 'POST' });
      setF({ ...f, password: '', confirm: '' });
      if (mode === 'register') { setMode('login'); return setInfo('Đã tạo tài khoản. Dùng tài khoản này đăng nhập trong app. Cần quản trị viên cấp quyền để vào trang quản trị.'); }
      return setErr('Tài khoản này không có quyền quản trị.');
    }
    router.replace(safeNext(sp.get('ve')));
    router.refresh();
  }

  const set = (k: keyof typeof f) => (e: React.ChangeEvent<HTMLInputElement>) => setF({ ...f, [k]: e.target.value });
  const pwProps = { onKeyUp: (e: React.KeyboardEvent) => setCaps(e.getModifierState('CapsLock')), onBlur: () => setCaps(false) };
  const eye = <button type="button" className="mm-eye" aria-label={show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'} onClick={() => setShow(!show)}><Icon n={show ? 'eyeoff' : 'eye'} /></button>;

  const field = (id: string, label: string, icon: string, input: React.ReactNode, extra?: React.ReactNode) => (
    <div className="mm-f"><label htmlFor={id}>{label}</label><div className="mm-w"><span className="mm-i"><Icon n={icon} /></span>{input}{extra}</div></div>
  );
  const isLogin = mode === 'login';
  const swap = (m: 'login' | 'register') => { setMode(m); setErr(''); setInfo(''); setForgot(false); };

  return (
    <div className="mm-auth"><main className="mm-b">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src="/maxmin/logo-2-tong.svg" alt="MaxMin" width={72} height={45} className="mm-logo" />
      <form onSubmit={submit} noValidate className="mm-card">
        <h1>{isLogin ? 'Đăng nhập' : 'Tạo tài khoản'}</h1>
        {sp.get('ve') && isLogin && <p className="mm-s" role="status">Phiên đăng nhập đã hết hạn. Đăng nhập lại để tiếp tục.</p>}
        <div className="mm-fs">
          {!isLogin && field('a-name', 'Họ tên', 'people', <input id="a-name" type="text" value={f.name} onChange={set('name')} autoComplete="name" />)}
          {field('a-email', isLogin ? 'Tên đăng nhập hoặc email' : 'Email', 'people', <input id="a-email" type="text" inputMode={isLogin ? 'text' : 'email'} value={f.email} onChange={set('email')} autoComplete={isLogin ? 'username' : 'email'} autoCapitalize="none" autoCorrect="off" spellCheck={false} autoFocus />)}
          {field('a-pw', 'Mật khẩu', 'key', <input id="a-pw" type={show ? 'text' : 'password'} value={f.password} onChange={set('password')} autoComplete={isLogin ? 'current-password' : 'new-password'} {...pwProps} />, eye)}
          {!isLogin && field('a-cf', 'Nhập lại mật khẩu', 'key', <input id="a-cf" type={show ? 'text' : 'password'} value={f.confirm} onChange={set('confirm')} autoComplete="new-password" />)}
          {isLogin && <label className="mm-chk"><input type="checkbox" checked={remember} onChange={(e) => setRemember(e.target.checked)} />Ghi nhớ đăng nhập trên thiết bị này</label>}
        </div>
        <div aria-live="polite">
          {caps && <p className="mm-m warn">Caps Lock đang bật.</p>}
          {err && <p className="mm-m bad" role="alert">{err}</p>}
          {info && <p className="mm-m ok" role="status">{info}</p>}
          {forgot && <p className="mm-m">Quản trị viên mới đặt lại được mật khẩu. Hãy liên hệ quản trị hệ thống của bạn.</p>}
        </div>
        <button className="mm-btn" disabled={busy}>{busy ? 'Đang xử lý…' : isLogin ? 'Đăng nhập' : 'Tạo tài khoản'}</button>
        <p className="mm-t">{isLogin
          ? <>Quên mật khẩu? <button type="button" onClick={() => setForgot(true)}>Hỏi quản trị viên</button>. Chưa có tài khoản? <button type="button" onClick={() => swap('register')}>Đăng ký</button></>
          : <>Đã có tài khoản? <button type="button" onClick={() => swap('login')}>Đăng nhập</button></>}</p>
      </form>
      <div className="mm-v">{APP_VERSION} · {APP_BUILD}</div>
    </main></div>
  );
}
