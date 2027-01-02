import type { KbPlanData, UserRecord } from '../types/ovulla';

const MONTHS_SHORT = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
];

export function formatIsoToLabel(iso: string): string {
  const parsed = parseIsoDate(iso);
  if (!parsed) return iso;
  return `${parsed.getDate()} ${MONTHS_SHORT[parsed.getMonth()]} ${parsed.getFullYear()}`;
}

export function parseIsoDate(iso?: string | null): Date | null {
  if (!iso) return null;
  const parts = iso.split('-').map(Number);
  if (parts.length !== 3 || parts.some((n) => Number.isNaN(n))) return null;
  return new Date(parts[0], parts[1] - 1, parts[2]);
}

function dateOnly(d: Date): Date {
  return new Date(d.getFullYear(), d.getMonth(), d.getDate());
}

export function addDays(d: Date, days: number): Date {
  const next = new Date(d.getFullYear(), d.getMonth(), d.getDate());
  next.setDate(next.getDate() + days);
  return next;
}

export function diffDays(a: Date, b: Date): number {
  const ms = dateOnly(a).getTime() - dateOnly(b).getTime();
  return Math.round(ms / 86400000);
}

export function toIsoDate(d: Date): string {
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function formatIntervalLabel(days: number): string {
  if (days <= 0) return 'Permanen / sesuai dokter';
  if (days === 1) return 'Setiap hari (1 hari)';
  if (days === 84) return '12 minggu (84 hari)';
  if (days === 28 || days === 30) return `1 bulan (${days} hari)`;
  if (days === 1095) return '3 tahun (1.095 hari)';
  if (days === 1825) return '5 tahun (1.825 hari)';
  return `Setiap ${days} hari`;
}

/** Ringkasan fase siklus pasien saat ini (sinkron dengan logika APK). */
export function computeCycleSummary(user: UserRecord, refDate: Date = new Date()) {
  const today = dateOnly(refDate);
  const start = parseIsoDate(user.tanggal_haid_terakhir) ?? today;
  const cycleLen = Math.max(16, user.panjang_siklus || 28);
  const periodLen = Math.max(1, Math.min(user.durasi_haid || 5, cycleLen - 4));

  const elapsed = diffDays(today, start);
  const cycleDay = (((elapsed % cycleLen) + cycleLen) % cycleLen) + 1;
  const ovulationDay = Math.max(10, Math.min(cycleLen - 2, 14));
  const fertileStartDay = Math.max(1, ovulationDay - 5);
  const fertileEndDay = Math.min(cycleLen, ovulationDay + 1);

  let fase = 'Luteal';
  if (cycleDay <= periodLen) {
    fase = 'Menstruasi';
  } else if (cycleDay < fertileStartDay) {
    fase = 'Folikular';
  } else if (cycleDay <= fertileEndDay) {
    fase = 'Masa Subur / Ovulasi';
  }

  const daysUntilNextPeriod = cycleLen - (cycleDay - 1);
  const nextPeriodDate = addDays(today, daysUntilNextPeriod);

  return {
    cycleDay,
    cycleLen,
    periodLen,
    fase,
    ovulationDay,
    fertileRangeLabel: `Hari ${fertileStartDay}–${fertileEndDay}`,
    nextPeriodLabel: formatIsoToLabel(toIsoDate(nextPeriodDate)),
    daysUntilNextPeriod,
  };
}

/** Menghitung jadwal KB berikutnya — identik dengan `ProtectionPlan.nextScheduleDate()` di APK. */
export function computeNextKbSchedule(
  plan: Pick<KbPlanData, 'tanggal_mulai' | 'interval_hari' | 'terakhir_selesai'>,
  refDate: Date = new Date()
) {
  const today = dateOnly(refDate);
  const anchor = parseIsoDate(plan.tanggal_mulai) ?? today;
  const interval = plan.interval_hari;

  if (interval <= 0) {
    return {
      nextDateIso: '',
      nextDateLabel: 'Kontrol sesuai anjuran dokter',
      daysRemaining: null as number | null,
      statusText: 'Permanen',
    };
  }

  if (interval === 1) {
    const doneToday = plan.terakhir_selesai === toIsoDate(today);
    const nextDate = doneToday ? addDays(today, 1) : today;
    return {
      nextDateIso: toIsoDate(nextDate),
      nextDateLabel: doneToday ? 'Besok' : 'Hari ini',
      daysRemaining: doneToday ? 1 : 0,
      statusText: doneToday ? 'Sudah selesai hari ini' : 'Jadwal harian aktif',
    };
  }

  if (today < anchor) {
    const remain = diffDays(anchor, today);
    return {
      nextDateIso: toIsoDate(anchor),
      nextDateLabel: formatIsoToLabel(toIsoDate(anchor)),
      daysRemaining: remain,
      statusText: `${remain} hari lagi`,
    };
  }

  const passed = diffDays(today, anchor);
  const cyclesPassed = Math.floor(passed / interval) + 1;
  const nextDate = addDays(anchor, cyclesPassed * interval);
  const remain = diffDays(nextDate, today);

  return {
    nextDateIso: toIsoDate(nextDate),
    nextDateLabel: formatIsoToLabel(toIsoDate(nextDate)),
    daysRemaining: remain,
    statusText: remain === 0 ? 'Hari ini jadwal kontrol' : `${remain} hari lagi`,
  };
}

export function formatFeatureLabel(key: string): string {
  const map: Record<string, string> = {
    kista_ovarium: 'Kista Ovarium',
    mood_swing_haid: 'Mood Swing',
    stres_mental: 'Stres Mental',
    insomnia: 'Insomnia',
    bmi: 'BMI',
    usia_pria: 'Usia Pasangan',
    bmi_pria: 'BMI Pasangan',
    tingkat_stres: 'Tingkat Stres',
    kualitas_tidur: 'Jam Tidur',
    pria_merokok: 'Merokok',
    pria_alkohol: 'Alkohol',
    pria_olahraga: 'Olahraga',
  };
  return map[key] ?? key.replace(/_/g, ' ');
}

export function formatFeatureValue(key: string, value: number): string {
  if (key === 'kista_ovarium') {
    return value === 2 ? 'Ya' : value === 1 ? 'Tidak' : 'Tidak Tahu';
  }
  if (key === 'mood_swing_haid') {
    return ['Extreme', 'High', 'Medium', 'Normal'][value] ?? String(value);
  }
  if (key === 'stres_mental' || key === 'insomnia' || key === 'pria_merokok') {
    return value === 1 ? 'Ya' : 'Tidak';
  }
  if (key === 'usia_pria') return `${value} thn`;
  if (key === 'kualitas_tidur') return `${value} jam`;
  return String(value);
}
