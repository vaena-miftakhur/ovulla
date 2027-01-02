import {
    Column,
    CreateDateColumn,
    Entity,
    JoinColumn,
    ManyToOne,
    PrimaryGeneratedColumn,
} from "typeorm";
import type { Relation } from "typeorm";
import { Kb } from "../../kb/entities/kb-entities.js";
import { Users } from "../../users/entities/users-entity.js";

@Entity({ name: 'rekomendasi_kb' })
export class RekomendasiKb {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ name: 'tanggal_mulai', type: 'date' })
    tanggalMulai: string;

    @Column({ name: 'interval_hari', type: 'int' })
    intervalHari: number;

    @Column({ name: 'jam_pengingat', type: 'varchar', length: 10, default: '20:00' })
    jamPengingat: string;

    @Column({ type: 'text', nullable: true })
    deskripsi: string | null;

    @Column({ name: 'catatan_bidan', type: 'text' })
    catatanBidan: string;

    @Column({ type: 'varchar', length: 20, default: 'Aktif' })
    status: string; // 'Aktif', 'Diberikan', 'Menunggu', 'Selesai'

    @CreateDateColumn({ name: 'created_at' })
    createdAt: Date;

    @ManyToOne(() => Kb, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'kb_id' })
    kb: Relation<Kb>;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'pasien_id' })
    pasien: Relation<Users>;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'bidan_id' })
    bidan: Relation<Users>;
}