import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface Pasien {
  id: string;
  nama: string;
  email: string;
  tanggal_lahir: string | null;
  tanggal_haid_terakhir: string | null;
}

const formatTanggal = (tgl: string | null) =>
  tgl ? new Date(tgl).toLocaleDateString('id-ID', { dateStyle: 'medium' }) : '-';

// onWriteNote dipakai lagi setelah catatan bidan tersambung ke backend
export default function PasienSaya(_props: { onWriteNote?: (userId: string) => void }) {
  const [patients, setPatients] = useState<Pasien[]>([]);
  const [search, setSearch] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    apiFetch<Pasien[]>('/pasien')
      .then(setPatients)
      .catch((err) => setError(err.message));
  }, []);

  const keyword = search.toLowerCase();
  const filtered = patients.filter(
    (p) => p.nama.toLowerCase().includes(keyword) || p.email.toLowerCase().includes(keyword),
  );

  return (
    <div style={{ width: '100%', maxWidth: 1100 }}>
      <h1 style={{ fontSize: 28, fontWeight: 800, color: '#011837', margin: 0 }}>Pasien Saya</h1>
      <p style={{ fontSize: 13.5, color: '#64748b' }}>Daftar pasien yang terhubung dengan Anda.</p>

      <div style={styles.card}>
        <input
          placeholder="Cari nama atau email pasien..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          style={styles.input}
        />

        <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left' }}>
          <thead>
            <tr>
              <th style={styles.th}>Nama</th>
              <th style={styles.th}>Email</th>
              <th style={styles.th}>Tanggal Lahir</th>
              <th style={styles.th}>Haid Terakhir</th>
            </tr>
          </thead>
          <tbody>
            {filtered.map((p) => (
              <tr key={p.id}>
                <td style={styles.td}>{p.nama}</td>
                <td style={styles.td}>{p.email}</td>
                <td style={styles.td}>{formatTanggal(p.tanggal_lahir)}</td>
                <td style={styles.td}>{formatTanggal(p.tanggal_haid_terakhir)}</td>
              </tr>
            ))}
          </tbody>
        </table>

        {error && <p style={{ fontSize: 13, color: '#b91c1c' }}>{error}</p>}
        {!error && filtered.length === 0 && (
          <p style={{ fontSize: 13, color: '#94a3b8' }}>Belum ada pasien.</p>
        )}
      </div>
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  card: { backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9' },
  input: { width: '100%', boxSizing: 'border-box', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', marginBottom: 14 },
  th: { padding: 12, backgroundColor: '#fff7f9', color: '#64748b', fontSize: 12 },
  td: { padding: 12, fontSize: 13, color: '#475569', borderBottom: '1px solid #f1f5f9' },
};