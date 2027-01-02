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

@Entity({ name: 'screenings' })
export class Screening {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ type: 'varchar', length: 20 })
    jenis: string; // 'pcos' atau 'sperma'

    @Column({ type: 'varchar', length: 100 })
    label: string;

    @Column({ type: 'int' })
    skor: number;

    @Column({ name: 'skor_maks', type: 'int' })
    skorMaks: number;

    @Column({ name: 'tingkat_risiko', type: 'varchar', length: 10 })
    tingkatRisiko: string; // 'rendah', 'sedang', 'tinggi'

    @CreateDateColumn({ name: 'created_at' })
    createdAt: Date;

    @ManyToOne(() => Users, { nullable: false, onDelete: 'CASCADE' })
    @JoinColumn({ name: 'user_id' })
    user: Relation<Users>;
}