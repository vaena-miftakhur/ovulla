import {
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class CreateTransactionsDto {
  @IsNotEmpty({ message: 'User harus diisi' })
  @IsUUID('4', { message: 'User ID tidak valid' })
  readonly user_id: string;

  @IsNotEmpty({ message: 'Mode harus diisi' })
  @IsInt({ message: 'Mode ID harus berupa angka' })
  readonly mode_id: number;

  @IsNotEmpty({ message: 'Tanggal transaksi harus diisi' })
  @IsDateString({}, { message: 'Tanggal transaksi tidak valid' })
  readonly tanggal_transaksi: string;

  @IsNotEmpty({ message: 'Tanggal terakhir harus diisi' })
  @IsDateString({}, { message: 'Tanggal terakhir tidak valid' })
  readonly tanggal_terakhir: string;

  @IsOptional()
  @IsDateString({}, { message: 'Tanggal lahir tidak valid' })
  readonly tanggal_lahir?: string;

  @IsNotEmpty({ message: 'Lama siklus harus diisi' })
  @IsInt({ message: 'Lama siklus harus berupa angka' })
  @Min(15, { message: 'Lama siklus minimal 15 hari' })
  @Max(90, { message: 'Lama siklus maksimal 90 hari' })
  readonly lama_siklus: number;

  @IsNotEmpty({ message: 'Durasi menstruasi harus diisi' })
  @IsInt({ message: 'Durasi menstruasi harus berupa angka' })
  @Min(1, { message: 'Durasi menstruasi minimal 1 hari' })
  @Max(20, { message: 'Durasi menstruasi maksimal 20 hari' })
  readonly durasi_menstruasi: number;

  @IsOptional()
  @IsString({ message: 'Siklus harus berupa teks' })
  @MaxLength(20, { message: 'Siklus maksimal 20 karakter' })
  readonly siklus?: string;
}
