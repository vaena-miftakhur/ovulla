import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Questions } from '../questions/entities/questions-entity.js';
import { CreateTransactionsDto } from './dto/create-transactions.dto.js';
import { OnboardingDto } from './dto/onboarding.dto.js';
import { TransactionsDetail } from './entities/transactions-detail-entity.js';
import { Transactions } from './entities/transactions-entity.js';

@Injectable()
export class TransactionsService {
  constructor(
    @InjectRepository(Transactions)
    private readonly transactionsRepository: Repository<Transactions>,
  ) {}

  findAll(): Promise<Transactions[]> {
    return this.transactionsRepository.find({
      relations: { user: true, mode: true, details: { pertanyaan: true }, recommendations: true },
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(id: string): Promise<Transactions> {
    const transaction = await this.transactionsRepository.findOne({
      where: { id },
      relations: { user: true, mode: true, details: { pertanyaan: true }, recommendations: true },
    });
    if (!transaction) {
      throw new NotFoundException(`Transaksi ${id} tidak ditemukan`);
    }

    return transaction;
  }

  // Simpan 1 transaksi + 6 jawaban kuesioner
  saveOnboarding(userId: string, dto: OnboardingDto): Promise<Transactions> {
    const { mode_id, ...jawaban } = dto;
    const tanggal = jawaban.daftar_tanggal_haid.split(',').sort();
    const terakhir = tanggal[tanggal.length - 1];
    const sebelumnya = tanggal[tanggal.length - 2];
    const lamaSiklus = sebelumnya
      ? (Date.parse(terakhir) - Date.parse(sebelumnya)) / 86400000
      : 28;
    const siklus = lamaSiklus >= 21 && lamaSiklus <= 35 ? lamaSiklus : 28;

    // kalau salah satu gagal, semua dibatalkan
    return this.transactionsRepository.manager.transaction(async (manager) => {
      const transaksi = await manager.save(Transactions, {
        user_id: userId,
        mode_id,
        tanggal_transaksi: new Date().toISOString().slice(0, 10),
        tanggal_terakhir: terakhir,
        lama_siklus: siklus,
        durasi_menstruasi: Number(jawaban.durasi_haid),
      });

      const questions = await manager.findBy(Questions, { jenis: 'onboarding' });
      await manager.save(
        TransactionsDetail,
        questions.map((q) => ({
          transaksi_id: transaksi.id,
          pertanyaan_id: q.id,
          jawaban: jawaban[q.featureKey as keyof typeof jawaban],
        })),
      );

      return transaksi;
    });
  }

  private findOnboarding(userId: string) {
    return this.transactionsRepository.findOne({
      where: { user_id: userId, details: { pertanyaan: { jenis: 'onboarding' } } },
      relations: { details: { pertanyaan: true } },
      order: { createdAt: 'DESC' },
    });
  }

  // Ambil jawaban kuesioner terbaru milik user
  async getOnboarding(userId: string) {
    const transaksi = await this.findOnboarding(userId);
    if (!transaksi) return {};

    return {
      ...Object.fromEntries(
        transaksi.details.map((d) => [d.pertanyaan.featureKey!, d.jawaban]),
      ),
      lama_siklus: String(transaksi.lama_siklus),
    };
  }

  // Ubah panjang siklus & durasi haid
  async updateSiklus(userId: string, lamaSiklus: number, durasi: number) {
    const transaksi = await this.findOnboarding(userId);
    if (!transaksi) {
      throw new NotFoundException('Data kuesioner belum ada');
    }

    await this.transactionsRepository.update(transaksi.id, {
      lama_siklus: lamaSiklus,
      durasi_menstruasi: durasi,
    });

    const detail = transaksi.details.find(
      (d) => d.pertanyaan.featureKey === 'durasi_haid',
    );
    if (detail) {
      await this.transactionsRepository.manager.update(
        TransactionsDetail,
        detail.id,
        { jawaban: String(durasi) },
      );
    }

    return { message: 'Siklus berhasil diubah' };
  }

  create(dto: CreateTransactionsDto): Promise<Transactions> {
    return this.transactionsRepository.save(this.transactionsRepository.create(dto));
  }

  async update(id: string, dto: CreateTransactionsDto): Promise<Transactions> {
    const transaction = await this.findOne(id);
    return this.transactionsRepository.save(
      this.transactionsRepository.merge(transaction, dto),
    );
  }

  async remove(id: string): Promise<{ message: string; deletedId: string }> {
    await this.findOne(id);
    await this.transactionsRepository.delete(id);

    return {
      message: `Transaksi ${id} berhasil dihapus`,
      deletedId: id,
    };
  }
}