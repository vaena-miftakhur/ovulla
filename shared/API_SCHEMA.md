# Ovulla Shared Data & API Contract (No-Backend Phase)

Dokumen ini menyamakan nama field (`snake_case`) di ketiga aplikasi:
- **APK User** (`ovulla apk/` — Flutter)
- **Web Admin** (`ovulla admin/` — React + TypeScript)
- **Web Bidan Mitra** (`ovulla bidan/` — React + TypeScript)

Data seed bersama ada di `shared/ovulla_seed_data.json`. Saat backend REST API dibuat nanti, cukup ganti sumber mock data di masing-masing app dengan endpoint yang mengembalikan JSON persis seperti skema ini.

---

## 1. Enum Standar

| Enum | Nilai API (`snake_case` / exact) | Label UI |
| --- | --- | --- |
| `mode_aktif` | `menstruasi`, `promil`, `kontrasepsi` | Menstruasi, Promil, Kontrasepsi |
| `pola_siklus` | `Teratur`, `Tidak Teratur` | Teratur, Tidak Teratur |
| `status_user` | `Aktif`, `Tidak Aktif` | Aktif, Tidak Aktif |
| `status_bidan` | `Terverifikasi`, `Menunggu` | Terverifikasi, Menunggu |
| `kategori_kb` | `Hormonal`, `Non-Hormonal`, `Barier`, `Permanen` | sama |
| `status_rekomendasi_kb` | `Diberikan`, `Menunggu` | sama |
| `status_konsultasi` | `Selesai`, `Menunggu`, `Dibatalkan` | sama |
| `jenis_screening` | `pcos`, `kesuburan` | PCOS, Kesuburan |
| `tingkat_risiko` | `rendah`, `sedang`, `tinggi` | Rendah, Sedang, Tinggi |

> Catatan APK: `AppMode.pencegahan` dipetakan otomatis ke `kontrasepsi` lewat extension `apiValue`.

---

## 2. Daftar Entitas & Field

### `users` (APK Profil / Admin Pengguna / Bidan Pasien)
`id`, `nama`, `email`, `no_telepon`, `tanggal_lahir`, `usia`, `mode_aktif`, `panjang_siklus`, `durasi_haid`, `tanggal_haid_terakhir`, `pola_siklus`, `gejala_terakhir[]`, `status`, `konsultasi_terakhir`, `bidan_id`, `notifikasi_aktif`, `kb_plan` (`alat_kb_id`, `metode_kb`, `kategori`, `tanggal_mulai`, `interval_hari`, `jam_pengingat`, `pengingat_aktif`, `terakhir_selesai`, `catatan`)

### `promil_logs` (APK Log Tes LH & hCG → dibaca Bidan Mitra)
`id`, `user_id`, `jenis` (`lh` | `hcg`), `tanggal_iso`, `jam`, `hasil` (`Rendah` | `Tinggi` | `Puncak` | `Positif` | `Negatif`), `catatan`

### `artikel` (Admin Artikel & Wawasan → APK "Wawasan untuk Anda")
`id`, `mode_kode` (`menstruasi` | `promil` | `kontrasepsi`), `kategori`, `judul`, `konten`, `tanggal_iso`, `tanggal_label`

### `bidan_mitra` (Admin Bidan Mitra)
`id`, `nama`, `email`, `no_str`, `lokasi_praktik`, `status`

### `modes` (Admin Mode / APK Mode)
`id`, `kode`, `nama`, `deskripsi`, `aktif`

### `fase_siklus` (Admin Fase)
`id`, `kode`, `nama`, `hari_mulai`, `hari_selesai`, `rentang_hari`, `ringkasan`

### `alat_kb` (Admin Alat KB / Bidan opsi metode / APK kontrasepsi)
`id`, `kode`, `nama`, `kategori`, `efektivitas`, `deskripsi`, `interval_hari`

### `rekomendasi_kb` (Bidan Rekomendasi & Jadwal KB)
`id`, `user_id`, `pasien_nama`, `bidan_id`, `alat_kb_id`, `metode_kb`, `kategori`, `tanggal_mulai`, `interval_hari`, `jam_pengingat`, `deskripsi`, `catatan_bidan`, `tanggal_iso`, `tanggal_label`, `status` (`Aktif` | `Diberikan` | `Menunggu` | `Selesai`)

### `konsultasi` (Bidan Riwayat Konsultasi / APK Riwayat Konsultasi)
`id`, `user_id`, `pasien_nama`, `bidan_id`, `nama_bidan`, `tanggal_iso`, `tanggal_label`, `waktu`, `topik`, `status`, `catatan`

### `edukasi_bidan` / `catatan_bidan` (Bidan → APK menu Profil → Catatan Bidan)
`id`, `user_id`, `pasien_nama`, `bidan_id`, `nama_bidan`, `judul`, `kategori`, `tindak_lanjut`, `ref_screening_id`, `status` (`Aktif` | `Perlu Follow-up` | `Selesai`), `dibaca_user`, `isi`, `tanggal_iso`, `tanggal_label`

### `cerita` (Admin Cerita / APK Berbagi Cerita)
`id`, `user_id`, `penulis`, `is_anonim`, `judul`, `konten`, `kategori`, `waktu_label`, `tanggal_iso`, `tanggal_label`, `jumlah_suka`, `jumlah_simpan`, `comments[]` (`id`, `user_id`, `penulis`, `is_anonim`, `waktu_label`, `isi`)

### `pertanyaan_screening` (Admin Pertanyaan / APK Kuesioner ML)
`id`, `jenis`, `urutan_fitur`, `feature_key`, `teks`, `tipe_input`, `opsi`

### `hasil_screening` (APK Riwayat Screening / Admin monitoring)
`id`, `user_id`, `jenis`, `model_file`, `inputs`, `label`, `tingkat_risiko`, `skor`, `skor_maks`, `confidence_percent`, `ringkasan`, `tanggal_iso`, `tanggal_label`

---

## 3. Model ONNX yang Ditanam di APK & Admin

Kedua file `.onnx` disalin dari `ovulla admin/src/assets/` ke:
- `ovulla admin/public/models/`
- `ovulla apk/assets/models/`

### A. `model_ovulla_svm_linear.onnx` (PCOS Screening — `SVMClassifier`)
- **Input tensor**: `float_input` (`float32`, shape `[None, 5]`)
- **Output**: `label` (`int64`), `probabilities` (`float32`, shape `[None, 2]`)
- **Temuan penting dari struktur internal model**:
  - Support vectors sudah ter-normalisasi (`StandardScaler`, rentang sekitar `-4.1` s.d. `2.2`), tetapi **scaler tidak ikut ter-export** di dalam file `.onnx`.
  - Berdasarkan jumlah nilai unik per kolom pada support vectors:
    - Index 0 (3 nilai unik) → kemungkinan `kista_ovarium` (0, 1, 2)
    - Index 1 (4 nilai unik) → kemungkinan `mood_swing_haid` (0, 1, 2, 3)
    - Index 2 (2 nilai unik) → kemungkinan `stres_mental` atau `insomnia` (0, 1)
    - Index 3 (2 nilai unik) → kemungkinan `insomnia` atau `stres_mental` (0, 1)
    - Index 4 (60 nilai unik) → kemungkinan `bmi` (desimal)
  - **Saran saat re-export dari Colab**: simpan `Pipeline([('scaler', StandardScaler()), ('clf', SVC(...))])` ke ONNX, **atau** simpan `scaler.mean_`, `scaler.scale_`, dan urutan persis `X.columns.tolist()` lalu isi ke `OvullaFeatureScaler` di `ovulla apk/lib/core/ml/ovulla_ml_service.dart` & `ovulla admin/src/services/mlServices.ts`.

### B. `model_fertility_rf.onnx` (Kesuburan / Sperma Screening — `TreeEnsembleClassifier`, 200 pohon)
- **Input tensor**: `float_input` (`float32`, shape `[None, 7]`)
- **Output**: `output_label` (`int64`), `output_probability` (`ZipMap`)
- **Urutan fitur** (cocok dengan jumlah nilai unik split threshold di model):
  0. `usia_pria` (63 nilai unik)
  1. `bmi_pria` (361 nilai unik)
  2. `tingkat_stres` (174 nilai unik)
  3. `kualitas_tidur` (163 nilai unik)
  4. `pria_merokok` (1 nilai unik — biner 0/1)
  5. `pria_alkohol` (5 nilai unik)
  6. `pria_olahraga` (5 nilai unik)
- **Temuan penting**: Threshold split juga berada di skala `StandardScaler` (`-2.96` s.d. `3.01`), sehingga scaler (`mean_` & `scale_`) diperlukan agar hasil prediksi ONNX akurat di skala data mentah. Sementara `isScalerConfigured = false`, APK tetap memuat & memvalidasi file `.onnx` asli di `assets/models/` dan memakai fallback rule-based yang aman.

---

## 4. Roadmap Integrasi Foto Testpack (Roboflow) — Untuk Tahap Berikutnya
1. Siapkan dataset foto strip tespek (hCG / LH) di Roboflow dengan kelas jelas (`positif`, `negatif`, `invalid`).
2. Latih model object detection (mis. YOLOv8n / YOLOv11n) atau klasifikasi (MobileNetV2) di Roboflow / Colab.
3. Export ke **TFLite (`.tflite`)** (ukuran kecil, cepat di HP) atau **ONNX (`.onnx`)**.
4. Taruh model di `ovulla apk/assets/models/testpack_detector.tflite` (atau `.onnx`).
5. Hubungkan ke `ovulla apk/lib/features/promil/jadwal_promil/service/strip_test_analyzer.dart` menggantikan logika kecerahan piksel sederhana saat ini.
