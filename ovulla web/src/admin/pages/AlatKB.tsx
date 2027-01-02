import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface Kb {
  id: number;
  nama: string | null;
  kategori: string;
  periode: string;
  efektivitas: string | null;
  deskripsi: string | null;
}

const emptyForm = { nama: '', kategori: 'Hormonal', periode: '', efektivitas: '', deskripsi: '' };

export default function AlatKB() {
  const [items, setItems] = useState<Kb[]>([]);
  const [form, setForm] = useState(emptyForm);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const load = () => apiFetch<Kb[]>('/kb').then(setItems).catch(showError);

  useEffect(() => {
    load();
  }, []);

  const openForm = (item?: Kb) => {
    setEditingId(item?.id ?? null);
    setForm(
      item
        ? {
            nama: item.nama ?? '',
            kategori: item.kategori,
            periode: item.periode,
            efektivitas: item.efektivitas ?? '',
            deskripsi: item.deskripsi ?? '',
          }
        : emptyForm,
    );
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await apiFetch(editingId ? `/kb/${editingId}` : '/kb', {
        method: editingId ? 'PUT' : 'POST',
        body: JSON.stringify(form),
      });
      setShowForm(false);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const handleDelete = (item: Kb) => {
    if (!window.confirm(`Hapus alat KB "${item.nama ?? item.kategori}"?`)) return;
    apiFetch(`/kb/${item.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Alat (KB)</h1>
          <p style={styles.subtitle}>Kelola daftar metode kontrasepsi.</p>
        </div>
        <button style={styles.primaryBtn} onClick={() => openForm()}>+ Tambah Alat KB</button>
      </div>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <div style={styles.grid}>
            <input required placeholder="Nama alat KB" value={form.nama} onChange={(e) => setForm({ ...form, nama: e.target.value })} style={styles.input} />
            <select value={form.kategori} onChange={(e) => setForm({ ...form, kategori: e.target.value })} style={styles.input}>
              {['Hormonal', 'Non-Hormonal', 'Barier', 'Permanen'].map((k) => <option key={k}>{k}</option>)}
            </select>
            <input required placeholder="Periode (mis: Setiap hari)" value={form.periode} onChange={(e) => setForm({ ...form, periode: e.target.value })} style={styles.input} />
            <input placeholder="Efektivitas (mis: 99%)" value={form.efektivitas} onChange={(e) => setForm({ ...form, efektivitas: e.target.value })} style={styles.input} />
          </div>
          <input placeholder="Deskripsi singkat" value={form.deskripsi} onChange={(e) => setForm({ ...form, deskripsi: e.target.value })} style={styles.input} />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
            <button type="button" style={styles.btnEdit} onClick={() => setShowForm(false)}>Batal</button>
            <button type="submit" style={styles.primaryBtn}>Simpan</button>
          </div>
        </form>
      )}

      <div style={styles.tableWrapper}>
        <table style={styles.table}>
          <thead>
            <tr style={styles.theadRow}>
              {['Nama Alat KB', 'Kategori', 'Periode / Interval', 'Efektivitas', 'Aksi'].map((h) => (
                <th key={h} style={styles.th}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {items.map((item) => (
              <tr key={item.id} style={{ borderBottom: '1px solid #f1f5f9' }}>
                <td style={styles.td}>
                  <div style={{ fontWeight: 700, color: '#011837' }}>{item.nama ?? '-'}</div>
                  <div style={{ fontSize: 12, color: '#64748b' }}>{item.deskripsi}</div>
                </td>
                <td style={styles.td}><span style={styles.badge}>{item.kategori}</span></td>
                <td style={styles.td}>{item.periode}</td>
                <td style={styles.td}>{item.efektivitas || '-'}</td>
                <td style={styles.td}>
                  <div style={{ display: 'flex', gap: 8 }}>
                    <button style={styles.btnEdit} onClick={() => openForm(item)}>Edit</button>
                    <button style={styles.btnHapus} onClick={() => handleDelete(item)}>Hapus</button>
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
  header: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24, flexWrap: 'wrap', gap: 16 },
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0 0', fontSize: 13.5, color: '#64748b' },
  primaryBtn: { backgroundColor: '#dc2e68', color: '#fff', border: 'none', padding: '10px 18px', borderRadius: 10, fontSize: 13, fontWeight: 700, cursor: 'pointer' },
  formCard: { display: 'flex', flexDirection: 'column', gap: 10, backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 18 },
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13.5 },
  tableWrapper: { backgroundColor: '#fff', borderRadius: 16, overflowX: 'auto', border: '1px solid #f0e4e9' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 740 },
  theadRow: { backgroundColor: '#011837', color: '#fff' },
  th: { padding: '15px 20px', fontSize: 13, fontWeight: 600 },
  td: { padding: '15px 20px', fontSize: 13 },
  badge: { padding: '5px 12px', borderRadius: 99, backgroundColor: '#fce4ec', color: '#d82b68', fontSize: 12, fontWeight: 700, whiteSpace: 'nowrap' },
  btnEdit: { padding: '7px 12px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', color: '#1e293b', fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnHapus: { padding: '7px 12px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
};
