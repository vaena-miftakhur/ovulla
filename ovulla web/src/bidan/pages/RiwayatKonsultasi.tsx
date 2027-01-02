import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';
import { formatIsoToLabel, toIsoDate } from '../../utils/cycleHelpers';

interface Konsultasi {
  id: number;
  topik: string;
  tanggal: string;
  waktu: string;
  status: string;
  catatan: string | null;
  pasien: { id: string; nama: string };
}

const statusList = ['Selesai', 'Menunggu', 'Dibatalkan'];
const emptyForm = () => ({
  pasienId: '',
  tanggal: toIsoDate(new Date()),
  waktu: '09.00',
  topik: '',
  status: 'Menunggu',
  catatan: '',
});

export default function RiwayatKonsultasi() {
  const [konsultasi, setKonsultasi] = useState<Konsultasi[]>([]);
  const [patients, setPatients] = useState<{ id: string; nama: string }[]>([]);
  const [search, setSearch] = useState('');
  const [filterStatus, setFilterStatus] = useState('Semua');
  const [selected, setSelected] = useState<Konsultasi | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const load = () => apiFetch<Konsultasi[]>('/konsultasi').then(setKonsultasi).catch(showError);

  useEffect(() => {
    load();
    apiFetch<{ id: string; nama: string }[]>('/pasien').then(setPatients).catch(showError);
  }, []);

  const filtered = konsultasi.filter((item) => {
    const text = `${item.pasien.nama} ${item.topik}`.toLowerCase();
    return text.includes(search.toLowerCase()) && (filterStatus === 'Semua' || item.status === filterStatus);
  });

  const openCreate = () => {
    setEditingId(null);
    setForm(emptyForm());
    setShowForm(true);
  };

  const openEdit = (k: Konsultasi) => {
    setEditingId(k.id);
    setForm({
      pasienId: k.pasien.id,
      tanggal: k.tanggal,
      waktu: k.waktu,
      topik: k.topik,
      status: k.status,
      catatan: k.catatan ?? '',
    });
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await apiFetch(editingId ? `/konsultasi/${editingId}` : '/konsultasi', {
        method: editingId ? 'PATCH' : 'POST',
        body: JSON.stringify(form),
      });
      setShowForm(false);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const handleDelete = (item: Konsultasi) => {
    if (!window.confirm(`Hapus konsultasi "${item.topik}"?`)) return;
    apiFetch(`/konsultasi/${item.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  const getStatusStyle = (status: string): React.CSSProperties => ({
    backgroundColor: status === 'Selesai' ? '#dcfce7' : status === 'Menunggu' ? '#fef3c7' : '#fee2e2',
    color: status === 'Selesai' ? '#15803d' : status === 'Menunggu' ? '#b45309' : '#b91c1c',
    padding: '5px 11px',
    borderRadius: 99,
    fontSize: 11.5,
    fontWeight: 700,
    whiteSpace: 'nowrap',
  });

  return (
    <div style={{ width: '100%', maxWidth: 1080 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Riwayat Konsultasi</h1>
          <p style={styles.subtitle}>Tambah, ubah status, lihat detail, atau hapus sesi konsultasi pasien.</p>
        </div>
        <button style={styles.primaryBtn} onClick={openCreate}>+ Tambah Konsultasi</button>
      </div>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <div style={styles.grid}>
            <select required value={form.pasienId} onChange={(e) => setForm({ ...form, pasienId: e.target.value })} style={styles.input}>
              <option value="">Pilih pasien</option>
              {patients.map((p) => <option key={p.id} value={p.id}>{p.nama}</option>)}
            </select>
            <input type="date" required value={form.tanggal} onChange={(e) => setForm({ ...form, tanggal: e.target.value })} style={styles.input} />
            <input required placeholder="Waktu (mis: 09.00)" value={form.waktu} onChange={(e) => setForm({ ...form, waktu: e.target.value })} style={styles.input} />
            <select value={form.status} onChange={(e) => setForm({ ...form, status: e.target.value })} style={styles.input}>
              {statusList.map((s) => <option key={s}>{s}</option>)}
            </select>
          </div>
          <input required placeholder="Topik konsultasi" value={form.topik} onChange={(e) => setForm({ ...form, topik: e.target.value })} style={{ ...styles.input, marginTop: 10 }} />
          <textarea rows={3} placeholder="Ringkasan catatan konsultasi..." value={form.catatan} onChange={(e) => setForm({ ...form, catatan: e.target.value })} style={{ ...styles.input, marginTop: 10, resize: 'vertical' }} />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end', marginTop: 10 }}>
            <button type="button" style={styles.btnSecondary} onClick={() => setShowForm(false)}>Batal</button>
            <button type="submit" style={styles.primaryBtn}>{editingId ? 'Simpan Perubahan' : 'Simpan'}</button>
          </div>
        </form>
      )}

      <div style={styles.contentCard}>
        <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap', marginBottom: 16 }}>
          <input placeholder="Cari pasien atau topik..." value={search} onChange={(e) => setSearch(e.target.value)} style={{ ...styles.input, flex: 1, minWidth: 220 }} />
          <select value={filterStatus} onChange={(e) => setFilterStatus(e.target.value)} style={{ ...styles.input, width: 180 }}>
            <option value="Semua">Semua Status</option>
            {statusList.map((s) => <option key={s}>{s}</option>)}
          </select>
        </div>

        <div style={styles.tableWrapper}>
          <table style={styles.table}>
            <thead>
              <tr>
                {['Pasien', 'Tanggal & Waktu', 'Topik', 'Status', 'Aksi'].map((h) => (
                  <th key={h} style={styles.th}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {filtered.map((item) => (
                <tr key={item.id}>
                  <td style={{ ...styles.td, fontWeight: 700, color: '#011837' }}>{item.pasien.nama}</td>
                  <td style={{ ...styles.td, whiteSpace: 'nowrap' }}>{formatIsoToLabel(item.tanggal)} · {item.waktu}</td>
                  <td style={styles.td}>{item.topik}</td>
                  <td style={styles.td}><span style={getStatusStyle(item.status)}>{item.status}</span></td>
                  <td style={styles.td}>
                    <div style={{ display: 'flex', gap: 6 }}>
                      <button style={styles.btnSecondary} onClick={() => setSelected(item)}>Detail</button>
                      <button style={styles.btnSecondary} onClick={() => openEdit(item)}>Edit</button>
                      <button style={styles.btnDelete} onClick={() => handleDelete(item)}>Hapus</button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {selected && (
        <div style={styles.overlay} onClick={() => setSelected(null)}>
          <div style={styles.modal} onClick={(e) => e.stopPropagation()}>
            <h3 style={{ margin: '0 0 8px', color: '#011837' }}>Detail Konsultasi</h3>
            <p style={{ margin: '0 0 12px', fontSize: 13, color: '#64748b' }}>
              {selected.pasien.nama} · {formatIsoToLabel(selected.tanggal)} {selected.waktu}
            </p>
            <div style={{ marginBottom: 10 }}>
              <span style={getStatusStyle(selected.status)}>{selected.status}</span>
            </div>
            <div style={{ fontWeight: 700, color: '#011837', marginBottom: 8 }}>{selected.topik}</div>
            <div style={{ padding: 14, borderRadius: 12, backgroundColor: '#fff5f8', fontSize: 13.5, lineHeight: 1.65, color: '#334155' }}>
              {selected.catatan || 'Belum ada catatan konsultasi.'}
            </div>
            <button style={{ ...styles.primaryBtn, width: '100%', marginTop: 16 }} onClick={() => setSelected(null)}>
              Tutup
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  header: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 14, marginBottom: 20 },
  title: { fontSize: 28, fontWeight: 800, color: '#011837', margin: 0 },
  subtitle: { fontSize: 13.5, color: '#64748b', marginTop: 6 },
  primaryBtn: { backgroundColor: '#dc2e68', color: '#fff', border: 'none', padding: '10px 18px', borderRadius: 10, fontSize: 13, fontWeight: 700, cursor: 'pointer' },
  formCard: { backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 18 },
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13 },
  contentCard: { backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9' },
  tableWrapper: { overflowX: 'auto' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 740 },
  th: { padding: '13px 12px', backgroundColor: '#fff7f9', color: '#64748b', fontSize: 12, fontWeight: 700, borderBottom: '1px solid #f0e4e9' },
  td: { padding: '14px 12px', fontSize: 13, color: '#475569', borderBottom: '1px solid #f1f5f9' },
  btnSecondary: { backgroundColor: '#fff', color: '#1e293b', border: '1px solid #cbd5e1', padding: '7px 11px', borderRadius: 8, fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnDelete: { backgroundColor: '#fef2f2', color: '#dc2626', border: '1px solid #fecaca', padding: '7px 11px', borderRadius: 8, fontSize: 12, fontWeight: 700, cursor: 'pointer' },
  overlay: { position: 'fixed', inset: 0, backgroundColor: 'rgba(1,24,55,0.55)', display: 'flex', justifyContent: 'center', alignItems: 'center', padding: 18, zIndex: 1000 },
  modal: { backgroundColor: '#fff', width: '100%', maxWidth: 480, borderRadius: 18, padding: 24 },
};
