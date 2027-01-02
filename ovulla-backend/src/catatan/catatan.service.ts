import { ForbiddenException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Users } from '../users/entities/users-entity.js';
import { CreateCatatanDto } from './dto/create-catatan.dto.js';
import { Catatan } from './entities/catatan-entity.js';

@Injectable()
export class CatatanService {
  constructor(
    @InjectRepository(Catatan)
    private readonly catatanRepo: Repository<Catatan>,
    @InjectRepository(Users)
    private readonly usersRepo: Repository<Users>,
  ) {}

  findByBidan(bidanId: string) {
    return this.catatanRepo.find({
      where: { bidan: { id: bidanId } },
      relations: { pasien: true },
      // password dll. tidak ikut terkirim
      select: { pasien: { id: true, nama: true } },
      order: { createdAt: 'DESC' },
    });
  }

  // catatan untuk user yang login
  findByPasien(pasienId: string) {
    return this.catatanRepo.find({
      where: { pasien: { id: pasienId } },
      relations: { bidan: true },
      // hanya nama bidan, password dll. tidak ikut terkirim
      select: { bidan: { id: true, nama: true } },
      order: { createdAt: 'DESC' },
    });
  }

  async create(dto: CreateCatatanDto, bidanId: string) {
    // bidan hanya boleh menulis untuk pasiennya sendiri
    const milikSaya = await this.usersRepo.existsBy({
      id: dto.pasienId,
      bidan: { id: bidanId },
    });
    if (!milikSaya) throw new ForbiddenException('Bukan pasien Anda');

    const { pasienId, ...data } = dto;
    return this.catatanRepo.save({
      ...data,
      pasien: { id: pasienId },
      bidan: { id: bidanId },
    });
  }
}