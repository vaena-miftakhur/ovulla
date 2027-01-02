import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';
import { computeNextKbSchedule, formatIntervalLabel, toIsoDate } from '../../utils/cycleHelpers';

interface Kb {
  id: number;
  nama: string | null;
  kategori: string;
  deskripsi: string | null;
}

interface Rekomendasi {
  id: number;
  tanggalMulai: string;
  intervalHari: number;
  jamPengingat: string;
  deskripsi: string | null;
  catatanBidan: string;
  status: string;
  kb: Kb;
  pasien: { id: string; nama: string };
}

const emptyForm = () => ({
  pasienId: '',
  kbId: 0,
  tanggalMulai: toIsoDate(new Date()),
  intervalHari: 1,
  jamPengingat: '20:00',
  deskripsi: '',
  catatanBidan: '',
  status: 'Aktif',
});

export default function RekomendasiKB() {
  const [recommendations, setRecommendations] = useState<Rekomendasi[]>([]);
  const [patients, setPatients] = useState<{ id: string; nama: string }[]>([]);
  const [methods, setMethods] = useState<Kb[]>([]);
  const [search, setSearch] = useState('');
  const [filterCategory, setFilterCategory] = useState('Semua');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [formData, setFormData] = useState(emptyForm);
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const load = () => apiFetch<Rekomendasi[]>('/rekomendasi-kb').then(setRecommendations).catch(showError);

  useEffect(() => {
    load();
    apiFetch<{ id: string; nama: string }[]>('/pasien').then(setPatients).catch(showError);
    apiFetch<Kb[]>('/kb').then(setMethods).catch(showError);
  }, []);

  const filtered = recommendations.filter((item) => {
    const text = `${item.pasien.nama} ${item.kb.nama}`.toLowerCase();
    return text.includes(search.toLowerCase()) && (filterCategory === 'Semua' || item.kb.kategori === filterCategory);
  });

  const resetForm = () => {
    setFormData(emptyForm());
    setEditingId(null);
    setShowForm(false);
  };

  const handleEdit = (item: Rekomendasi) => {
    setFormData({
      pasienId: item.pasien.id,
      kbId: item.kb.id,
      tanggalMulai: item.tanggalMulai,
      intervalHari: item.intervalHari,
      jamPengingat: item.jamPengingat,
      deskripsi: item.deskripsi ?? '',
      catatanBidan: item.catatanBidan,
      status: item.status,
    });
    setEditingId(item.id);
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await apiFetch(editingId ? `/rekomendasi-kb/${editingId}` : '/rekomendasi-kb', {
        method: editingId ? 'PATCH' : 'POST',
        body: JSON.stringify(formData),
      });
      resetForm();
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const handleDelete = (item: Rekomendasi) => {
    if (!window.confirm(`Hapus rekomendasi KB untuk ${item.pasien.nama}?`)) return;
    apiFetch(`/rekomendasi-kb/${item.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  return (
    <div style={{ width: '100%', maxWidth: 1120 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Rekomendasi &amp; Jadwal KB</h1>
          <p style={styles.subtitle}>Kelola metode, interval hari, tanggal mulai, dan pengingat KB pasien.</p>
        </div>
        <button style={styles.primaryBtn} onClick={() => { resetForm(); setShowForm(true); }}>
          + Tambah Rekomendasi KB
        </button>
      </div>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <h3 style={{ margin: '0 0 10px', color: '#011837' }}>
            {editingId ? 'Edit Rekomendasi KB' : 'Tambah Rekomendasi & Jadwal KB'}
          </h3>
          <div style={styles.grid}>
            <select required value={formData.pasienId} onChange={(e) => setFormData({ ...formData, pasienId: e.target.value })} style={styles.input}>
              <option value="">Pilih pasien</option>
              {patients.map((p) => <option key={p.id} value={p.id}>{p.nama}</option>)}
            </select>
            <select
              required
              value={formData.kbId || ''}
              onChange={(e) => {
                const kb = methods.find((m) => m.id === Number(e.target.value));
                setFormData({ ...formData, kbId: Number(e.target.value), deskripsi: kb?.deskripsi ?? '' });
              }}
              style={styles.input}
            >
              <option value="">Pilih metode KB (dari Admin)</option>
              {methods.map((m) => <option key={m.id} value={m.id}>{m.nama} ({m.kategori})</option>)}
            </select>
            <input type="date" required value={formData.tanggalMulai} onChange={(e) => setFormData({ ...formData, tanggalMulai: e.target.value })} style={styles.input} title="Tanggal Mulai KB" />
            <input type="number" min={0} required value={formData.intervalHari} onChange={(e) => setFormData({ ...formData, intervalHari: Number(e.target.value) })} style={styles.input} title="Interval (hari)" />
            <input type="time" required value={formData.jamPengingat} onChange={(e) => setFormData({ ...formData, jamPengingat: e.target.value })} style={styles.input} title="Jam Pengingat" />
            <select value={formData.status} onChange={(e) => setFormData({ ...formData, status: e.target.value })} style={styles.input}>
              {['Aktif', 'Diberikan', 'Menunggu', 'Selesai'].map((s) => <option key={s}>{s}</option>)}
            </select>
          </div>
          <input placeholder="Penjelasan metode" value={formData.deskripsi} onChange={(e) => setFormData({ ...formData, deskripsi: e.target.value })} style={{ ...styles.input, marginTop: 10 }} />
          <textarea required rows={3} placeholder="Catatan bidan (aturan pakai, jadwal kontrol, efek samping...)" value={formData.catatanBidan} onChange={(e) => setFormData({ ...formData, catatanBidan: e.target.value })} style={{ ...styles.input, marginTop: 10, resize: 'vertical' }} />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end', marginTop: 10 }}>
            <button type="button" style={styles.btnSecondary} onClick={resetForm}>Batal</button>
            <button type="submit" style={styles.primaryBtn}>{editingId ? 'Simpan Perubahan' : 'Simpan'}</button>
          </div>
        </form>
      )}

      <div style={styles.contentCard}>
        <div style={styles.filterContainer}>
          <input placeholder="Cari pasien atau metode KB..." value={search} onChange={(e) => setSearch(e.target.value)} style={{ ...styles.input, flex: 1, minWidth: 220 }} />
          <select value={filterCategory} onChange={(e) => setFilterCategory(e.target.value)} style={{ ...styles.input, width: 190 }}>
            <option value="Semua">Semua Kategori</option>
            {['Hormonal', 'Non-Hormonal', 'Barier', 'Permanen'].map((k) => <option key={k}>{k}</option>)}
          </select>
        </div>

        <div style={styles.tableWrapper}>
          <table style={styles.table}>
            <thead>
              <tr>
                {['Pasien', 'Metode KB', 'Periode / Interval', 'Jadwal Berikutnya', 'Status', 'Aksi'].map((h) => (
                  <th key={h} style={styles.th}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {filtered.map((item) => {
                const next = computeNextKbSchedule({
                  tanggal_mulai: item.tanggalMulai,
                  interval_hari: item.intervalHari,
                  jam_pengingat: item.jamPengingat,
                } as Parameters<typeof computeNextKbSchedule>[0]);
                const aktif = item.status === 'Aktif' || item.status === 'Diberikan';

                return (
                  <tr key={item.id}>
                    <td style={{ ...styles.td, fontWeight: 700, color: '#011837' }}>{item.pasien.nama}</td>
                    <td style={styles.td}>
                      <div style={{ fontWeight: 700, color: '#011837' }}>{item.kb.nama}</div>
                      <span style={styles.badgePink}>{item.kb.kategori}</span>
                    </td>
                    <td style={styles.td}>
                      <div style={{ fontWeight: 600, color: '#011837' }}>{formatIntervalLabel(item.intervalHari)}</div>
                      <div style={{ fontSize: 11.5, color: '#64748b' }}>Mulai: {item.tanggalMulai} · {item.jamPengingat} WIB</div>
                    </td>
                    <td style={styles.td}>
                      <div style={{ fontWeight: 700, color: '#dc2e68' }}>{next.nextDateLabel}</div>
                      <div style={{ fontSize: 11.5, color: '#64748b' }}>{next.statusText}</div>
                    </td>
                    <td style={styles.td}>
                      <span style={{
                        ...styles.badgePink,
                        backgroundColor: aktif ? '#dcfce7' : item.status === 'Menunggu' ? '#fef3c7' : '#f1f5f9',
                        color: aktif ? '#15803d' : item.status === 'Menunggu' ? '#b45309' : '#64748b',
                      }}>
                        {item.status}
                      </span>
                    </td>
                    <td style={styles.td}>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <button style={styles.btnSecondary} onClick={() => handleEdit(item)}>Edit</button>
                        <button style={styles.btnDelete} onClick={() => handleDelete(item)}>Hapus</button>
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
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
  filterContainer: { display: 'flex', gap: 10, flexWrap: 'wrap', marginBottom: 16 },
  tableWrapper: { overflowX: 'auto' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 820 },
  th: { padding: '13px 12px', backgroundColor: '#fff7f9', color: '#64748b', fontSize: 12, fontWeight: 700, borderBottom: '1px solid #f0e4e9' },
  td: { padding: '14px 12px', fontSize: 12.5, color: '#475569', borderBottom: '1px solid #f1f5f9', verticalAlign: 'middle' },
  badgePink: { display: 'inline-block', padding: '3px 9px', borderRadius: 99, backgroundColor: '#fce4ec', color: '#dc2e68', fontSize: 11, fontWeight: 700, marginTop: 3, whiteSpace: 'nowrap' },
  btnSecondary: { backgroundColor: '#fff', color: '#1e293b', border: '1px solid #cbd5e1', padding: '7px 12px', borderRadius: 8, fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnDelete: { backgroundColor: '#fef2f2', color: '#dc2626', border: '1px solid #fecaca', padding: '7px 11px', borderRadius: 8, fontSize: 12, fontWeight: 700, cursor: 'pointer' },
};
