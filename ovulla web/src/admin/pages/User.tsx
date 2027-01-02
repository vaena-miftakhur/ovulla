import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';
import { MODE_LABELS } from '../../types/ovulla';
import type { ModeKode } from '../../types/ovulla';

interface Pengguna {
  id: string;
  nama: string;
  email: string;
  noTelepon: string | null;
  tanggal_lahir: string | null;
  tanggal_haid_terakhir: string | null;
  modeAktif: ModeKode;
  panjangSiklus: number;
  durasiHaid: number;
  polaSiklus: string;
  isActive: boolean;
  bidan: { id: string; nama: string } | null;
  kb: { id: number; nama: string | null }[];
  totalScreening: number;
}

const emptyForm = {
  nama: '', email: '', password: '', noTelepon: '', tanggal_lahir: '', tanggal_haid_terakhir: '',
  modeAktif: 'menstruasi', panjangSiklus: 28, durasiHaid: 5, polaSiklus: 'Teratur', isActive: true, bidanId: '',
};

export default function Pengguna() {
  const [users, setUsers] = useState<Pengguna[]>([]);
  const [bidans, setBidans] = useState<{ id: string; nama: string; isVerified: boolean }[]>([]);
  const [selected, setSelected] = useState<Pengguna | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const load = () => apiFetch<Pengguna[]>('/pengguna').then(setUsers).catch(showError);

  useEffect(() => {
    load();
    apiFetch<typeof bidans>('/verifikasi').then(setBidans).catch(showError);
  }, []);

  const openForm = (u?: Pengguna) => {
    setError('');
    setEditingId(u?.id ?? null);
    setForm(
      u
        ? {
            nama: u.nama,
            email: u.email,
            password: '',
            noTelepon: u.noTelepon ?? '',
            tanggal_lahir: u.tanggal_lahir ?? '',
            tanggal_haid_terakhir: u.tanggal_haid_terakhir ?? '',
            modeAktif: u.modeAktif,
            panjangSiklus: u.panjangSiklus,
            durasiHaid: u.durasiHaid,
            polaSiklus: u.polaSiklus,
            isActive: u.isActive,
            bidanId: u.bidan?.id ?? '',
          }
        : emptyForm,
    );
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await apiFetch(editingId ? `/pengguna/${editingId}` : '/pengguna', {
        method: editingId ? 'PUT' : 'POST',
        // isian kosong tidak dikirim
        body: JSON.stringify({
          ...form,
          password: form.password || undefined,
          tanggal_lahir: form.tanggal_lahir || undefined,
          tanggal_haid_terakhir: form.tanggal_haid_terakhir || undefined,
          bidanId: form.bidanId || null,
        }),
      });
      setShowForm(false);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const handleDelete = (u: Pengguna) => {
    if (!window.confirm(`Hapus pengguna ${u.nama}?`)) return;
    apiFetch(`/pengguna/${u.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  return (
    <div style={{ maxWidth: 1080 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Pengguna APK</h1>
          <p style={styles.subtitle}>Kelola akun pengguna, mode aktif, siklus, dan penugasan Bidan Mitra.</p>
        </div>
        <button style={styles.primaryBtn} onClick={() => openForm()}>+ Tambah Pengguna</button>
      </div>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <h3 style={{ margin: '0 0 8px', color: '#011837' }}>{editingId ? 'Edit Pengguna' : 'Tambah Pengguna Baru'}</h3>
          <div style={styles.grid}>
            <input required placeholder="Nama lengkap" value={form.nama} onChange={(e) => setForm({ ...form, nama: e.target.value })} style={styles.input} />
            <input required type="email" placeholder="Email" value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} style={styles.input} />
            <input required={!editingId} type="password" minLength={8} autoComplete="new-password" placeholder={editingId ? 'Password baru (opsional)' : 'Password (min. 8)'} value={form.password} onChange={(e) => setForm({ ...form, password: e.target.value })} style={styles.input} />
            <input placeholder="No. Telepon" value={form.noTelepon} onChange={(e) => setForm({ ...form, noTelepon: e.target.value })} style={styles.input} />
            <input type="date" title="Tanggal lahir" value={form.tanggal_lahir} onChange={(e) => setForm({ ...form, tanggal_lahir: e.target.value })} style={styles.input} />
            <select value={form.modeAktif} onChange={(e) => setForm({ ...form, modeAktif: e.target.value })} style={styles.input}>
              <option value="menstruasi">Mode Menstruasi</option>
              <option value="promil">Mode Promil</option>
              <option value="kontrasepsi">Mode Kontrasepsi</option>
            </select>
            <select value={form.bidanId} onChange={(e) => setForm({ ...form, bidanId: e.target.value })} style={styles.input}>
              <option value="">Tanpa Bidan Mitra</option>
              {bidans.filter((b) => b.isVerified).map((b) => <option key={b.id} value={b.id}>{b.nama}</option>)}
            </select>
            <input type="number" min={16} max={45} title="Panjang siklus (hari)" value={form.panjangSiklus} onChange={(e) => setForm({ ...form, panjangSiklus: Number(e.target.value) })} style={styles.input} />
            <input type="number" min={1} max={14} title="Durasi haid (hari)" value={form.durasiHaid} onChange={(e) => setForm({ ...form, durasiHaid: Number(e.target.value) })} style={styles.input} />
            <input type="date" title="Haid terakhir (HPHT)" value={form.tanggal_haid_terakhir} onChange={(e) => setForm({ ...form, tanggal_haid_terakhir: e.target.value })} style={styles.input} />
            <select value={form.polaSiklus} onChange={(e) => setForm({ ...form, polaSiklus: e.target.value })} style={styles.input}>
              <option>Teratur</option>
              <option>Tidak Teratur</option>
            </select>
            <select value={form.isActive ? 'Aktif' : 'Tidak Aktif'} onChange={(e) => setForm({ ...form, isActive: e.target.value === 'Aktif' })} style={styles.input}>
              <option>Aktif</option>
              <option>Tidak Aktif</option>
            </select>
          </div>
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
              {['Nama & Email', 'Mode Aktif', 'Siklus', 'Bidan Pendamping', 'Status', 'Aksi'].map((h) => (
                <th key={h} style={styles.th}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {users.map((u) => (
              <tr key={u.id} style={{ borderBottom: '1px solid #f1f5f9' }}>
                <td style={styles.td}>
                  <div style={{ fontWeight: 700, color: '#011837' }}>{u.nama}</div>
                  <div style={{ fontSize: 12, color: '#64748b' }}>{u.email}</div>
                </td>
                <td style={styles.td}><span style={styles.badge}>{MODE_LABELS[u.modeAktif]}</span></td>
                <td style={{ ...styles.td, color: '#475569', whiteSpace: 'nowrap' }}>
                  {u.panjangSiklus} hr / {u.durasiHaid} hr · {u.polaSiklus}
                </td>
                <td style={{ ...styles.td, color: '#475569' }}>{u.bidan?.nama ?? 'Belum ditugaskan'}</td>
                <td style={styles.td}>
                  <span style={{ ...styles.badge, backgroundColor: u.isActive ? '#dcfce7' : '#f1f5f9', color: u.isActive ? '#15803d' : '#64748b' }}>
                    {u.isActive ? 'Aktif' : 'Tidak Aktif'}
                  </span>
                </td>
                <td style={styles.td}>
                  <div style={{ display: 'flex', gap: 6 }}>
                    <button style={styles.btnEdit} onClick={() => setSelected(u)}>Detail</button>
                    <button style={styles.btnEdit} onClick={() => openForm(u)}>Edit</button>
                    <button style={styles.btnHapus} onClick={() => handleDelete(u)}>Hapus</button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {selected && (
        <div style={styles.overlay} onClick={() => setSelected(null)}>
          <div style={styles.modal} onClick={(e) => e.stopPropagation()}>
            <h3 style={{ margin: '0 0 12px', color: '#011837' }}>Detail Pengguna — {selected.nama}</h3>
            <div style={styles.infoBox}>
              <div><strong>Email:</strong> {selected.email}</div>
              <div><strong>Telepon:</strong> {selected.noTelepon || '-'}</div>
              <div><strong>Mode:</strong> {MODE_LABELS[selected.modeAktif]}</div>
              <div><strong>Siklus:</strong> {selected.panjangSiklus} hari (haid {selected.durasiHaid} hari, {selected.polaSiklus})</div>
              <div><strong>HPHT:</strong> {selected.tanggal_haid_terakhir || '-'}</div>
              <div><strong>Bidan Mitra:</strong> {selected.bidan?.nama ?? 'Belum ditugaskan'}</div>
              <div><strong>KB:</strong> {selected.kb.map((k) => k.nama).join(', ') || '-'}</div>
              <div><strong>Total Screening:</strong> {selected.totalScreening} kali</div>
            </div>
            <button style={{ ...styles.primaryBtn, width: '100%', marginTop: 16 }} onClick={() => setSelected(null)}>Tutup</button>
          </div>
        </div>
      )}
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  header: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 14, marginBottom: 24 },
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0 0', fontSize: 13.5, color: '#64748b' },
  primaryBtn: { backgroundColor: '#dc2e68', color: '#fff', border: 'none', padding: '10px 18px', borderRadius: 10, fontSize: 13, fontWeight: 700, cursor: 'pointer' },
  formCard: { backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 18, display: 'flex', flexDirection: 'column', gap: 10 },
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(175px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13 },
  tableWrapper: { backgroundColor: '#fff', borderRadius: 16, overflowX: 'auto', border: '1px solid #f0e4e9' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 860 },
  theadRow: { backgroundColor: '#011837', color: '#fff' },
  th: { padding: '15px 16px', fontSize: 13, fontWeight: 600 },
  td: { padding: '14px 16px', fontSize: 13 },
  badge: { padding: '4px 11px', borderRadius: 99, backgroundColor: '#fce4ec', color: '#dc2e68', fontSize: 12, fontWeight: 700, whiteSpace: 'nowrap' },
  btnEdit: { padding: '7px 11px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', color: '#1e293b', fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnHapus: { padding: '7px 11px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
  overlay: { position: 'fixed', inset: 0, backgroundColor: 'rgba(1,24,55,0.5)', display: 'flex', justifyContent: 'center', alignItems: 'center', padding: 20, zIndex: 1000 },
  modal: { backgroundColor: '#fff', width: '100%', maxWidth: 460, borderRadius: 18, padding: 24 },
  infoBox: { display: 'flex', flexDirection: 'column', gap: 8, fontSize: 13.5, color: '#334155', lineHeight: 1.6 },
};
