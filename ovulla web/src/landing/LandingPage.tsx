import React from 'react';
import { Link } from 'react-router-dom';
import {
  Activity,
  ArrowRight,
  Award,
  CalendarHeart,
  CheckCircle2,
  Heart,
  Home,
  Info,
  LayoutGrid,
  Sparkles,
  Stethoscope,
  ShieldCheck,
} from 'lucide-react';

export default function LandingPage() {
  const features = [
    {
      icon: <CalendarHeart size={26} />,
      title: 'Pemantauan Menstruasi',
      description:
        'Catat siklus menstruasi, kenali fase tubuh setiap bulan, dan pantau pola keteraturan secara akurat.',
      tag: 'Mode Menstruasi',
    },
    {
      icon: <Heart size={26} />,
      title: 'Perencanaan Kehamilan',
      description:
        'Estimasi masa subur, jadwal tes LH/hCG, serta skrining awal risiko PCOS dan kesuburan pasangan.',
      tag: 'Mode Promil',
    },
    {
      icon: <ShieldCheck size={26} />,
      title: 'Pencegahan Kehamilan',
      description:
        'Informasi metode & alat kontrasepsi lengkap dengan pengingat jadwal minum pil atau kontrol ulang.',
      tag: 'Mode Kontrasepsi',
    },
  ];

  const advantages = [
    'Terhubung langsung antara pengguna APK, Bidan Mitra, dan Admin',
    'Dilengkapi skrining awal berbasis model Machine Learning (ONNX)',
    'Antarmuka ramah, modern, dan mudah digunakan sehari-hari',
    'Mendukung pendampingan serta edukasi oleh tenaga kesehatan terverifikasi',
  ];

  return (
    <div style={styles.page}>
      {/* NAVBAR */}
      <nav style={styles.navbar}>
        <a href="#beranda" style={styles.logo}>
          <img
            src="/ovulla-logo.png"
            alt="Logo Ovulla"
            style={styles.logoImg}
            onError={(e) => {
              e.currentTarget.style.display = 'none';
            }}
          />
          <span>
            OVU<span style={{ color: '#dc2e68' }}>LLA</span>
          </span>
        </a>

        <div className="ovulla-nav-links" style={styles.navLinks}>
          <a href="#beranda" style={styles.navLink}>Beranda</a>
          <a href="#fitur" style={styles.navLink}>Fitur</a>
          <a href="#keunggulan" style={styles.navLink}>Keunggulan</a>
          <a href="#tentang" style={styles.navLink}>Tentang Kami</a>
        </div>

        <div style={styles.navActions}>
          <Link to="/login" style={styles.loginButton}>
            Masuk
          </Link>
          <Link to="/register" style={styles.registerButton}>
            Daftar
          </Link>
        </div>
      </nav>

      {/* HERO SECTION */}
      <section id="beranda" style={styles.hero}>
        <div className="ovulla-hero-grid" style={styles.heroInner}>
          <div style={styles.heroContent}>
            <div style={styles.heroBadge}>
              <Sparkles size={15} color="#dc2e68" />
              <span>Portal Admin &amp; Bidan Mitra Ovulla</span>
            </div>

            <h1 style={styles.heroTitle}>
              Lebih Kenal Tubuh,
              <br />
              Lebih <span style={{ color: '#dc2e68' }}>Peduli Diri</span>
              <br />
              Bersama Ovulla.
            </h1>

            <p style={styles.heroDescription}>
              Ovulla membantu perempuan memantau siklus menstruasi, merencanakan
              kehamilan, memilih kontrasepsi, dan terhubung langsung dengan
              Bidan Mitra terverifikasi dalam satu ekosistem digital.
            </p>

            <div className="ovulla-hero-actions" style={styles.heroActions}>
              <Link to="/register" style={styles.primaryButton}>
                Daftar Bidan Mitra <ArrowRight size={18} />
              </Link>
              <Link to="/login" style={styles.secondaryButton}>
                Masuk ke Dashboard
              </Link>
            </div>

            <div className="ovulla-hero-note" style={styles.heroNote}>
              <CheckCircle2 size={17} color="#dc2e68" />
              <span>Terintegrasi dengan data aplikasi mobile Ovulla (APK).</span>
            </div>
          </div>

          <div style={styles.heroVisual}>
            <div style={styles.heroCard}>
              <img
                src="/ovulla-hero.png"
                alt="Ilustrasi kesehatan reproduksi Ovulla"
                style={styles.heroImage}
              />
            </div>
          </div>
        </div>
      </section>

      {/* FEATURE SECTION */}
      <section id="fitur" style={styles.featureSection}>
        <div style={styles.sectionHeading}>
          <span style={styles.sectionLabel}>LAYANAN OVULLA</span>
          <h2 style={styles.sectionTitle}>
            Tiga Mode Utama <span style={{ color: '#dc2e68' }}>Ovulla</span>
          </h2>
          <p style={styles.sectionDescription}>
            Seluruh mode dan field data diselaraskan antara APK pengguna,
            dashboard Admin, dan panel Bidan Mitra.
          </p>
        </div>

        <div className="ovulla-feature-grid" style={styles.featureGrid}>
          {features.map((feature) => (
            <div key={feature.title} style={styles.featureCard}>
              <div style={styles.featureTop}>
                <div style={styles.featureIcon}>{feature.icon}</div>
                <span style={styles.featureTag}>{feature.tag}</span>
              </div>
              <h3 style={styles.featureTitle}>{feature.title}</h3>
              <p style={styles.featureDescription}>{feature.description}</p>
              <Link to="/register" style={styles.featureLink}>
                Gabung sekarang <ArrowRight size={15} />
              </Link>
            </div>
          ))}
        </div>
      </section>

      {/* ADVANTAGE SECTION */}
      <section id="keunggulan" style={styles.advantageSection}>
        <div className="ovulla-advantage-grid" style={styles.advantageInner}>
          <div style={styles.advantageVisual}>
            <div style={styles.advantageCard}>
              <div style={styles.advantageMainIcon}>
                <Stethoscope size={38} color="#dc2e68" />
              </div>
              <h3 style={styles.advantageCardTitle}>
                Kesehatan Reproduksi Lebih Terpantau
              </h3>
              <p style={styles.advantageCardText}>
                Pantau siklus, hasil skrining PCOS &amp; kesuburan, edukasi, dan
                rekomendasi KB pasien dalam satu alur kerja yang rapi.
              </p>
              <div style={styles.advantageDecoration}>
                <Heart size={24} color="#dc2e68" fill="#fce4ec" />
                <Activity size={24} color="#dc2e68" />
                <CalendarHeart size={24} color="#dc2e68" />
              </div>
            </div>
          </div>

          <div style={styles.advantageContent}>
            <span style={styles.sectionLabel}>KENAPA OVULLA?</span>
            <h2 style={styles.advantageTitle}>
              Pendamping Digital untuk Memahami Kesehatan Reproduksi
            </h2>
            <p style={styles.advantageDescription}>
              Ovulla menggabungkan teknologi analisis data dan peran aktif bidan
              mitra agar pasien mendapatkan panduan yang cepat, terukur, dan
              mudah dipahami.
            </p>

            <div style={styles.advantageList}>
              {advantages.map((item) => (
                <div key={item} style={styles.advantageItem}>
                  <CheckCircle2 size={20} color="#dc2e68" />
                  <span>{item}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* ABOUT SECTION */}
      <section id="tentang" style={styles.aboutSection}>
        <div style={styles.aboutContent}>
          <span style={styles.sectionLabel}>TENTANG OVULLA</span>
          <h2 style={styles.aboutTitle}>
            Apa Itu <span style={{ color: '#dc2e68' }}>Ovulla?</span>
          </h2>
          <p style={styles.aboutDescription}>
            Ovulla adalah platform kesehatan reproduksi perempuan yang membantu
            pengguna memahami pola siklus menstruasi, merencanakan kehamilan,
            serta mendapatkan rekomendasi alat kontrasepsi yang tepat melalui
            dukungan aplikasi mobile dan tenaga kesehatan mitra.
          </p>
        </div>
      </section>

      {/* CTA SECTION */}
      <section style={styles.ctaSection}>
        <h2 style={styles.ctaTitle}>
          Siap Bergabung Bersama Ekosistem Ovulla?
        </h2>
        <p style={styles.ctaDescription}>
          Masuk sebagai Admin atau Bidan Mitra, atau daftarkan praktik bidan
          Anda sekarang.
        </p>
        <div style={styles.ctaActions}>
          <Link to="/register" style={styles.ctaPrimary}>
            Daftar Sekarang <ArrowRight size={17} />
          </Link>
          <Link to="/login" style={styles.ctaSecondary}>
            Sudah Punya Akun? Masuk
          </Link>
        </div>
      </section>

      {/* FOOTER */}
      <footer style={styles.footer}>
        <div style={styles.footerTop}>
          <div>
            <a href="#beranda" style={styles.footerLogo}>
              <Activity size={22} color="#fd36ab" />
              <span>OVULLA</span>
            </a>
            <p style={styles.footerDescription}>
              Sahabat digital untuk memahami kesehatan reproduksi perempuan.
            </p>
          </div>

          <div style={styles.footerLinks}>
            <strong>Menu</strong>
            <a href="#beranda" style={styles.footerLinkItem}>
              <Home size={15} /> Beranda
            </a>
            <a href="#fitur" style={styles.footerLinkItem}>
              <LayoutGrid size={15} /> Fitur
            </a>
            <a href="#keunggulan" style={styles.footerLinkItem}>
              <Award size={15} /> Keunggulan
            </a>
            <a href="#tentang" style={styles.footerLinkItem}>
              <Info size={15} /> Tentang Kami
            </a>
          </div>

          <div style={styles.footerLinks}>
            <strong>Akses Portal</strong>
            <Link to="/login" style={styles.footerLinkItem}>Masuk</Link>
            <Link to="/register" style={styles.footerLinkItem}>Daftar Bidan Mitra</Link>
          </div>
        </div>

        <div style={styles.footerBottom}>
          <span>© 2026 Ovulla. All Rights Reserved.</span>
        </div>
      </footer>
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  page: {
    width: '100%',
    minHeight: '100vh',
    color: '#011837',
    backgroundColor: '#fff',
    overflowX: 'hidden',
  },
  navbar: {
    height: 76,
    padding: '0 7%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'space-between',
    backgroundColor: 'rgba(255,255,255,0.95)',
    backdropFilter: 'blur(10px)',
    borderBottom: '1px solid #f4e6ea',
    position: 'sticky',
    top: 0,
    zIndex: 100,
    gap: 20,
  },
  logo: {
    display: 'flex',
    alignItems: 'center',
    gap: 10,
    color: '#011837',
    fontSize: 22,
    fontWeight: 800,
    textDecoration: 'none',
    letterSpacing: '-0.5px',
  },
  logoImg: {
    width: 34,
    height: 34,
    objectFit: 'contain',
    borderRadius: 10,
  },
  navLinks: {
    display: 'flex',
    alignItems: 'center',
    gap: 30,
  },
  navLink: {
    textDecoration: 'none',
    color: '#475569',
    fontSize: 13.5,
    fontWeight: 600,
  },
  navActions: {
    display: 'flex',
    alignItems: 'center',
    gap: 12,
  },
  loginButton: {
    textDecoration: 'none',
    color: '#011837',
    fontWeight: 700,
    fontSize: 13.5,
    padding: '10px 18px',
    borderRadius: 999,
    border: '1px solid #dce6f2',
    backgroundColor: '#fff',
  },
  registerButton: {
    textDecoration: 'none',
    color: '#fff',
    backgroundColor: '#dc2e68',
    padding: '10px 20px',
    borderRadius: 999,
    fontWeight: 700,
    fontSize: 13.5,
    boxShadow: '0 6px 16px rgba(220,46,104,0.22)',
  },
  hero: {
    padding: '72px 7%',
    background:
      'linear-gradient(135deg, #fff5f8 0%, #ffffff 55%, #f2f7fd 100%)',
  },
  heroInner: {
    maxWidth: 1180,
    margin: '0 auto',
    display: 'grid',
    gridTemplateColumns: '1.1fr 0.9fr',
    alignItems: 'center',
    gap: 48,
  },
  heroContent: {
    maxWidth: 580,
  },
  heroBadge: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 8,
    padding: '8px 15px',
    backgroundColor: '#fce4ec',
    borderRadius: 999,
    color: '#dc2e68',
    fontSize: 12.5,
    fontWeight: 700,
    marginBottom: 22,
  },
  heroTitle: {
    fontSize: 'clamp(34px, 4.4vw, 54px)',
    lineHeight: 1.15,
    letterSpacing: '-1.5px',
    margin: '0 0 20px',
    fontWeight: 800,
    color: '#011837',
  },
  heroDescription: {
    color: '#475569',
    fontSize: 15.5,
    lineHeight: 1.75,
    marginBottom: 30,
  },
  heroActions: {
    display: 'flex',
    alignItems: 'center',
    flexWrap: 'wrap',
    gap: 14,
  },
  primaryButton: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 9,
    padding: '14px 24px',
    borderRadius: 999,
    backgroundColor: '#dc2e68',
    color: '#fff',
    textDecoration: 'none',
    fontWeight: 700,
    fontSize: 14,
    boxShadow: '0 10px 24px rgba(220,46,104,0.24)',
  },
  secondaryButton: {
    display: 'inline-flex',
    alignItems: 'center',
    padding: '14px 22px',
    border: '1px solid #cbd5e1',
    borderRadius: 999,
    color: '#011837',
    backgroundColor: '#fff',
    textDecoration: 'none',
    fontWeight: 700,
    fontSize: 14,
  },
  heroNote: {
    display: 'flex',
    alignItems: 'center',
    gap: 9,
    marginTop: 26,
    fontSize: 12.5,
    color: '#64748b',
    fontWeight: 600,
  },
  heroVisual: {
    display: 'flex',
    justifyContent: 'center',
  },
  heroCard: {
    backgroundColor: '#fff',
    borderRadius: 28,
    padding: 20,
    border: '1px solid #f4e6ea',
    boxShadow: '0 20px 50px rgba(1,24,55,0.08)',
    maxWidth: 440,
    width: '100%',
  },
  heroImage: {
    width: '100%',
    height: 'auto',
    display: 'block',
    borderRadius: 18,
  },
  featureSection: {
    padding: '80px 7%',
    backgroundColor: '#fff',
  },
  sectionHeading: {
    textAlign: 'center',
    maxWidth: 660,
    margin: '0 auto 44px',
  },
  sectionLabel: {
    color: '#dc2e68',
    fontSize: 12,
    fontWeight: 800,
    letterSpacing: 1.4,
  },
  sectionTitle: {
    fontSize: 32,
    fontWeight: 800,
    letterSpacing: '-0.8px',
    margin: '12px 0',
    color: '#011837',
  },
  sectionDescription: {
    color: '#64748b',
    fontSize: 14.5,
    lineHeight: 1.75,
  },
  featureGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(3, minmax(0, 1fr))',
    gap: 22,
    maxWidth: 1120,
    margin: '0 auto',
  },
  featureCard: {
    padding: 28,
    borderRadius: 22,
    border: '1px solid #f0e4e9',
    backgroundColor: '#fff',
    boxShadow: '0 10px 30px rgba(1,24,55,0.04)',
    display: 'flex',
    flexDirection: 'column',
  },
  featureTop: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 20,
  },
  featureIcon: {
    width: 54,
    height: 54,
    borderRadius: 16,
    backgroundColor: '#fce4ec',
    color: '#dc2e68',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
  },
  featureTag: {
    fontSize: 11.5,
    fontWeight: 700,
    padding: '5px 12px',
    borderRadius: 999,
    backgroundColor: '#f4f8fc',
    color: '#011837',
  },
  featureTitle: {
    fontSize: 18,
    fontWeight: 800,
    color: '#011837',
    margin: '0 0 10px',
  },
  featureDescription: {
    fontSize: 13.5,
    lineHeight: 1.75,
    color: '#64748b',
    flex: 1,
    margin: '0 0 18px',
  },
  featureLink: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 6,
    color: '#dc2e68',
    textDecoration: 'none',
    fontWeight: 700,
    fontSize: 13,
  },
  advantageSection: {
    padding: '80px 7%',
    backgroundColor: '#fff7f9',
  },
  advantageInner: {
    maxWidth: 1120,
    margin: '0 auto',
    display: 'grid',
    gridTemplateColumns: '0.9fr 1.1fr',
    alignItems: 'center',
    gap: 64,
  },
  advantageVisual: {
    display: 'flex',
    justifyContent: 'center',
  },
  advantageCard: {
    width: '100%',
    maxWidth: 380,
    padding: 34,
    backgroundColor: '#fff',
    borderRadius: 24,
    border: '1px solid #f4e6ea',
    textAlign: 'center',
    boxShadow: '0 16px 40px rgba(1,24,55,0.06)',
  },
  advantageMainIcon: {
    width: 82,
    height: 82,
    margin: '0 auto 20px',
    borderRadius: 22,
    backgroundColor: '#fce4ec',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
  },
  advantageCardTitle: {
    fontSize: 20,
    fontWeight: 800,
    color: '#011837',
    lineHeight: 1.35,
    margin: '0 0 10px',
  },
  advantageCardText: {
    fontSize: 13.5,
    color: '#64748b',
    lineHeight: 1.75,
    margin: 0,
  },
  advantageDecoration: {
    display: 'flex',
    justifyContent: 'center',
    gap: 24,
    paddingTop: 20,
    marginTop: 20,
    borderTop: '1px solid #f1f5f9',
  },
  advantageContent: {
    maxWidth: 560,
  },
  advantageTitle: {
    fontSize: 32,
    lineHeight: 1.25,
    letterSpacing: '-0.8px',
    margin: '12px 0 14px',
    fontWeight: 800,
    color: '#011837',
  },
  advantageDescription: {
    fontSize: 14.5,
    lineHeight: 1.8,
    color: '#475569',
    marginBottom: 24,
  },
  advantageList: {
    display: 'flex',
    flexDirection: 'column',
    gap: 15,
  },
  advantageItem: {
    display: 'flex',
    alignItems: 'center',
    gap: 12,
    fontSize: 14,
    fontWeight: 600,
    color: '#1e293b',
  },
  aboutSection: {
    padding: '76px 7%',
    textAlign: 'center',
    backgroundColor: '#fff',
  },
  aboutContent: {
    maxWidth: 760,
    margin: '0 auto',
  },
  aboutTitle: {
    fontSize: 34,
    fontWeight: 800,
    color: '#011837',
    margin: '12px 0 18px',
  },
  aboutDescription: {
    fontSize: 15,
    lineHeight: 1.9,
    color: '#475569',
    margin: 0,
  },
  ctaSection: {
    padding: '64px 7%',
    textAlign: 'center',
    backgroundColor: '#011837',
    color: '#fff',
  },
  ctaTitle: {
    fontSize: 30,
    fontWeight: 800,
    margin: '0 auto 12px',
    maxWidth: 640,
  },
  ctaDescription: {
    color: '#cbd5e1',
    fontSize: 14.5,
    margin: '0 auto 28px',
    maxWidth: 540,
  },
  ctaActions: {
    display: 'flex',
    justifyContent: 'center',
    flexWrap: 'wrap',
    gap: 14,
  },
  ctaPrimary: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 8,
    padding: '13px 24px',
    borderRadius: 999,
    backgroundColor: '#dc2e68',
    color: '#fff',
    textDecoration: 'none',
    fontWeight: 700,
    fontSize: 14,
  },
  ctaSecondary: {
    display: 'inline-flex',
    alignItems: 'center',
    padding: '13px 22px',
    borderRadius: 999,
    border: '1px solid rgba(255,255,255,0.28)',
    color: '#fff',
    textDecoration: 'none',
    fontWeight: 600,
    fontSize: 14,
  },
  footer: {
    padding: '44px 7% 22px',
    backgroundColor: '#0d1525',
    color: '#fff',
  },
  footerTop: {
    maxWidth: 1120,
    margin: '0 auto',
    display: 'flex',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 36,
    paddingBottom: 32,
  },
  footerLogo: {
    display: 'flex',
    alignItems: 'center',
    gap: 9,
    color: '#fff',
    fontSize: 21,
    fontWeight: 800,
    textDecoration: 'none',
  },
  footerDescription: {
    maxWidth: 300,
    fontSize: 13,
    lineHeight: 1.75,
    color: '#94a3b8',
    marginTop: 10,
  },
  footerLinks: {
    display: 'flex',
    flexDirection: 'column',
    gap: 11,
    fontSize: 13,
  },
  footerLinkItem: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 7,
    color: '#cbd5e1',
    textDecoration: 'none',
  },
  footerBottom: {
    maxWidth: 1120,
    margin: '0 auto',
    borderTop: '1px solid #263247',
    paddingTop: 18,
    color: '#94a3b8',
    fontSize: 12,
  },
};
