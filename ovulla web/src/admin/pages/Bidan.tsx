import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface Bidan {
  id: string;
  nama: string;
  email: string;
  isVerified: boolean;
  noStr: string | null;
  lokasiPraktik: string | null;
}

const filters = ['Semua', 'Terverifikasi', 'Menunggu ACC'];
const statusOf = (b: Bidan) => (b.isVerified ? 'Terverifikasi' : 'Menunggu ACC');

export default function BidanMitra() {
  const [bidans, setBidans] = useState<Bidan[]>([]);
  const [filter, setFilter] = useState('Semua');
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState({ nama: '', noStr: '', lokasiPraktik: '' });
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const load = () => apiFetch<Bidan[]>('/verifikasi').then(setBidans).catch(showError);

  useEffect(() => {
    load();
  }, []);

  // kirim perubahan ke backend, lalu muat ulang tabel
  const send = async (path: string, method: string, body?: object) => {
    setError('');
    try {
      await apiFetch(path, { method, body: body && JSON.stringify(body) });
      setEditingId(null);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const openEdit = (b: Bidan) => {
    setEditingId(b.id);
    setForm({ nama: b.nama, noStr: b.noStr ?? '', lokasiPraktik: b.lokasiPraktik ?? '' });
  };

  const verified = bidans.filter((b) => b.isVerified).length;
  const filtered = bidans.filter((b) => filter === 'Semua' || statusOf(b) === filter);

  return (
    <div style={{ maxWidth: 1080 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Bidan Mitra</h1>
          <p style={styles.subtitle}>Edit, ACC, nonaktifkan, atau hapus akun bidan mitra.</p>
        </div>
        <div style={{ display: 'flex', gap: 10 }}>
          <span style={{ ...styles.badge, ...styles.green }}>{verified} Terverifikasi</span>
          <span style={{ ...styles.badge, ...styles.yellow }}>{bidans.length - verified} Menunggu ACC</span>
        </div>
      </div>

      <div style={{ display: 'flex', gap: 8, marginBottom: 16 }}>
        {filters.map((f) => (
          <button key={f} onClick={() => setFilter(f)} style={{ ...styles.btn, ...(filter === f ? styles.navy : {}) }}>
            {f}
          </button>
        ))}
      </div>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {editingId && (
        <form
          onSubmit={(e) => {
            e.preventDefault();
            send(`/verifikasi/${editingId}`, 'PATCH', form);
          }}
          style={styles.formCard}
        >
          <input required placeholder="Nama & gelar" value={form.nama} onChange={(e) => setForm({ ...form, nama: e.target.value })} style={styles.input} />
          <input placeholder="No. STR" value={form.noStr} onChange={(e) => setForm({ ...form, noStr: e.target.value })} style={styles.input} />
          <input placeholder="Lokasi praktik" value={form.lokasiPraktik} onChange={(e) => setForm({ ...form, lokasiPraktik: e.target.value })} style={styles.input} />
          <button type="submit" style={{ ...styles.btn, ...styles.pink }}>Simpan</button>
          <button type="button" style={styles.btn} onClick={() => setEditingId(null)}>Batal</button>
        </form>
      )}

      <div style={styles.tableWrapper}>
        <table style={styles.table}>
          <thead>
            <tr style={styles.navy}>
              {['Nama Bidan', 'Email', 'No. STR', 'Lokasi Praktik', 'Status', 'Aksi'].map((h) => (
                <th key={h} style={styles.cell}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {filtered.map((b) => (
              <tr key={b.id}>
                <td style={{ ...styles.cell, fontWeight: 600, color: '#011837' }}>{b.nama}</td>
                <td style={styles.cell}>{b.email}</td>
                <td style={styles.cell}>{b.noStr || '-'}</td>
                <td style={styles.cell}>{b.lokasiPraktik || '-'}</td>
                <td style={styles.cell}>
                  <span style={{ ...styles.badge, ...(b.isVerified ? styles.green : styles.yellow) }}>{statusOf(b)}</span>
                </td>
                <td style={styles.cell}>
                  <div style={{ display: 'flex', gap: 6 }}>
                    <button
                      onClick={() => send(`/verifikasi/${b.id}`, b.isVerified ? 'DELETE' : 'PUT')}
                      style={{ ...styles.btn, ...(b.isVerified ? {} : styles.pink) }}
                    >
                      {b.isVerified ? 'Nonaktifkan' : 'ACC'}
                    </button>
                    <button onClick={() => openEdit(b)} style={styles.btn}>Edit</button>
                    <button
                      onClick={() => {
                        if (window.confirm(`Hapus bidan ${b.nama}?`)) send(`/verifikasi/${b.id}/akun`, 'DELETE');
                      }}
                      style={{ ...styles.btn, color: '#dc2626' }}
                    >
                      Hapus
                    </button>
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
  header: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 14, marginBottom: 18 },
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0', fontSize: 13.5, color: '#64748b' },
  badge: { padding: '5px 12px', borderRadius: 99, fontSize: 12, fontWeight: 700, whiteSpace: 'nowrap' },
  green: { backgroundColor: '#dcfce7', color: '#15803d' },
  yellow: { backgroundColor: '#fef3c7', color: '#b45309' },
  navy: { backgroundColor: '#011837', color: '#fff' },
  pink: { backgroundColor: '#dc2e68', color: '#fff', border: 'none' },
  btn: { padding: '7px 12px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
  formCard: { display: 'flex', flexWrap: 'wrap', gap: 10, backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 18 },
  input: { flex: 1, minWidth: 180, padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13.5 },
  tableWrapper: { backgroundColor: '#fff', borderRadius: 16, overflowX: 'auto', border: '1px solid #f0e4e9' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 860 },
  cell: { padding: '15px 18px', fontSize: 13, borderBottom: '1px solid #f1f5f9' },
};