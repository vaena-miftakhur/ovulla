import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreateArtikelDto } from './dto/create-artikel.dto.js';
import { UpdateArtikelDto } from './dto/update-artikel.dto.js';
import { Artikel, type ModeKode } from './entities/artikel-entity.js';

@Injectable()
export class ArtikelService {
  constructor(
    @InjectRepository(Artikel)
    private readonly artikelRepo: Repository<Artikel>,
  ) {}

  async create(dto: CreateArtikelDto): Promise<Artikel> {
    const today = new Date().toISOString().slice(0, 10);
    const entity = this.artikelRepo.create({
      mode_kode: dto.mode_kode,
      kategori: dto.kategori?.trim() || 'Edukasi',
      judul: dto.judul.trim(),
      konten: dto.konten.trim(),
      tanggal_iso: dto.tanggal_iso ?? today,
    });
    return this.artikelRepo.save(entity);
  }

  async findAll(modeKode?: ModeKode): Promise<Artikel[]> {
    return this.artikelRepo.find({
      where: modeKode ? { mode_kode: modeKode } : {},
      order: { tanggal_iso: 'DESC', created_at: 'DESC' },
    });
  }

  async findOne(id: string): Promise<Artikel> {
    const item = await this.artikelRepo.findOne({ where: { id } });
    if (!item) {
      throw new NotFoundException(`Artikel dengan id ${id} tidak ditemukan`);
    }
    return item;
  }

  async update(id: string, dto: UpdateArtikelDto): Promise<Artikel> {
    const item = await this.findOne(id);
    if (dto.mode_kode !== undefined) item.mode_kode = dto.mode_kode;
    if (dto.kategori !== undefined) item.kategori = dto.kategori.trim() || 'Edukasi';
    if (dto.judul !== undefined) item.judul = dto.judul.trim();
    if (dto.konten !== undefined) item.konten = dto.konten.trim();
    if (dto.tanggal_iso !== undefined) item.tanggal_iso = dto.tanggal_iso;
    return this.artikelRepo.save(item);
  }

  async remove(id: string): Promise<{ deleted: boolean; id: string }> {
    const item = await this.findOne(id);
    await this.artikelRepo.remove(item);
    return { deleted: true, id };
  }
}
