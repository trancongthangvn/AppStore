// Mô tả từng tài nguyên quản trị: bảng, thẻ thống kê, bộ lọc và form đều sinh từ đây (một nguồn).
export type Tone = 'ok' | 'warn' | 'muted' | 'info' | 'bad';
export type FieldType = 'text' | 'textarea' | 'number' | 'bool' | 'select' | 'password' | 'datetime' | 'date' | 'time' | 'money' | 'appRef' | 'appRefs';
export type Field = {
  key: string; label: string; type: FieldType; options?: string[]; labels?: Record<string, string>; tone?: Record<string, Tone>;
  list?: boolean; readonly?: boolean; required?: boolean; weight?: number; pri?: 2 | 3; align?: 'center' | 'right'; mask?: boolean; noForm?: boolean; lock?: boolean; hint?: string; shownAs?: string; group?: string;
};
/** Thẻ thống kê bấm được để lọc: không key = tổng. */
export type Stat = { label: string; key?: string; equals?: unknown; notEmpty?: boolean; today?: boolean; lte?: number; tone?: Tone };
export type Group = 'Quản lý';
export type ResourceName = 'apps' | 'users';
export type Resource = {
  name: ResourceName; title: string; group: Group; icon: string; singular: string; canCreate: boolean; canEdit: boolean;
  titleKey: string; subKey?: string; defaultSort: { key: string; dir: 'asc' | 'desc' }; filters: string[]; stats: Stat[];
  defaults: Record<string, unknown>; fields: Field[]; emptyText: string;
};

const t = (key: string, label: string, extra: Partial<Field> = {}): Field => ({ key, label, type: 'text', list: true, ...extra });
const SHOW: Record<string, string> = { published: 'Đang bật', hidden: 'Đang tắt' };

export const RESOURCES: Resource[] = [
  { name: 'apps', title: 'Custom App', singular: 'Custom App', group: 'Quản lý', icon: 'apps', canCreate: false, canEdit: true, titleKey: 'name', subKey: 'developer',
    defaultSort: { key: 'order', dir: 'asc' }, filters: ['category', 'status'], emptyText: 'Chưa có Custom App nào.',
    stats: [{ label: 'Tất cả' }, { label: 'Đang bật', key: 'status', equals: 'published', tone: 'ok' }, { label: 'Đang tắt', key: 'status', equals: 'hidden', tone: 'muted' }],
    defaults: {},
    fields: [t('name', 'Tên', { required: true, weight: 4 }), t('subtitle', 'Phụ đề', { list: false }), t('developer', 'Nhà phát triển', { weight: 3, required: true, pri: 2 }),
      t('category', 'Danh mục', { weight: 2.2, required: true, pri: 2 }), t('version', 'Phiên bản', { weight: 1.6, required: true, pri: 3 }),
      { key: 'status', label: 'Trạng thái', type: 'select', options: ['published', 'hidden'], labels: SHOW, tone: { published: 'ok', hidden: 'muted' }, list: true, weight: 2.6, align: 'center', group: 'Hiển thị', hint: 'Tắt = không ai thấy app custom này, mọi người dùng app thật.' },
      { key: 'trackId', label: 'Track ID app thật bị thay', type: 'number', readonly: true, list: false, group: 'Phân phối', hint: 'Cố định theo bản dựng app, không sửa.' },
      t('testflightJoin', 'Mã TestFlight', { list: false, mask: true, group: 'Phân phối', hint: 'Phần cuối link testflight.apple.com/join/<mã>.' }),
      t('iconURL', 'URL icon', { list: false, group: 'Hiển thị' }),
      { key: 'screenshotURLs', label: 'Ảnh màn hình (mỗi dòng một URL)', type: 'textarea', group: 'Hiển thị' },
      { key: 'description', label: 'Mô tả', type: 'textarea', group: 'Nội dung' }, { key: 'whatsNew', label: 'Có gì mới', type: 'textarea', group: 'Nội dung' },
      t('ageRating', 'Độ tuổi', { list: false, group: 'Thông tin chi tiết' }), t('sizeText', 'Dung lượng', { list: false, group: 'Thông tin chi tiết' }),
      t('languageText', 'Ngôn ngữ', { list: false, group: 'Thông tin chi tiết' }), t('rating', 'Điểm đánh giá', { type: 'number', list: false, group: 'Thông tin chi tiết' }),
      t('ratingCountText', 'Số lượt đánh giá', { list: false, group: 'Thông tin chi tiết' }), t('order', 'Thứ tự', { type: 'number', list: false, group: 'Hiển thị' })] },
  { name: 'users', title: 'Người dùng', singular: 'người dùng', group: 'Quản lý', icon: 'people', canCreate: true, canEdit: true, titleKey: 'name', subKey: 'email',
    defaultSort: { key: 'createdAt', dir: 'desc' }, filters: ['role', 'disabled'], emptyText: 'Chưa có người dùng.',
    stats: [{ label: 'Tất cả' }, { label: 'Quản trị', key: 'role', equals: 'admin', tone: 'info' }, { label: 'Người dùng', key: 'role', equals: 'user' },
      { label: 'Hoạt động', key: 'disabled', equals: false, tone: 'ok' }, { label: 'Bị khóa', key: 'disabled', equals: true, tone: 'bad' }, { label: 'Hết hạn', key: 'accessState', equals: 'expired', tone: 'warn' }, { label: 'Mới hôm nay', key: 'createdAt', today: true }],
    defaults: { role: 'user', disabled: false, accessFrom: '', accessUntil: '', dailyFrom: '', dailyTo: '', customApps: '' },
    fields: [t('name', 'Họ tên', { required: true, weight: 3 }), t('email', 'Email / tên đăng nhập', { required: true, weight: 4 }),
      { key: 'password', label: 'Mật khẩu', type: 'password', hint: 'Tối thiểu 8 ký tự. Khi sửa, để trống nếu không đổi.' },
      { key: 'role', label: 'Vai trò', type: 'select', options: ['user', 'admin'], labels: { user: 'Người dùng', admin: 'Quản trị' }, tone: { admin: 'info', user: 'muted' }, list: true, weight: 2.2, align: 'center' },
      { key: 'disabled', label: 'Bị khóa', type: 'bool', list: true, weight: 2, align: 'center', pri: 2 },
      { key: 'accessState', label: 'Truy cập', type: 'select', options: ['open', 'limited', 'expired', 'upcoming'], labels: { open: 'Không giới hạn', limited: 'Có giới hạn', expired: 'Hết hạn', upcoming: 'Chưa đến hạn' }, tone: { open: 'muted', limited: 'info', expired: 'bad', upcoming: 'warn' }, list: true, readonly: true, weight: 2.8, align: 'center', pri: 2 },
      { key: 'accessFrom', label: 'Dùng từ ngày', type: 'date', group: 'Giới hạn truy cập' }, { key: 'accessUntil', label: 'Hết hạn ngày', type: 'date', group: 'Giới hạn truy cập' },
      { key: 'dailyFrom', label: 'Được dùng từ giờ', type: 'time', group: 'Giờ sử dụng trong ngày' }, { key: 'dailyTo', label: 'Đến giờ', type: 'time', group: 'Giờ sử dụng trong ngày' },
      { key: 'customApps', label: 'Custom App được dùng', type: 'appRefs', list: true, weight: 3.2, shownAs: 'customCount', group: 'Custom App', hint: 'Không chọn app nào = người này chỉ thấy app thật trên App Store. Chọn app nào, app đó sẽ thay thế bản thật.' },
      { key: 'lastSeenAt', label: 'Truy cập gần nhất', type: 'datetime', list: true, readonly: true, weight: 2.4, pri: 3 }, { key: 'createdAt', label: 'Ngày tạo', type: 'datetime', readonly: true, weight: 2.4 }] },
];

export const resourceByName = (n: string) => RESOURCES.find((r) => r.name === n);
export const GROUPS: Group[] = ['Quản lý'];

// Custom App: admin chỉ quản lý bật/tắt và mã TestFlight. Thông tin hiển thị (icon, mô tả, ảnh...) nằm trong app iOS,
// nên ẩn khỏi form (dữ liệu vẫn giữ trong DB, đổi lại bằng cách bỏ noForm).
for (const f of RESOURCES.find((r) => r.name === 'apps')!.fields) {
  if (f.key === 'name') f.lock = true;
  else if (f.key !== 'status' && f.key !== 'testflightJoin') f.noForm = true;
}
