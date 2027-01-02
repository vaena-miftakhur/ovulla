import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Put, UseGuards, ValidationPipe } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { UsersService } from './users.service.js';
import { UpdateBidanDto } from './dto/update-bidan.dto.js';

@Controller('verifikasi')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@RequirePermissions('user.manage')
export class VerifikasiController {
  constructor(private readonly usersService: UsersService) {}

  @Get()
  findAll() {
    return this.usersService.findBidan();
  }

  @Put(':id')
  async acc(@Param('id', ParseUUIDPipe) id: string) {
    await this.usersService.verify(id);
    return { message: 'Bidan disetujui' };
  }

  @Delete(':id')
  async cabut(@Param('id', ParseUUIDPipe) id: string) {
    await this.usersService.verify(id, false);
    return { message: 'Verifikasi dicabut' };
  }

  @Patch(':id')
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body(new ValidationPipe({ whitelist: true })) dto: UpdateBidanDto,
  ) {
    await this.usersService.updateBidan(id, dto);
    return { message: 'Data bidan diperbarui' };
  }

  @Delete(':id/akun')
  async hapus(@Param('id', ParseUUIDPipe) id: string) {
    await this.usersService.removeBidan(id);
    return { message: 'Bidan dihapus' };
  }
}