import { Column, Entity, OneToMany, PrimaryGeneratedColumn } from "typeorm";
import { TransactionsDetail } from "../../transactions/entities/transactions-detail-entity.js";

@Entity({ name: 'questions' })
export class Questions {
    @PrimaryGeneratedColumn()
    id: number;

    @Column({ type: 'varchar', length: 255 })
    questions: string;

    @Column({ type: 'varchar', length: 20 })
    type: string;

    @Column({ type: 'varchar', length: 20, nullable: true })
    jenis: string | null; // 'pcos' atau 'kesuburan'

    @Column({ name: 'urutan_fitur', type: 'int', default: 0 })
    urutanFitur: number;

    @Column({ name: 'feature_key', type: 'varchar', length: 100, nullable: true })
    featureKey: string | null;

    @Column({ type: 'varchar', length: 255, nullable: true })
    opsi: string | null;

    @OneToMany(() => TransactionsDetail, (detail) => detail.pertanyaan)
    transactionDetails: TransactionsDetail[];
}