import { IsDateString, IsIn, IsInt, IsNotEmpty, IsOptional, IsString, IsUUID, MaxLength, Min } from 'class-validator';

export class CreateRekomendasiKbDto {
  @IsUUID()
  pasienId: string;

  @IsInt()
  kbId: number;

  @IsDateString()
  tanggalMulai: string;

  @IsInt() @Min(0)
  intervalHari: number;

  @IsString() @MaxLength(10)
  jamPengingat: string;

  @IsOptional() @IsString()
  deskripsi?: string;

  @IsString() @IsNotEmpty()
  catatanBidan: string;

  @IsIn(['Aktif', 'Diberikan', 'Menunggu', 'Selesai'])
  status: string;
}