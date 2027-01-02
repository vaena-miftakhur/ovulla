import 'package:ovulla/features/promil/sperma_screening/models/sperma_question.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';

class SpermaScreeningData {
  static const String medicalDisclaimer =
      'Pengingat penting: Hasil skrining ini bersifat edukasi awal berdasarkan data gaya hidup dan bukan pengganti pemeriksaan medis maupun analisis sperma di laboratorium.';

  static const List<SpermaQuestion> questions = [
    SpermaQuestion(
      id: 'usia_pria',
      category: 'Profil Dasar',
      question: 'Masukkan Usia (tahun)',
      inputType: ScreeningInputType.integer,
      placeholder: 'Contoh: 34',
      unitLabel: 'tahun',
      helperText: 'Isi usia dalam tahun (misal: 25–45).',
      minValue: 15,
      maxValue: 80,
    ),
    SpermaQuestion(
      id: 'bmi_pria',
      category: 'Indeks Massa Tubuh',
      question: 'Masukkan BMI (contoh: 23.5)',
      inputType: ScreeningInputType.decimal,
      placeholder: 'Contoh: 23.5',
      unitLabel: 'BMI',
      helperText: 'Bisa menggunakan angka desimal, misalnya 23.5 atau 34.',
      minValue: 10,
      maxValue: 65,
    ),
    SpermaQuestion(
      id: 'tingkat_stres',
      category: 'Kesehatan Mental',
      question: 'Masukkan Tingkat Stres (1-10)',
      inputType: ScreeningInputType.decimal,
      placeholder: 'Contoh: 3',
      unitLabel: 'skala 1–10',
      helperText: 'Semakin besar angkanya, semakin tinggi tingkat stres yang dirasakan.',
      minValue: 1,
      maxValue: 10,
    ),
    SpermaQuestion(
      id: 'kualitas_tidur',
      category: 'Pola Tidur',
      question: 'Masukkan Jam Tidur / Kualitas',
      inputType: ScreeningInputType.decimal,
      placeholder: 'Contoh: 7',
      unitLabel: 'jam',
      helperText: 'Masukkan rata-rata jam tidur per hari (anjuran umum 7–8 jam).',
      minValue: 0,
      maxValue: 18,
    ),
    SpermaQuestion(
      id: 'pria_merokok',
      category: 'Gaya Hidup',
      question: 'Apakah Merokok? (0=Tidak, 1=Ya)',
      inputType: ScreeningInputType.integer,
      placeholder: '0 atau 1',
      unitLabel: '0 = Tidak · 1 = Ya',
      helperText: 'Ketik 0 jika tidak merokok atau 1 jika merokok.',
      minValue: 0,
      maxValue: 1,
    ),
    SpermaQuestion(
      id: 'pria_alkohol',
      category: 'Gaya Hidup',
      question: 'Tingkat Alkohol (contoh: 0,1,2,3)',
      inputType: ScreeningInputType.integer,
      placeholder: 'Contoh: 0',
      unitLabel: 'level 0–3',
      helperText: 'Masukkan tingkat konsumsi alkohol (misalnya 0, 1, 2, atau 3).',
      minValue: 0,
      maxValue: 10,
    ),
    SpermaQuestion(
      id: 'pria_olahraga',
      category: 'Aktivitas Fisik',
      question: 'Tingkat Olahraga (contoh: 0,1,2,3)',
      inputType: ScreeningInputType.integer,
      placeholder: 'Contoh: 2',
      unitLabel: 'level 0–3',
      helperText: 'Masukkan tingkat frekuensi olahraga (misalnya 0, 1, 2, atau 3).',
      minValue: 0,
      maxValue: 10,
    ),
    SpermaQuestion(
      id: 'pria_trauma',
      category: 'Riwayat Trauma',
      question: 'Apakah Anda memiliki trauma masa kecil?',
      inputType: ScreeningInputType.integer,
      placeholder: '0 atau 1',
      // Penjelasannya sudah ditampilkan oleh TraumaStepWidget
      unitLabel: null,
      helperText: null,
      minValue: 0,
      maxValue: 1,
    ),
  ];

  static SpermaScreeningResult evaluateFromValues(Map<String, double> values) {
    final double usia = values['usia_pria'] ?? 30;
    final double bmi = values['bmi_pria'] ?? 22.0;
    final double stres = values['tingkat_stres'] ?? 3.0;
    final double tidur = values['kualitas_tidur'] ?? 7.0;
    final int merokok = (values['pria_merokok'] ?? 0).round();
    final double alkohol = values['pria_alkohol'] ?? 0;
    final double olahraga = values['pria_olahraga'] ?? 1;

    int riskPoints = 0;
    if (merokok == 1) riskPoints += 2;
    if (alkohol >= 2) riskPoints += 2;
    if (tidur < 6.0) riskPoints += 2;
    if (stres >= 6.0) riskPoints += 2;
    if (bmi < 18.5 || bmi >= 30.0) riskPoints += 1;
    if (olahraga == 0) riskPoints += 1;
    if (usia >= 40) riskPoints += 1;

    final recommendations = <String>[];
    if (merokok == 1) {
      recommendations.add(
        'Kurangi atau hentikan kebiasaan merokok (dapat merusak DNA sperma).',
      );
    }
    if (alkohol >= 2) {
      recommendations.add(
        'Batasi konsumsi alkohol (dapat menurunkan motilitas sperma).',
      );
    }
    if (tidur < 6.0) {
      recommendations.add(
        'Perbaiki durasi dan kualitas tidur (minimal 7–8 jam per hari).',
      );
    }
    if (stres >= 6.0) {
      recommendations.add(
        'Kelola stres dengan relaksasi dan istirahat seimbang.',
      );
    }
    if (olahraga == 0 || bmi < 18.5 || bmi >= 30.0) {
      recommendations.add(
        'Jaga berat badan ideal dan olahraga teratur untuk mendukung kualitas sperma.',
      );
    }

    if (recommendations.isEmpty) {
      recommendations.addAll(const [
        'Pola hidup mendukung kualitas sperma yang baik.',
        'Pertahankan olahraga teratur, waktu tidur cukup, dan hindari stres tinggi.',
      ]);
    } else {
      recommendations.add(
        'Disarankan melakukan analisis semen laboratorium untuk konfirmasi lanjutan.',
      );
    }

    if (riskPoints >= 3) {
      return SpermaScreeningResult(
        riskLevel: SpermaRiskLevel.tinggi,
        totalScore: riskPoints,
        maxScore: 11,
        headline: 'Beresiko (Potensi Gangguan Sperma)',
        summary:
            'Terdapat faktor risiko gaya hidup yang berpotensi menurunkan kualitas sperma berdasarkan data yang diinputkan.',
        nextSteps: recommendations,
        disclaimer: medicalDisclaimer,
      );
    }

    if (riskPoints >= 1) {
      return SpermaScreeningResult(
        riskLevel: SpermaRiskLevel.sedang,
        totalScore: riskPoints,
        maxScore: 11,
        headline: 'Perlu Penyesuaian Gaya Hidup',
        summary:
            'Sebagian kebiasaan sudah cukup baik, namun ada faktor gaya hidup yang sebaiknya diperbaiki untuk mengoptimalkan kesuburan.',
        nextSteps: recommendations,
        disclaimer: medicalDisclaimer,
      );
    }

    return SpermaScreeningResult(
      riskLevel: SpermaRiskLevel.rendah,
      totalScore: riskPoints,
      maxScore: 11,
      headline: 'Normal (Potensi Subur)',
      summary:
          'Pola hidup mendukung kualitas sperma yang baik berdasarkan input usia, BMI, stres, tidur, dan kebiasaan harian.',
      nextSteps: recommendations,
      disclaimer: medicalDisclaimer,
    );
  }
}