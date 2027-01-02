import 'package:ovulla/core/enums/app_mode.dart';

/// Kontrak model data standar (snake_case) yang identik dengan:
/// - `shared/ovulla_seed_data.json`
/// - `ovulla admin/src/types/ovulla.ts`
/// - `ovulla bidan/src/types/ovulla.ts`
class BidanRecord {
  final String id;
  final String nama;
  final String email;
  final String noStr;
  final String lokasiPraktik;
  final String status;

  const BidanRecord({
    required this.id,
    required this.nama,
    required this.email,
    required this.noStr,
    required this.lokasiPraktik,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'email': email,
    'no_str': noStr,
    'lokasi_praktik': lokasiPraktik,
    'status': status,
  };

  factory BidanRecord.fromJson(Map<String, dynamic> json) => BidanRecord(
    id: json['id']?.toString() ?? '',
    nama: json['nama']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    noStr: json['no_str']?.toString() ?? '',
    lokasiPraktik: json['lokasi_praktik']?.toString() ?? '',
    status: json['status']?.toString() ?? 'Menunggu',
  );
}

class AlatKBRecord {
  final String id;
  final String kode;
  final String nama;
  final String kategori;
  final String efektivitas;
  final String deskripsi;
  final int intervalHari;

  const AlatKBRecord({
    required this.id,
    required this.kode,
    required this.nama,
    required this.kategori,
    required this.efektivitas,
    required this.deskripsi,
    required this.intervalHari,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'kode': kode,
    'nama': nama,
    'kategori': kategori,
    'efektivitas': efektivitas,
    'deskripsi': deskripsi,
    'interval_hari': intervalHari,
  };

  factory AlatKBRecord.fromJson(Map<String, dynamic> json) => AlatKBRecord(
    id: json['id']?.toString() ?? '',
    kode: json['kode']?.toString() ?? '',
    nama: json['nama']?.toString() ?? '',
    kategori: json['kategori']?.toString() ?? '',
    efektivitas: json['efektivitas']?.toString() ?? '',
    deskripsi: json['deskripsi']?.toString() ?? '',
    intervalHari: (json['interval_hari'] as num?)?.toInt() ?? 1,
  );
}

class FaseSiklusRecord {
  final String id;
  final String kode;
  final String nama;
  final int hariMulai;
  final int hariSelesai;
  final String rentangHari;
  final String ringkasan;

  const FaseSiklusRecord({
    required this.id,
    required this.kode,
    required this.nama,
    required this.hariMulai,
    required this.hariSelesai,
    required this.rentangHari,
    required this.ringkasan,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'kode': kode,
    'nama': nama,
    'hari_mulai': hariMulai,
    'hari_selesai': hariSelesai,
    'rentang_hari': rentangHari,
    'ringkasan': ringkasan,
  };
}

class KonsultasiRecord {
  final String id;
  final String userId;
  final String pasienNama;
  final String bidanId;
  final String namaBidan;
  final String tanggalIso;
  final String tanggalLabel;
  final String waktu;
  final String topik;
  final String status;
  final String catatan;

  const KonsultasiRecord({
    required this.id,
    required this.userId,
    required this.pasienNama,
    required this.bidanId,
    required this.namaBidan,
    required this.tanggalIso,
    required this.tanggalLabel,
    required this.waktu,
    required this.topik,
    required this.status,
    required this.catatan,
  });

  DateTime get tanggal => DateTime.tryParse(tanggalIso) ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'pasien_nama': pasienNama,
    'bidan_id': bidanId,
    'nama_bidan': namaBidan,
    'tanggal_iso': tanggalIso,
    'tanggal_label': tanggalLabel,
    'waktu': waktu,
    'topik': topik,
    'status': status,
    'catatan': catatan,
  };
}

class EdukasiBidanRecord {
  final String id;
  final String userId;
  final String pasienNama;
  final String bidanId;
  final String namaBidan;
  final String judul;
  final String kategori;
  final String tindakLanjut;
  final String? refScreeningId;
  final String status; // 'Aktif' | 'Perlu Follow-up' | 'Selesai'
  final bool dibacaUser;
  final String isi;
  final String tanggalIso;
  final String tanggalLabel;

  const EdukasiBidanRecord({
    required this.id,
    required this.userId,
    required this.pasienNama,
    required this.bidanId,
    this.namaBidan = 'Bidan Mitra Ovulla',
    required this.judul,
    required this.kategori,
    this.tindakLanjut = 'Pantau Siklus',
    this.refScreeningId,
    this.status = 'Aktif',
    this.dibacaUser = false,
    required this.isi,
    required this.tanggalIso,
    required this.tanggalLabel,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'pasien_nama': pasienNama,
    'bidan_id': bidanId,
    'nama_bidan': namaBidan,
    'judul': judul,
    'kategori': kategori,
    'tindak_lanjut': tindakLanjut,
    'ref_screening_id': refScreeningId,
    'status': status,
    'dibaca_user': dibacaUser,
    'isi': isi,
    'tanggal_iso': tanggalIso,
    'tanggal_label': tanggalLabel,
  };
}

class RekomendasiKBRecord {
  final String id;
  final String userId;
  final String pasienNama;
  final String bidanId;
  final String alatKbId;
  final String metodeKb;
  final String kategori;
  final String tanggalMulai;
  final int intervalHari;
  final String jamPengingat;
  final String deskripsi;
  final String catatanBidan;
  final String tanggalIso;
  final String tanggalLabel;
  final String status;

  const RekomendasiKBRecord({
    required this.id,
    required this.userId,
    required this.pasienNama,
    required this.bidanId,
    required this.alatKbId,
    required this.metodeKb,
    required this.kategori,
    this.tanggalMulai = '',
    this.intervalHari = 1,
    this.jamPengingat = '20:00',
    required this.deskripsi,
    required this.catatanBidan,
    required this.tanggalIso,
    required this.tanggalLabel,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'pasien_nama': pasienNama,
    'bidan_id': bidanId,
    'alat_kb_id': alatKbId,
    'metode_kb': metodeKb,
    'kategori': kategori,
    'tanggal_mulai': tanggalMulai,
    'interval_hari': intervalHari,
    'jam_pengingat': jamPengingat,
    'deskripsi': deskripsi,
    'catatan_bidan': catatanBidan,
    'tanggal_iso': tanggalIso,
    'tanggal_label': tanggalLabel,
    'status': status,
  };
}

class HasilScreeningRecord {
  final String id;
  final String userId;
  final String jenis; // 'pcos' | 'kesuburan'
  final String modelFile;
  final Map<String, num> inputs;
  final String label;
  final String tingkatRisiko; // 'rendah' | 'sedang' | 'tinggi'
  final int skor;
  final int skorMaks;
  final double? confidencePercent;
  final String ringkasan;
  final String tanggalIso;
  final String tanggalLabel;

  const HasilScreeningRecord({
    required this.id,
    required this.userId,
    required this.jenis,
    required this.modelFile,
    required this.inputs,
    required this.label,
    required this.tingkatRisiko,
    required this.skor,
    required this.skorMaks,
    this.confidencePercent,
    required this.ringkasan,
    required this.tanggalIso,
    required this.tanggalLabel,
  });

  DateTime get tanggal => DateTime.tryParse(tanggalIso) ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'jenis': jenis,
    'model_file': modelFile,
    'inputs': inputs,
    'label': label,
    'tingkat_risiko': tingkatRisiko,
    'skor': skor,
    'skor_maks': skorMaks,
    'confidence_percent': confidencePercent,
    'ringkasan': ringkasan,
    'tanggal_iso': tanggalIso,
    'tanggal_label': tanggalLabel,
  };
}

/// Helper untuk memformat DateTime menjadi `YYYY-MM-DD`.
String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Helper konversi mode di map kuesioner.
String modeKodeFromDynamic(dynamic raw, {AppMode fallback = AppMode.menstruasi}) {
  if (raw is AppMode) return raw.apiValue;
  return AppMode.fromApiValue(raw?.toString(), fallback: fallback)
      .apiValue;
}
