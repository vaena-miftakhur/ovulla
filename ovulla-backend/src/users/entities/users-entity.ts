import {
    Column,
    CreateDateColumn,
    DeleteDateColumn,
    Entity,
    JoinColumn,
    ManyToMany,
    ManyToOne,
    OneToMany,
    PrimaryGeneratedColumn,
    UpdateDateColumn,
} from "typeorm";
import type { Relation } from "typeorm";
import { Kb } from "../../kb/entities/kb-entities.js";
import { Phase } from "../../phase/entities/phase-entity.js";
import { UserRole } from "../../roles/entities/user-role.entity.js";
import { Modes } from "../../modes/entities/modes-entity.js";

@Entity({ name: 'users' })
export class Users {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column({ type: 'varchar', length: 100 })
    nama: string;

    @Column({ type: 'varchar', length: 100, unique: true })
    email: string;

    @Column({ type: 'varchar', nullable: true })
    password: string | null;

    @Column({ type: 'date', nullable: true })
    tanggal_lahir: string | null;

    @Column({ name: 'google_sub', type: 'varchar', unique: true, nullable: true })
    googleSub: string | null;

    @Column({ name: 'is_active', type: 'boolean', default: true })
    isActive: boolean;

    // ACC admin, khusus akun bidan
    @Column({ name: 'is_verified', type: 'boolean', default: false })
    isVerified: boolean;

    @Column({ name: 'no_str', type: 'varchar', length: 50, nullable: true })
    noStr: string | null;

    @Column({ name: 'lokasi_praktik', type: 'varchar', length: 150, nullable: true })
    lokasiPraktik: string | null;

    @Column({ name: 'no_telepon', type: 'varchar', length: 20, nullable: true })
    noTelepon: string | null;

    @Column({ name: 'mode_aktif', type: 'varchar', length: 20, default: 'menstruasi' })
    modeAktif: string;

    @Column({ name: 'panjang_siklus', type: 'int', default: 28 })
    panjangSiklus: number;

    @Column({ name: 'durasi_haid', type: 'int', default: 5 })
    durasiHaid: number;

    @Column({ name: 'pola_siklus', type: 'varchar', length: 20, default: 'Teratur' })
    polaSiklus: string;

    @Column({ type: 'date', nullable: true })
    tanggal_haid_terakhir: string | null;

    @ManyToOne(() => Phase, (phase) => phase.users, {
        nullable: true,
        onDelete: 'SET NULL',
    })
    @JoinColumn({ name: 'phase_id' })
    phase: Phase | null;

    @ManyToMany(() => Kb, (kb) => kb.users)
    kb: Kb[];

    @CreateDateColumn({ name: 'created_at' })
    createdAt: Date;

    @UpdateDateColumn({ name: 'updated_at' })
    updatedAt: Date;

    @DeleteDateColumn({ name: 'deleted_at' })
    deletedAt: Date;

    // di dalam class Users:
    @OneToMany(() => UserRole, (userRole) => userRole.user)
    roles: Relation<UserRole[]>;

        // bidan yang dipilih pasien
    @ManyToOne(() => Users, (user) => user.pasien, {
        nullable: true,
        onDelete: 'SET NULL',
    })
    @JoinColumn({ name: 'bidan_id' })
    bidan: Relation<Users> | null;

    // daftar pasien milik bidan
    @OneToMany(() => Users, (user) => user.bidan)
    pasien: Relation<Users[]>;

    @ManyToOne(() => Modes, { nullable: true, onDelete: 'SET NULL' })
    @JoinColumn({ name: 'mode_id' })
    mode?: Modes | null;

    @Column({ name: 'mode_id', type: 'int', nullable: true })
    modeId?: number | null;
    }