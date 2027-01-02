import {
  Column,
  CreateDateColumn,
  DeleteDateColumn,
  Entity,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from "typeorm";
import { Users } from "../../users/entities/users-entity.js";
import { CategoryStory } from "../../category-story/entities/category-story-entity.js";

@Entity({ name: "story" })
export class Story {
  @PrimaryGeneratedColumn("uuid")
  id: string;

  @Column({ type: "uuid" })
  user_id: string;

  @Column({ type: "int" })
  category_id: number;

  @Column({ type: "varchar", length: 200 })
  judul: string;

  @Column({ type: "text" })
  konten: string;

  @Column({ type: "boolean", default: false })
  is_anonim: boolean;

  @Column({ type: "varchar", nullable: true })
  foto: string | null;

  @Column({ type: "int", default: 0 })
  jumlah_suka: number;

  @Column({ type: "int", default: 0 })
  jumlah_simpan: number;

  @CreateDateColumn({ name: "created_at" })
  createdAt: Date;

  @UpdateDateColumn({ name: "updated_at" })
  updatedAt: Date;

  @DeleteDateColumn({ name: "deleted_at" })
  deletedAt: Date;

  @ManyToOne(() => Users, { onDelete: "CASCADE" })
  @JoinColumn({ name: "user_id" })
  user: Users;

  @ManyToOne(() => CategoryStory)
  @JoinColumn({ name: "category_id" })
  category: CategoryStory;
}
