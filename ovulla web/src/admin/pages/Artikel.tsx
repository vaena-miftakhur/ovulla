import React, { useCallback, useEffect, useState } from 'react';
import { useOvullaStore } from '../../context/OvullaStore';
import { apiFetch } from '../../services/api';
import { MODE_LABELS } from '../../types/ovulla';
import type { ArtikelRecord, ModeKode } from '../../types/ovulla';
import { formatIsoToLabel, toIsoDate } from '../../utils/cycleHelpers';

type ApiArtikelItem = Partial<ArtikelRecord> & {
  id?: string | number;
  mode_kode?: ModeKode;
  mode?: ModeKode;
  kategori?: string;
  category?: string;
  judul?: string;
  title?: string;
  konten?: string;
  content?: string;
  tanggal_iso?: string;
  created_at?: string;
};

function extractArtikelList(payload: unknown): ApiArtikelItem[] {
  if (Array.isArray(payload)) return payload as ApiArtikelItem[];
  if (payload && typeof payload === 'object') {
    const obj = payload as Record<string, unknown>;
    for (const key of ['data', 'items', 'artikel', 'articles', 'results']) {
      if (Array.isArray(obj[key])) {
        return obj[key] as ApiArtikelItem[];
      }
    }
  }
  return [];
}

function normalizeMode(raw: unknown): ModeKode {
  if (raw === 'promil' || raw === 'kontrasepsi' || raw === 'menstruasi') {
    return raw;
  }
  return 'menstruasi';
}

function normalizeArtikel(item: ApiArtikelItem): ArtikelRecord {
  const isoSource =
    item.tanggal_iso ||
    (typeof item.created_at === 'string' ? item.created_at.slice(0, 10) : '') ||
    toIsoDate(new Date());
  const tanggalIso = isoSource.slice(0, 10);

  return {
    id: String(item.id ?? ''),
    mode_kode: normalizeMode(item.mode_kode ?? item.mode),
    kategori: String(item.kategori ?? item.category ?? 'Edukasi').trim() || 'Edukasi',
    judul: String(item.judul ?? item.title ?? '').trim(),
    konten: String(item.konten ?? item.content ?? '').trim(),
    tanggal_iso: tanggalIso,
    tanggal_label: item.tanggal_label || formatIsoToLabel(tanggalIso),
  };
}

export default function Artikel() {
  const { artikel: storeArtikel, saveArtikel, deleteArtikel } = useOvullaStore();
  const [items, setItems] = useState<ArtikelRecord[]>([]);
  const [loading, setLoading] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [deletingId, setDeletingId] = useState<string | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [filterMode, setFilterMode] = useState<'semua' | ModeKode>('semua');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState<{
    mode_kode: ModeKode;
    kategori: string;
    judul: string;
    konten: string;
  }>({
    mode_kode: 'menstruasi',
    kategori: 'Siklus',
    judul: '',
    konten: '',
  });

  const loadArtikel = useCallback(async () => {
    setLoading(true);
    setErrorMsg(null);
    try {
      const query =
        filterMode === 'semua' ? '' : `?mode_kode=${encodeURIComponent(filterMode)}`;
      const res = await apiFetch<unknown>(`/artikel${query}`);
      const list = extractArtikelList(res)
        .map(normalizeArtikel)
        .filter((a) => a.id && a.judul);
      setItems(list);
    } catch (err) {
      const apiErr = err as { status?: number; message?: string };
      const fallback =
        filterMode === 'semua'
          ? storeArtikel
          : storeArtikel.filter((a) => a.mode_kode === filterMode);
      setItems(fallback);
      if (apiErr?.status !== 404) {
        setErrorMsg(apiErr?.message || 'Gagal memuat daftar artikel dari server.');
      }
    } finally {
      setLoading(false);
    }
  }, [filterMode, storeArtikel]);

  useEffect(() => {
    void loadArtikel();
  }, [loadArtikel]);

  const filtered =
    filterMode === 'semua'
      ? items
      : items.filter((a) => a.mode_kode === filterMode);

  const openCreate = () => {
    setErrorMsg(null);
    setEditingId(null);
    setForm({ mode_kode: 'menstruasi', kategori: 'Siklus', judul: '', konten: '' });
    setShowForm(true);
  };

  const openEdit = (item: ArtikelRecord) => {
    setErrorMsg(null);
    setEditingId(item.id);
    setForm({
      mode_kode: item.mode_kode,
      kategori: item.kategori,
      judul: item.judul,
      konten: item.konten,
    });
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.judul.trim() || !form.konten.trim() || submitting) return;

    setSubmitting(true);
    setErrorMsg(null);

    const todayIso = toIsoDate(new Date());
    const payload = {
      mode_kode: form.mode_kode,
      kategori: form.kategori.trim() || 'Edukasi',
      judul: form.judul.trim(),
      konten: form.konten.trim(),
      tanggal_iso: todayIso,
    };

    try {
      const res = editingId
        ? await apiFetch<ApiArtikelItem>(`/artikel/${encodeURIComponent(editingId)}`, {
            method: 'PATCH',
            body: JSON.stringify(payload),
          })
        : await apiFetch<ApiArtikelItem>('/artikel', {
            method: 'POST',
            body: JSON.stringify(payload),
          });

      const saved = normalizeArtikel({
        ...payload,
        ...(res && typeof res === 'object' ? res : {}),
        id: res?.id ?? editingId ?? `tmp-${Date.now()}`,
        tanggal_iso: res?.tanggal_iso ?? todayIso,
      });

      saveArtikel(
        {
          mode_kode: saved.mode_kode,
          kategori: saved.kategori,
          judul: saved.judul,
          konten: saved.konten,
          tanggal_iso: saved.tanggal_iso,
          tanggal_label: formatIsoToLabel(saved.tanggal_iso),
        },
        editingId
      );

      setItems((prev) => {
        if (editingId) {
          return prev.map((row) => (row.id === editingId ? saved : row));
        }
        return [saved, ...prev];
      });

      setShowForm(false);
      setEditingId(null);
      await loadArtikel();
    } catch (err) {
      const apiErr = err as { message?: string };
      setErrorMsg(apiErr?.message || 'Gagal menyimpan artikel.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async (item: ArtikelRecord) => {
    if (!window.confirm(`Hapus artikel "${item.judul}"?`) || deletingId) return;

    setDeletingId(item.id);
    setErrorMsg(null);
    try {
      await apiFetch(`/artikel/${encodeURIComponent(item.id)}`, {
        method: 'DELETE',
      });
      deleteArtikel(item.id);
      setItems((prev) => prev.filter((row) => row.id !== item.id));
    } catch (err) {
      const apiErr = err as { message?: string };
      setErrorMsg(apiErr?.message || 'Gagal menghapus artikel.');
    } finally {
      setDeletingId(null);
    }
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Artikel &amp; Wawasan</h1>
          <p style={styles.subtitle}>
            Kelola konten edukasi &ldquo;Wawasan untuk Anda&rdquo; di setiap mode APK Ovulla.
          </p>
        </div>
        <button style={styles.primaryBtn} onClick={openCreate}>
          + Tambah Artikel
        </button>
      </div>

      <div style={{ display: 'flex', gap: 8, marginBottom: 18, flexWrap: 'wrap' }}>
        {(['semua', 'menstruasi', 'promil', 'kontrasepsi'] as const).map((m) => (
          <button
            key={m}
            onClick={() => setFilterMode(m)}
            style={{
              ...styles.filterBtn,
              ...(filterMode === m ? styles.filterBtnActive : {}),
            }}
          >
            {m === 'semua' ? 'Semua Mode' : MODE_LABELS[m]}
          </button>
        ))}
      </div>

      {errorMsg && <div style={styles.errorBanner}>{errorMsg}</div>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <h3 style={{ margin: '0 0 12px', color: '#011837' }}>
            {editingId ? 'Edit Artikel' : 'Tambah Artikel Baru'}
          </h3>
          <div style={styles.row}>
            <select
              value={form.mode_kode}
              onChange={(e) => setForm({ ...form, mode_kode: e.target.value as ModeKode })}
              style={styles.input}
            >
              <option value="menstruasi">Mode Menstruasi</option>
              <option value="promil">Mode Promil</option>
              <option value="kontrasepsi">Mode Kontrasepsi</option>
            </select>
            <input
              required
              placeholder="Kategori (mis: Siklus, Ovulasi, Hormon)"
              value={form.kategori}
              onChange={(e) => setForm({ ...form, kategori: e.target.value })}
              style={styles.input}
            />
          </div>
          <input
            required
            placeholder="Judul artikel"
            value={form.judul}
            onChange={(e) => setForm({ ...form, judul: e.target.value })}
            style={styles.input}
          />
          <textarea
            required
            rows={4}
            placeholder="Isi artikel edukasi..."
            value={form.konten}
            onChange={(e) => setForm({ ...form, konten: e.target.value })}
            style={{ ...styles.input, resize: 'vertical' }}
          />
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
            <button
              type="button"
              style={styles.btnEdit}
              disabled={submitting}
              onClick={() => setShowForm(false)}
            >
              Batal
            </button>
            <button type="submit" style={styles.primaryBtn} disabled={submitting}>
              {submitting
                ? 'Menyimpan...'
                : editingId
                  ? 'Simpan Perubahan'
                  : 'Simpan Artikel'}
            </button>
          </div>
        </form>
      )}

      <div style={styles.tableWrapper}>
        <table style={styles.table}>
          <thead>
            <tr style={styles.theadRow}>
              <th style={styles.th}>Judul Artikel</th>
              <th style={styles.th}>Mode APK</th>
              <th style={styles.th}>Kategori</th>
              <th style={styles.th}>Tanggal</th>
              <th style={styles.th}>Aksi</th>
            </tr>
          </thead>
          <tbody>
            {filtered.map((item, i) => (
              <tr
                key={item.id}
                style={{ borderBottom: i === filtered.length - 1 ? 'none' : '1px solid #f1f5f9' }}
              >
                <td style={{ ...styles.td, maxWidth: 380 }}>
                  <div style={{ fontWeight: 700, color: '#011837' }}>{item.judul}</div>
                  <div style={{ fontSize: 12, color: '#64748b', marginTop: 4 }}>{item.konten}</div>
                </td>
                <td style={styles.td}>
                  <span style={styles.badge}>{MODE_LABELS[item.mode_kode]}</span>
                </td>
                <td style={{ ...styles.td, color: '#475569' }}>{item.kategori}</td>
                <td style={{ ...styles.td, color: '#64748b', whiteSpace: 'nowrap' }}>
                  {item.tanggal_label}
                </td>
                <td style={styles.td}>
                  <div style={{ display: 'flex', gap: 8 }}>
                    <button style={styles.btnEdit} onClick={() => openEdit(item)}>
                      Edit
                    </button>
                    <button
                      style={styles.btnHapus}
                      disabled={deletingId === item.id}
                      onClick={() => void handleDelete(item)}
                    >
                      {deletingId === item.id ? 'Menghapus...' : 'Hapus'}
                    </button>
                  </div>
                </td>
              </tr>
            ))}
            {!loading && filtered.length === 0 && (
              <tr>
                <td colSpan={5} style={{ ...styles.td, textAlign: 'center', color: '#94a3b8', padding: 30 }}>
                  Belum ada artikel untuk mode ini.
                </td>
              </tr>
            )}
            {loading && filtered.length === 0 && (
              <tr>
                <td colSpan={5} style={{ ...styles.td, textAlign: 'center', color: '#94a3b8', padding: 30 }}>
                  Memuat artikel...
                </td>
              </tr>
            )}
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
  filterBtn: { padding: '8px 14px', borderRadius: 99, border: '1px solid #d7e0eb', backgroundColor: '#fff', color: '#475569', fontSize: 12.5, fontWeight: 600, cursor: 'pointer' },
  filterBtnActive: { backgroundColor: '#011837', color: '#fff', borderColor: '#011837' },
  errorBanner: { backgroundColor: '#fef2f2', border: '1px solid #fecaca', color: '#b91c1c', padding: '10px 14px', borderRadius: 10, fontSize: 13, marginBottom: 14 },
  formCard: { backgroundColor: '#fff', borderRadius: 16, padding: 20, border: '1px solid #f0e4e9', marginBottom: 18, display: 'flex', flexDirection: 'column', gap: 10 },
  row: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: 10 },
  input: { width: '100%', padding: '10px 12px', borderRadius: 9, border: '1px solid #d7e0eb', fontSize: 13.5 },
  tableWrapper: { backgroundColor: '#fff', borderRadius: 16, overflowX: 'auto', border: '1px solid #f0e4e9' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left', minWidth: 740 },
  theadRow: { backgroundColor: '#011837', color: '#fff' },
  th: { padding: '15px 20px', fontSize: 13, fontWeight: 600 },
  td: { padding: '15px 20px', fontSize: 13, verticalAlign: 'top' },
  badge: { padding: '5px 12px', borderRadius: 99, backgroundColor: '#fce4ec', color: '#dc2e68', fontSize: 12, fontWeight: 700, whiteSpace: 'nowrap' },
  btnEdit: { padding: '7px 12px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', color: '#1e293b', fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  btnHapus: { padding: '7px 12px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
};
