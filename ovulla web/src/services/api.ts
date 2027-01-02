const BASE_URL =
  import.meta.env.VITE_API_URL?.replace(/\/+$/, '') || 'http://localhost:3000';

const TOKEN_KEY = 'ovulla_token';
const REFRESH_TOKEN_KEY = 'ovulla_refresh_token';
const USER_KEY = 'ovulla_user';

export interface ApiError extends Error {
  status?: number;
  data?: unknown;
}

export function getToken(): string | null {
  return (
    localStorage.getItem(TOKEN_KEY) || sessionStorage.getItem(TOKEN_KEY)
  );
}

export function getRefreshToken(): string | null {
  return (
    localStorage.getItem(REFRESH_TOKEN_KEY) ||
    sessionStorage.getItem(REFRESH_TOKEN_KEY)
  );
}

export function getStoredUser<T = unknown>(): T | null {
  const raw =
    localStorage.getItem(USER_KEY) || sessionStorage.getItem(USER_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw) as T;
  } catch {
    return null;
  }
}

export function setAuthSession(
  token: string,
  user?: unknown,
  remember = true,
  refreshToken?: string
) {
  const existingUser = user === undefined ? getStoredUser() : user;
  const existingRefresh =
    refreshToken === undefined ? getRefreshToken() : refreshToken;

  clearAuthStorage();
  const storage = remember ? localStorage : sessionStorage;
  storage.setItem(TOKEN_KEY, token);

  if (existingRefresh) {
    storage.setItem(REFRESH_TOKEN_KEY, existingRefresh);
  }
  if (existingUser !== undefined && existingUser !== null) {
    storage.setItem(USER_KEY, JSON.stringify(existingUser));
  }
}

export function clearAuthStorage() {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(REFRESH_TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
  sessionStorage.removeItem(TOKEN_KEY);
  sessionStorage.removeItem(REFRESH_TOKEN_KEY);
  sessionStorage.removeItem(USER_KEY);
}

export async function apiFetch<T>(
  path: string,
  init: RequestInit & { skipAuth?: boolean } = {}
): Promise<T> {
  const { skipAuth = false, ...requestInit } = init;
  const token = skipAuth ? null : getToken();
  const isFormData =
    typeof FormData !== 'undefined' && requestInit.body instanceof FormData;

  const headers = new Headers(requestInit.headers);

  if (!isFormData && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }

  if (token && !headers.has('Authorization')) {
    headers.set('Authorization', `Bearer ${token}`);
  }

  const normalizedPath = path.startsWith('/') ? path : `/${path}`;
  const res = await fetch(`${BASE_URL}${normalizedPath}`, {
    ...requestInit,
    headers,
  });

  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    const message = Array.isArray(data?.message)
      ? data.message.join(', ')
      : data?.message || `Request gagal (${res.status}).`;

    const err = new Error(message) as ApiError;
    err.status = res.status;
    err.data = data;
    throw err;
  }

  return data as T;
}

