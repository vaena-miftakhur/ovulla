import { IsBoolean, IsNotEmpty, IsOptional, IsString, MaxLength } from "class-validator";

export class CreateModesDto {
    @IsNotEmpty({ message: "Jenis mode harus diisi" })
    @IsString({ message: "Jenis mode harus berupa teks" })
    @MaxLength(100, { message: "Jenis mode maksimal 100 karakter" })
    readonly jenis: string;

    @IsOptional() @IsString() @MaxLength(50)
    readonly kode?: string;

    @IsOptional() @IsString() @MaxLength(255)
    readonly deskripsi?: string;

    @IsOptional() @IsBoolean()
    readonly aktif?: boolean;
}