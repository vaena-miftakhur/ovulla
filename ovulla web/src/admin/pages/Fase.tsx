import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface FaseItem {
  id: number;
  nama_fase: string;
  keterangan: string | null;
  kode: string | null;
  hariMulai: number;
  hariSelesai: number;
}

const emptyForm = { nama_fase: '', kode: '', hariMulai: 1, hariSelesai: 5, keterangan: '' };

export default function Fase() {
  const [fases, setFases] = useState<FaseItem[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [form, setForm] = useState(emptyForm);

  const showError = (err: Error) => window.alert(err.message);
  const load = () => apiFetch<FaseItem[]>('/phase').then(setFases).catch(showError);

  useEffect(() => {
    load();
  }, []);

  const openForm = (f?: FaseItem) => {
    setEditingId(f?.id ?? null);
    setForm(
      f
        ? { nama_fase: f.nama_fase, kode: f.kode ?? '', hariMulai: f.hariMulai, hariSelesai: f.hariSelesai, keterangan: f.keterangan ?? '' }
        : emptyForm,
    );
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await apiFetch(editingId ? `/phase/${editingId}` : '/phase', {
        method: editingId ? 'PUT' : 'POST',
        body: JSON.stringify(form),
      });
      setShowForm(false);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const handleDelete = (f: FaseItem) => {
    if (!window.confirm(`Hapus fase "${f.nama_fase}"?`)) return;
    apiFetch(`/phase/${f.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Fase Siklus</h1>
          <p style={styles.subtitle}>Master data fase siklus menstruasi yang ditampilkan di aplikasi.</p>
        </div>
        <button style={styles.primaryBtn} onClick={() => openForm()}>+ Tambah Fase</button>
      </div>

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <div style={styles.grid}>
            <input required placeholder="Nama fase" value={form.nama_fase} onChange={(e) => setForm({ ...form, nama_fase: e.target.value })} style={styles.input} />
            <input placeholder="Kode (mis: luteal)" value={form.kode} onChange={(e) => setForm({ ...form, kode: e.target.value })} style={styles.input} />
            <input type="number" min={1} max={45} title="Hari mulai" value={form.hariMulai} onChange={(e) => setForm({ ...form, hariMulai: Number(e.target.value) })} style={styles.input} />
            <input type="number" min={1} max={45} title="Hari selesai" value={form.hariSelesai} onChange={(e) => setForm({ ...form, hariSelesai: Number(e.target.value) })} style={styles.input} />
          </div>
          <input required placeholder="Ringkasan penjelasan fase" value={form.keterangan} onChange={(e) => setForm({ ...form, keterangan: e.target.value })} style={styles.input} />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
            <button type="button" style={styles.btnEdit} onClick={() => setShowForm(false)}>Batal</button>
            <button type="submit" style={styles.primaryBtn}>{editingId ? 'Simpan Perubahan' : 'Simpan'}</button>
          </div>
        </form>
      )}

      <div style={styles.tableWrapper}>
        <table style={styles.table}>
          <thead>
            <tr style={styles.theadRow}>
              {['Nama Fase', 'Rentang Hari', 'Ringkasan', 'Aksi'].map((h) => <th key={h} style={styles.th}>{h}</th>)}
            </tr>
          </thead>
          <tbody>
            {fases.map((f) => (
              <tr key={f.id} style={{ borderBottom: '1px solid #f1f5f9' }}>
                <td style={{ ...styles.td, fontWeight: 700, color: '#011837' }}>{f.nama_fase}</td>
                <td style={styles.td}>
                  <span style={styles.badge}>Hari {f.hariMulai} - {f.hariSelesai}</span>
                </td>
                <td style={{ ...styles.td, color: '#475569' }}>{f.keterangan}</td>
                <td style={styles.td}>
                  <div style={{ display: 'flex', gap: 8 }}>
                    <button style={styles.btnEdit} onClick={() => openForm(f)}>Edit</button>
                    <button style={styles.btnHapus} onClick={() => handleDelete(f)}>Hapus</button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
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
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(150px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13.5 },
  tableWrapper: { backgroundColor: '#fff', borderRadius: 16, overflowX: 'auto', border: '1px solid #f0e4e9' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 680 },
  theadRow: { backgroundColor: '#011837', color: '#fff' },
  th: { padding: '15px 20px', fontSize: 13, fontWeight: 600 },
  td: { padding: '15px 20px', fontSize: 13 },
  badge: { padding: '5px 12px', borderRadius: 99, backgroundColor: '#fce4ec', color: '#d82b68', fontSize: 12, fontWeight: 700, whiteSpace: 'nowrap' },
  btnEdit: { padding: '7px 12px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', color: '#1e293b', fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnHapus: { padding: '7px 12px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
};
