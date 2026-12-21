import type { ReactNode } from 'react';
import { Plus_Jakarta_Sans } from 'next/font/google';
import './globals.css';

const jakarta = Plus_Jakarta_Sans({ subsets: ['latin', 'vietnamese'], display: 'swap' });

export const metadata = { title: 'App Store Admin', description: 'Trang quản trị App Store clone' };

export default function RootLayout({ children }: { children: ReactNode }) {
  return <html lang="vi"><body className={jakarta.className}>{children}</body></html>;
}
