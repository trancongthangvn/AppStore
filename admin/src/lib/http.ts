import { NextResponse } from 'next/server';
export const ok = (data: unknown, status = 200) => NextResponse.json(data, { status });
export const fail = (message: string, status = 400) => NextResponse.json({ error: message }, { status });
export async function body<T>(req: Request): Promise<Partial<T>> { try { return (await req.json()) as Partial<T>; } catch { return {}; } }
