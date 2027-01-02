import {
  IsIn,
  IsISO8601,
  IsNotEmpty,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';
import type { ModeKode } from '../entities/artikel-entity.js';

const MODES: ModeKode[] = ['menstruasi', 'promil', 'kontrasepsi'];

export class CreateArtikelDto {
  @IsIn(MODES, { message: 'mode_kode harus menstruasi, promil, atau kontrasepsi' })
  mode_kode: ModeKode;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  kategori?: string;

  @IsNotEmpty({ message: 'Judul artikel harus diisi' })
  @IsString()
  @MaxLength(200)
  judul: string;

  @IsNotEmpty({ message: 'Konten artikel harus diisi' })
  @IsString()
  konten: string;

  @IsOptional()
  @IsISO8601({ strict: true })
  tanggal_iso?: string;
}
