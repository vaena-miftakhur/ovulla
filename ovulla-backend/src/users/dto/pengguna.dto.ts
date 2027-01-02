import { IsBoolean, IsDateString, IsEmail, IsIn, IsInt, IsNotEmpty, IsOptional, IsString, IsUUID, Max, MaxLength, Min, MinLength } from 'class-validator';

export class PenggunaDto {
  @IsString() @IsNotEmpty() @MaxLength(100)
  nama: string;

  @IsEmail()
  email: string;

  @IsOptional() @IsString() @MinLength(8)
  password?: string; // wajib hanya saat tambah

  @IsOptional() @IsString() @MaxLength(20)
  noTelepon?: string;

  @IsOptional() @IsDateString()
  tanggal_lahir?: string;

  @IsOptional() @IsDateString()
  tanggal_haid_terakhir?: string;

  @IsIn(['menstruasi', 'promil', 'kontrasepsi'])
  modeAktif: string;

  @IsInt() @Min(16) @Max(45)
  panjangSiklus: number;

  @IsInt() @Min(1) @Max(14)
  durasiHaid: number;

  @IsIn(['Teratur', 'Tidak Teratur'])
  polaSiklus: string;

  @IsBoolean()
  isActive: boolean;

  @IsOptional() @IsUUID()
  bidanId?: string | null;
}