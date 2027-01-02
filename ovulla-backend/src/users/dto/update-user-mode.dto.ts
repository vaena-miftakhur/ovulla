import { IsInt, IsOptional, IsString, Min } from 'class-validator';

export class UpdateUserModeDto {
  @IsOptional()
  @IsInt({ message: 'modeId harus berupa angka bulat' })
  @Min(1, { message: 'modeId tidak valid' })
  readonly modeId?: number;

  @IsOptional()
  @IsString({ message: 'kode harus berupa teks' })
  readonly kode?: string;
}
