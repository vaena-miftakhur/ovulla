import 'package:ovulla/features/promil/pcos_screening/models/pcos_question.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_screening_result.dart';

class PcosScreeningData {
  static const String medicalDisclaimer =
      'Pengingat penting: Skrining ini bersifat edukasi awal berbasis data yang diinputkan dan bukan pengganti diagnosis dokter maupun pemeriksaan medis/USG.';

  static const List<PcosQuestion> questions = [
    PcosQuestion(
      id: 'bmi',
      category: 'Indeks Massa Tubuh',
      question: 'Berapa nilai BMI (Indeks Massa Tubuh) kamu saat ini?',
      options: [
        PcosOption(
          label: 'Kurus (< 18,5)',
          helperText: 'Contoh nilai BMI sekitar 17.5',
          score: 18,
        ),
        PcosOption(
          label: 'Normal / Ideal (18,5 – 24,9)',
          helperText: 'Contoh nilai BMI sekitar 22.4',
          score: 22,
        ),
        PcosOption(
          label: 'Gemuk / Overweight (25,0 – 29,9)',
          helperText: 'Contoh nilai BMI sekitar 27.0',
          score: 27,
        ),
        PcosOption(
          label: 'Obesitas (≥ 30,0)',
          helperText: 'Contoh nilai BMI sekitar 32.0',
          score: 32,
        ),
      ],
    ),
    PcosQuestion(
      id: 'kista_ovarium',
      category: 'Riwayat Reproduksi',
      question: 'Apakah kamu memiliki riwayat kista ovarium?',
      options: [
        PcosOption(
          label: 'Tidak Tahu (0)',
          helperText: 'Belum pernah melakukan pemeriksaan atau USG',
          score: 0,
        ),
        PcosOption(
          label: 'Tidak (1)',
          helperText: 'Tidak terdeteksi kista ovarium',
          score: 1,
        ),
        PcosOption(
          label: 'Ya (2)',
          helperText: 'Memiliki riwayat atau terdeteksi kista ovarium',
          score: 2,
        ),
      ],
    ),
    PcosQuestion(
      id: 'mood_swing_haid',
      category: 'Siklus & Emosi',
      question: 'Bagaimana perubahan suasana hati (mood swing) saat haid?',
      options: [
        PcosOption(
          label: 'Extreme (0)',
          helperText: 'Perubahan emosi sangat drastis dan sulit dikendalikan',
          score: 0,
        ),
        PcosOption(
          label: 'High (1)',
          helperText: 'Perubahan suasana hati cukup kuat',
          score: 1,
        ),
        PcosOption(
          label: 'Medium (2)',
          helperText: 'Perubahan suasana hati sedang',
          score: 2,
        ),
        PcosOption(
          label: 'Normal (3)',
          helperText: 'Relatif stabil saat haid',
          score: 3,
        ),
      ],
    ),
    PcosQuestion(
      id: 'stres_mental',
      category: 'Kesehatan Mental',
      question: 'Apakah kamu mengalami stres mental?',
      options: [
        PcosOption(
          label: 'Tidak (0)',
          helperText: 'Tidak mengalami tekanan mental yang berarti',
          score: 0,
        ),
        PcosOption(
          label: 'Ya (1)',
          helperText: 'Mengalami stres atau tekanan mental',
          score: 1,
        ),
      ],
    ),
    PcosQuestion(
      id: 'insomnia',
      category: 'Pola Tidur',
      question: 'Apakah kamu mengalami insomnia atau sulit tidur?',
      options: [
        PcosOption(
          label: 'Tidak (0)',
          helperText: 'Dapat tidur dengan cukup teratur',
          score: 0,
        ),
        PcosOption(
          label: 'Ya (1)',
          helperText: 'Sering kesulitan memulai atau mempertahankan tidur',
          score: 1,
        ),
      ],
    ),
  ];

  static int get maxScore => questions.fold<int>(
    0,
    (sum, q) =>
        sum + q.options.map((o) => o.score).reduce((a, b) => a > b ? a : b),
  );

  static PcosScreeningResult evaluate(Map<String, int> selectedScores) {
    final int bmi = selectedScores['bmi'] ?? 22;
    final int kistaOvarium = selectedScores['kista_ovarium'] ?? 0;
    final int moodSwingHaid = selectedScores['mood_swing_haid'] ?? 3;
    final int stresMental = selectedScores['stres_mental'] ?? 0;
    final int insomnia = selectedScores['insomnia'] ?? 0;

    int riskPoints = 0;
    if (kistaOvarium == 2) {
      riskPoints += 3;
    } else if (kistaOvarium == 0) {
      riskPoints += 1;
    }
    if (bmi >= 25 || bmi < 18.5) riskPoints += 2;
    if (moodSwingHaid == 0) {
      riskPoints += 2;
    } else if (moodSwingHaid == 1) {
      riskPoints += 1;
    }
    if (stresMental == 1) riskPoints += 2;
    if (insomnia == 1) riskPoints += 2;

    final nextSteps = <String>[];
    if (kistaOvarium == 2) {
      nextSteps.add(
        'Jadwalkan konsultasi dokter spesialis kandungan (Sp.OG) serta evaluasi USG lanjutan untuk memantau kista ovarium.',
      );
    } else if (kistaOvarium == 0) {
      nextSteps.add(
        'Pertimbangkan pemeriksaan USG panggul bila siklus haid tidak teratur untuk memastikan kondisi ovarium.',
      );
    }
    if (bmi >= 25 || bmi < 18.5) {
      nextSteps.add(
        'Arahkan BMI ke rentang ideal (18,5–24,9) melalui pola makan seimbang dan aktivitas fisik teratur.',
      );
    }
    if (moodSwingHaid <= 1) {
      nextSteps.add(
        'Catat pola gejala pramenstruasi dan haid untuk membantu evaluasi hormonal bersama tenaga medis.',
      );
    }
    if (stresMental == 1) {
      nextSteps.add(
        'Terapkan manajemen stres harian seperti teknik pernapasan, jeda kerja, atau konseling bila diperlukan.',
      );
    }
    if (insomnia == 1) {
      nextSteps.add(
        'Perbaiki sleep hygiene (jam tidur konsisten, kurangi layar sebelum tidur) dan konsultasikan bila keluhan menetap.',
      );
    }
    nextSteps.add(
      'Gunakan hasil ini sebagai bahan diskusi awal; diagnosis PCOS tetap memerlukan evaluasi klinis dan laboratorium.',
    );

    if (riskPoints >= 5) {
      return PcosScreeningResult(
        riskLevel: PcosRiskLevel.tinggi,
        totalScore: riskPoints,
        maxScore: 11,
        headline: 'Beresiko (Perlu Evaluasi Lanjutan)',
        summary: 'Terdapat beberapa indikator pada BMI, riwayat ovarium, emosi haid, stres, atau tidur yang berkaitan dengan risiko PCOS.',
        nextSteps: nextSteps,
        disclaimer: medicalDisclaimer,
      );
    }

    if (riskPoints >= 2) {
      return PcosScreeningResult(
        riskLevel: PcosRiskLevel.sedang,
        totalScore: riskPoints,
        maxScore: 11,
        headline: 'Perlu Perhatian',
        summary: 'Ada beberapa faktor pendukung yang sebaiknya dipantau dan diperbaiki bersama anjuran tenaga kesehatan.',
        nextSteps: nextSteps,
        disclaimer: medicalDisclaimer,
      );
    }

    return PcosScreeningResult(
      riskLevel: PcosRiskLevel.rendah,
      totalScore: riskPoints,
      maxScore: 11,
      headline: 'Risiko Rendah',
      summary: 'Data yang dimasukkan cenderung menunjukkan profil risiko PCOS yang lebih rendah saat ini.',
      nextSteps: [
        'Pertahankan berat badan ideal, kualitas tidur, dan pengelolaan stres.',
        'Tetap pantau keteraturan siklus haid dan periksakan diri bila muncul gejala baru.',
      ],
      disclaimer: medicalDisclaimer,
    );
  }
}
