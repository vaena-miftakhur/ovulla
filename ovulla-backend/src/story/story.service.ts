import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Story } from './entities/story-entity.js';
import { CreateStoryDto } from './dto/create-story.dto.js';

export interface UpdateStoryInput {
  category_id?: number;
  judul?: string;
  konten?: string;
  is_anonim?: boolean;
  foto?: string | null;
}

@Injectable()
export class StoryService {
  constructor(
    @InjectRepository(Story)
    private readonly storyRepo: Repository<Story>,
  ) {}

  async findAll(categoryId?: number): Promise<Story[]> {
    return this.storyRepo.find({
      where: categoryId ? { category_id: categoryId } : {},
      relations: { user: true, category: true },
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(id: string): Promise<Story> {
    const story = await this.storyRepo.findOne({
      where: { id },
      relations: { user: true, category: true },
    });
    if (!story) {
      throw new NotFoundException(`Story dengan id ${id} tidak ditemukan.`);
    }
    return story;
  }

  async create(dto: CreateStoryDto, userIdFromJwt?: string): Promise<Story> {
    const entity = this.storyRepo.create({
      user_id: userIdFromJwt ?? dto.user_id,
      category_id: dto.category_id,
      judul: dto.judul,
      konten: dto.konten,
      is_anonim: dto.is_anonim ?? false,
      foto: dto.foto ?? null,
    });
    const saved = await this.storyRepo.save(entity);
    return this.findOne(saved.id);
  }

  async update(id: string, dto: UpdateStoryInput): Promise<Story> {
    const story = await this.findOne(id);
    Object.assign(story, {
      ...(dto.category_id !== undefined ? { category_id: dto.category_id } : {}),
      ...(dto.judul !== undefined ? { judul: dto.judul } : {}),
      ...(dto.konten !== undefined ? { konten: dto.konten } : {}),
      ...(dto.is_anonim !== undefined ? { is_anonim: dto.is_anonim } : {}),
      ...(dto.foto !== undefined ? { foto: dto.foto } : {}),
    });
    await this.storyRepo.save(story);
    return this.findOne(id);
  }

  async remove(id: string): Promise<{ deleted: true; id: string }> {
    await this.findOne(id);
    await this.storyRepo.softDelete(id);
    return { deleted: true, id };
  }
}
