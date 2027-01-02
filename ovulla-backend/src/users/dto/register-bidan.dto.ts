import { IsEmail, IsNotEmpty, IsString, MaxLength, MinLength } from 'class-validator';

export class RegisterBidanDto {
  @IsString() @IsNotEmpty() @MaxLength(100)
  nama: string;

  @IsEmail() @MaxLength(100)
  email: string;

  @IsString() @MinLength(8)
  password: string;

  @IsString() @IsNotEmpty() @MaxLength(50)
  noStr: string;

  @IsString() @IsNotEmpty() @MaxLength(150)
  lokasiPraktik: string;
}