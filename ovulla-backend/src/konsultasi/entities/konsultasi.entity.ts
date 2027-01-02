import {
    Column,
    CreateDateColumn,
    Entity,
    JoinColumn,
    ManyToOne,
    PrimaryGeneratedColumn,
} from "typeorm";
import type { Relation } from "typeorm";
import { Users } from "../../users/entities/users-entity.js";

@Entity({ name: 'konsultasi' })
export class Konsultasi {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ type: 'varchar', length: 150 })
    topik: string;

    @Column({ type: 'date' })
    tanggal: string;

    @Column({ type: 'varchar', length: 20, default: 'Menunggu' })
    status: string; // 'Menunggu', 'Selesai', 'Batal'

    @Column({ type: 'varchar', length: 10, default: '09.00' })
    waktu: string;

    @Column({ type: 'text', nullable: true })
    catatan: string | null;

    @CreateDateColumn({ name: 'created_at' })
    createdAt: Date;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'pasien_id' })
    pasien: Relation<Users>;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'bidan_id' })
    bidan: Relation<Users>;
}