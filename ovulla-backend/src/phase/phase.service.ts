import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreatePhaseDto } from './dto/create-phase.dto.js';
import { UpdatePhaseDto } from './dto/update-phase.dto.js';
import { Phase } from './entities/phase-entity.js';

@Injectable()
export class PhaseService {
  constructor(
    @InjectRepository(Phase)
    private readonly phaseRepository: Repository<Phase>,
  ) {}

  findAll(): Promise<Phase[]> {
    return this.phaseRepository.find({ order: { id: 'ASC' } });
  }

  async findOne(id: number): Promise<Phase> {
    const phase = await this.phaseRepository.findOneBy({ id });
    if (!phase) {
      throw new NotFoundException(`Fase ${id} tidak ditemukan`);
    }

    return phase;
  }

  async create(dto: CreatePhaseDto): Promise<Phase> {
    try {
      return await this.phaseRepository.save(this.phaseRepository.create(dto));
    } catch (error) {
      if (this.getPgErrorCode(error) === '23505') {
        throw new ConflictException('Data fase sudah terdaftar');
      }
      throw error;
    }
  }

  async update(id: number, dto: UpdatePhaseDto): Promise<Phase> {
    const phase = await this.findOne(id);
    try {
      return await this.phaseRepository.save(
        this.phaseRepository.merge(phase, dto),
      );
    } catch (error) {
      if (this.getPgErrorCode(error) === '23505') {
        throw new ConflictException('Data fase sudah terdaftar');
      }
      throw error;
    }
  }

  async remove(id: number): Promise<{ message: string; deletedId: number }> {
    await this.findOne(id);
    try {
      await this.phaseRepository.delete(id);
    } catch (error) {
      if (this.getPgErrorCode(error) === '23503') {
        throw new ConflictException(
          `Fase ${id} tidak bisa dihapus karena masih digunakan oleh data lain`,
        );
      }
      throw error;
    }

    return {
      message: `Fase ${id} berhasil dihapus`,
      deletedId: id,
    };
  }

  private getPgErrorCode(error: unknown): string | undefined {
    if (!error || typeof error !== 'object') {
      return undefined;
    }
    const err = error as { code?: string; driverError?: { code?: string } };
    return err.code ?? err.driverError?.code;
  }
}
