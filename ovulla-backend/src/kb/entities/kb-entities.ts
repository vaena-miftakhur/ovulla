import {
    Column,
    Entity,
    JoinColumn,
    JoinTable,
    ManyToMany,
    ManyToOne,
    PrimaryGeneratedColumn,
} from "typeorm";
import type { Relation } from "typeorm";
import { Users } from "../../users/entities/users-entity.js";

@Entity({ name: 'kb' })
export class Kb {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ type: 'varchar', length: 100 })
    kategori: string;

    @Column({ type: 'varchar', length: 100 })
    periode: string;

    @Column({ type: 'varchar', length: 100, nullable: true })
    nama: string | null;

    @Column({ type: 'varchar', length: 50, nullable: true })
    efektivitas: string | null;

    @Column({ type: 'text', nullable: true })
    deskripsi: string | null;

    @ManyToMany(() => Users, (user) => user.kb)
    @JoinTable({
        name: 'users_kb',
        joinColumn: { name: 'kb_id', referencedColumnName: 'id' },
        inverseJoinColumn: { name: 'user_id', referencedColumnName: 'id' },
    })
    users: Users[];

    @ManyToOne(() => Users, { nullable: true, onDelete: 'SET NULL' })
    @JoinColumn({ name: 'created_by_id' })
    createdBy: Relation<Users> | null;
}
