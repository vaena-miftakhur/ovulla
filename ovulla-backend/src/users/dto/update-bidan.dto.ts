import { IsOptional, IsString, MaxLength } from 'class-validator';

export class UpdateBidanDto {
  @IsOptional() @IsString() @MaxLength(100)
  nama?: string;

  @IsOptional() @IsString() @MaxLength(50)
  noStr?: string;

  @IsOptional() @IsString() @MaxLength(150)
  lokasiPraktik?: string;
}