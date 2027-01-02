import { IsDateString, IsIn, IsNotEmpty, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';

export class CreateKonsultasiDto {
  @IsUUID()
  pasienId: string;

  @IsString() @IsNotEmpty() @MaxLength(150)
  topik: string;

  @IsDateString()
  tanggal: string;

  @IsString() @MaxLength(10)
  waktu: string;

  @IsIn(['Menunggu', 'Selesai', 'Dibatalkan'])
  status: string;

  @IsOptional() @IsString()
  catatan?: string;
}