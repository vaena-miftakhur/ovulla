import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Post, Put, UseGuards, UsePipes, ValidationPipe } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { PenggunaDto } from './dto/pengguna.dto.js';
import { PenggunaService } from './pengguna.service.js';

@Controller('pengguna')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@RequirePermissions('user.manage')
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class PenggunaController {
  constructor(private readonly service: PenggunaService) {}

  @Get()
  findAll() {
    return this.service.findAll();
  }

  @Post()
  create(@Body() dto: PenggunaDto) {
    return this.service.create(dto);
  }

  @Put(':id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: PenggunaDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.service.remove(id);
  }
}