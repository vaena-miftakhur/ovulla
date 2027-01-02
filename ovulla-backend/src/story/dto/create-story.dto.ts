import {
  IsBoolean,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
} from "class-validator";

export class CreateStoryDto {
  @IsNotEmpty({ message: "User ID harus diisi" })
  @IsUUID(undefined, { message: "User ID harus berupa UUID" })
  readonly user_id: string;

  @IsNotEmpty({ message: "Kategori harus diisi" })
  @IsInt({ message: "Kategori harus berupa angka" })
  readonly category_id: number;

  @IsNotEmpty({ message: "Judul cerita harus diisi" })
  @IsString({ message: "Judul cerita harus berupa teks" })
  @MaxLength(200, { message: "Judul cerita maksimal 200 karakter" })
  readonly judul: string;

  @IsNotEmpty({ message: "Isi cerita harus diisi" })
  @IsString({ message: "Isi cerita harus berupa teks" })
  readonly konten: string;

  @IsOptional()
  @IsBoolean({ message: "Status anonim harus berupa boolean" })
  readonly is_anonim?: boolean;

  @IsOptional()
  @IsString({ message: "Foto harus berupa teks" })
  readonly foto?: string;
}
