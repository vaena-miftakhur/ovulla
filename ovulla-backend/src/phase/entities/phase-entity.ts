import { Column, Entity, OneToMany, PrimaryGeneratedColumn } from 'typeorm';
import { Users } from '../../users/entities/users-entity.js';

@Entity({ name: 'phase' })
export class Phase {
  @PrimaryGeneratedColumn()
  id: number;

  @Column({ type: 'varchar', length: 100 })
  nama_fase: string;

  @Column({ type: 'text', nullable: true })
  keterangan: string | null;

  @Column({ type: 'varchar', length: 50, nullable: true })
  kode: string | null;

  @Column({ name: 'hari_mulai', type: 'int', default: 1 })
  hariMulai: number;

  @Column({ name: 'hari_selesai', type: 'int', default: 5 })
  hariSelesai: number;

  @OneToMany(() => Users, (user) => user.phase)
  users: Users[];
}