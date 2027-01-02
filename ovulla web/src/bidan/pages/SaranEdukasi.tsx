import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface Catatan {
  id: number;
  judul: string;
  isi: string;
  tindakLanjut: string;
  createdAt: string;
  pasien: { id: string; nama: string };
}

const emptyForm = { pasienId: '', judul: '', isi: '', tindakLanjut: 'Pantau Siklus' };
const pilihanTindak = ['Pantau Siklus', 'Lanjutkan KB', 'Jadwal Kontrol Ulang', 'Rujuk Sp.OG / USG', 'Perbaiki Pola Hidup'];

// props dari App.tsx, belum dipakai di versi ini
export default function SaranEdukasi(_props: {
  preselectedUserId?: string | null;
  onClearPreselect?: () => void;
}) {
  const [notes, setNotes] = useState<Catatan[]>([]);
  const [patients, setPatients] = useState<{ id: string; nama: string }[]>([]);
  const [form, setForm] = useState(emptyForm);
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const loadNotes = () => apiFetch<Catatan[]>('/catatan').then(setNotes).catch(showError);

  useEffect(() => {
    loadNotes();
    apiFetch<{ id: string; nama: string }[]>('/pasien').then(setPatients).catch(showError);
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await apiFetch('/catatan', { method: 'POST', body: JSON.stringify(form) });
      setForm(emptyForm);
      await loadNotes();
    } catch (err) {
      showError(err as Error);
    }
  };

  return (
    <div style={{ width: '100%', maxWidth: 1080 }}>
      <h1 style={{ fontSize: 28, fontWeight: 800, color: '#011837' }}>Catatan Bidan</h1>

      <form onSubmit={handleSubmit} style={styles.card}>
        <select required value={form.pasienId} onChange={(e) => setForm({ ...form, pasienId: e.target.value })} style={styles.input}>
          <option value="">Pilih pasien</option>
          {patients.map((p) => <option key={p.id} value={p.id}>{p.nama}</option>)}
        </select>
        <select value={form.tindakLanjut} onChange={(e) => setForm({ ...form, tindakLanjut: e.target.value })} style={styles.input}>
          {pilihanTindak.map((t) => <option key={t}>{t}</option>)}
        </select>
        <input required maxLength={150} placeholder="Judul catatan" value={form.judul} onChange={(e) => setForm({ ...form, judul: e.target.value })} style={styles.input} />
        <textarea required rows={4} placeholder="Isi catatan" value={form.isi} onChange={(e) => setForm({ ...form, isi: e.target.value })} style={styles.input} />
        <button type="submit" style={styles.button}>Kirim Catatan</button>
      </form>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {notes.map((n) => (
        <div key={n.id} style={styles.card}>
          <div style={{ fontSize: 12, color: '#dc2e68', fontWeight: 700 }}>
            {n.tindakLanjut} · {new Date(n.createdAt).toLocaleDateString('id-ID', { dateStyle: 'medium' })}
          </div>
          <h3 style={{ margin: '6px 0', color: '#011837' }}>{n.judul}</h3>
          <p style={{ margin: 0, fontSize: 13.5, color: '#475569' }}>{n.isi}</p>
          <div style={{ fontSize: 12.5, color: '#64748b', marginTop: 8 }}>Untuk pasien: {n.pasien.nama}</div>
        </div>
      ))}
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  card: { backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 14 },
  input: { width: '100%', boxSizing: 'border-box', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', marginBottom: 10 },
  button: { backgroundColor: '#dc2e68', color: '#fff', border: 'none', padding: '10px 18px', borderRadius: 10, fontWeight: 700, cursor: 'pointer' },
};