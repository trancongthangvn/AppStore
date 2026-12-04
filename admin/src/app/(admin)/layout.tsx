import type { ReactNode } from 'react';
import { redirect } from 'next/navigation';
import { currentUser } from '@/lib/auth';
import Shell from '@/components/Shell';

export const dynamic = 'force-dynamic';

export default async function AdminLayout({ children }: { children: ReactNode }) {
  const u = await currentUser();
  if (!u) redirect('/login');
  if (u.role !== 'admin') redirect('/login?denied=1');
  return <Shell me={{ name: u.name, email: u.email, role: u.role }}>{children}</Shell>;
}
