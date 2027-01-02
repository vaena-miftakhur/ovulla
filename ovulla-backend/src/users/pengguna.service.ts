import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { PenggunaDto } from './dto/pengguna.dto.js';
import { Users } from './entities/users-entity.js';

const isUser = { roles: { role: { name: 'user' } } };

@Injectable()
export class PenggunaService {
  constructor(@InjectRepository(Users) private readonly repo: Repository<Users>) {}

  async findAll() {
    const users = await this.repo.find({
      where: isUser,
      relations: { bidan: true, kb: true },
      // password tidak ikut terkirim
      select: {
        id: true, nama: true, email: true, noTelepon: true, tanggal_lahir: true,
        tanggal_haid_terakhir: true, modeAktif: true, panjangSiklus: true,
        durasiHaid: true, polaSiklus: true, isActive: true,
        bidan: { id: true, nama: true },
        kb: { id: true, nama: true },
      },
      order: { createdAt: 'DESC' },
    });

    const counts: { user_id: string; total: number }[] = await this.repo.query(
      'SELECT user_id, COUNT(*)::int AS total FROM screenings GROUP BY user_id',
    );
    return users.map((u) => ({
      ...u,
      totalScreening: counts.find((c) => c.user_id === u.id)?.total ?? 0,
    }));
  }

  async create(dto: PenggunaDto) {
    if (!dto.password) throw new BadRequestException('Password wajib diisi');
    const data = await this.toData(dto);

    await this.repo.manager.transaction(async (manager) => {
      const user = await manager.save(Users, data);
      await manager.query(
        `INSERT INTO user_roles (user_id, role_id) SELECT $1, id FROM roles WHERE name = 'user'`,
        [user.id],
      );
    });
    return { message: 'Pengguna ditambahkan' };
  }

  async update(id: string, dto: PenggunaDto) {
    await this.pastikanUser(id);
    await this.repo.update(id, await this.toData(dto, id));
    return { message: 'Pengguna diperbarui' };
  }

  async remove(id: string) {
    await this.pastikanUser(id);
    await this.repo.softDelete(id);
    return { message: 'Pengguna dihapus' };
  }

  // supaya admin/bidan tidak bisa diubah dari halaman ini
  private async pastikanUser(id: string) {
    const ada = await this.repo.existsBy({ id, ...isUser });
    if (!ada) throw new NotFoundException('Pengguna tidak ditemukan');
  }

  private async toData({ bidanId, password, ...dto }: PenggunaDto, id?: string) {
    const email = dto.email.trim().toLowerCase();
    const lain = await this.repo.findOne({ where: { email }, withDeleted: true });
    if (lain && lain.id !== id) throw new ConflictException('Email sudah terdaftar');

    if (bidanId) {
      const ok = await this.repo.existsBy({ id: bidanId, isVerified: true, roles: { role: { name: 'bidan' } } });
      if (!ok) throw new BadRequestException('Bidan belum disetujui');
    }

    return {
      ...dto,
      email,
      bidan: bidanId ? { id: bidanId } : null,
      // password hanya diganti kalau diisi
      ...(password && { password: await bcrypt.hash(password, 10) }),
    };
  }
}