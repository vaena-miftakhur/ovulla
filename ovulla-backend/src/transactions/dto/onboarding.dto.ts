import { IsDateString, IsInt, IsNumberString, IsString, Matches } from 'class-validator';

export class OnboardingDto {
  @IsInt()
  mode_id: number;

  @IsDateString()
  tanggal_lahir: string;

  // contoh: "2026-12-05,2026-12-30"
  @Matches(/^\d{4}-\d{2}-\d{2}(,\d{4}-\d{2}-\d{2})*$/)
  daftar_tanggal_haid: string;

  @IsNumberString()
  durasi_haid: string;

  @IsString()
  tingkat_nyeri_haid: string;

  @IsNumberString()
  tinggi_badan_cm: string;

  @IsString()
  @IsNumberString()
  berat_badan_kg: string;
}