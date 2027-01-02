import { IsNotEmpty, IsOptional, IsString, MaxLength } from "class-validator";

export class CreateKbDto {
    @IsNotEmpty({ message: "Nama KB harus diisi" })
    @IsString()
    @MaxLength(100)
    readonly nama: string;

    @IsNotEmpty({ message: "Kategori KB harus diisi" })
    @IsString()
    @MaxLength(100)
    readonly kategori: string;

    @IsNotEmpty({ message: "Periode KB harus diisi" })
    @IsString()
    @MaxLength(100)
    readonly periode: string;

    @IsOptional()
    @IsString()
    @MaxLength(50)
    readonly efektivitas?: string;

    @IsOptional()
    @IsString()
    readonly deskripsi?: string;
}