import React from 'react';
import { LogOut, ShieldCheck } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useOvullaStore } from '../context/OvullaStore';

interface AdminLayoutProps {
  activeMenu: string;
  setActiveMenu: (menu: string) => void;
  children: React.ReactNode;
}

const menuItems = [
  { id: 'dashboard', label: 'Dashboard' },
  { id: 'models', label: 'Model ML' },
  { id: 'pertanyaan', label: 'Pertanyaan' },
  { id: 'mode', label: 'Mode' },
  { id: 'alat-kb', label: 'Alat (KB)' },
  { id: 'artikel', label: 'Artikel' },
  { id: 'cerita', label: 'Cerita' },
  { id: 'fase', label: 'Fase' },
  { id: 'bidan', label: 'Bidan Mitra' },
  { id: 'pengguna', label: 'Pengguna' },
];

export default function AdminLayout({
  activeMenu,
  setActiveMenu,
  children,
}: AdminLayoutProps) {
  const navigate = useNavigate();
  const { logout, session } = useOvullaStore();

  const handleLogout = () => {
    logout();
    navigate('/', { replace: true });
  };

  return (
    <div className="ovulla-dashboard-shell" style={styles.container}>
      <aside className="ovulla-sidebar" style={styles.sidebar}>
        <div>
          <div style={styles.brand}>
            <span style={styles.brandWhite}>Ovulla</span>{' '}
            <span style={styles.brandPink}>Admin</span>
          </div>

          <div style={styles.roleCard}>
            <ShieldCheck size={16} color="#fd36ab" />
            <div style={{ minWidth: 0 }}>
              <div style={styles.roleName}>
                {session?.nama ?? 'Administrator'}
              </div>
              <div style={styles.roleTag}>@{session?.username ?? 'ovulla'}</div>
            </div>
          </div>

          <nav className="ovulla-sidebar-nav" style={styles.nav}>
            {menuItems.map((item) => {
              const isActive = activeMenu === item.id;
              return (
                <button
                  key={item.id}
                  onClick={() => setActiveMenu(item.id)}
                  style={{
                    ...styles.navItem,
                    ...(isActive ? styles.navItemActive : {}),
                  }}
                >
                  {item.label}
                </button>
              );
            })}
          </nav>
        </div>

        <button onClick={handleLogout} style={styles.logoutBtn}>
          <LogOut size={16} /> Keluar
        </button>
      </aside>

      <main className="ovulla-main" style={styles.main}>
        {children}
      </main>
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  container: {
    display: 'flex',
    minHeight: '100vh',
    backgroundColor: '#fff5f7',
  },
  sidebar: {
    width: 240,
    backgroundColor: '#011837',
    padding: '26px 14px 20px',
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'space-between',
    position: 'sticky',
    top: 0,
    height: '100vh',
    flexShrink: 0,
    gap: 16,
  },
  brand: {
    fontSize: 21,
    fontWeight: 800,
    padding: '0 12px',
    marginBottom: 16,
    letterSpacing: '-0.3px',
  },
  brandWhite: { color: '#ffffff' },
  brandPink: { color: '#fd36ab' },
  roleCard: {
    display: 'flex',
    alignItems: 'center',
    gap: 10,
    padding: '10px 12px',
    marginBottom: 18,
    borderRadius: 12,
    backgroundColor: 'rgba(255,255,255,0.08)',
  },
  roleName: {
    color: '#fff',
    fontSize: 12.5,
    fontWeight: 700,
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
  },
  roleTag: {
    color: '#94a3b8',
    fontSize: 11,
  },
  nav: {
    display: 'flex',
    flexDirection: 'column',
    gap: 5,
  },
  navItem: {
    padding: '10px 14px',
    borderRadius: 10,
    border: 'none',
    backgroundColor: 'transparent',
    color: '#cbd5e1',
    fontSize: 13.5,
    fontWeight: 500,
    textAlign: 'left',
    cursor: 'pointer',
  },
  navItemActive: {
    backgroundColor: '#dc2e68',
    color: '#ffffff',
    fontWeight: 700,
  },
  logoutBtn: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    padding: '10px 14px',
    borderRadius: 10,
    border: '1px solid rgba(255,255,255,0.18)',
    backgroundColor: 'transparent',
    color: '#f8fafc',
    fontSize: 13,
    fontWeight: 600,
    cursor: 'pointer',
  },
  main: {
    flex: 1,
    padding: '34px 38px',
    minWidth: 0,
  },
};
