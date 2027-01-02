import React, { useCallback, useEffect, useState } from 'react';
import { CheckCircle2, Cpu, UploadCloud, AlertCircle, Power, Trash2 } from 'lucide-react';
import { apiFetch } from '../../services/api';
import {
  FERTILITY_FEATURE_KEYS,
  MODEL_PATHS,
  PCOS_FEATURE_KEYS,
  invalidateModelSession,
  loadModel,
  prediksiOvulla,
  type BackendModelKey,
} from '../../services/mlServices';

type MlModelRow = {
  id: string;
  model_key: BackendModelKey;
  display_name: string;
  version: string;
  file_name: string;
  is_active: boolean;
};

type ApiError = { status?: number; message?: string };

const MODEL_CARDS: Array<{
  id: 'pcos' | 'kesuburan';
  backendKey: BackendModelKey;
  name: string;
  defaultFile: string;
  path: string;
  algo: string;
  features: readonly string[];
  dummyInput: number[];
}> = [
  {
    id: 'pcos',
    backendKey: 'pcos',
    name: 'Screening Risiko PCOS',
    defaultFile: 'model_ovulla_svm_linear.onnx',
    path: MODEL_PATHS.pcos,
    algo: 'Linear SVM (84 support vectors)',
    features: PCOS_FEATURE_KEYS,
    dummyInput: [1, 2, 0, 1, 22.4],
  },
  {
    id: 'kesuburan',
    backendKey: 'sperma',
    name: 'Screening Kesuburan / Sperma',
    defaultFile: 'model_fertility_rf.onnx',
    path: MODEL_PATHS.kesuburan,
    algo: 'Random Forest (200 trees)',
    features: FERTILITY_FEATURE_KEYS,
    dummyInput: [28, 22.8, 3, 7.5, 0, 0, 2],
  },
];

export function TestUploadOnnx() {
  const [models, setModels] = useState<MlModelRow[]>([]);
  const [targetKey, setTargetKey] = useState<BackendModelKey>('pcos');
  const [busy, setBusy] = useState(false);
  const [status, setStatus] = useState('');
  const [isError, setIsError] = useState(false);

  const loadModels = useCallback(async () => {
    try {
      const res = await apiFetch<MlModelRow[] | { data?: MlModelRow[] }>('/ml-inference');
      setModels(Array.isArray(res) ? res : res?.data ?? []);
    } catch (err) {
      const e = err as ApiError;
      if (e?.status === 403) {
        setIsError(true);
        setStatus('Akses ditolak (403): akun belum memiliki izin ml_models.manage.');
        return;
      }
      if (e?.status !== 404) {
        setIsError(true);
        setStatus(e?.message || 'Gagal memuat daftar model.');
      }
    }
  }, []);

  useEffect(() => {
    void loadModels();
  }, [loadModels]);

  const handleFileUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const input = e.currentTarget;
    const file = input.files?.[0];
    if (!file || busy) return;

    const selectedKey = targetKey;
    const preset = MODEL_CARDS.find((m) => m.backendKey === selectedKey) ?? MODEL_CARDS[0];

    setBusy(true);
    setIsError(false);
    setStatus('');

    try {
      const bytes = new Uint8Array(await file.arrayBuffer());
      const cacheKey = `preview-${selectedKey}`;
      const session = await loadModel(bytes, cacheKey);
      const hasilTest = await prediksiOvulla(preset.dummyInput, bytes, cacheKey);

      const fd = new FormData();
      fd.append('file', file);
      fd.append('model_key', selectedKey);
      fd.append('display_name', preset.name);
      fd.append('activate_now', 'true');
      fd.append('feature_keys', JSON.stringify(preset.features));

      await apiFetch('/ml-inference/upload', { method: 'POST', body: fd });
      await invalidateModelSession(`active-${selectedKey}`);
      await loadModels();

      setStatus(
        `Terpasang (${file.name} · ${selectedKey})! Input: ${session.inputNames.join(', ')} · Dummy: ${hasilTest}`
      );
    } catch (err) {
      const e = err as ApiError;
      setIsError(true);
      setStatus(
        e?.status === 403
          ? 'Akses ditolak (403) saat upload model.'
          : e?.message || 'File .onnx tidak valid, fitur tidak sesuai, atau upload gagal.'
      );
    } finally {
      input.value = '';
      setBusy(false);
    }
  };

  const handleAction = async (
    id: string,
    action: 'activate' | 'deactivate' | 'delete',
    key: BackendModelKey,
  ) => {
    if (busy) return;
    setBusy(true);
    setIsError(false);
    setStatus('');

    try {
      const path =
        action === 'activate'
          ? `/ml-inference/${id}/activate`
          : action === 'deactivate'
            ? `/ml-inference/${id}/deactivate`
            : `/ml-inference/${id}`;
      const method =
        action === 'delete' ? 'DELETE' : 'PATCH';

      await apiFetch(path, { method });
      await invalidateModelSession(`active-${key}`);
      await loadModels();
      setStatus(
        action === 'activate'
          ? 'Model diaktifkan.'
          : action === 'deactivate'
            ? 'Model dinonaktifkan.'
            : 'Model dicopot.',
      );
    } catch (err) {
      const e = err as ApiError;
      setIsError(true);
      setStatus(e?.message || 'Aksi model gagal.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div style={{ maxWidth: 1050 }}>
      <div style={{ marginBottom: 24 }}>
        <h1 style={styles.title}>Model ML</h1>
        <p style={styles.subtitle}>
          Kelola, pasang, copot, dan uji model ONNX di backend NestJS &amp; Flutter APK.
        </p>
      </div>

      <div style={styles.grid}>
        {MODEL_CARDS.map((model) => {
          const active = models.find((m) => m.model_key === model.backendKey && m.is_active);
          return (
            <div key={model.id} style={styles.card}>
              <div style={styles.cardTop}>
                <div style={styles.iconBox}>
                  <Cpu size={20} color="#dc2e68" />
                </div>
                <span style={styles.badge}>
                  {active ? `Aktif · ${active.version}` : 'Default Lokal'}
                </span>
              </div>
              <h3 style={styles.cardTitle}>{model.name}</h3>
              <code style={styles.code}>{active?.file_name ?? model.defaultFile}</code>
              <p style={styles.meta}>{model.algo}</p>
              <div style={styles.featureBox}>
                <div style={styles.featureLabel}>Urutan Fitur ({model.features.length})</div>
                <div style={styles.featureChips}>
                  {model.features.map((key, idx) => (
                    <span key={key} style={styles.chip}>
                      {idx}. {key}
                    </span>
                  ))}
                </div>
              </div>
            </div>
          );
        })}
      </div>

      <div style={styles.uploadCard}>
        <div style={styles.uploadHeader}>
          <UploadCloud size={22} color="#dc2e68" />
          <div>
            <h3 style={styles.uploadTitle}>Uji &amp; Pasang File .onnx Baru</h3>
            <p style={styles.uploadSubtitle}>
              Validasi di browser lalu simpan ke folder <code>models/</code> backend.
            </p>
          </div>
        </div>

        <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap', alignItems: 'center' }}>
          <select
            value={targetKey}
            disabled={busy}
            onChange={(e) => setTargetKey(e.target.value as BackendModelKey)}
            style={styles.select}
          >
            <option value="pcos">Target: pcos</option>
            <option value="sperma">Target: sperma</option>
            <option value="tespek">Target: tespek</option>
          </select>

          <label style={{ ...styles.uploadBtn, opacity: busy ? 0.6 : 1 }}>
            {busy ? 'Memproses...' : 'Pilih & Pasang .onnx'}
            <input
              type="file"
              accept=".onnx"
              disabled={busy}
              onChange={handleFileUpload}
              style={{ display: 'none' }}
            />
          </label>
        </div>

        {status && (
          <div
            style={{
              ...styles.statusBox,
              backgroundColor: isError ? '#fef2f2' : '#f0fdf4',
              borderColor: isError ? '#fecaca' : '#bbf7d0',
              color: isError ? '#b91c1c' : '#15803d',
            }}
          >
            {isError ? <AlertCircle size={17} /> : <CheckCircle2 size={17} />}
            <span>{status}</span>
          </div>
        )}
      </div>

      {models.length > 0 && (
        <div style={styles.historyCard}>
          {models.map((m) => (
            <div key={m.id} style={styles.historyRow}>
              <div>
                <strong>{m.model_key}</strong> · {m.version} · <code>{m.file_name}</code>
              </div>
              <div style={{ display: 'flex', gap: 8 }}>
                <button
                  type="button"
                  disabled={busy || m.is_active}
                  onClick={() => void handleAction(m.id, 'activate', m.model_key)}
                  style={styles.smallBtn}
                >
                  <Power size={13} /> {m.is_active ? 'Aktif' : 'Aktifkan'}
                </button>
                <button
                  type="button"
                  disabled={busy || m.is_active}
                  onClick={() => void handleAction(m.id, 'delete', m.model_key)}
                  style={styles.smallDangerBtn}
                >
                  <Trash2 size={13} /> Copot
                </button>
              </div>
            </div>
          ))}
        </div>
      )}

      <div style={styles.noteCard}>
        <AlertCircle size={18} color="#011837" style={{ flexShrink: 0, marginTop: 2 }} />
        <p style={styles.noteText}>
          <strong>Catatan StandardScaler:</strong> Setelah nilai <code>mean_</code> dan{' '}
          <code>scale_</code> dari Colab tersedia, isi di{' '}
          <code>ovulla apk/lib/core/ml/ovulla_ml_service.dart</code> agar prediksi ONNX berjalan penuh.
        </p>
      </div>
    </div>
  );
}

export default TestUploadOnnx;

const styles: Record<string, React.CSSProperties> = {
  title: { margin: 0, fontSize: 28, fontWeight: 800, color: '#011837' },
  subtitle: { margin: '6px 0 0 0', fontSize: 13.5, color: '#64748b' },
  grid: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: 18, marginBottom: 20 },
  card: { backgroundColor: '#fff', borderRadius: 16, padding: 22, border: '1px solid #f0e4e9' },
  cardTop: { display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 },
  iconBox: { width: 42, height: 42, borderRadius: 12, backgroundColor: '#fce4ec', display: 'flex', alignItems: 'center', justifyContent: 'center' },
  badge: { padding: '5px 12px', borderRadius: 99, backgroundColor: '#dcfce7', color: '#15803d', fontSize: 11.5, fontWeight: 700 },
  cardTitle: { margin: '0 0 6px', fontSize: 17, fontWeight: 800, color: '#011837' },
  code: { fontSize: 12, color: '#dc2e68', fontWeight: 700 },
  meta: { fontSize: 12.5, color: '#64748b', margin: '6px 0 14px' },
  featureBox: { backgroundColor: '#f4f8fc', borderRadius: 12, padding: 12 },
  featureLabel: { fontSize: 11.5, fontWeight: 700, color: '#011837', marginBottom: 8 },
  featureChips: { display: 'flex', flexWrap: 'wrap', gap: 6 },
  chip: { padding: '4px 9px', borderRadius: 8, backgroundColor: '#fff', border: '1px solid #dce6f2', fontSize: 11.5, color: '#334155', fontWeight: 600 },
  uploadCard: { backgroundColor: '#fff', borderRadius: 16, padding: 24, border: '1px solid #f0e4e9', marginBottom: 18 },
  uploadHeader: { display: 'flex', alignItems: 'center', gap: 12, marginBottom: 14 },
  uploadTitle: { margin: 0, fontSize: 16, fontWeight: 700, color: '#011837' },
  uploadSubtitle: { margin: '3px 0 0', fontSize: 13, color: '#64748b' },
  select: { padding: '10px 12px', borderRadius: 10, border: '1px solid #cbd5e1', fontSize: 13, fontWeight: 600 },
  uploadBtn: { display: 'inline-block', backgroundColor: '#dc2e68', color: '#fff', padding: '10px 20px', borderRadius: 10, fontSize: 13.5, fontWeight: 700, cursor: 'pointer' },
  statusBox: { marginTop: 14, padding: '12px 14px', borderRadius: 10, border: '1px solid', display: 'flex', alignItems: 'center', gap: 9, fontSize: 13, fontWeight: 600 },
  historyCard: { backgroundColor: '#fff', borderRadius: 16, padding: 16, border: '1px solid #f0e4e9', marginBottom: 18, display: 'flex', flexDirection: 'column', gap: 10 },
  historyRow: { display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 12, flexWrap: 'wrap', fontSize: 13 },
  smallBtn: { display: 'inline-flex', alignItems: 'center', gap: 5, padding: '6px 10px', borderRadius: 8, border: '1px solid #cbd5e1', backgroundColor: '#fff', fontSize: 12, fontWeight: 600, cursor: 'pointer' },
  smallDangerBtn: { display: 'inline-flex', alignItems: 'center', gap: 5, padding: '6px 10px', borderRadius: 8, border: '1px solid #fecaca', backgroundColor: '#fef2f2', color: '#dc2626', fontSize: 12, fontWeight: 700, cursor: 'pointer' },
  noteCard: { display: 'flex', gap: 11, padding: '14px 18px', borderRadius: 14, backgroundColor: '#f4f8fc', border: '1px solid #dce7f5' },
  noteText: { margin: 0, fontSize: 12.5, lineHeight: 1.65, color: '#334155' },
};
