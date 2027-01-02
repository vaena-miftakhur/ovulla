import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface ModeItem {
  id: number;
  jenis: string;
  kode: string | null;
  deskripsi: string | null;
  aktif: boolean;
}

const emptyForm = { kode: '', jenis: '', deskripsi: '', aktif: true };

const toBody = (m: ModeItem) => ({
  jenis: m.jenis,
  kode: m.kode ?? '',
  deskripsi: m.deskripsi ?? '',
  aktif: m.aktif,
});

export default function Mode() {
  const [modes, setModes] = useState<ModeItem[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [form, setForm] = useState(emptyForm);

  const showError = (err: Error) => window.alert(err.message);
  const load = () => apiFetch<ModeItem[]>('/modes').then(setModes).catch(showError);

  useEffect(() => {
    load();
  }, []);

  const save = async (id: number | null, body: typeof emptyForm) => {
    try {
      await apiFetch(id ? `/modes/${id}` : '/modes', {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(body),
      });
      setShowForm(false);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const openForm = (m?: ModeItem) => {
    setEditingId(m?.id ?? null);
    setForm(m ? toBody(m) : emptyForm);
    setShowForm(true);
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    save(editingId, form);
  };

  const handleDelete = (m: ModeItem) => {
    if (!window.confirm(`Hapus mode "${m.jenis}"?`)) return;
    apiFetch(`/modes/${m.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Mode</h1>
          <p style={styles.subtitle}>Kelola mode utama yang tersedia di aplikasi Ovulla.</p>
        </div>
        <button style={styles.primaryBtn} onClick={() => openForm()}>+ Tambah Mode</button>
      </div>

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <div style={styles.row}>
            <input required placeholder="Nama mode (mis: Promil)" value={form.jenis} onChange={(e) => setForm({ ...form, jenis: e.target.value })} style={styles.input} />
            <input placeholder="Kode API (mis: promil)" value={form.kode} onChange={(e) => setForm({ ...form, kode: e.target.value })} style={styles.input} />
          </div>
          <input required placeholder="Deskripsi singkat" value={form.deskripsi} onChange={(e) => setForm({ ...form, deskripsi: e.target.value })} style={styles.input} />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
            <button type="button" style={styles.btnCopot} onClick={() => setShowForm(false)}>Batal</button>
            <button type="submit" style={styles.primaryBtn}>{editingId ? 'Simpan Perubahan' : 'Simpan'}</button>
          </div>
        </form>
      )}

      <div style={styles.grid}>
        {modes.map((m) => (
          <div key={m.id} style={styles.card}>
            <div style={styles.cardTop}>
              <div>
                <h3 style={styles.modeName}>{m.jenis}</h3>
                <code style={{ fontSize: 11.5, color: '#64748b' }}>{m.kode}</code>
              </div>
              <span style={{ ...styles.badge, backgroundColor: m.aktif ? '#fce4ec' : '#e8edf5', color: m.aktif ? '#d82b68' : '#52607a' }}>
                {m.aktif ? 'Aktif' : 'Nonaktif'}
              </span>
            </div>
            <p style={styles.desc}>{m.deskripsi}</p>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              <button onClick={() => save(m.id, { ...toBody(m), aktif: !m.aktif })} style={m.aktif ? styles.btnCopot : styles.btnPasang}>
                {m.aktif ? 'Nonaktifkan' : 'Aktifkan'}
              </button>
              <button onClick={() => openForm(m)} style={styles.btnCopot}>Edit</button>
              <button onClick={() => handleDelete(m)} style={styles.btnHapus}>Hapus</button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  header: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 14, marginBottom: 24 },
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0 0', fontSize: 13.5, color: '#64748b' },
  primaryBtn: { backgroundColor: '#dc2e68', color: '#fff', border: 'none', padding: '10px 18px', borderRadius: 10, fontSize: 13, fontWeight: 700, cursor: 'pointer' },
  formCard: { backgroundColor: '#fff', padding: 18, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 18, display: 'flex', flexDirection: 'column', gap: 10 },
  row: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13.5 },
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))', gap: 20 },
  card: { backgroundColor: '#fff', borderRadius: 16, padding: 24, border: '1px solid #f0e4e9', display: 'flex', flexDirection: 'column', gap: 12 },
  cardTop: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' },
  modeName: { margin: 0, fontSize: 18, fontWeight: 800, color: '#011837' },
  desc: { margin: 0, fontSize: 13.5, color: '#64748b', lineHeight: 1.55, flex: 1 },
  badge: { padding: '5px 12px', borderRadius: 99, fontSize: 12, fontWeight: 700 },
  btnPasang: { padding: '8px 14px', borderRadius: 8, border: 'none', backgroundColor: '#dc2e68', color: '#fff', fontSize: 12.5, fontWeight: 700, cursor: 'pointer' },
  btnCopot: { padding: '8px 14px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', color: '#1e293b', fontSize: 12.5, fontWeight: 600, cursor: 'pointer' },
  btnHapus: { padding: '8px 12px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12.5, fontWeight: 700, cursor: 'pointer' },
};
