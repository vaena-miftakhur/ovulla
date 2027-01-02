import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useOvullaStore } from '../../context/OvullaStore';
import { apiFetch, getStoredUser } from '../../services/api';
import type { CeritaCommentRecord, CeritaRecord } from '../../types/ovulla';
import { formatIsoToLabel, toIsoDate } from '../../utils/cycleHelpers';

type ApiStoryItem = Record<string, unknown>;

interface CategoryOption {
  id: number;
  name: string;
}

interface StoredAuthUser {
  id?: string;
  sub?: string;
  nama?: string;
  name?: string;
  email?: string;
}

const DEFAULT_CATEGORIES: CategoryOption[] = [
  { id: 1, name: 'Promil' },
  { id: 2, name: 'Menstruasi' },
  { id: 3, name: 'PCOS' },
  { id: 4, name: 'Kontrasepsi' },
  { id: 5, name: 'Umum' },
];

function extractList<T = Record<string, unknown>>(payload: unknown): T[] {
  if (Array.isArray(payload)) return payload as T[];
  if (payload && typeof payload === 'object') {
    const obj = payload as Record<string, unknown>;
    if (Array.isArray(obj.data)) return obj.data as T[];
    if (Array.isArray(obj.items)) return obj.items as T[];
  }
  return [];
}

function normalizeComment(
  raw: Record<string, unknown>,
  idx: number
): CeritaCommentRecord {
  return {
    id: String(raw.id ?? `comment-${idx}`),
    user_id: String(raw.user_id ?? raw.author_id ?? ''),
    penulis: String(raw.penulis ?? raw.author_name ?? raw.author ?? 'Pengguna'),
    isi: String(raw.isi ?? raw.content ?? raw.body ?? ''),
    is_anonim: Boolean(raw.is_anonim ?? raw.isAnonymous ?? false),
    waktu_label: String(raw.waktu_label ?? 'Baru saja'),
  };
}

function normalizeStory(
  raw: ApiStoryItem,
  fallbackDateIso: string,
  categories: CategoryOption[]
): CeritaRecord {
  const createdAt = String(
    raw.tanggal_iso ?? raw.createdAt ?? raw.created_at ?? fallbackDateIso
  );
  const dateIso = createdAt.slice(0, 10) || fallbackDateIso;

  const rawCategory = raw.category as
    | { id?: number; name?: string; nama?: string }
    | null
    | undefined;
  const categoryId = Number(raw.category_id ?? rawCategory?.id ?? 0);
  const matchedCat = categories.find((c) => c.id === categoryId);

  const categoryName =
    rawCategory?.name ??
    rawCategory?.nama ??
    matchedCat?.name ??
    (typeof raw.kategori === 'string' ? raw.kategori : 'Umum');

  const rawUser = raw.user as
    | { id?: string; nama?: string; name?: string; email?: string }
    | null
    | undefined;
  const isAnonim = Boolean(raw.is_anonim ?? raw.isAnonymous ?? false);
  const authorName = isAnonim
    ? 'Anonim'
    : String(
        raw.penulis ??
          rawUser?.nama ??
          rawUser?.name ??
          rawUser?.email ??
          'Tim Ovulla'
      );

  const rawComments = Array.isArray(raw.comments) ? raw.comments : [];

  return {
    id: String(raw.id ?? ''),
    user_id: String(raw.user_id ?? rawUser?.id ?? 'admin'),
    penulis: authorName,
    is_anonim: isAnonim,
    judul: String(raw.judul ?? raw.title ?? ''),
    konten: String(raw.konten ?? raw.content ?? raw.body ?? ''),
    kategori: categoryName,
    waktu_label: String(raw.waktu_label ?? 'Baru saja'),
    tanggal_iso: dateIso,
    tanggal_label: String(raw.tanggal_label ?? formatIsoToLabel(dateIso)),
    jumlah_suka: Number(raw.jumlah_suka ?? raw.likes_count ?? 0),
    jumlah_simpan: Number(raw.jumlah_simpan ?? raw.bookmarks_count ?? 0),
    comments: rawComments.map((c, idx) =>
      normalizeComment((c ?? {}) as Record<string, unknown>, idx)
    ),
  };
}

export default function Cerita() {
  const {
    cerita: storePosts,
    saveCerita,
    deleteCerita,
    deleteCeritaComment,
  } = useOvullaStore();

  const [categories, setCategories] =
    useState<CategoryOption[]>(DEFAULT_CATEGORIES);
  const [selectedCategoryId, setSelectedCategoryId] = useState<string>('');
  const [posts, setPosts] = useState<CeritaRecord[]>(storePosts);
  const [loading, setLoading] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const categoryEndpointMissingRef = useRef(false);
  const [selected, setSelected] = useState<CeritaRecord | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState({
    penulis: 'Tim Ovulla',
    category_id: DEFAULT_CATEGORIES[0].id,
    judul: '',
    konten: '',
    is_anonim: false,
  });

    const loadCategories = useCallback(async (): Promise<CategoryOption[]> => {
    if (categoryEndpointMissingRef.current) {
      return DEFAULT_CATEGORIES;
    }

    try {
      const res = await apiFetch<unknown>('/category-story');
      const items = extractList<Record<string, unknown>>(res)
        .map((item) => ({
          id: Number(item.id),
          name: String(
            item.category_name ?? item.name ?? item.nama ?? item.title ?? ''
          ),
        }))
        .filter((item) => Number.isFinite(item.id) && item.id > 0 && item.name);

      if (items.length > 0) {
        setCategories(items);
        return items;
      }
    } catch (err) {
      const status = (err as { status?: number })?.status;
      const message = err instanceof Error ? err.message : '';
      if (status === 404 || message.includes('404')) {
        categoryEndpointMissingRef.current = true;
      }
    }

    return DEFAULT_CATEGORIES;
  }, []);


  const loadStories = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const activeCategories = await loadCategories();
      const query = selectedCategoryId
        ? `?category_id=${encodeURIComponent(selectedCategoryId)}`
        : '';
      const res = await apiFetch<unknown>(`/story${query}`);
      const todayIso = toIsoDate(new Date());
      const items = extractList<ApiStoryItem>(res).map((item) =>
        normalizeStory(item, todayIso, activeCategories)
      );
      setPosts(items);
    } catch (err) {
      setPosts(storePosts);
      setError(
        err instanceof Error
          ? `Mode lokal/fallback: ${err.message}`
          : 'Gagal memuat cerita dari server.'
      );
    } finally {
      setLoading(false);
    }
  }, [loadCategories, selectedCategoryId, storePosts]);

  useEffect(() => {
    void loadStories();
  }, [loadStories]);

  const activeSelected = selected
    ? posts.find((p) => p.id === selected.id) ?? null
    : null;

  const openCreate = () => {
    const authUser = getStoredUser<StoredAuthUser>();
    const defaultAuthor =
      authUser?.nama || authUser?.name || authUser?.email || 'Tim Ovulla';

    setEditingId(null);
    setForm({
      penulis: defaultAuthor,
      category_id: categories[0]?.id ?? 1,
      judul: '',
      konten: '',
      is_anonim: false,
    });
    setShowForm(true);
  };

  const openEdit = (p: CeritaRecord) => {
    const matchedCategory = categories.find(
      (c) => c.name.toLowerCase() === p.kategori.toLowerCase()
    );

    setEditingId(p.id);
    setForm({
      penulis: p.penulis,
      category_id: matchedCategory?.id ?? categories[0]?.id ?? 1,
      judul: p.judul,
      konten: p.konten,
      is_anonim: p.is_anonim,
    });
    setShowForm(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.judul.trim() || !form.konten.trim()) return;

    setSubmitting(true);
    setError('');

    const existing = editingId ? posts.find((p) => p.id === editingId) : null;
    const todayIso = toIsoDate(new Date());
    const authUser = getStoredUser<StoredAuthUser>();
    const currentUserId = authUser?.id || authUser?.sub || existing?.user_id;

    const categoryObj =
      categories.find((c) => c.id === Number(form.category_id)) ??
      categories[0];
    const categoryName = categoryObj?.name ?? 'Umum';

    try {
      if (editingId) {
        const updatePayload = {
          category_id: Number(form.category_id),
          judul: form.judul.trim(),
          konten: form.konten.trim(),
          is_anonim: form.is_anonim,
        };
        const updated = await apiFetch<ApiStoryItem>(`/story/${editingId}`, {
          method: 'PATCH',
          body: JSON.stringify(updatePayload),
        });
        const normalized = normalizeStory(
          updated,
          existing?.tanggal_iso ?? todayIso,
          categories
        );
        const merged: CeritaRecord = {
          ...normalized,
          id: normalized.id || editingId,
          penulis: form.is_anonim
            ? 'Anonim'
            : form.penulis.trim() || normalized.penulis,
          kategori: normalized.kategori || categoryName,
        };
        setPosts((prev) =>
          prev.map((item) => (item.id === editingId ? merged : item))
        );
      } else {
        const createPayload: Record<string, unknown> = {
          category_id: Number(form.category_id),
          judul: form.judul.trim(),
          konten: form.konten.trim(),
          is_anonim: form.is_anonim,
        };
        if (currentUserId) {
          createPayload.user_id = currentUserId;
        }

        const created = await apiFetch<ApiStoryItem>('/story', {
          method: 'POST',
          body: JSON.stringify(createPayload),
        });
        const normalized = normalizeStory(created, todayIso, categories);
        const merged: CeritaRecord = {
          ...normalized,
          penulis: form.is_anonim
            ? 'Anonim'
            : form.penulis.trim() || normalized.penulis,
          kategori: normalized.kategori || categoryName,
        };
        setPosts((prev) => [merged, ...prev]);
      }

      saveCerita(
        {
          user_id: currentUserId ?? 'admin',
          penulis: form.is_anonim
            ? 'Anonim'
            : form.penulis.trim() || 'Tim Ovulla',
          is_anonim: form.is_anonim,
          judul: form.judul.trim(),
          konten: form.konten.trim(),
          kategori: categoryName,
          waktu_label: existing?.waktu_label ?? 'Baru saja',
          tanggal_iso: existing?.tanggal_iso ?? todayIso,
          tanggal_label: existing?.tanggal_label ?? formatIsoToLabel(todayIso),
          jumlah_suka: existing?.jumlah_suka ?? 0,
          jumlah_simpan: existing?.jumlah_simpan ?? 0,
          comments: existing?.comments ?? [],
        },
        editingId
      );

      setShowForm(false);
      setEditingId(null);
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Gagal menyimpan cerita ke server.'
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handleDeleteStory = async (post: CeritaRecord) => {
    if (!window.confirm(`Hapus cerita "${post.judul}"?`)) return;
    setError('');
    try {
      await apiFetch(`/story/${post.id}`, { method: 'DELETE' });
      setPosts((prev) => prev.filter((item) => item.id !== post.id));
      deleteCerita(post.id);
      if (selected?.id === post.id) setSelected(null);
    } catch (err) {
      setError(
        err instanceof Error ? err.message : 'Gagal menghapus cerita.'
      );
    }
  };

  const handleDeleteComment = async (storyId: string, commentId: string) => {
    setError('');
    try {
      await apiFetch(`/story/${storyId}/comments/${commentId}`, {
        method: 'DELETE',
      });
      setPosts((prev) =>
        prev.map((item) =>
          item.id === storyId
            ? {
                ...item,
                comments: item.comments.filter((c) => c.id !== commentId),
              }
            : item
        )
      );
      deleteCeritaComment(storyId, commentId);
    } catch {
      setPosts((prev) =>
        prev.map((item) =>
          item.id === storyId
            ? {
                ...item,
                comments: item.comments.filter((c) => c.id !== commentId),
              }
            : item
        )
      );
      deleteCeritaComment(storyId, commentId);
    }
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={styles.header}>
        <div>
          <h1 style={styles.title}>Cerita Komunitas</h1>
          <p style={styles.subtitle}>
            Moderasi, tambah, edit, lihat komentar, atau hapus postingan Berbagi Cerita di APK.
          </p>
        </div>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          <select
            value={selectedCategoryId}
            onChange={(e) => setSelectedCategoryId(e.target.value)}
            style={styles.filterSelect}
            disabled={loading}
          >
            <option value="">Semua Kategori</option>
            {categories.map((cat) => (
              <option key={cat.id} value={String(cat.id)}>
                {cat.name}
              </option>
            ))}
          </select>
          <button
            type="button"
            style={styles.btnEdit}
            onClick={() => void loadStories()}
            disabled={loading}
          >
            {loading ? 'Memuat...' : 'Refresh'}
          </button>
          <button style={styles.primaryBtn} onClick={openCreate}>
            + Tambah Cerita
          </button>
        </div>
      </div>

      {error && <div style={styles.errorBanner}>{error}</div>}

      {showForm && (
        <form onSubmit={handleSubmit} style={styles.formCard}>
          <div style={styles.grid}>
            <input
              required
              placeholder="Penulis"
              value={form.penulis}
              onChange={(e) => setForm({ ...form, penulis: e.target.value })}
              style={styles.input}
              disabled={submitting}
            />
            <select
              value={String(form.category_id)}
              onChange={(e) =>
                setForm({ ...form, category_id: Number(e.target.value) })
              }
              style={styles.input}
              disabled={submitting}
            >
              {categories.map((cat) => (
                <option key={cat.id} value={String(cat.id)}>
                  {cat.name}
                </option>
              ))}
            </select>
          </div>
          <input
            required
            placeholder="Judul cerita"
            value={form.judul}
            onChange={(e) => setForm({ ...form, judul: e.target.value })}
            style={styles.input}
            disabled={submitting}
          />
          <textarea
            required
            rows={3}
            placeholder="Isi cerita..."
            value={form.konten}
            onChange={(e) => setForm({ ...form, konten: e.target.value })}
            style={{ ...styles.input, resize: 'vertical' }}
            disabled={submitting}
          />
          <label
            style={{
              display: 'flex',
              gap: 8,
              alignItems: 'center',
              fontSize: 13,
              color: '#475569',
            }}
          >
            <input
              type="checkbox"
              checked={form.is_anonim}
              onChange={(e) => setForm({ ...form, is_anonim: e.target.checked })}
              disabled={submitting}
            />
            Tampilkan sebagai Anonim
          </label>
          <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
            <button
              type="button"
              style={styles.btnEdit}
              onClick={() => setShowForm(false)}
              disabled={submitting}
            >
              Batal
            </button>
            <button type="submit" style={styles.primaryBtn} disabled={submitting}>
              {submitting
                ? 'Menyimpan...'
                : editingId
                  ? 'Simpan Perubahan'
                  : 'Posting'}
            </button>
          </div>
        </form>
      )}

      <div style={styles.tableWrapper}>
        <table style={styles.table}>
          <thead>
            <tr style={styles.theadRow}>
              <th style={styles.th}>Judul Cerita</th>
              <th style={styles.th}>Penulis</th>
              <th style={styles.th}>Kategori</th>
              <th style={styles.th}>Interaksi</th>
              <th style={styles.th}>Tanggal</th>
              <th style={styles.th}>Aksi</th>
            </tr>
          </thead>
          <tbody>
            {posts.map((p, i) => (
              <tr
                key={p.id || i}
                style={{
                  borderBottom:
                    i === posts.length - 1 ? 'none' : '1px solid #f1f5f9',
                }}
              >
                <td style={{ ...styles.td, fontWeight: 600, color: '#011837' }}>
                  {p.judul}
                </td>
                <td style={{ ...styles.td, color: '#475569' }}>
                  {p.penulis}
                  {p.is_anonim ? ' (Anonim)' : ''}
                </td>
                <td style={styles.td}>
                  <span style={styles.badge}>{p.kategori}</span>
                </td>
                <td
                  style={{
                    ...styles.td,
                    color: '#64748b',
                    whiteSpace: 'nowrap',
                  }}
                >
                  {p.jumlah_suka} suka · {p.comments.length} kom.
                </td>
                <td
                  style={{
                    ...styles.td,
                    color: '#64748b',
                    whiteSpace: 'nowrap',
                  }}
                >
                  {p.tanggal_label}
                </td>
                <td style={styles.td}>
                  <div style={{ display: 'flex', gap: 6 }}>
                    <button style={styles.btnEdit} onClick={() => setSelected(p)}>
                      Detail
                    </button>
                    <button style={styles.btnEdit} onClick={() => openEdit(p)}>
                      Edit
                    </button>
                    <button
                      style={styles.btnHapus}
                      onClick={() => void handleDeleteStory(p)}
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

      {activeSelected && (
        <div style={styles.overlay} onClick={() => setSelected(null)}>
          <div style={styles.modal} onClick={(e) => e.stopPropagation()}>
            <h3 style={{ margin: '0 0 6px', color: '#011837' }}>
              {activeSelected.judul}
            </h3>
            <p style={{ margin: '0 0 12px', fontSize: 12.5, color: '#64748b' }}>
              {activeSelected.penulis}{' '}
              {activeSelected.is_anonim ? '(Anonim di APK)' : ''} ·{' '}
              {activeSelected.kategori} · {activeSelected.tanggal_label}
            </p>
            <div style={styles.contentBox}>{activeSelected.konten}</div>

            <h4 style={{ margin: '18px 0 8px', color: '#011837' }}>
              Komentar ({activeSelected.comments.length})
            </h4>
            {activeSelected.comments.length === 0 ? (
              <p style={{ fontSize: 13, color: '#94a3b8' }}>
                Belum ada komentar.
              </p>
            ) : (
              activeSelected.comments.map((cm) => (
                <div key={cm.id} style={styles.commentItem}>
                  <div>
                    <strong style={{ fontSize: 12.5, color: '#011837' }}>
                      {cm.penulis} {cm.is_anonim ? '(Anonim)' : ''}
                    </strong>
                    <p style={{ margin: '4px 0 0', fontSize: 13, color: '#475569' }}>
                      {cm.isi}
                    </p>
                  </div>
                  <button
                    style={styles.btnHapus}
                    onClick={() =>
                      void handleDeleteComment(activeSelected.id, cm.id)
                    }
                  >
                    Hapus
                  </button>
                </div>
              ))
            )}
            <button
              style={{ ...styles.primaryBtn, width: '100%', marginTop: 18 }}
              onClick={() => setSelected(null)}
            >
              Tutup
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  header: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    flexWrap: 'wrap',
    gap: 14,
    marginBottom: 24,
  },
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0 0', fontSize: 13.5, color: '#64748b' },
  filterSelect: {
    padding: '9px 12px',
    borderRadius: 10,
    border: '1px solid #cbd5e1',
    backgroundColor: '#fff',
    color: '#0f172a',
    fontSize: 13,
    fontWeight: 600,
  },
  primaryBtn: {
    backgroundColor: '#dc2e68',
    color: '#fff',
    border: 'none',
    padding: '10px 18px',
    borderRadius: 10,
    fontSize: 13,
    fontWeight: 700,
    cursor: 'pointer',
  },
  errorBanner: {
    marginBottom: 14,
    padding: '10px 14px',
    borderRadius: 10,
    backgroundColor: '#fef2f2',
    border: '1px solid #fecaca',
    color: '#b91c1c',
    fontSize: 13,
    fontWeight: 600,
  },
  formCard: {
    backgroundColor: '#fff',
    padding: 18,
    borderRadius: 16,
    border: '1px solid #f0e4e9',
    marginBottom: 18,
    display: 'flex',
    flexDirection: 'column',
    gap: 10,
  },
  grid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
    gap: 10,
  },
  input: {
    width: '100%',
    padding: '10px 12px',
    borderRadius: 9,
    border: '1px solid #d7e0eb',
    fontSize: 13.5,
  },
  tableWrapper: {
    backgroundColor: '#fff',
    borderRadius: 16,
    overflowX: 'auto',
    border: '1px solid #f0e4e9',
  },
  table: {
    width: '100%',
    borderCollapse: 'collapse',
    textAlign: 'left',
    minWidth: 780,
  },
  theadRow: { backgroundColor: '#011837', color: '#fff' },
  th: { padding: '15px 18px', fontSize: 13, fontWeight: 600 },
  td: { padding: '15px 18px', fontSize: 13 },
  badge: {
    padding: '5px 12px',
    borderRadius: 99,
    backgroundColor: '#fce4ec',
    color: '#d82b68',
    fontSize: 12,
    fontWeight: 700,
  },
  btnEdit: {
    padding: '7px 11px',
    borderRadius: 8,
    border: '1px solid #cbd5e1',
    backgroundColor: '#fff',
    color: '#1e293b',
    fontSize: 12,
    fontWeight: 600,
    cursor: 'pointer',
  },
  btnHapus: {
    padding: '7px 11px',
    borderRadius: 8,
    border: '1px solid #fecaca',
    backgroundColor: '#fef2f2',
    color: '#dc2626',
    fontSize: 12,
    fontWeight: 700,
    cursor: 'pointer',
  },
  overlay: {
    position: 'fixed',
    inset: 0,
    backgroundColor: 'rgba(1,24,55,0.5)',
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    padding: 20,
    zIndex: 1000,
  },
  modal: {
    backgroundColor: '#fff',
    width: '100%',
    maxWidth: 520,
    maxHeight: '88vh',
    overflowY: 'auto',
    borderRadius: 18,
    padding: 24,
  },
  contentBox: {
    padding: 14,
    borderRadius: 12,
    backgroundColor: '#f8fafc',
    fontSize: 13.5,
    lineHeight: 1.65,
    color: '#334155',
  },
  commentItem: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: 10,
    padding: '10px 12px',
    borderRadius: 10,
    border: '1px solid #f1f5f9',
    marginBottom: 8,
  },
};
