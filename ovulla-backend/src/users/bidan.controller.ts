import { Controller, Get, NotFoundException, Param, ParseUUIDPipe, Put, Req, UnauthorizedException, UseGuards } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { Users } from './entities/users-entity.js';

const isBidan = { isActive: true, isVerified: true, roles: { role: { name: 'bidan' } } };

@Controller('bidan')
@UseGuards(JwtAuthGuard)
export class BidanController {
  constructor(
    @InjectRepository(Users)
    private readonly usersRepo: Repository<Users>,
  ) {}

  @Get()
  findAll() {
    return this.usersRepo.find({ where: isBidan, select: { id: true, nama: true } });
  }

  @Put(':id/pilih')
  async pilih(@Param('id', ParseUUIDPipe) id: string, @Req() req: any) {
    const userId = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!userId) throw new UnauthorizedException();

    const ada = await this.usersRepo.existsBy({ id, ...isBidan });
    if (!ada) throw new NotFoundException('Bidan tidak ditemukan');

    await this.usersRepo.update(userId, { bidan: { id } });
    return { message: 'Bidan berhasil dipilih' };
  }

  @Get('status')
  status(@Req() req: any) {
    const id = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!id) throw new UnauthorizedException();
    return this.usersRepo.findOne({ where: { id }, select: { id: true, isVerified: true } });
  }
}