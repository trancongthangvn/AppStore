// Quy tắc tài khoản TỐI GIẢN theo lệnh CEO 04/12/2026 (giai đoạn thử: tài khoản kiểu 1/1). Khi cần bảo mật thì nâng PASSWORD_MIN,
// NAME_MIN và bật lại kiểm tra email ở đây (AuthSession.swift AuthValidation phải khớp).
export const PASSWORD_MIN = 1;
export const NAME_MIN = 1;

export function normalizeEmail(email: string): string {
  return email.trim().toLowerCase();
}

export function validateRegister(input: { name?: string; email?: string; password?: string; confirm?: string }): string | null {
  if ((input.name ?? '').trim().length < NAME_MIN) return 'Vui lòng nhập họ tên.';
  if (!normalizeEmail(input.email ?? '')) return 'Vui lòng nhập email hoặc tên đăng nhập.';
  if ((input.password ?? '').length < PASSWORD_MIN) return 'Vui lòng nhập mật khẩu.';
  if (input.confirm !== undefined && input.confirm !== input.password) return 'Mật khẩu nhập lại không khớp.';
  return null;
}

/** Đăng nhập nhận email hoặc tên đăng nhập (vd tài khoản demo "1"); chỉ đăng ký mới bắt buộc email. */
export function validateLogin(input: { email?: string; password?: string }): string | null {
  if (!normalizeEmail(input.email ?? '')) return 'Vui lòng nhập email hoặc tên đăng nhập.';
  if (!input.password) return 'Vui lòng nhập mật khẩu.';
  return null;
}

export function validateNewPassword(current: string, next: string, confirm?: string): string | null {
  if (!current) return 'Vui lòng nhập mật khẩu hiện tại.';
  if (next.length < PASSWORD_MIN) return 'Vui lòng nhập mật khẩu mới.';
  if (next === current) return 'Mật khẩu mới phải khác mật khẩu hiện tại.';
  if (confirm !== undefined && confirm !== next) return 'Mật khẩu nhập lại không khớp.';
  return null;
}

/** Một câu cho cả sai email lẫn sai mật khẩu (không lộ tài khoản có tồn tại). */
export const LOGIN_FAILED = 'Email hoặc mật khẩu không đúng.';
