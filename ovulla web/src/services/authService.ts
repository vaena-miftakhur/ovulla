import { apiFetch, clearAuthStorage, setAuthSession } from './api';

export type PortalRole = 'admin' | 'bidan';

export interface AuthUser {
  id: string | number;
  email: string;
  role?: PortalRole | string;
  roles?: Array<string | { name?: string; kode?: string }>;
  nama?: string;
}

interface LoginResponse {
  accessToken?: string;
  access_token?: string;
  token?: string;
  refresh_token?: string;
  refreshToken?: string;
  user?: AuthUser;
  data?: {
    accessToken?: string;
    access_token?: string;
    token?: string;
    refresh_token?: string;
    refreshToken?: string;
    user?: AuthUser;
  };
}

function extractRoles(input: unknown): string[] {
  const roles: string[] = [];
  const push = (val: unknown) => {
    if (typeof val === 'string' && val.trim()) {
      roles.push(val.trim().toLowerCase());
    } else if (val && typeof val === 'object') {
      const obj = val as Record<string, unknown>;
      for (const k of ['name', 'kode', 'code', 'slug', 'role']) {
        if (typeof obj[k] === 'string' && obj[k].trim()) {
          roles.push(String(obj[k]).trim().toLowerCase());
        }
      }
    }
  };

  if (!input || typeof input !== 'object') return roles;
  const obj = input as Record<string, unknown>;
  push(obj.role);
  push(obj.role_name);
  push(obj.roleName);
  if (Array.isArray(obj.roles)) obj.roles.forEach(push);
  if (Array.isArray(obj.user_roles)) obj.user_roles.forEach(push);
  return roles;
}

export function decodeJwtPayload(token: string): Record<string, unknown> | null {
  try {
    const parts = token.split('.');
    if (parts.length !== 3) return null;
    const base64 = parts[1].replace(/-/g, '+').replace(/_/g, '/');
    return JSON.parse(atob(base64)) as Record<string, unknown>;
  } catch {
    return null;
  }
}

async function tryFetchProfile(token: string): Promise<Record<string, unknown> | null> {
  const baseUrl =
    import.meta.env.VITE_API_URL?.replace(/\/+$/, '') || 'http://localhost:3000';

  for (const path of ['/auth/me', '/auth/profile']) {
    try {
      const res = await fetch(`${baseUrl}${path}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      if (!res.ok) continue;
      const json = (await res.json()) as Record<string, unknown>;
      return (
        (json.user as Record<string, unknown> | undefined) ??
        (json.data as Record<string, unknown> | undefined) ??
        json
      );
    } catch {
      // abaikan, lanjut ke kandidat berikutnya
    }
  }
  return null;
}

export async function loginPortal(
  email: string,
  password: string,
  remember: boolean
): Promise<{ user: AuthUser; role: PortalRole; token: string }> {
  const normalizedEmail = email.trim().toLowerCase();
  const payload = await apiFetch<LoginResponse>('/auth/login', {
    method: 'POST',
    body: JSON.stringify({ email: normalizedEmail, password }),
  });

  const token =
    payload.access_token ||
    payload.accessToken ||
    payload.token ||
    payload.data?.access_token ||
    payload.data?.accessToken ||
    payload.data?.token;

  if (!token) {
    throw new Error('Token login tidak ditemukan pada respons server.');
  }

  const jwt = decodeJwtPayload(token);
  const sub = String(jwt?.sub ?? '');

  // Simpan token dulu agar apiFetch berikutnya bisa pakai Authorization header
  setAuthSession(token, undefined, remember);

  const rawUser = payload.user ?? payload.data?.user;
  const profile = rawUser ? (rawUser as unknown as Record<string, unknown>) : await tryFetchProfile(token);

  const roles = [
    ...extractRoles(profile),
    ...extractRoles(jwt),
  ];

  const role: PortalRole | null = roles.includes('admin')
    ? 'admin'
    : roles.includes('bidan')
      ? 'bidan'
      : null;

  if (!role) {
    clearAuthStorage();
    throw new Error(
      'Role akun tidak terdeteksi dari token/profil. Pastikan endpoint /auth/me mengembalikan role atau sertakan roles di JWT.'
    );
  }

  const normalizedUser: AuthUser = {
    id: (profile?.id as string | number) ?? sub,
    email: (profile?.email as string) ?? normalizedEmail,
    nama: (profile?.nama as string) ?? (profile?.name as string),
    role,
    roles: roles.length > 0 ? roles : [role],
  };

  setAuthSession(token, normalizedUser, remember);
  return { user: normalizedUser, role, token };
}

export function logoutPortal() {
  clearAuthStorage();
}
