import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import {
  Activity,
  ArrowLeft,
  Eye,
  EyeOff,
  LockKeyhole,
  UserRound,
} from 'lucide-react';
import { useOvullaStore } from '../context/OvullaStore';

const API_BASE_URL =
  import.meta.env.VITE_API_URL?.replace(/\/+$/, '') || 'http://localhost:3000';

const TOKEN_KEY = 'ovulla_token';
const REFRESH_TOKEN_KEY = 'ovulla_refresh_token';
const USER_KEY = 'ovulla_user';

interface ApiAuthUser {
  id?: string | number;
  email?: string;
  username?: string;
  nama?: string;
  role?: string;
  roles?: Array<string | { name?: string; kode?: string }>;
}

interface LoginApiResponse {
  accessToken?: string;
  access_token?: string;
  token?: string;
  refresh_token?: string;
  refreshToken?: string;
  user?: ApiAuthUser;
  data?: {
    accessToken?: string;
    access_token?: string;
    token?: string;
    refresh_token?: string;
    refreshToken?: string;
    user?: ApiAuthUser;
  };
  message?: string | string[];
}

function clearStoredSession() {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(REFRESH_TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
  sessionStorage.removeItem(TOKEN_KEY);
  sessionStorage.removeItem(REFRESH_TOKEN_KEY);
  sessionStorage.removeItem(USER_KEY);
}

function decodeJwtPayload(token: string): Record<string, unknown> | null {
  try {
    const parts = token.split('.');
    if (parts.length !== 3) return null;
    const base64 = parts[1].replace(/-/g, '+').replace(/_/g, '/');
    return JSON.parse(atob(base64)) as Record<string, unknown>;
  } catch {
    return null;
  }
}

function extractRoles(
  user?: Record<string, unknown>,
  token?: string
): string[] {
  const roles: string[] = [];

  const pushRole = (val: unknown) => {
    if (typeof val === 'string' && val.trim()) {
      roles.push(val.trim().toLowerCase());
    } else if (val && typeof val === 'object') {
      const obj = val as Record<string, unknown>;
      for (const key of ['name', 'kode', 'code', 'slug', 'role']) {
        if (typeof obj[key] === 'string' && obj[key].trim()) {
          roles.push(String(obj[key]).trim().toLowerCase());
        }
      }
    }
  };

  if (user) {
    pushRole(user.role);
    pushRole(user.role_name);
    pushRole(user.roleName);
    if (Array.isArray(user.roles)) user.roles.forEach(pushRole);
    if (Array.isArray(user.user_roles)) user.user_roles.forEach(pushRole);
  }

  if (roles.length === 0 && token) {
    const payload = decodeJwtPayload(token);
    if (payload) {
      pushRole(payload.role);
      pushRole(payload.role_name);
      if (Array.isArray(payload.roles)) payload.roles.forEach(pushRole);
    }
  }

  return roles;
}

export default function LoginPage() {
  const navigate = useNavigate();
  const store = useOvullaStore() as ReturnType<typeof useOvullaStore> & {
    setAuthSession?: (payload: {
      token: string;
      user: ApiAuthUser;
      role: 'admin' | 'bidan';
    }) => void;
  };

  const [identifier, setIdentifier] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [remember, setRemember] = useState(true);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleLogin = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();

    const cleanIdentifier = identifier.trim();
    if (!cleanIdentifier || !password.trim()) {
      setError('Username / email dan kata sandi wajib diisi.');
      return;
    }

    if (password.length < 6) {
      setError('Kata sandi minimal 6 karakter.');
      return;
    }

    setError('');
    setLoading(true);

    try {
      const payload = cleanIdentifier.includes('@')
        ? { email: cleanIdentifier.toLowerCase(), password }
        : { username: cleanIdentifier, email: cleanIdentifier, password };

      const response = await fetch(`${API_BASE_URL}/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });

      const body = (await response.json().catch(() => ({}))) as LoginApiResponse;

      if (!response.ok) {
        const msg = Array.isArray(body.message)
          ? body.message.join(', ')
          : body.message || 'Email/username atau kata sandi salah.';
        throw new Error(msg);
      }

      const token =
        body.access_token ||
        body.accessToken ||
        body.token ||
        body.data?.access_token ||
        body.data?.accessToken ||
        body.data?.token;

      if (!token) {
        throw new Error('Token autentikasi tidak ditemukan pada respons API.');
      }

      const refreshToken =
        body.refresh_token ||
        body.refreshToken ||
        body.data?.refresh_token ||
        body.data?.refreshToken;

      const jwtPayload = decodeJwtPayload(token);
      const sub = String(jwtPayload?.sub ?? '');

      const storage = remember ? localStorage : sessionStorage;
      clearStoredSession();
      storage.setItem(TOKEN_KEY, token);
      if (refreshToken) {
        storage.setItem(REFRESH_TOKEN_KEY, refreshToken);
      }

      const initialUser = (body.user ?? body.data?.user) as
        | Record<string, unknown>
        | undefined;
      let resolvedRoles = extractRoles(initialUser, token);
      let resolvedRole: 'admin' | 'bidan' | null = resolvedRoles.includes(
        'admin'
      )
        ? 'admin'
        : resolvedRoles.includes('bidan')
          ? 'bidan'
          : null;

      let profileUser: ApiAuthUser = {
        id: (initialUser?.id as string | number) ?? sub,
        email:
          (initialUser?.email as string) ??
          (cleanIdentifier.includes('@') ? cleanIdentifier : ''),
        username: (initialUser?.username as string) ?? cleanIdentifier,
        nama:
          (initialUser?.nama as string) ??
          (initialUser?.name as string) ??
          undefined,
      };

      const profilePaths = [
        '/auth/me',
        '/auth/profile',
        sub ? `/users/${sub}` : '',
      ].filter(Boolean);

      for (const profilePath of profilePaths) {
        try {
          const meRes = await fetch(`${API_BASE_URL}${profilePath}`, {
            headers: { Authorization: `Bearer ${token}` },
          });
          if (!meRes.ok) continue;

          const meData = (await meRes.json()) as Record<string, unknown>;
          const rawUser =
            (meData?.user as Record<string, unknown> | undefined) ??
            (meData?.data as Record<string, unknown> | undefined) ??
            meData;

          const roles = extractRoles(rawUser, token);
          if (roles.length > 0) {
            resolvedRoles = roles;
            resolvedRole = roles.includes('admin')
              ? 'admin'
              : roles.includes('bidan')
                ? 'bidan'
                : null;
          }

          profileUser = {
            id: (rawUser?.id as string | number) ?? profileUser.id,
            email: (rawUser?.email as string) ?? profileUser.email,
            username: (rawUser?.username as string) ?? profileUser.username,
            nama:
              (rawUser?.nama as string) ??
              (rawUser?.name as string) ??
              profileUser.nama,
            roles: roles.length > 0 ? (roles as ApiAuthUser['roles']) : undefined,
          };
          break;
        } catch {
          // lanjut ke fallback berikutnya
        }
      }

      if (!resolvedRole) {
        clearStoredSession();
        throw new Error(
          'Akun ini tidak memiliki akses ke portal Admin maupun Bidan.'
        );
      }

      profileUser.role = resolvedRole;
      storage.setItem(USER_KEY, JSON.stringify(profileUser));

      if (typeof store.setAuthSession === 'function') {
        store.setAuthSession({
          token,
          user: profileUser,
          role: resolvedRole,
        });
      }

      navigate(resolvedRole === 'admin' ? '/admin' : '/bidan', {
        replace: true,
      });
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Gagal terhubung ke server login.'
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={styles.page}>
      <div style={styles.decorationOne} />
      <div style={styles.decorationTwo} />

      <div style={styles.wrapper}>
        <Link to="/" style={styles.backLink}>
          <ArrowLeft size={16} /> Kembali ke Beranda
        </Link>

        <div style={styles.card}>
          <div style={styles.logo}>
            <img
              src="/ovulla-logo.png"
              alt="Logo Ovulla"
              style={styles.logoImg}
              onError={(e) => {
                e.currentTarget.style.display = 'none';
              }}
            />
            <span>Ovulla</span>
            <Activity size={24} color="#dc2e68" />
          </div>

          <div style={styles.welcome}>Selamat Datang Kembali</div>
          <h1 style={styles.heading}>Masuk ke Portal</h1>
          <p style={styles.description}>
            Gunakan akun <b>Admin</b> atau akun <b>Bidan Mitra</b> untuk
            mengakses dashboard Ovulla.
          </p>

          <form onSubmit={handleLogin} style={styles.form}>
            <div style={styles.field}>
              <label style={styles.label}>Username atau Email</label>
              <div style={styles.inputWrapper}>
                <UserRound size={18} color="#475569" />
                <input
                  type="text"
                  placeholder="contoh: admin@ovulla.com atau vaena@gmail.com"
                  value={identifier}
                  onChange={(e) => setIdentifier(e.target.value)}
                  style={styles.input}
                  autoComplete="username"
                  disabled={loading}
                />
              </div>
            </div>

            <div style={styles.field}>
              <label style={styles.label}>Kata Sandi</label>
              <div style={styles.inputWrapper}>
                <LockKeyhole size={18} color="#475569" />
                <input
                  type={showPassword ? 'text' : 'password'}
                  placeholder="Masukkan kata sandi"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  style={styles.input}
                  autoComplete="current-password"
                  disabled={loading}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  style={styles.eyeButton}
                  aria-label={
                    showPassword
                      ? 'Sembunyikan kata sandi'
                      : 'Lihat kata sandi'
                  }
                  disabled={loading}
                >
                  {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            <div style={styles.options}>
              <label style={styles.remember}>
                <input
                  type="checkbox"
                  checked={remember}
                  onChange={(e) => setRemember(e.target.checked)}
                  disabled={loading}
                />
                Ingat saya
              </label>
            </div>

            {error && <p style={styles.error}>{error}</p>}

            <button
              type="submit"
              style={{ ...styles.submit, opacity: loading ? 0.7 : 1 }}
              disabled={loading}
            >
              {loading ? 'Memproses...' : 'Masuk ke Akun'}
            </button>
          </form>

          <div style={styles.hintBox}>
            <span>
              <strong>Info akses:</strong> Arah tujuan dashboard ditentukan
              otomatis dari role akun di database (<b>admin</b> →{' '}
              <code>/admin</code>, <b>bidan</b> → <code>/bidan</code>).
            </span>
          </div>

          <p style={styles.switchText}>
            Belum punya akun Bidan Mitra?{' '}
            <Link to="/register" style={styles.switchLink}>
              Daftar sekarang
            </Link>
          </p>
        </div>

        <p style={styles.footer}>
          Dengan masuk, Anda menyetujui Ketentuan Layanan &amp; Kebijakan
          Privasi Ovulla.
        </p>
      </div>
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  page: {
    minHeight: '100vh',
    width: '100%',
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    padding: '32px 20px',
    background:
      'linear-gradient(135deg, #fff5f8 0%, #ffffff 55%, #eef5fc 100%)',
    position: 'relative',
    overflow: 'hidden',
  },
  decorationOne: {
    position: 'absolute',
    width: 320,
    height: 320,
    border: '2px solid rgba(220,46,104,0.09)',
    borderRadius: '50%',
    top: -140,
    right: -100,
  },
  decorationTwo: {
    position: 'absolute',
    width: 320,
    height: 320,
    border: '2px solid rgba(1,24,55,0.06)',
    borderRadius: '50%',
    bottom: -160,
    left: -120,
  },
  wrapper: {
    width: '100%',
    maxWidth: 460,
    position: 'relative',
    zIndex: 1,
  },
  backLink: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 7,
    color: '#011837',
    textDecoration: 'none',
    fontSize: 13,
    fontWeight: 700,
    marginBottom: 14,
  },
  card: {
    backgroundColor: '#fff',
    border: '1px solid #f0e4e9',
    borderRadius: 24,
    padding: '34px 32px 28px',
    boxShadow: '0 18px 45px rgba(1,24,55,0.08)',
  },
  logo: {
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    gap: 8,
    fontSize: 28,
    fontWeight: 800,
    color: '#011837',
    marginBottom: 18,
  },
  logoImg: {
    width: 32,
    height: 32,
    objectFit: 'contain',
    borderRadius: 8,
  },
  welcome: {
    display: 'table',
    margin: '0 auto 12px',
    padding: '6px 14px',
    borderRadius: 999,
    backgroundColor: '#fce4ec',
    color: '#dc2e68',
    fontSize: 12,
    fontWeight: 700,
  },
  heading: {
    textAlign: 'center',
    fontSize: 28,
    fontWeight: 800,
    color: '#011837',
    margin: '0 0 8px',
  },
  description: {
    textAlign: 'center',
    color: '#64748b',
    fontSize: 13.5,
    lineHeight: 1.65,
    margin: '0 0 24px',
  },
  form: {
    display: 'flex',
    flexDirection: 'column',
    gap: 17,
  },
  field: {
    display: 'flex',
    flexDirection: 'column',
    gap: 7,
  },
  label: {
    fontSize: 13,
    fontWeight: 700,
    color: '#1e293b',
  },
  inputWrapper: {
    display: 'flex',
    alignItems: 'center',
    gap: 10,
    height: 46,
    padding: '0 14px',
    border: '1px solid #d7e0eb',
    borderRadius: 12,
    backgroundColor: '#fff',
  },
  input: {
    border: 'none',
    outline: 'none',
    width: '100%',
    fontSize: 14,
    color: '#011837',
    backgroundColor: 'transparent',
    minWidth: 0,
  },
  eyeButton: {
    border: 'none',
    background: 'transparent',
    cursor: 'pointer',
    display: 'flex',
    alignItems: 'center',
    color: '#64748b',
    padding: 0,
  },
  options: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  remember: {
    display: 'flex',
    alignItems: 'center',
    gap: 8,
    color: '#475569',
    fontSize: 12.5,
    fontWeight: 600,
    cursor: 'pointer',
  },
  error: {
    color: '#dc2e68',
    fontSize: 12.5,
    fontWeight: 600,
    margin: '-4px 0 0',
  },
  submit: {
    height: 46,
    border: 'none',
    borderRadius: 999,
    backgroundColor: '#011837',
    color: '#fff',
    fontSize: 14.5,
    fontWeight: 700,
    cursor: 'pointer',
    marginTop: 2,
    boxShadow: '0 10px 22px rgba(1,24,55,0.18)',
  },
  hintBox: {
    marginTop: 18,
    padding: '12px 14px',
    borderRadius: 12,
    backgroundColor: '#f4f8fc',
    border: '1px solid #dce7f5',
    fontSize: 12,
    lineHeight: 1.6,
    color: '#334155',
  },
  switchText: {
    textAlign: 'center',
    fontSize: 13,
    color: '#64748b',
    margin: '18px 0 0',
  },
  switchLink: {
    color: '#dc2e68',
    fontWeight: 700,
    textDecoration: 'none',
  },
  footer: {
    textAlign: 'center',
    color: '#64748b',
    fontSize: 12,
    marginTop: 18,
  },
};
