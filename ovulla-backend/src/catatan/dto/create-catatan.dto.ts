import { IsNotEmpty, IsString, IsUUID, MaxLength } from 'class-validator';

export class CreateCatatanDto {
  @IsUUID()
  pasienId: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(150)
  judul: string;

  @IsString()
  @IsNotEmpty()
  isi: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  tindakLanjut: string;
}