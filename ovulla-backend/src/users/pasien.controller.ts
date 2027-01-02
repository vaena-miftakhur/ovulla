import { Controller, Get, Req, UnauthorizedException, UseGuards } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { Users } from './entities/users-entity.js';
import { BidanVerifiedGuard } from '../common/guards/bidan-verified.guard.js';

@Controller('pasien')
@UseGuards(JwtAuthGuard, PermissionsGuard, BidanVerifiedGuard)
export class PasienController {
  constructor(
    @InjectRepository(Users)
    private readonly usersRepo: Repository<Users>,
  ) {}

  @Get()
  @RequirePermissions('pasien.read')
  findMine(@Req() req: any) {
    const bidanId = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!bidanId) throw new UnauthorizedException();

    return this.usersRepo.find({
      where: { bidan: { id: bidanId } },
      relations: { kb: true },
      // hanya field ini yang dikirim, password tidak ikut
      select: {
        id: true,
        nama: true,
        email: true,
        tanggal_lahir: true,
        tanggal_haid_terakhir: true,
        kb: { id: true, nama: true, kategori: true, periode: true },
      },
      order: { nama: 'ASC' },
    });
  }
}