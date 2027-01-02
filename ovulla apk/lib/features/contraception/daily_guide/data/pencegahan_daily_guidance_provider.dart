import 'package:ovulla/features/contraception/daily_guide/model/pencegahan_daily_guidance.dart';

class PencegahanDailyGuidanceProvider {
  static PencegahanDailyGuidance forCycleDay({
    required int cycleDay,
    required int cycleLength,
    required int periodLength,
    required int ovulationDay,
  }) {
    final int fertileStart = (ovulationDay - 5).clamp(1, cycleLength);
    final int fertileEnd = (ovulationDay + 1).clamp(fertileStart, cycleLength);
    final int daysLeft = (cycleLength - cycleDay).clamp(0, cycleLength);

    // Masa subur dicek paling dulu, karena pada siklus pendek
    // bisa bertabrakan dengan hari haid.
    if (cycleDay >= fertileStart && cycleDay <= fertileEnd) {
      return const PencegahanDailyGuidance(
        summary: 'Sperma bisa bertahan hingga 5 hari, jadi peluang hamil hari ini paling tinggi. Sebaiknya pakai kontrasepsi dengan benar, misalnya kondom.',
      );
    }

    if (cycleDay <= periodLength) {
      return const PencegahanDailyGuidance(
        summary: 'Peluang hamil saat haid kecil, tapi tidak nol. Ovulasi bisa datang lebih awal dari perkiraan, apalagi jika siklusmu tidak teratur. Sebaiknya kontrasepsi tetap dipakai.',
      );
    }

    if (cycleDay < fertileStart) {
      return PencegahanDailyGuidance(
        summary:
            'Peluang hamil hari ini masih rendah. Masa subur mulai hari ke-$fertileStart, ${fertileStart - cycleDay} hari lagi.',
      );
    }

    if (cycleDay <= cycleLength - 3) {
      return const PencegahanDailyGuidance(
        summary: 'Masa subur sudah lewat, peluang hamil menurun tapi belum nol. Kontrasepsi tetap membantu.',
      );
    }

    return PencegahanDailyGuidance(
      summary: daysLeft == 0
          ? 'Haid diperkirakan datang hari ini. Jika telat beberapa hari, coba tes kehamilan.'
          : '$daysLeft hari lagi menuju haid. Peluang hamil rendah selama kontrasepsi dipakai konsisten.',
    );
  }
}
