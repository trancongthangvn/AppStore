import { Suspense } from 'react';
import { notFound } from 'next/navigation';
import DataView from '@/components/DataView';
import { resourceByName } from '@/lib/schema';

export async function generateMetadata({ params }: { params: Promise<{ resource: string }> }) {
  const r = resourceByName((await params).resource);
  return { title: r ? `${r.title} · App Store Admin` : 'App Store Admin' };
}

export default async function ResourcePage({ params }: { params: Promise<{ resource: string }> }) {
  const r = resourceByName((await params).resource);
  if (!r) notFound();
  return <Suspense><DataView resource={r} /></Suspense>;
}
