import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Screening } from './entities/screening-entity.js';

@Injectable()
export class ScreeningsService {
  constructor(
    @InjectRepository(Screening)
    private readonly screeningRepo: Repository<Screening>,
  ) {}

  // simpan hasil tes sperma milik user yang login
  save(
    userId: string,
    data: Pick<Screening, 'label' | 'skor' | 'skorMaks' | 'tingkatRisiko'>,
  ) {
    return this.screeningRepo.save({
      ...data,
      jenis: 'sperma',
      user: { id: userId },
    });
  }

  // riwayat tes sperma milik user yang login
  findByUser(userId: string) {
    return this.screeningRepo.find({
      where: { user: { id: userId }, jenis: 'sperma' },
      order: { createdAt: 'DESC' },
    });
  }

  // screening berisiko, hanya dari pasien milik bidan ini
  async findRiskyByBidan(bidanId: string) {
    const data = await this.screeningRepo.find({
      where: {
        tingkatRisiko: In(['sedang', 'tinggi']),
        user: { bidan: { id: bidanId } },
      },
      relations: { user: true },
      order: { createdAt: 'DESC' },
    });

    // pilih field saja, supaya password dll. tidak ikut terkirim
    return data.map((s) => ({
      id: s.id,
      nama: s.user.nama,
      jenis: s.jenis,
      label: s.label,
      skor: s.skor,
      skorMaks: s.skorMaks,
      tingkatRisiko: s.tingkatRisiko,
      createdAt: s.createdAt,
    }));
  }
}