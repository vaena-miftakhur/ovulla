import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Users } from '../users/entities/users-entity.js';
import { CreateRekomendasiKbDto } from './dto/create-rekomendasi-kb.dto.js';
import { RekomendasiKb } from './entities/rekomendasi-kb.entity.js';

@Injectable()
export class RekomendasiKbService {
  constructor(
    @InjectRepository(RekomendasiKb)
    private readonly repo: Repository<RekomendasiKb>,
    @InjectRepository(Users)
    private readonly usersRepo: Repository<Users>,
  ) {}

  findByBidan(bidanId: string) {
    return this.repo.find({
      where: { bidan: { id: bidanId } },
      relations: { pasien: true, kb: true },
      select: { pasien: { id: true, nama: true } },
      order: { createdAt: 'DESC' },
    });
  }

  async create(dto: CreateRekomendasiKbDto, bidanId: string) {
    return this.repo.save({ ...(await this.toData(dto, bidanId)), bidan: { id: bidanId } });
  }

  async update(id: number, dto: CreateRekomendasiKbDto, bidanId: string) {
    const data = await this.toData(dto, bidanId);
    const hasil = await this.repo.update({ id, bidan: { id: bidanId } }, data);
    if (!hasil.affected) throw new NotFoundException('Rekomendasi tidak ditemukan');
    return { message: 'Rekomendasi diperbarui' };
  }

  async remove(id: number, bidanId: string) {
    const hasil = await this.repo.delete({ id, bidan: { id: bidanId } });
    if (!hasil.affected) throw new NotFoundException('Rekomendasi tidak ditemukan');
    return { message: 'Rekomendasi dihapus' };
  }

  // pastikan pasien milik bidan ini
  private async toData({ pasienId, kbId, ...data }: CreateRekomendasiKbDto, bidanId: string) {
    const milikSaya = await this.usersRepo.existsBy({ id: pasienId, bidan: { id: bidanId } });
    if (!milikSaya) throw new ForbiddenException('Bukan pasien Anda');
    return { ...data, pasien: { id: pasienId }, kb: { id: kbId } };
  }
}