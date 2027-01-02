import { IsIn, IsInt, IsNotEmpty, IsOptional, IsString, MaxLength, Min } from 'class-validator';

export class CreateQuestionsDto {
  @IsNotEmpty({ message: 'Pertanyaan harus diisi' })
  @IsString({ message: 'Pertanyaan harus berupa teks' })
  @MaxLength(255, { message: 'Pertanyaan maksimal 255 karakter' })
  readonly questions: string;

  @IsNotEmpty({ message: 'Tipe harus diisi' })
  @IsString({ message: 'Tipe harus berupa teks' })
  @IsIn(['yes/no', 'pilihan', 'angka'], { message: 'Tipe tidak valid' })
  readonly type: string;

  @IsOptional() @IsIn(['pcos', 'kesuburan'])
  readonly jenis?: string;

  @IsOptional() @IsInt() @Min(0)
  readonly urutanFitur?: number;

  @IsOptional() @IsString() @MaxLength(100)
  readonly featureKey?: string;

  @IsOptional() @IsString() @MaxLength(255)
  readonly opsi?: string;
}
