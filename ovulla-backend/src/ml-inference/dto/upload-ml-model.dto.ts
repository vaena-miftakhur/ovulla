import { Transform } from 'class-transformer';
import {
  IsArray,
  IsBoolean,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';
import type { MlModelKey } from '../entities/ml-inference.entity.js';

const MODEL_KEYS: MlModelKey[] = ['pcos', 'sperma', 'tespek'];

function parseJsonArray<T>(value: unknown): T[] | undefined {
  if (value === undefined || value === null || value === '') return undefined;
  if (Array.isArray(value)) return value as T[];
  if (typeof value !== 'string') return undefined;

  const trimmed = value.trim();
  if (!trimmed) return undefined;

  try {
    const parsed: unknown = JSON.parse(trimmed);
    return Array.isArray(parsed) ? (parsed as T[]) : undefined;
  } catch {
    return undefined;
  }
}

function parseBoolean(value: unknown): boolean | undefined {
  if (value === undefined || value === null || value === '') return undefined;
  if (typeof value === 'boolean') return value;
  if (typeof value === 'number') return value === 1;
  if (typeof value === 'string') {
    const normalized = value.trim().toLowerCase();
    if (normalized === 'true' || normalized === '1') return true;
    if (normalized === 'false' || normalized === '0') return false;
  }
  return undefined;
}

export class UploadMlModelDto {
  @IsIn(MODEL_KEYS, {
    message: 'model_key harus pcos, sperma, atau tespek',
  })
  model_key: MlModelKey;

  @IsNotEmpty({ message: 'display_name wajib diisi' })
  @IsString()
  @MaxLength(120)
  display_name: string;

  @IsOptional()
  @IsString()
  @MaxLength(32)
  version?: string;

  @IsOptional()
  @Transform(({ value }) => parseJsonArray<string>(value))
  @IsArray()
  @IsString({ each: true })
  feature_keys?: string[];

  @IsOptional()
  @Transform(({ value }) => parseJsonArray<number>(value))
  @IsArray()
  @IsNumber({}, { each: true })
  scaler_mean?: number[];

  @IsOptional()
  @Transform(({ value }) => parseJsonArray<number>(value))
  @IsArray()
  @IsNumber({}, { each: true })
  scaler_scale?: number[];

  @IsOptional()
  @Transform(({ value }) => parseBoolean(value))
  @IsBoolean()
  activate_now?: boolean;
}
