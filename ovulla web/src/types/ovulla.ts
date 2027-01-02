export type ModeKode = 'menstruasi' | 'promil' | 'kontrasepsi';
export type PolaSiklus = 'Teratur' | 'Tidak Teratur';
export type StatusUser = 'Aktif' | 'Tidak Aktif';
export type StatusBidan = 'Terverifikasi' | 'Menunggu';
export type KategoriKB = 'Hormonal' | 'Non-Hormonal' | 'Barier' | 'Permanen';
export type StatusRekomendasiKB = 'Aktif' | 'Diberikan' | 'Menunggu' | 'Selesai';
export type StatusKonsultasi = 'Selesai' | 'Menunggu' | 'Dibatalkan';
export type JenisScreening = 'pcos' | 'kesuburan';
export type TingkatRisiko = 'rendah' | 'sedang' | 'tinggi';
export type StatusCatatanBidan = 'Aktif' | 'Perlu Follow-up' | 'Selesai';

export const MODE_LABELS: Record<ModeKode, string> = {
  menstruasi: 'Menstruasi',
  promil: 'Promil',
  kontrasepsi: 'Kontrasepsi',
};

/** Sesuai ProtectionPlan di APK (`protection_plan.dart`). */
export interface KbPlanData {
  alat_kb_id: string;
  metode_kb: string;
  kategori: KategoriKB;
  tanggal_mulai: string; // YYYY-MM-DD
  interval_hari: number; // 1=Pil/Kondom, 84=Suntik 3 bln, 1095=Implan, 1825=IUD
  jam_pengingat: string; // HH:mm
  pengingat_aktif: boolean;
  terakhir_selesai?: string; // YYYY-MM-DD
  catatan?: string;
}

/** Sesuai log tes LH & hCG di APK (`jadwal_promil_models.dart`). */
export interface PromilTestLog {
  id: string;
  user_id: string;
  jenis: 'lh' | 'hcg';
  tanggal_iso: string;
  jam: string;
  hasil: 'Rendah' | 'Tinggi' | 'Puncak' | 'Positif' | 'Negatif';
  catatan?: string;
}

export interface UserRecord {
  id: string;
  nama: string;
  email: string;
  no_telepon: string;
  tanggal_lahir: string;
  usia: number;
  mode_aktif: ModeKode;
  panjang_siklus: number;
  durasi_haid: number;
  tanggal_haid_terakhir: string;
  pola_siklus: PolaSiklus;
  gejala_terakhir?: string[];
  status: StatusUser;
  konsultasi_terakhir: string;
  bidan_id: string | null;
  notifikasi_aktif: boolean;
  kb_plan?: KbPlanData | null;
}

export interface BidanRecord {
  id: string;
  nama: string;
  email: string;
  no_str: string;
  lokasi_praktik: string;
  status: StatusBidan;
}

export interface AppModeRecord {
  id: string;
  kode: ModeKode | string;
  nama: string;
  deskripsi: string;
  aktif: boolean;
}

export interface FaseSiklusRecord {
  id: string;
  kode: string;
  nama: string;
  hari_mulai: number;
  hari_selesai: number;
  rentang_hari: string;
  ringkasan: string;
}

export interface AlatKBRecord {
  id: string;
  kode: string;
  nama: string;
  kategori: KategoriKB;
  efektivitas: string;
  deskripsi: string;
  interval_hari: number;
}

/** Sinkron dengan `ArticleRepository` di APK (`article_data.dart`). */
export interface ArtikelRecord {
  id: string;
  mode_kode: ModeKode;
  kategori: string;
  judul: string;
  konten: string;
  tanggal_iso: string;
  tanggal_label: string;
}

export interface RekomendasiKBRecord {
  id: string;
  user_id: string;
  pasien_nama: string;
  bidan_id: string;
  alat_kb_id: string;
  metode_kb: string;
  kategori: KategoriKB;
  tanggal_mulai: string;
  interval_hari: number;
  jam_pengingat: string;
  deskripsi: string;
  catatan_bidan: string;
  tanggal_iso: string;
  tanggal_label: string;
  status: StatusRekomendasiKB;
}

export interface KonsultasiRecord {
  id: string;
  user_id: string;
  pasien_nama: string;
  bidan_id: string;
  nama_bidan: string;
  tanggal_iso: string;
  tanggal_label: string;
  waktu: string;
  topik: string;
  status: StatusKonsultasi;
  catatan: string;
}

/** Catatan Bidan (Saran & Edukasi) berdasarkan siklus, KB, & screening pasien. */
export interface EdukasiBidanRecord {
  id: string;
  user_id: string;
  pasien_nama: string;
  bidan_id: string;
  nama_bidan?: string;
  judul: string;
  kategori: string;
  tindak_lanjut: string;
  ref_screening_id?: string | null;
  status: StatusCatatanBidan;
  dibaca_user?: boolean;
  isi: string;
  tanggal_iso: string;
  tanggal_label: string;
}

export interface CeritaCommentRecord {
  id: string;
  user_id: string;
  penulis: string;
  is_anonim: boolean;
  waktu_label: string;
  isi: string;
}

export interface CeritaRecord {
  id: string;
  user_id: string;
  penulis: string;
  is_anonim: boolean;
  judul: string;
  konten: string;
  kategori: string;
  waktu_label: string;
  tanggal_iso: string;
  tanggal_label: string;
  jumlah_suka: number;
  jumlah_simpan: number;
  comments: CeritaCommentRecord[];
}

export interface PertanyaanScreeningRecord {
  id: string;
  jenis: JenisScreening;
  urutan_fitur: number;
  feature_key: string;
  teks: string;
  tipe_input: 'angka' | 'pilihan';
  opsi: string;
}

export interface HasilScreeningRecord {
  id: string;
  user_id: string;
  jenis: JenisScreening;
  model_file: string;
  inputs: Record<string, number>;
  label: string;
  tingkat_risiko: TingkatRisiko;
  skor: number;
  skor_maks: number;
  confidence_percent: number | null;
  ringkasan: string;
  tanggal_iso: string;
  tanggal_label: string;
}
