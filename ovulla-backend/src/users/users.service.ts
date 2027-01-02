import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { Users } from './entities/users-entity.js';
import { CreateUsersDto } from './dto/create-users.dto.js';
import { UpdateBidanDto } from './dto/update-bidan.dto.js';
import { RegisterBidanDto } from './dto/register-bidan.dto.js';
import { UpdateUserModeDto } from './dto/update-user-mode.dto.js';
import { UpdateProfileDto } from './dto/update-profile.dto.js';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(Users)
    private userRepository: Repository<Users>,
    private readonly dataSource: DataSource,
  ) {}

  // mencari semua data user (tanpa password)
  async findAll(): Promise<Users[]> {
    return await this.userRepository.find({
      select: {
        id: true,
        nama: true,
        email: true,
        tanggal_haid_terakhir: true,
        phase: { id: true, nama_fase: true, keterangan: true },
        createdAt: true,
        updatedAt: true,
      },
      relations: { phase: true },
      order: { createdAt: 'DESC' },
    });
  }

  // mencari data user berdasarkan id
  async findOne(id: string): Promise<Users> {
    const user = await this.userRepository.findOne({
      where: { id },
      select: {
        id: true,
        nama: true,
        email: true,
        tanggal_haid_terakhir: true,
        phase: { id: true, nama_fase: true, keterangan: true },
        createdAt: true,
        updatedAt: true,
      },
      relations: { phase: true },
    });

    if (!user) {
      throw new NotFoundException(`User ${id} tidak ditemukan`);
    }
    return user;
  }

  async findById(id: string): Promise<Users> {
    const user = await this.userRepository.findOne({
      where: { id },
      select: { id: true, nama: true, email: true, isActive: true },
    });

    if (!user) {
      throw new NotFoundException(`User ${id} tidak ditemukan`);
    }
    return user;
  }

  async findByEmail(email: string): Promise<Users | null> {
    return this.userRepository.findOne({
      where: { email: email.trim().toLowerCase() },
      select: { id: true, nama: true, email: true, isActive: true },
    });
  }

  async findByEmailWithPassword(email: string): Promise<Users | null> {
    return this.userRepository.findOne({
      where: { email: email.trim().toLowerCase() },
      select: {
        id: true,
        nama: true,
        email: true,
        password: true,
        isActive: true,
      },
    });
  }

  async findByGoogleSub(googleSub: string): Promise<Users | null> {
    return this.userRepository.findOne({
      where: { googleSub },
      select: { id: true, nama: true, email: true, isActive: true },
    });
  }

  async updatePassword(id: string, password: string): Promise<void> {
    const user = await this.userRepository.findOneBy({ id });
    if (!user) {
      throw new NotFoundException(`User ${id} tidak ditemukan`);
    }

    user.password = await bcrypt.hash(password, 10);
    await this.userRepository.save(user);
  }

  // membuat data user baru + auto-assign role 'user'
  async create(dto: CreateUsersDto): Promise<Users> {
    const email = dto.email.trim().toLowerCase();
    const exist = await this.userRepository.findOneBy({ email });
    if (exist) {
      throw new ConflictException('Email sudah terdaftar');
    }

    const hashed = await bcrypt.hash(dto.password, 10);
    const saved = await this.userRepository.save(
      this.userRepository.create({ ...dto, email, password: hashed }),
    );
    await this.assignDefaultUserRole(saved.id);
    return await this.findOne(saved.id);
  }

  async createGoogleUser(
    nama: string,
    email: string,
    googleSub: string,
  ): Promise<Users> {
    const normalizedEmail = email.trim().toLowerCase();
    const [existingEmail, existingGoogleSub] = await Promise.all([
      this.userRepository.findOneBy({ email: normalizedEmail }),
      this.userRepository.findOneBy({ googleSub }),
    ]);
    if (existingEmail || existingGoogleSub) {
      throw new ConflictException('Email sudah terdaftar');
    }

    const saved = await this.userRepository.save(
      this.userRepository.create({
        nama,
        email: normalizedEmail,
        password: null,
        googleSub,
      }),
    );
    await this.assignDefaultUserRole(saved.id);
    return this.findById(saved.id);
  }

  async linkGoogleAccount(id: string, googleSub: string): Promise<void> {
    const user = await this.userRepository.findOneBy({ id });
    if (!user) {
      throw new NotFoundException(`User ${id} tidak ditemukan`);
    }

    const linkedUser = await this.userRepository.findOneBy({ googleSub });
    if (linkedUser && linkedUser.id !== id) {
      throw new ConflictException('Akun Google sudah terhubung ke user lain');
    }

    user.googleSub = googleSub;
    await this.userRepository.save(user);
  }

  // mengupdate data user berdasarkan id
  async update(id: string, dto: CreateUsersDto): Promise<Users> {
    const user = await this.findOne(id);

    const email = dto.email.trim().toLowerCase();
    if (email !== user.email) {
      const exist = await this.userRepository.findOneBy({ email });
      if (exist) {
        throw new ConflictException('Email sudah terdaftar');
      }
    }

    const hashed = await bcrypt.hash(dto.password, 10);
    await this.userRepository.save(
      this.userRepository.merge(user, {
        ...dto,
        email,
        password: hashed,
      }),
    );
    return await this.findOne(id);
  }

  // menghapus data user berdasarkan id
  async remove(id: string): Promise<{ message: string; deletedId: string }> {
    await this.findOne(id);
    await this.userRepository.softDelete(id);

    return {
      message: `User ${id} berhasil dihapus`,
      deletedId: id,
    };
  }

  async getRoles(userId: string): Promise<string[]> {
    const rows: Array<{ name: string }> = await this.dataSource.query(
      `
      SELECT DISTINCT r.name
      FROM user_roles ur
      JOIN roles r ON r.id = ur.role_id
      WHERE ur.user_id = $1
        AND r."isActive" = true
      `,
      [userId],
    );

    return rows.map((row) => row.name);
  }

  async getPermissions(userId: string): Promise<string[]> {
    const rows: Array<{ name: string }> = await this.dataSource.query(
      `
      SELECT DISTINCT p.name
      FROM user_roles ur
      JOIN roles r ON r.id = ur.role_id
      JOIN role_permissions rp ON rp.role_id = ur.role_id
      JOIN permissions p ON p.id = rp.permission_id
      WHERE ur.user_id = $1
        AND r."isActive" = true
        AND p."isActive" = true
      `,
      [userId],
    );

    return rows.map((row) => row.name);
  }

  async assignRole(userId: string, roleId: string) {
    await this.findById(userId);
    const roleRows: Array<{ id: string; name: string }> = await this.dataSource.query(
      `SELECT id, name FROM roles WHERE id = $1 AND "isActive" = true`,
      [roleId],
    );
    if (roleRows.length === 0) {
      throw new NotFoundException(`Role ${roleId} tidak ditemukan atau tidak aktif`);
    }

    await this.dataSource.query(
      `
      INSERT INTO user_roles (user_id, role_id)
      VALUES ($1, $2)
      ON CONFLICT DO NOTHING
      `,
      [userId, roleId],
    );

    return {
      message: `Role ${roleRows[0].name} berhasil ditambahkan ke user`,
      userId,
      roleId,
      roles: await this.getRoles(userId),
    };
  }

  async removeRole(userId: string, roleId: string) {
    await this.findById(userId);
    await this.dataSource.query(
      `DELETE FROM user_roles WHERE user_id = $1 AND role_id = $2`,
      [userId, roleId],
    );

    return {
      message: `Role berhasil dicabut dari user`,
      userId,
      roleId,
      roles: await this.getRoles(userId),
    };
  }

  private async assignDefaultUserRole(userId: string): Promise<void> {
    await this.dataSource.query(
      `
      INSERT INTO user_roles (user_id, role_id)
      SELECT $1, r.id
      FROM roles r
      WHERE r.name = 'user'
        AND r."isActive" = true
      ON CONFLICT DO NOTHING
      `,
      [userId],
    );
  }

  async verify(id: string, isVerified = true) {
    await this.userRepository.update(id, { isVerified });
  }

  async findBidan() {
    return this.userRepository.find({
      where: { roles: { role: { name: 'bidan' } } },
      select: { id: true, nama: true, email: true, isVerified: true, noStr: true, lokasiPraktik: true },
      order: { nama: 'ASC' },
    });
  }

  // supaya endpoint bidan tidak bisa mengubah akun selain bidan
  private async pastikanBidan(id: string) {
    const ada = await this.userRepository.existsBy({ id, roles: { role: { name: 'bidan' } } });
    if (!ada) throw new NotFoundException('Bidan tidak ditemukan');
  }

  async updateBidan(id: string, dto: UpdateBidanDto) {
    await this.pastikanBidan(id);
    await this.userRepository.update(id, dto);
  }

  async removeBidan(id: string) {
    await this.pastikanBidan(id);
    await this.userRepository.update({ bidan: { id } }, { bidan: null }); // lepas pasiennya
    await this.userRepository.softDelete(id);
  }

  async registerBidan(dto: RegisterBidanDto) {
    const email = dto.email.trim().toLowerCase();
    const exist = await this.userRepository.findOne({ where: { email }, withDeleted: true });
    if (exist) throw new ConflictException('Email sudah terdaftar');

    const password = await bcrypt.hash(dto.password, 10);

    // akun dan role disimpan sekaligus; gagal satu, batal semua
    await this.dataSource.transaction(async (manager) => {
      const user = await manager.save(Users, { ...dto, email, password });
      await manager.query(
        `INSERT INTO user_roles (user_id, role_id) SELECT $1, id FROM roles WHERE name = 'bidan'`,
        [user.id],
      );
    });

    return { message: 'Pendaftaran berhasil, menunggu ACC admin' };
  }

  async getMe(userId: string) {
    const user = await this.userRepository.findOne({
      where: { id: userId },
      select: {
        id: true,
        nama: true,
        email: true,
        tanggal_haid_terakhir: true,
        modeId: true,
        mode: { id: true, jenis: true, kode: true, deskripsi: true, aktif: true },
        phase: { id: true, nama_fase: true, keterangan: true },
        createdAt: true,
        updatedAt: true,
      },
      relations: { mode: true, phase: true },
    });

    if (!user) {
      throw new NotFoundException(`User ${userId} tidak ditemukan`);
    }
    return user;
  }

  // user mengubah nama & email sendiri
  async updateMe(userId: string, dto: UpdateProfileDto) {
    const email = dto.email.trim().toLowerCase();
    const pemilik = await this.userRepository.findOne({
      where: { email },
      withDeleted: true,
    });
    if (pemilik && pemilik.id !== userId) {
      throw new ConflictException('Email sudah dipakai akun lain');
    }

    await this.userRepository.update(userId, { nama: dto.nama.trim(), email });
    return this.getMe(userId);
  }

  async updateUserMode(userId: string, dto: UpdateUserModeDto) {
    const user = await this.userRepository.findOneBy({ id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} tidak ditemukan`);
    }

    let modeRow:
      | { id: number; jenis: string; kode: string | null; deskripsi: string | null; aktif: boolean }
      | undefined;

    if (dto.modeId !== undefined) {
      const rows = await this.dataSource.query(
        `SELECT id, jenis, kode, deskripsi, aktif FROM modes WHERE id = $1 AND aktif = true`,
        [dto.modeId],
      );
      modeRow = rows[0];
    } else if (dto.kode && dto.kode.trim().length > 0) {
      let normalized = dto.kode.trim().toLowerCase();
      if (normalized === 'pencegahan') normalized = 'kontrasepsi';

      const rows = await this.dataSource.query(
        `SELECT id, jenis, kode, deskripsi, aktif FROM modes WHERE LOWER(kode) = $1 AND aktif = true`,
        [normalized],
      );
      modeRow = rows[0];
    } else {
      throw new BadRequestException('Wajib menyertakan modeId atau kode');
    }

    if (!modeRow) {
      throw new NotFoundException('Mode tidak ditemukan atau tidak aktif');
    }

    await this.userRepository.update(userId, { modeId: modeRow.id });

    return {
      message: 'Mode berhasil diperbarui',
      mode: modeRow,
    };
  }

  // ganti kata sandi: cek yang lama dulu
  async changePassword(userId: string, lama: string, baru: string) {
    const user = await this.userRepository.findOne({
      where: { id: userId },
      select: { id: true, password: true },
    });

    // akun Google tidak punya password
    if (!user?.password) {
      throw new BadRequestException('Akun ini masuk lewat Google, tidak punya kata sandi');
    }
    if (!(await bcrypt.compare(lama, user.password))) {
      throw new BadRequestException('Kata sandi saat ini salah');
    }

    await this.updatePassword(userId, baru);
    return { message: 'Kata sandi berhasil diubah' };
  }
}
