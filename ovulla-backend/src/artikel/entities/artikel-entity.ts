import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';

export type ModeKode = 'menstruasi' | 'promil' | 'kontrasepsi';

@Entity({ name: 'artikel' })
export class Artikel {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ type: 'varchar', length: 32 })
  mode_kode: ModeKode;

  @Column({ type: 'varchar', length: 100, default: 'Edukasi' })
  kategori: string;

  @Column({ type: 'varchar', length: 200 })
  judul: string;

  @Column({ type: 'text' })
  konten: string;

  @Column({ type: 'date' })
  tanggal_iso: string;

  @CreateDateColumn({ type: 'timestamptz' })
  created_at: Date;

  @UpdateDateColumn({ type: 'timestamptz' })
  updated_at: Date;
}
