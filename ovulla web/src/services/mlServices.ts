import * as ort from 'onnxruntime-web';
import type { JenisScreening } from '../types/ovulla';

const API_BASE_URL =
  import.meta.env.VITE_API_URL?.replace(/\/+$/, '') || 'http://localhost:3000';

export type BackendModelKey = 'pcos' | 'sperma' | 'tespek';

export function toBackendModelKey(jenis: JenisScreening): BackendModelKey {
  return jenis === 'kesuburan' ? 'sperma' : 'pcos';
}

export function getActiveModelFileUrl(key: BackendModelKey): string {
  return `${API_BASE_URL}/ml-inference/${encodeURIComponent(key)}/file`;
}

export const MODEL_PATHS: Record<JenisScreening, string> = {
  pcos: getActiveModelFileUrl('pcos'),
  kesuburan: getActiveModelFileUrl('sperma'),
};

export const PCOS_FEATURE_KEYS = [
  'kista_ovarium',
  'mood_swing_haid',
  'stres_mental',
  'insomnia',
  'bmi',
] as const;

export const FERTILITY_FEATURE_KEYS = [
  'usia_pria',
  'bmi_pria',
  'tingkat_stres',
  'kualitas_tidur',
  'pria_merokok',
  'pria_alkohol',
  'pria_olahraga',
] as const;

const sessions = new Map<string, ort.InferenceSession>();

export async function invalidateModelSession(cacheKey?: string): Promise<void> {
  if (cacheKey) {
    const existing = sessions.get(cacheKey);
    if (existing) {
      await existing.release().catch(() => undefined);
      sessions.delete(cacheKey);
    }
    return;
  }

  await Promise.all(
    Array.from(sessions.values()).map((s) => s.release().catch(() => undefined)),
  );
  sessions.clear();
}

export async function loadModel(
  modelSource: string | Uint8Array = MODEL_PATHS.pcos,
  cacheKey?: string,
): Promise<ort.InferenceSession> {
  const key =
    cacheKey ?? (typeof modelSource === 'string' ? modelSource : 'uploaded-buffer');

  if (typeof modelSource === 'string') {
    const cached = sessions.get(key);
    if (cached) return cached;
    const created = await ort.InferenceSession.create(modelSource);
    sessions.set(key, created);
    return created;
  }

  await invalidateModelSession(key);
  const created = await ort.InferenceSession.create(modelSource);
  sessions.set(key, created);
  return created;
}

export async function prediksiOvulla(
  inputFitur: number[],
  modelSource: string | Uint8Array = MODEL_PATHS.pcos,
  cacheKey?: string,
): Promise<number> {
  const activeSession = await loadModel(modelSource, cacheKey);

  const inputTensor = new ort.Tensor(
    'float32',
    Float32Array.from(inputFitur),
    [1, inputFitur.length],
  );

  const inputName = activeSession.inputNames[0];
  const results = await activeSession.run({ [inputName]: inputTensor });

  const outputName = activeSession.outputNames[0];
  const outputData = results[outputName].data;

  return Number(outputData[0]);
}

export async function prediksiByFeatureMap(
  jenis: JenisScreening,
  inputs: Record<string, number>,
): Promise<number> {
  const keys = jenis === 'pcos' ? PCOS_FEATURE_KEYS : FERTILITY_FEATURE_KEYS;
  const vector = keys.map((key) => inputs[key] ?? 0);
  return prediksiOvulla(vector, MODEL_PATHS[jenis], `active-${jenis}`);
}
