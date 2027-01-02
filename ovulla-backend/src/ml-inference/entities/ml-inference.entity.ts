import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';

export type MlModelKey = 'pcos' | 'sperma' | 'tespek';

@Entity({ name: 'ml_inference_models' })
@Index(['model_key', 'is_active'])
export class MlInferenceModel {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ type: 'varchar', length: 32 })
  model_key: MlModelKey;

  @Column({ type: 'varchar', length: 120 })
  display_name: string;

  @Column({ type: 'varchar', length: 32, default: 'v1' })
  version: string;

  @Column({ type: 'varchar', length: 255 })
  file_name: string;

  @Column({ type: 'varchar', length: 500 })
  storage_path: string;

  @Column({ type: 'varchar', length: 64, nullable: true })
  sha256: string | null;

  @Column({ type: 'jsonb', nullable: true })
  feature_keys: string[] | null;

  @Column({ type: 'jsonb', nullable: true })
  scaler_mean: number[] | null;

  @Column({ type: 'jsonb', nullable: true })
  scaler_scale: number[] | null;

  @Column({ type: 'boolean', default: false })
  is_active: boolean;

  @Column({ type: 'bigint', default: 0 })
  file_size_bytes: number;

  @CreateDateColumn({ type: 'timestamptz' })
  created_at: Date;

  @UpdateDateColumn({ type: 'timestamptz' })
  updated_at: Date;
}
