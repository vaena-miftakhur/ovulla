import React, { createContext, useContext, useEffect, useState } from 'react';
import {
  ALAT_KB_DATA,
  ARTIKEL_DATA,
  BIDAN_DATA,
  CERITA_DATA,
  EDUKASI_BIDAN_DATA,
  FASE_SIKLUS_DATA,
  HASIL_SCREENING_DATA,
  KONSULTASI_DATA,
  MODES_DATA,
  PERTANYAAN_SCREENING_DATA,
  PROMIL_LOGS_DATA,
  REKOMENDASI_KB_DATA,
  USERS_DATA,
} from '../data/mockData';
import type {
  AlatKBRecord,
  AppModeRecord,
  ArtikelRecord,
  BidanRecord,
  CeritaRecord,
  EdukasiBidanRecord,
  FaseSiklusRecord,
  HasilScreeningRecord,
  KonsultasiRecord,
  PertanyaanScreeningRecord,
  PromilTestLog,
  RekomendasiKBRecord,
  UserRecord,
} from '../types/ovulla';
import { clearAuthStorage } from '../services/api';

export interface AuthSession {
  role: 'admin' | 'bidan';
  username: string;
  nama: string;
  bidanId?: string;
}

interface RegisteredAccount {
  email: string;
  password: string;
  bidanId: string;
  nama: string;
}

interface PersistedState {
  users: UserRecord[];
  bidans: BidanRecord[];
  modes: AppModeRecord[];
  fases: FaseSiklusRecord[];
  alatKb: AlatKBRecord[];
  artikel: ArtikelRecord[];
  cerita: CeritaRecord[];
  pertanyaan: PertanyaanScreeningRecord[];
  hasilScreening: HasilScreeningRecord[];
  promilLogs: PromilTestLog[];
  rekomendasiKb: RekomendasiKBRecord[];
  konsultasi: KonsultasiRecord[];
  edukasi: EdukasiBidanRecord[];
  accounts: RegisteredAccount[];
  session: AuthSession | null;
}

const STORAGE_KEY = 'ovulla_web_state_v2';

const defaultState: PersistedState = {
  users: USERS_DATA,
  bidans: BIDAN_DATA,
  modes: MODES_DATA,
  fases: FASE_SIKLUS_DATA,
  alatKb: ALAT_KB_DATA,
  artikel: ARTIKEL_DATA,
  cerita: CERITA_DATA,
  pertanyaan: PERTANYAAN_SCREENING_DATA,
  hasilScreening: HASIL_SCREENING_DATA,
  promilLogs: PROMIL_LOGS_DATA,
  rekomendasiKb: REKOMENDASI_KB_DATA,
  konsultasi: KONSULTASI_DATA,
  edukasi: EDUKASI_BIDAN_DATA,
  accounts: [],
  session: null,
};

function loadInitialState(): PersistedState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return defaultState;
    const parsed = JSON.parse(raw) as Partial<PersistedState>;
    return {
      ...defaultState,
      ...parsed,
    };
  } catch {
    return defaultState;
  }
}

interface OvullaStoreValue extends PersistedState {
  login: (identifier: string, password: string) => AuthSession;
  registerBidan: (payload: {
    nama: string;
    email: string;
    no_str: string;
    lokasi_praktik: string;
    password: string;
  }) => AuthSession;
  logout: () => void;

  setAuthSession: (payload: {
    user: { id?: string | number; email?: string; nama?: string };
    role: 'admin' | 'bidan';
  }) => void;

  // Users CRUD
  saveUser: (item: Omit<UserRecord, 'id'>, editingId?: string | null) => void;
  deleteUser: (id: string) => void;

  // Bidan CRUD + ACC
  saveBidan: (item: Omit<BidanRecord, 'id'>, editingId?: string | null) => void;
  toggleBidanStatus: (id: string) => void;
  rejectBidan: (id: string) => void;

  // Modes CRUD
  saveMode: (item: Omit<AppModeRecord, 'id'>, editingId?: string | null) => void;
  toggleModeStatus: (id: string) => void;
  deleteMode: (id: string) => void;

  // Fase Siklus CRUD
  saveFase: (item: Omit<FaseSiklusRecord, 'id'>, editingId?: string | null) => void;
  deleteFase: (id: string) => void;

  // Alat KB CRUD
  saveAlatKb: (item: Omit<AlatKBRecord, 'id'>, editingId?: string | null) => void;
  deleteAlatKb: (id: string) => void;

  // Artikel / Wawasan CRUD
  saveArtikel: (item: Omit<ArtikelRecord, 'id'>, editingId?: string | null) => void;
  deleteArtikel: (id: string) => void;

  // Cerita Komunitas CRUD
  saveCerita: (item: Omit<CeritaRecord, 'id'>, editingId?: string | null) => void;
  deleteCerita: (id: string) => void;
  deleteCeritaComment: (ceritaId: string, commentId: string) => void;

  // Pertanyaan Screening CRUD
  savePertanyaan: (
    item: Omit<PertanyaanScreeningRecord, 'id'>,
    editingId?: string | null
  ) => void;
  deletePertanyaan: (id: string) => void;
  setPertanyaan: (items: PertanyaanScreeningRecord[]) => void;

  // Screening History
  deleteHasilScreening: (id: string) => void;

  // Rekomendasi KB CRUD (otomatis sinkron ke kb_plan pasien bila status 'Aktif')
  saveRekomendasiKb: (
    item: Omit<RekomendasiKBRecord, 'id'>,
    editingId?: string | null
  ) => void;
  deleteRekomendasiKb: (id: string) => void;

  // Konsultasi CRUD
  saveKonsultasi: (
    item: Omit<KonsultasiRecord, 'id'>,
    editingId?: string | null
  ) => void;
  deleteKonsultasi: (id: string) => void;

  // Catatan Bidan (Saran & Edukasi) CRUD
  saveEdukasi: (
    item: Omit<EdukasiBidanRecord, 'id'>,
    editingId?: string | null
  ) => void;
  deleteEdukasi: (id: string) => void;

  // Promil LH/hCG Test Logs CRUD
  savePromilLog: (item: Omit<PromilTestLog, 'id'>) => void;
  deletePromilLog: (id: string) => void;
}

const OvullaStoreContext = createContext<OvullaStoreValue | null>(null);

export function OvullaStoreProvider({
  children,
}: {
  children: React.ReactNode;
}) {
  const [state, setState] = useState<PersistedState>(loadInitialState);

  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Abaikan jika storage penuh / diblokir browser
    }
  }, [state]);

  // Sinkronisasi otomatis antar tab (mis. Admin ACC bidan di tab lain)
  useEffect(() => {
    const onStorage = (e: StorageEvent) => {
      if (e.key === STORAGE_KEY && e.newValue) {
        try {
          const parsed = JSON.parse(e.newValue) as Partial<PersistedState>;
          setState((prev) => ({ ...prev, ...parsed }));
        } catch {
          // Abaikan payload tidak valid
        }
      }
    };
    window.addEventListener('storage', onStorage);
    return () => window.removeEventListener('storage', onStorage);
  }, []);

  const login = (identifier: string, password: string): AuthSession => {
    const trimmed = identifier.trim();
    const lower = trimmed.toLowerCase();

    if (lower === 'ovulla' && password === '12345678') {
      const session: AuthSession = {
        role: 'admin',
        username: 'ovulla',
        nama: 'Administrator Ovulla',
      };
      setState((prev) => ({ ...prev, session }));
      return session;
    }

    const matchedAccount = state.accounts.find(
      (a) => a.email.toLowerCase() === lower
    );
    const matchedBidan = state.bidans.find(
      (b) => b.email.toLowerCase() === lower
    );

    const displayName =
      matchedAccount?.nama ??
      matchedBidan?.nama ??
      (trimmed.includes('@') ? trimmed.split('@')[0] : trimmed);

    const session: AuthSession = {
      role: 'bidan',
      username: trimmed,
      nama: displayName || 'Bidan Mitra',
      bidanId: matchedAccount?.bidanId ?? matchedBidan?.id ?? 'bdn-001',
    };
    setState((prev) => ({ ...prev, session }));
    return session;
  };

  const registerBidan = (payload: {
    nama: string;
    email: string;
    no_str: string;
    lokasi_praktik: string;
    password: string;
  }): AuthSession => {
    const bidanId = `bdn-${Date.now()}`;
    const newBidan: BidanRecord = {
      id: bidanId,
      nama: payload.nama.trim(),
      email: payload.email.trim(),
      no_str: payload.no_str.trim(),
      lokasi_praktik: payload.lokasi_praktik.trim(),
      status: 'Menunggu',
    };
    const newAccount: RegisteredAccount = {
      email: payload.email.trim(),
      password: payload.password,
      bidanId,
      nama: newBidan.nama,
    };

    setState((prev) => ({
      ...prev,
      bidans: [newBidan, ...prev.bidans],
      accounts: [
        ...prev.accounts.filter(
          (a) => a.email.toLowerCase() !== newAccount.email.toLowerCase()
        ),
        newAccount,
      ],
    }));

    return {
      role: 'bidan',
      username: newBidan.email,
      nama: newBidan.nama,
      bidanId,
    };
  };

  const setAuthSession: OvullaStoreValue['setAuthSession'] = ({ user, role }) => {
    const bidan = state.bidans.find((b) => b.email === user.email);
    const session: AuthSession = {
      role,
      username: user.email ?? '',
      nama: user.nama ?? user.email ?? '',
      bidanId: role === 'bidan' ? bidan?.id ?? String(user.id) : undefined,
    };
    setState((prev) => ({ ...prev, session }));
  };

  const logout = () => {
    clearAuthStorage();
    setState((prev) => ({ ...prev, session: null }));
  };

  // Users
  const saveUser = (item: Omit<UserRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      users: editingId
        ? prev.users.map((u) => (u.id === editingId ? { ...item, id: editingId } : u))
        : [{ ...item, id: `usr-${Date.now()}` }, ...prev.users],
    }));
  };
  const deleteUser = (id: string) => {
    setState((prev) => ({
      ...prev,
      users: prev.users.filter((u) => u.id !== id),
    }));
  };

  // Bidan
  const saveBidan = (item: Omit<BidanRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      bidans: editingId
        ? prev.bidans.map((b) => (b.id === editingId ? { ...item, id: editingId } : b))
        : [{ ...item, id: `bdn-${Date.now()}` }, ...prev.bidans],
    }));
  };
  const toggleBidanStatus = (id: string) => {
    setState((prev) => ({
      ...prev,
      bidans: prev.bidans.map((b) =>
        b.id === id
          ? {
              ...b,
              status: b.status === 'Terverifikasi' ? 'Menunggu' : 'Terverifikasi',
            }
          : b
      ),
    }));
  };
  const rejectBidan = (id: string) => {
    setState((prev) => ({
      ...prev,
      bidans: prev.bidans.filter((b) => b.id !== id),
      accounts: prev.accounts.filter((a) => a.bidanId !== id),
    }));
  };

  // Modes
  const saveMode = (item: Omit<AppModeRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      modes: editingId
        ? prev.modes.map((m) => (m.id === editingId ? { ...item, id: editingId } : m))
        : [{ ...item, id: `mode-${Date.now()}` }, ...prev.modes],
    }));
  };
  const toggleModeStatus = (id: string) => {
    setState((prev) => ({
      ...prev,
      modes: prev.modes.map((m) => (m.id === id ? { ...m, aktif: !m.aktif } : m)),
    }));
  };
  const deleteMode = (id: string) => {
    setState((prev) => ({
      ...prev,
      modes: prev.modes.filter((m) => m.id !== id),
    }));
  };

  // Fase
  const saveFase = (item: Omit<FaseSiklusRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      fases: editingId
        ? prev.fases.map((f) => (f.id === editingId ? { ...item, id: editingId } : f))
        : [...prev.fases, { ...item, id: `fase-${Date.now()}` }],
    }));
  };
  const deleteFase = (id: string) => {
    setState((prev) => ({
      ...prev,
      fases: prev.fases.filter((f) => f.id !== id),
    }));
  };

  // Alat KB
  const saveAlatKb = (item: Omit<AlatKBRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      alatKb: editingId
        ? prev.alatKb.map((k) => (k.id === editingId ? { ...item, id: editingId } : k))
        : [{ ...item, id: `kb-${Date.now()}` }, ...prev.alatKb],
    }));
  };
  const deleteAlatKb = (id: string) => {
    setState((prev) => ({
      ...prev,
      alatKb: prev.alatKb.filter((item) => item.id !== id),
    }));
  };

  // Artikel
  const saveArtikel = (item: Omit<ArtikelRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      artikel: editingId
        ? prev.artikel.map((a) => (a.id === editingId ? { ...item, id: editingId } : a))
        : [{ ...item, id: `art-${Date.now()}` }, ...prev.artikel],
    }));
  };
  const deleteArtikel = (id: string) => {
    setState((prev) => ({
      ...prev,
      artikel: prev.artikel.filter((a) => a.id !== id),
    }));
  };

  // Cerita
  const saveCerita = (item: Omit<CeritaRecord, 'id'>, editingId?: string | null) => {
    setState((prev) => ({
      ...prev,
      cerita: editingId
        ? prev.cerita.map((c) => (c.id === editingId ? { ...item, id: editingId } : c))
        : [{ ...item, id: `crt-${Date.now()}` }, ...prev.cerita],
    }));
  };
  const deleteCerita = (id: string) => {
    setState((prev) => ({
      ...prev,
      cerita: prev.cerita.filter((item) => item.id !== id),
    }));
  };
  const deleteCeritaComment = (ceritaId: string, commentId: string) => {
    setState((prev) => ({
      ...prev,
      cerita: prev.cerita.map((c) =>
        c.id === ceritaId
          ? { ...c, comments: c.comments.filter((cm) => cm.id !== commentId) }
          : c
      ),
    }));
  };

  // Pertanyaan Screening
  const savePertanyaan = (
    item: Omit<PertanyaanScreeningRecord, 'id'>,
    editingId?: string | null
  ) => {
    setState((prev) => ({
      ...prev,
      pertanyaan: editingId
        ? prev.pertanyaan.map((p) => (p.id === editingId ? { ...item, id: editingId } : p))
        : [...prev.pertanyaan, { ...item, id: `q-${Date.now()}` }],
    }));
  };
  const deletePertanyaan = (id: string) => {
    setState((prev) => ({
      ...prev,
      pertanyaan: prev.pertanyaan.filter((p) => p.id !== id),
    }));
  };
  const setPertanyaan = (items: PertanyaanScreeningRecord[]) => {
    setState((prev) => ({ ...prev, pertanyaan: items }));
  };

  // Hasil Screening
  const deleteHasilScreening = (id: string) => {
    setState((prev) => ({
      ...prev,
      hasilScreening: prev.hasilScreening.filter((h) => h.id !== id),
    }));
  };

  // Rekomendasi KB (sinkron langsung ke kb_plan user bila status 'Aktif')
  const saveRekomendasiKb = (
    item: Omit<RekomendasiKBRecord, 'id'>,
    editingId?: string | null
  ) => {
    setState((prev) => {
      const nextRek = editingId
        ? prev.rekomendasiKb.map((r) =>
            r.id === editingId ? { ...item, id: editingId } : r
          )
        : [{ ...item, id: `rkb-${Date.now()}` }, ...prev.rekomendasiKb];

      const nextUsers =
        item.status === 'Aktif' && item.user_id
          ? prev.users.map((u) =>
              u.id === item.user_id
                ? {
                    ...u,
                    mode_aktif: 'kontrasepsi' as const,
                    kb_plan: {
                      alat_kb_id: item.alat_kb_id,
                      metode_kb: item.metode_kb,
                      kategori: item.kategori,
                      tanggal_mulai: item.tanggal_mulai,
                      interval_hari: item.interval_hari,
                      jam_pengingat: item.jam_pengingat || '20:00',
                      pengingat_aktif: true,
                      catatan: item.catatan_bidan,
                    },
                  }
                : u
            )
          : prev.users;

      return { ...prev, rekomendasiKb: nextRek, users: nextUsers };
    });
  };
  const deleteRekomendasiKb = (id: string) => {
    setState((prev) => ({
      ...prev,
      rekomendasiKb: prev.rekomendasiKb.filter((r) => r.id !== id),
    }));
  };

  // Konsultasi
  const saveKonsultasi = (
    item: Omit<KonsultasiRecord, 'id'>,
    editingId?: string | null
  ) => {
    setState((prev) => ({
      ...prev,
      konsultasi: editingId
        ? prev.konsultasi.map((k) =>
            k.id === editingId ? { ...item, id: editingId } : k
          )
        : [{ ...item, id: `kns-${Date.now()}` }, ...prev.konsultasi],
    }));
  };
  const deleteKonsultasi = (id: string) => {
    setState((prev) => ({
      ...prev,
      konsultasi: prev.konsultasi.filter((k) => k.id !== id),
    }));
  };

  // Catatan Bidan / Saran & Edukasi
  const saveEdukasi = (
    item: Omit<EdukasiBidanRecord, 'id'>,
    editingId?: string | null
  ) => {
    setState((prev) => ({
      ...prev,
      edukasi: editingId
        ? prev.edukasi.map((e) =>
            e.id === editingId ? { ...item, id: editingId } : e
          )
        : [{ ...item, id: `edu-${Date.now()}` }, ...prev.edukasi],
    }));
  };
  const deleteEdukasi = (id: string) => {
    setState((prev) => ({
      ...prev,
      edukasi: prev.edukasi.filter((e) => e.id !== id),
    }));
  };

  // Promil LH/hCG logs
  const savePromilLog = (item: Omit<PromilTestLog, 'id'>) => {
    setState((prev) => ({
      ...prev,
      promilLogs: [{ ...item, id: `log-${Date.now()}` }, ...prev.promilLogs],
    }));
  };
  const deletePromilLog = (id: string) => {
    setState((prev) => ({
      ...prev,
      promilLogs: prev.promilLogs.filter((l) => l.id !== id),
    }));
  };

  return (
    <OvullaStoreContext.Provider
      value={{
        ...state,
        login,
        registerBidan,
        logout,
        setAuthSession,
        saveUser,
        deleteUser,
        saveBidan,
        toggleBidanStatus,
        rejectBidan,
        saveMode,
        toggleModeStatus,
        deleteMode,
        saveFase,
        deleteFase,
        saveAlatKb,
        deleteAlatKb,
        saveArtikel,
        deleteArtikel,
        saveCerita,
        deleteCerita,
        deleteCeritaComment,
        savePertanyaan,
        deletePertanyaan,
        setPertanyaan,
        deleteHasilScreening,
        saveRekomendasiKb,
        deleteRekomendasiKb,
        saveKonsultasi,
        deleteKonsultasi,
        saveEdukasi,
        deleteEdukasi,
        savePromilLog,
        deletePromilLog,
      }}
    >
      {children}
    </OvullaStoreContext.Provider>
  );
}

export function useOvullaStore() {
  const ctx = useContext(OvullaStoreContext);
  if (!ctx) {
    throw new Error('useOvullaStore harus digunakan di dalam OvullaStoreProvider.');
  }
  return ctx;
}
