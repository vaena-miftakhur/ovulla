import { IsInt, IsNotEmpty, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';

export class CreatePhaseDto {
  @IsNotEmpty({ message: 'Nama fase harus diisi' })
  @IsString({ message: 'Nama fase harus berupa teks' })
  @MaxLength(100, { message: 'Nama fase maksimal 100 karakter' })
  readonly nama_fase: string;

  @IsOptional()
  @IsString({ message: 'Keterangan harus berupa teks' })
  readonly keterangan?: string;

  @IsOptional() @IsString()
  readonly kode?: string;

  @IsInt() @Min(1) @Max(45)
  readonly hariMulai: number;

  @IsInt() @Min(1) @Max(45)
  readonly hariSelesai: number;
}