import { useState } from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { OvullaStoreProvider, useOvullaStore } from './context/OvullaStore';

// 1. Landing & Auth (pintu masuk utama)
import LandingPage from './landing/LandingPage';
import LoginPage from './landing/LoginPage';
import RegisterPage from './landing/RegisterPage';

// 2. Dashboard Admin (user: ovulla / pw: 12345678)
import AdminLayout from './admin/AdminLayout';
import Dashboard from './admin/pages/Dashboard';
import ModelManagement from './admin/pages/ModelManagement';
import Pertanyaan from './admin/pages/Question';
import Mode from './admin/pages/Mode';
import AlatKB from './admin/pages/AlatKB';
import Artikel from './admin/pages/Artikel';
import Cerita from './admin/pages/Story';
import Fase from './admin/pages/Fase';
import BidanMitra from './admin/pages/Bidan';
import Pengguna from './admin/pages/User';

// 3. Dashboard Bidan Mitra (selain ovulla / 12345678)
import BidanLayout from './bidan/BidanLayout';
import BidanDashboard from './bidan/pages/BidanDashboard';
import PasienSaya from './bidan/pages/Pasien';
import SaranEdukasi from './bidan/pages/SaranEdukasi';
import RekomendasiKB from './bidan/pages/RekomendasiKB';
import RiwayatKonsultasi from './bidan/pages/RiwayatKonsultasi';

function AdminPortal() {
  const { session } = useOvullaStore();
  const [activeMenu, setActiveMenu] = useState('dashboard');

  if (!session) return <Navigate to="/login" replace />;
  if (session.role !== 'admin') return <Navigate to="/bidan" replace />;

  const renderPage = () => {
    switch (activeMenu) {
      case 'dashboard':
        return <Dashboard />;
      case 'models':
        return <ModelManagement />;
      case 'pertanyaan':
        return <Pertanyaan />;
      case 'mode':
        return <Mode />;
      case 'alat-kb':
        return <AlatKB />;
      case 'artikel':
        return <Artikel />;
      case 'cerita':
        return <Cerita />;
      case 'fase':
        return <Fase />;
      case 'bidan':
        return <BidanMitra />;
      case 'pengguna':
        return <Pengguna />;
      default:
        return <Dashboard />;
    }
  };

  return (
    <AdminLayout activeMenu={activeMenu} setActiveMenu={setActiveMenu}>
      {renderPage()}
    </AdminLayout>
  );
}

function BidanPortal() {
  const { session } = useOvullaStore();
  const [activeMenu, setActiveMenu] = useState('dashboard');
  const [notePatientId, setNotePatientId] = useState<string | null>(null);

  if (!session) return <Navigate to="/login" replace />;
  if (session.role === 'admin') return <Navigate to="/admin" replace />;

  const renderPage = () => {
    switch (activeMenu) {
      case 'dashboard':
        return <BidanDashboard />;
      case 'pasien':
        return (
          <PasienSaya
            onWriteNote={(userId) => {
              setNotePatientId(userId);
              setActiveMenu('edukasi');
            }}
          />
        );
      case 'edukasi':
        return (
          <SaranEdukasi
            preselectedUserId={notePatientId}
            onClearPreselect={() => setNotePatientId(null)}
          />
        );
      case 'rekomendasi-kb':
        return <RekomendasiKB />;
      case 'riwayat':
        return <RiwayatKonsultasi />;
      default:
        return <BidanDashboard />;
    }
  };

  return (
    <BidanLayout activeMenu={activeMenu} setActiveMenu={setActiveMenu}>
      {renderPage()}
    </BidanLayout>
  );
}

export default function App() {
  return (
    <OvullaStoreProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/" element={<LandingPage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/register" element={<RegisterPage />} />
          <Route path="/admin" element={<AdminPortal />} />
          <Route path="/bidan" element={<BidanPortal />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </OvullaStoreProvider>
  );
}
