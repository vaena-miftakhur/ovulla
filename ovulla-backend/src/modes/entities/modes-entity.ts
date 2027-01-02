import { Column, Entity, PrimaryGeneratedColumn } from "typeorm";

@Entity({ name: 'modes' })
export class Modes {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ type: 'varchar', length: 100, unique: true })
    jenis: string;

    @Column({ type: 'varchar', length: 50, nullable: true })
    kode: string | null;

    @Column({ type: 'varchar', length: 255, nullable: true })
    deskripsi: string | null;

    @Column({ type: 'boolean', default: true })
    aktif: boolean;
}