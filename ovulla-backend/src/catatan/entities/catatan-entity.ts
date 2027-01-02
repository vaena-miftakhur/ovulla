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

@Entity({ name: 'catatan' })
export class Catatan {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ type: 'varchar', length: 150 })
    judul: string;

    @Column({ type: 'text' })
    isi: string;

    @Column({ name: 'tindak_lanjut', type: 'varchar', length: 100 })
    tindakLanjut: string;

    @CreateDateColumn({ name: 'created_at' })
    createdAt: Date;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'pasien_id' })
    pasien: Relation<Users>;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'bidan_id' })
    bidan: Relation<Users>;
}