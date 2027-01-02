import 'package:ovulla/core/data/ovulla_schema.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/models/cerita_models.dart';

/// Mirror dari `shared/ovulla_seed_data.json` agar APK, Admin, dan Bidan Mitra
/// terhubung dengan ID & field identik sebelum backend API tersedia.
class OvullaMockData {
  static const String activeUserId = 'usr-001';
  static const String activeUserName = 'Aulia Putri';
  static const String activeUserEmail = 'aulia@mail.com';
  static const String activeUserPhone = '081234567890';
  static const String activeBidanId = 'bdn-001';

  static const List<BidanRecord> bidanMitra = [
    BidanRecord(
      id: 'bdn-001',
      nama: 'Bidan Siti Rahma, S.Tr.Keb',
      email: 'siti.rahma@ovulla.id',
      noStr: 'STR-3328-2026-01',
      lokasiPraktik: 'Tegal',
      status: 'Terverifikasi',
    ),
    BidanRecord(
      id: 'bdn-002',
      nama: 'Bidan Dewi Lestari, A.Md.Keb',
      email: 'dewi.lestari@ovulla.id',
      noStr: 'STR-3328-2026-02',
      lokasiPraktik: 'Slawi',
      status: 'Menunggu',
    ),
    BidanRecord(
      id: 'bdn-003',
      nama: 'Bidan Nadia Putri, S.Tr.Keb',
      email: 'nadia.putri@ovulla.id',
      noStr: 'STR-3328-2026-03',
      lokasiPraktik: 'Brebes',
      status: 'Terverifikasi',
    ),
  ];

  static const List<AlatKBRecord> alatKb = [
    AlatKBRecord(
      id: 'kb-001',
      kode: 'pil_kb',
      nama: 'Pil KB Kombinasi',
      kategori: 'Hormonal',
      efektivitas: '91% - 99%',
      deskripsi:
          'Pil kontrasepsi hormonal yang perlu dikonsumsi rutin setiap hari di jam yang sama.',
      intervalHari: 1,
    ),
    AlatKBRecord(
      id: 'kb-002',
      kode: 'iud_nonhormonal',
      nama: 'IUD (Spiral)',
      kategori: 'Non-Hormonal',
      efektivitas: '99%',
      deskripsi:
          'Alat kontrasepsi yang dipasang di dalam rahim oleh tenaga kesehatan terlatih.',
      intervalHari: 1825,
    ),
    AlatKBRecord(
      id: 'kb-003',
      kode: 'kondom',
      nama: 'Kondom',
      kategori: 'Barier',
      efektivitas: '85% - 98%',
      deskripsi:
          'Metode kontrasepsi penghalang yang juga membantu mengurangi risiko infeksi menular seksual.',
      intervalHari: 1,
    ),
    AlatKBRecord(
      id: 'kb-004',
      kode: 'suntik_kb',
      nama: 'Suntik KB 3 Bulan',
      kategori: 'Hormonal',
      efektivitas: '94% - 99%',
      deskripsi: 'Kontrasepsi suntik berkala sesuai jadwal 12 minggu (84 hari).',
      intervalHari: 84,
    ),
    AlatKBRecord(
      id: 'kb-005',
      kode: 'implan',
      nama: 'Implan',
      kategori: 'Hormonal',
      efektivitas: '99%',
      deskripsi:
          'Susuk kontrasepsi jangka panjang yang dipasang di bawah kulit lengan.',
      intervalHari: 1095,
    ),
    AlatKBRecord(
      id: 'kb-006',
      kode: 'metode_operasi',
      nama: 'Metode Operasi',
      kategori: 'Permanen',
      efektivitas: '99%',
      deskripsi:
          'Kontrasepsi permanen melalui prosedur medis sesuai konsultasi dokter.',
      intervalHari: 0,
    ),
  ];

  static const List<KonsultasiRecord> konsultasi = [
    KonsultasiRecord(
      id: 'kns-001',
      userId: 'usr-001',
      pasienNama: 'Aulia Putri',
      bidanId: 'bdn-001',
      namaBidan: 'Bidan Siti Rahma, S.Tr.Keb',
      tanggalIso: '2026-12-18',
      tanggalLabel: '18 Des 2026',
      waktu: '09.00',
      topik: 'Konsultasi Siklus & Program Hamil',
      status: 'Selesai',
      catatan:
          'Diskusi mengenai persiapan kehamilan, pemantauan masa subur, serta pentingnya menjaga asupan nutrisi.',
    ),
    KonsultasiRecord(
      id: 'kns-002',
      userId: 'usr-002',
      pasienNama: 'Rina Marlina',
      bidanId: 'bdn-001',
      namaBidan: 'Bidan Siti Rahma, S.Tr.Keb',
      tanggalIso: '2026-12-17',
      tanggalLabel: '17 Des 2026',
      waktu: '10.30',
      topik: 'Konsultasi Siklus Menstruasi',
      status: 'Selesai',
      catatan:
          'Pasien mengalami siklus menstruasi yang tidak teratur. Disarankan mencatat tanggal menstruasi secara rutin dan menjaga pola hidup sehat.',
    ),
    KonsultasiRecord(
      id: 'kns-003',
      userId: 'usr-003',
      pasienNama: 'Salsa Bila',
      bidanId: 'bdn-003',
      namaBidan: 'Bidan Nadia Putri, S.Tr.Keb',
      tanggalIso: '2026-12-16',
      tanggalLabel: '16 Des 2026',
      waktu: '13.00',
      topik: 'Konsultasi Kontrasepsi',
      status: 'Menunggu',
      catatan:
          'Pasien mendapatkan edukasi mengenai beberapa pilihan metode kontrasepsi. Pemilihan metode perlu disesuaikan dengan kondisi kesehatan.',
    ),
    KonsultasiRecord(
      id: 'kns-004',
      userId: 'usr-004',
      pasienNama: 'Nadia Amelia',
      bidanId: 'bdn-001',
      namaBidan: 'Bidan Siti Rahma, S.Tr.Keb',
      tanggalIso: '2026-12-15',
      tanggalLabel: '15 Des 2026',
      waktu: '14.00',
      topik: 'Penanganan Gejala PCOS & Pola Makan',
      status: 'Dibatalkan',
      catatan: 'Konsultasi dibatalkan oleh pasien.',
    ),
    KonsultasiRecord(
      id: 'kns-005',
      userId: 'usr-005',
      pasienNama: 'Rani Oktavia',
      bidanId: 'bdn-003',
      namaBidan: 'Bidan Nadia Putri, S.Tr.Keb',
      tanggalIso: '2026-12-10',
      tanggalLabel: '10 Des 2026',
      waktu: '09.30',
      topik: 'Pemantauan Siklus Menstruasi',
      status: 'Selesai',
      catatan:
          'Pasien diberikan edukasi mengenai fase siklus menstruasi dan cara melakukan pemantauan secara mandiri.',
    ),
  ];

  static const List<EdukasiBidanRecord> catatanBidan = [
    EdukasiBidanRecord(
      id: 'edu-001',
      userId: 'usr-001',
      pasienNama: 'Aulia Putri',
      bidanId: 'bdn-001',
      namaBidan: 'Bidan Siti Rahma, S.Tr.Keb',
      judul: 'Tindak Lanjut Skrining PCOS & Puncak LH',
      kategori: 'Screening PCOS',
      tindakLanjut: 'Rujuk Sp.OG / USG',
      refScreeningId: 'scr-pcos-001',
      status: 'Perlu Follow-up',
      dibacaUser: false,
      isi:
          'Dari data skrining PCOS (skor 8/11) ada riwayat kista ovarium dan BMI 26.2. Sambil memantau puncak LH bulan ini, jadwalkan kontrol USG panggul bersama dokter Sp.OG dan perbaiki asupan asam folat serta pola tidur 7-8 jam.',
      tanggalIso: '2026-12-26',
      tanggalLabel: '26 Des 2026',
    ),
    EdukasiBidanRecord(
      id: 'edu-002',
      userId: 'usr-002',
      pasienNama: 'Rina Marlina',
      bidanId: 'bdn-001',
      namaBidan: 'Bidan Siti Rahma, S.Tr.Keb',
      judul: 'Catatan Pola Siklus 34 Hari',
      kategori: 'Siklus Menstruasi',
      tindakLanjut: 'Pantau Siklus',
      status: 'Aktif',
      dibacaUser: true,
      isi:
          'Siklus kamu cenderung panjang (34 hari) dengan kram perut bawah. Tetap catat tanggal hari pertama haid tiap bulan, lakukan kompres hangat hari ke-1 sampai ke-2, dan evaluasi lagi setelah 3 siklus berturut-turut.',
      tanggalIso: '2026-12-17',
      tanggalLabel: '17 Des 2026',
    ),
    EdukasiBidanRecord(
      id: 'edu-003',
      userId: 'usr-003',
      pasienNama: 'Salsa Bila',
      bidanId: 'bdn-001',
      namaBidan: 'Bidan Siti Rahma, S.Tr.Keb',
      judul: 'Kepatuhan Jadwal Pil KB Harian',
      kategori: 'Kontrasepsi (KB)',
      tindakLanjut: 'Lanjutkan KB',
      status: 'Aktif',
      dibacaUser: false,
      isi:
          'Konsumsi Pil KB Kombinasi kamu sudah teratur pukul 20.00 WIB. Pertahankan pengingat aktif setiap hari dan segera hubungi bidan bila muncul mual berat atau terlewat > 12 jam.',
      tanggalIso: '2026-12-22',
      tanggalLabel: '22 Des 2026',
    ),
  ];

  static const List<HasilScreeningRecord> hasilScreeningPcos = [
    HasilScreeningRecord(
      id: 'scr-pcos-001',
      userId: 'usr-001',
      jenis: 'pcos',
      modelFile: 'model_ovulla_svm_linear.onnx',
      inputs: {
        'kista_ovarium': 2,
        'mood_swing_haid': 1,
        'stres_mental': 1,
        'insomnia': 0,
        'bmi': 26.2,
      },
      label: 'Berpotensi PCOS',
      tingkatRisiko: 'tinggi',
      skor: 8,
      skorMaks: 11,
      ringkasan: 'Skor gejala sedang, disarankan pantau siklus & konsultasi.',
      tanggalIso: '2026-12-21',
      tanggalLabel: '21 Des 2026',
    ),
    HasilScreeningRecord(
      id: 'scr-pcos-002',
      userId: 'usr-001',
      jenis: 'pcos',
      modelFile: 'model_ovulla_svm_linear.onnx',
      inputs: {
        'kista_ovarium': 0,
        'mood_swing_haid': 2,
        'stres_mental': 0,
        'insomnia': 1,
        'bmi': 23.0,
      },
      label: 'Terindikasi Ringan',
      tingkatRisiko: 'sedang',
      skor: 3,
      skorMaks: 11,
      ringkasan: 'Perlu evaluasi lanjutan BMI dan pola tidur.',
      tanggalIso: '2026-12-20',
      tanggalLabel: '20 Des 2026',
    ),
  ];

  static const List<HasilScreeningRecord> hasilScreeningKesuburan = [
    HasilScreeningRecord(
      id: 'scr-fert-001',
      userId: 'usr-001',
      jenis: 'kesuburan',
      modelFile: 'model_fertility_rf.onnx',
      inputs: {
        'usia_pria': 28,
        'bmi_pria': 22.8,
        'tingkat_stres': 3,
        'kualitas_tidur': 7.5,
        'pria_merokok': 0,
        'pria_alkohol': 0,
        'pria_olahraga': 2,
      },
      label: 'Optimal',
      tingkatRisiko: 'rendah',
      skor: 0,
      skorMaks: 11,
      ringkasan: 'Indikator kesuburan dalam rentang baik.',
      tanggalIso: '2026-12-21',
      tanggalLabel: '21 Des 2026',
    ),
    HasilScreeningRecord(
      id: 'scr-fert-002',
      userId: 'usr-001',
      jenis: 'kesuburan',
      modelFile: 'model_fertility_rf.onnx',
      inputs: {
        'usia_pria': 32,
        'bmi_pria': 26.5,
        'tingkat_stres': 7,
        'kualitas_tidur': 5.5,
        'pria_merokok': 1,
        'pria_alkohol': 1,
        'pria_olahraga': 0,
      },
      label: 'Perlu Pemantauan',
      tingkatRisiko: 'tinggi',
      skor: 7,
      skorMaks: 11,
      ringkasan: 'Catat kembali setelah penyesuaian gaya hidup.',
      tanggalIso: '2026-12-20',
      tanggalLabel: '20 Des 2026',
    ),
  ];

  static List<CeritaPost> createCeritaPosts() => [
    CeritaPost(
      id: 'crt-001',
      userId: 'usr-001',
      author: 'Anonim',
      penulisAsli: 'Aulia Putri',
      judul: 'Pengalaman 6 bulan promil dengan pola hidup sehat',
      kategori: 'Promil',
      tanggal: '2026-12-15',
      timeAgo: '2 jam',
      content:
          'Bulan ke-6 promil. Mulai perbaiki jam tidur, makan seimbang, dan catat masa subur bareng pasangan. Saling baca cerita di sini bikin berasa nggak sendirian.',
      likes: 128,
      saves: 19,
      comments: const [
        CeritaComment(
          id: 'cmt-001',
          userId: 'usr-002',
          author: 'Rina Marlina',
          timeAgo: '1 jam',
          text: 'Semangat ya kak, pelan-pelan pasti membaik.',
          isAnonymous: false,
        ),
      ],
    ),
    CeritaPost(
      id: 'crt-002',
      userId: 'usr-002',
      author: 'Rina Marlina',
      penulisAsli: 'Rina Marlina',
      judul: 'Tips mengatasi nyeri haid di hari pertama',
      kategori: 'Menstruasi',
      tanggal: '2026-12-16',
      timeAgo: '5 jam',
      content:
          'Akhirnya rutin kompres hangat dan minum air hangat setiap hari pertama haid. Nyeri perut bawah terasa jauh lebih ringan.',
      isAnonymous: false,
      likes: 96,
      saves: 14,
      comments: const [
        CeritaComment(
          id: 'cmt-002',
          userId: 'usr-004',
          author: 'Anonim',
          timeAgo: '3 jam',
          text: 'Terima kasih tipsnya, sangat membantu.',
        ),
      ],
    ),
    CeritaPost(
      id: 'crt-003',
      userId: 'usr-004',
      author: 'Anonim',
      penulisAsli: 'Nadia Amelia',
      judul: 'Pertama kali coba skrining PCOS di Ovulla',
      kategori: 'PCOS',
      tanggal: '2026-12-17',
      timeAgo: 'kemarin',
      content:
          'Akhirnya periksa ke dokter setelah siklus haid sering telat. Skrining awal di Ovulla bikin aku lebih siap menjelaskan keluhan saat konsultasi.',
      likes: 74,
      saves: 11,
      comments: const [],
    ),
  ];
}
