import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Users } from '../users/entities/users-entity.js';
import { CreateKonsultasiDto } from './dto/create-konsultasi.dto.js';
import { Konsultasi } from './entities/konsultasi.entity.js';

@Injectable()
export class KonsultasiService {
  constructor(
    @InjectRepository(Konsultasi)
    private readonly repo: Repository<Konsultasi>,
    @InjectRepository(Users)
    private readonly usersRepo: Repository<Users>,
  ) {}

  findByBidan(bidanId: string) {
    return this.repo.find({
      where: { bidan: { id: bidanId } },
      relations: { pasien: true },
      select: { pasien: { id: true, nama: true } },
      order: { tanggal: 'DESC' },
    });
  }

    async create(dto: CreateKonsultasiDto, bidanId: string) {
    return this.repo.save({ ...(await this.toData(dto, bidanId)), bidan: { id: bidanId } });
  }

  async update(id: number, dto: CreateKonsultasiDto, bidanId: string) {
    const data = await this.toData(dto, bidanId);
    const hasil = await this.repo.update({ id, bidan: { id: bidanId } }, data);
    if (!hasil.affected) throw new NotFoundException('Konsultasi tidak ditemukan');
    return { message: 'Konsultasi diperbarui' };
  }

  async remove(id: number, bidanId: string) {
    const hasil = await this.repo.delete({ id, bidan: { id: bidanId } });
    if (!hasil.affected) throw new NotFoundException('Konsultasi tidak ditemukan');
    return { message: 'Konsultasi dihapus' };
  }

  // pastikan pasien milik bidan ini
  private async toData({ pasienId, ...data }: CreateKonsultasiDto, bidanId: string) {
    const milikSaya = await this.usersRepo.existsBy({ id: pasienId, bidan: { id: bidanId } });
    if (!milikSaya) throw new ForbiddenException('Bukan pasien Anda');
    return { ...data, pasien: { id: pasienId } };
  }
}
