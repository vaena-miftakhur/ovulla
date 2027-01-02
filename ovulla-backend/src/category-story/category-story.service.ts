import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreateCategoryStoryDto } from './dto/create-category-story.dto.js';
import { CategoryStory } from './entities/category-story-entity.js';

@Injectable()
export class CategoryStoryService {
  constructor(
    @InjectRepository(CategoryStory)
    private readonly categoryStoryRepo: Repository<CategoryStory>,
  ) {}

  async create(dto: CreateCategoryStoryDto): Promise<CategoryStory> {
    const normalizedName = dto.category_name.trim();
    const existing = await this.categoryStoryRepo.findOne({
      where: { category_name: normalizedName },
    });

    if (existing) {
      throw new ConflictException('Nama kategori cerita sudah terdaftar');
    }

    const category = this.categoryStoryRepo.create({
      category_name: normalizedName,
    });
    return this.categoryStoryRepo.save(category);
  }

  async findAll(): Promise<CategoryStory[]> {
    return this.categoryStoryRepo.find({
      order: { id: 'ASC' },
    });
  }

  async findOne(id: number): Promise<CategoryStory> {
    const category = await this.categoryStoryRepo.findOne({ where: { id } });
    if (!category) {
      throw new NotFoundException(
        `Kategori cerita dengan id ${id} tidak ditemukan`,
      );
    }
    return category;
  }
}
