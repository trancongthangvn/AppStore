import { fail } from '@/lib/http';

// Không có đăng ký công khai: mọi tài khoản do quản trị viên tạo trong trang quản trị.
export async function POST() {
  return fail('Không hỗ trợ đăng ký. Liên hệ quản trị viên để được cấp tài khoản.', 403);
}
