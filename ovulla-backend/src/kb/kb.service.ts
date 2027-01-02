import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreateKbDto } from './dto/create-kb.dto.js';
import { UpdateKbDto } from './dto/update-kb.dto.js';
import { Kb } from './entities/kb-entities.js';

@Injectable()
export class KbService {
  constructor(
    @InjectRepository(Kb)
    private readonly kbRepository: Repository<Kb>,
  ) {}

  findAll(): Promise<Kb[]> {
    return this.kbRepository.find({ order: { id: 'ASC' } });
  }

  async findOne(id: number): Promise<Kb> {
    const kb = await this.kbRepository.findOne({
      where: { id },
    });
    if (!kb) {
      throw new NotFoundException(`KB ${id} tidak ditemukan`);
    }

    return kb;
  }

  create(dto: CreateKbDto, userId: string): Promise<Kb> {
    return this.kbRepository.save(
      this.kbRepository.create({
        ...dto,
        createdBy: { id: userId },
      }),
    );
  }

  async update(id: number, dto: UpdateKbDto, userId?: string): Promise<Kb> {
    const kb = await this.findOne(id);
    const merged = this.kbRepository.merge(kb, dto);

    if (userId && 'updatedBy' in merged) {
      (merged as Kb & { updatedBy?: { id: string } }).updatedBy = { id: userId };
    }

    return this.kbRepository.save(merged);
  }

  async remove(id: number): Promise<{ message: string; deletedId: number }> {
    await this.findOne(id);
    await this.kbRepository.delete(id);

    return {
      message: `KB ${id} berhasil dihapus`,
      deletedId: id,
    };
  }
}
