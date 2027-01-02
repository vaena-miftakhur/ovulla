import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../services/api';

interface Pertanyaan {
  id: number;
  questions: string;
  type: string;
  jenis: string | null;
  urutanFitur: number;
  featureKey: string | null;
  opsi: string | null;
}

const emptyForm = { jenis: 'pcos', urutanFitur: 0, featureKey: '', questions: '', type: 'pilihan', opsi: '' };

export default function Pertanyaan() {
  const [items, setItems] = useState<Pertanyaan[]>([]);
  const [filterJenis, setFilterJenis] = useState('semua');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [error, setError] = useState('');

  const showError = (err: Error) => setError(err.message);
  const load = () => apiFetch<Pertanyaan[]>('/questions').then(setItems).catch(showError);

  useEffect(() => {
    load();
  }, []);

  const filtered = filterJenis === 'semua' ? items : items.filter((i) => i.jenis === filterJenis);

  const openForm = (item?: Pertanyaan) => {
    setEditingId(item?.id ?? null);
    setForm(
      item
        ? {
            jenis: item.jenis ?? '',
            urutanFitur: item.urutanFitur,
            featureKey: item.featureKey ?? '',
            questions: item.questions,
            type: item.type,
            opsi: item.opsi ?? '',
          }
        : { ...emptyForm, urutanFitur: filtered.length },
    );
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await apiFetch(editingId ? `/questions/${editingId}` : '/questions', {
        method: editingId ? 'PUT' : 'POST',
        body: JSON.stringify({ ...form, jenis: form.jenis || undefined }),
      });
      setShowForm(false);
      await load();
    } catch (err) {
      showError(err as Error);
    }
  };

  const handleDelete = (item: Pertanyaan) => {
    if (!window.confirm(`Hapus pertanyaan "${item.questions}"?`)) return;
    apiFetch(`/questions/${item.id}`, { method: 'DELETE' }).then(load).catch(showError);
  };

  // setiap kolom CSV (selain target) jadi satu pertanyaan
  const handleImportCSV = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    e.target.value = '';
    if (!file) return;

    const [header, ...rows] = (await file.text())
      .split('\n')
      .map((line) => line.split(',').map((v) => v.trim()));
    const jenis = header.some((h) => h.toLowerCase().includes('kista')) ? 'pcos' : 'kesuburan';
    const target = ['kualitas_sperma', 'pcos', 'label', 'target'];

    try {
      for (const [index, key] of header.entries()) {
        const sudahAda = items.some((i) => i.jenis === jenis && i.featureKey === key);
        if (!key || target.includes(key.toLowerCase()) || sudahAda) continue;

        const values = [...new Set(rows.map((r) => r[index]).filter(Boolean))];
        const angka = values.length > 5 && values.every((v) => !isNaN(Number(v)));

        await apiFetch('/questions', {
          method: 'POST',
          body: JSON.stringify({
            jenis,
            urutanFitur: index,
            featureKey: key,
            questions: `Masukkan / pilih ${key.replace(/_/g, ' ')}`,
            type: angka ? 'angka' : 'pilihan',
            opsi: angka ? 'Input Angka' : values.slice(0, 5).join(', '),
          }),
        });
      }
    } catch (err) {
      showError(err as Error);
    }
    await load();
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Pertanyaan Screening</h1>
          <p style={styles.subtitle}>Kelola pertanyaan &amp; urutan fitur model PCOS / Kesuburan.</p>
        </div>
        <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
          <button style={styles.primaryBtn} onClick={() => openForm()}>+ Tambah Pertanyaan</button>
          <label style={styles.secondaryBtn}>
            Import CSV
            <input type="file" accept=".csv" onChange={handleImportCSV} style={{ display: 'none' }} />
          </label>
        </div>
      </div>

      <div style={{ display: 'flex', gap: 8, marginBottom: 16 }}>
        {[['semua', 'Semua'], ['pcos', 'PCOS'], ['kesuburan', 'Kesuburan']].map(([value, label]) => (
          <button key={value} onClick={() => setFilterJenis(value)} style={{ ...styles.filterBtn, ...(filterJenis === value ? styles.filterActive : {}) }}>
            {label}
          </button>
        ))}
      </div>

      {error && <p style={{ color: '#b91c1c', fontSize: 13 }}>{error}</p>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <h3 style={{ margin: '0 0 8px', color: '#011837' }}>{editingId ? 'Edit Pertanyaan' : 'Tambah Pertanyaan'}</h3>
          <div style={styles.grid}>
            <select value={form.jenis} onChange={(e) => setForm({ ...form, jenis: e.target.value })} style={styles.input}>
              <option value="">Umum</option>
              <option value="pcos">PCOS</option>
              <option value="kesuburan">Kesuburan</option>
            </select>
            <input type="number" min={0} title="Urutan fitur" value={form.urutanFitur} onChange={(e) => setForm({ ...form, urutanFitur: Number(e.target.value) })} style={styles.input} />
            <input placeholder="feature_key (mis: bmi)" value={form.featureKey} onChange={(e) => setForm({ ...form, featureKey: e.target.value })} style={styles.input} />
            <select value={form.type} onChange={(e) => setForm({ ...form, type: e.target.value })} style={styles.input}>
              <option value="pilihan">Pilihan</option>
              <option value="yes/no">Ya / Tidak</option>
              <option value="angka">Angka</option>
            </select>
          </div>
          <input required maxLength={255} placeholder="Kalimat pertanyaan" value={form.questions} onChange={(e) => setForm({ ...form, questions: e.target.value })} style={styles.input} />
          <input maxLength={255} placeholder="Opsi / nilai (mis: 0=Tidak, 1=Ya)" value={form.opsi} onChange={(e) => setForm({ ...form, opsi: e.target.value })} style={styles.input} />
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
              {['Jenis', 'Feature Key', 'Kalimat Pertanyaan', 'Tipe', 'Opsi', 'Aksi'].map((h) => (
                <th key={h} style={styles.th}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {filtered.map((item) => (
              <tr key={item.id} style={{ borderBottom: '1px solid #f1f5f9' }}>
                <td style={styles.td}>
                  <span style={styles.badge}>{(item.jenis ?? 'umum').toUpperCase()} #{item.urutanFitur}</span>
                </td>
                <td style={{ ...styles.td, fontWeight: 700, color: '#011837' }}>{item.featureKey || '-'}</td>
                <td style={{ ...styles.td, color: '#475569' }}>{item.questions}</td>
                <td style={styles.td}><span style={styles.badge}>{item.type}</span></td>
                <td style={{ ...styles.td, color: '#64748b' }}>{item.opsi || '-'}</td>
                <td style={styles.td}>
                  <div style={{ display: 'flex', gap: 6 }}>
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
  header: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 18, flexWrap: 'wrap', gap: 16 },
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0 0', fontSize: 13.5, color: '#64748b' },
  primaryBtn: { backgroundColor: '#dc2e68', color: '#fff', border: 'none', padding: '10px 18px', borderRadius: 10, fontSize: 13, fontWeight: 700, cursor: 'pointer' },
  secondaryBtn: { backgroundColor: '#fff', color: '#011837', border: '1px solid #cbd5e1', padding: '10px 16px', borderRadius: 10, fontSize: 13, fontWeight: 700, cursor: 'pointer', display: 'inline-block' },
  filterBtn: { padding: '7px 14px', borderRadius: 99, border: '1px solid #d7e0eb', backgroundColor: '#fff', color: '#475569', fontSize: 12.5, fontWeight: 600, cursor: 'pointer' },
  filterActive: { backgroundColor: '#011837', color: '#fff', borderColor: '#011837' },
  formCard: { backgroundColor: '#fff', padding: 20, borderRadius: 16, border: '1px solid #f0e4e9', marginBottom: 18, display: 'flex', flexDirection: 'column', gap: 10 },
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(150px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13.5 },
  tableWrapper: { backgroundColor: '#fff', borderRadius: 16, overflowX: 'auto', border: '1px solid #f0e4e9' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 820 },
  theadRow: { backgroundColor: '#011837', color: '#fff' },
  th: { padding: '15px 16px', fontSize: 13, fontWeight: 600 },
  td: { padding: '14px 16px', fontSize: 13 },
  badge: { padding: '4px 10px', borderRadius: 99, backgroundColor: '#fce4ec', color: '#d82b68', fontSize: 11.5, fontWeight: 700, whiteSpace: 'nowrap' },
  btnEdit: { padding: '7px 11px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', color: '#1e293b', fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnHapus: { padding: '7px 11px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
};
