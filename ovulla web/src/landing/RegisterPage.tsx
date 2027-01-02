import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import {
  Activity,
  ArrowLeft,
  BadgeCheck,
  CheckCircle2,
  Eye,
  EyeOff,
  LockKeyhole,
  Mail,
  MapPin,
  UserRound,
} from 'lucide-react';
import { apiFetch } from '../services/api';

export default function RegisterPage() {
  const navigate = useNavigate();

  const [nama, setNama] = useState('');
  const [email, setEmail] = useState('');
  const [noStr, setNoStr] = useState('');
  const [lokasiPraktik, setLokasiPraktik] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState('');
  const [submittedName, setSubmittedName] = useState<string | null>(null);

  const handleSubmit = async(e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();

    if (
      !nama.trim() ||
      !email.trim() ||
      !noStr.trim() ||
      !lokasiPraktik.trim() ||
      !password.trim()
    ) {
      setError('Semua kolom wajib diisi.');
      return;
    }

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      setError('Masukkan alamat email yang valid.');
      return;
    }

    if (password.length < 8) {
      setError('Kata sandi minimal 8 karakter.');
      return;
    }

    if (password !== confirmPassword) {
      setError('Konfirmasi kata sandi tidak cocok.');
      return;
    }

    setError('');
    try {
      await apiFetch('/register-bidan', {
        method: 'POST',
        skipAuth: true,
        body: JSON.stringify({ nama, email, password, noStr, lokasiPraktik }),
      });
      setSubmittedName(nama.trim());
    } catch (err) {
      setError((err as Error).message);
    }
  };

  if (submittedName) {
    return (
      <div style={styles.page}>
        <div style={styles.decorationOne} />
        <div style={styles.decorationTwo} />

        <div style={styles.wrapper}>
          <div style={{ ...styles.card, textAlign: 'center' }}>
            <div style={styles.successIcon}>
              <CheckCircle2 size={36} color="#15803d" />
            </div>
            <div style={{ ...styles.welcome, backgroundColor: '#fef3c7', color: '#b45309' }}>
              Menunggu ACC Admin
            </div>
            <h1 style={styles.heading}>Pendaftaran Terkirim!</h1>
            <p style={styles.description}>
              Akun yang didaftarkan masuk ke antrean verifikasi Admin. Data pasien
              baru bisa diakses setelah disetujui.
            </p>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              <button
                type="button"
                onClick={() => navigate('/login')}
                style={styles.submit}
              >
                Lanjut ke Halaman Masuk
              </button>
              <Link to="/" style={styles.secondaryBtn}>
                Kembali ke Beranda
              </Link>
            </div>
          </div>
        </div>
      </div>
    );
  }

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

          <div style={styles.welcome}>Pendaftaran Mitra</div>
          <h1 style={styles.heading}>Daftar Bidan Mitra</h1>
          <p style={styles.description}>
            Akun yang didaftarkan otomatis masuk ke antrean verifikasi Admin.
            Data pasien baru bisa diakses setelah disetujui.
          </p>

          <form onSubmit={handleSubmit} style={styles.form}>
            <div style={styles.field}>
              <label style={styles.label}>Nama Lengkap &amp; Gelar</label>
              <div style={styles.inputWrapper}>
                <UserRound size={18} color="#475569" />
                <input
                  type="text"
                  placeholder="contoh: Bidan Larasati, S.Tr.Keb"
                  value={nama}
                  onChange={(e) => setNama(e.target.value)}
                  style={styles.input}
                />
              </div>
            </div>

            <div style={styles.field}>
              <label style={styles.label}>Email</label>
              <div style={styles.inputWrapper}>
                <Mail size={18} color="#475569" />
                <input
                  type="email"
                  placeholder="contoh: larasati@ovulla.id"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  style={styles.input}
                />
              </div>
            </div>

            <div style={styles.twoCol}>
              <div style={styles.field}>
                <label style={styles.label}>No. STR</label>
                <div style={styles.inputWrapper}>
                  <BadgeCheck size={18} color="#475569" />
                  <input
                    type="text"
                    placeholder="STR-3328-2026-04"
                    value={noStr}
                    onChange={(e) => setNoStr(e.target.value)}
                    style={styles.input}
                  />
                </div>
              </div>

              <div style={styles.field}>
                <label style={styles.label}>Lokasi Praktik</label>
                <div style={styles.inputWrapper}>
                  <MapPin size={18} color="#475569" />
                  <input
                    type="text"
                    placeholder="Tegal / Slawi"
                    value={lokasiPraktik}
                    onChange={(e) => setLokasiPraktik(e.target.value)}
                    style={styles.input}
                  />
                </div>
              </div>
            </div>

            <div style={styles.field}>
              <label style={styles.label}>Kata Sandi</label>
              <div style={styles.inputWrapper}>
                <LockKeyhole size={18} color="#475569" />
                <input
                  type={showPassword ? 'text' : 'password'}
                  placeholder="Minimal 8 karakter"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  style={styles.input}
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
                >
                  {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            <div style={styles.field}>
              <label style={styles.label}>Konfirmasi Kata Sandi</label>
              <div style={styles.inputWrapper}>
                <LockKeyhole size={18} color="#475569" />
                <input
                  type={showPassword ? 'text' : 'password'}
                  placeholder="Ulangi kata sandi"
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  style={styles.input}
                />
              </div>
            </div>

            {error && <p style={styles.error}>{error}</p>}

            <button type="submit" style={styles.submit}>
              Daftar Sekarang
            </button>
          </form>

          <p style={styles.switchText}>
            Sudah punya akun?{' '}
            <Link to="/login" style={styles.switchLink}>
              Masuk di sini
            </Link>
          </p>
        </div>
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
    maxWidth: 500,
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
    padding: '32px 32px 28px',
    boxShadow: '0 18px 45px rgba(1,24,55,0.08)',
  },
  logo: {
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    gap: 8,
    fontSize: 26,
    fontWeight: 800,
    color: '#011837',
    marginBottom: 16,
  },
  logoImg: {
    width: 30,
    height: 30,
    objectFit: 'contain',
    borderRadius: 8,
  },
  welcome: {
    display: 'table',
    margin: '0 auto 10px',
    padding: '6px 14px',
    borderRadius: 999,
    backgroundColor: '#fce4ec',
    color: '#dc2e68',
    fontSize: 12,
    fontWeight: 700,
  },
  heading: {
    textAlign: 'center',
    fontSize: 27,
    fontWeight: 800,
    color: '#011837',
    margin: '0 0 8px',
  },
  description: {
    textAlign: 'center',
    color: '#64748b',
    fontSize: 13,
    lineHeight: 1.65,
    margin: '0 0 22px',
  },
  form: {
    display: 'flex',
    flexDirection: 'column',
    gap: 15,
  },
  twoCol: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
    gap: 12,
  },
  field: {
    display: 'flex',
    flexDirection: 'column',
    gap: 6,
  },
  label: {
    fontSize: 12.5,
    fontWeight: 700,
    color: '#1e293b',
  },
  inputWrapper: {
    display: 'flex',
    alignItems: 'center',
    gap: 10,
    height: 44,
    padding: '0 13px',
    border: '1px solid #d7e0eb',
    borderRadius: 12,
    backgroundColor: '#fff',
  },
  input: {
    border: 'none',
    outline: 'none',
    width: '100%',
    fontSize: 13.5,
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
  error: {
    color: '#dc2e68',
    fontSize: 12.5,
    fontWeight: 600,
    margin: 0,
  },
  submit: {
    height: 46,
    border: 'none',
    borderRadius: 999,
    backgroundColor: '#dc2e68',
    color: '#fff',
    fontSize: 14.5,
    fontWeight: 700,
    cursor: 'pointer',
    marginTop: 4,
    boxShadow: '0 10px 22px rgba(220,46,104,0.22)',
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
  successIcon: {
    width: 68,
    height: 68,
    borderRadius: '50%',
    backgroundColor: '#dcfce7',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    margin: '0 auto 14px',
  },
  secondaryBtn: {
    display: 'inline-flex',
    alignItems: 'center',
    justifyContent: 'center',
    height: 44,
    borderRadius: 999,
    border: '1px solid #d7e0eb',
    color: '#011837',
    textDecoration: 'none',
    fontSize: 13.5,
    fontWeight: 700,
  },
};