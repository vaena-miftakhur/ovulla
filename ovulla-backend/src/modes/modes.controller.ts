import { Body, Controller, Delete, Get, Param, ParseIntPipe, Post, Put, UseGuards, UsePipes, ValidationPipe } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreateModesDto } from './dto/create-modes.dto.js';
import { ModesService } from './modes.service.js';

@Controller('modes')
@UseGuards(JwtAuthGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class ModesController {
  constructor(private readonly modesService: ModesService) {}

  // semua yang login boleh membaca (dipakai APK)
  @Get()
  findAll() {
    return this.modesService.findAll();
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.modesService.findOne(id);
  }

  // ubah data hanya admin
  @Post()
  @UseGuards(PermissionsGuard)
  @RequirePermissions('user.manage')
  create(@Body() dto: CreateModesDto) {
    return this.modesService.create(dto);
  }

  @Put(':id')
  @UseGuards(PermissionsGuard)
  @RequirePermissions('user.manage')
  update(@Param('id', ParseIntPipe) id: number, @Body() dto: CreateModesDto) {
    return this.modesService.update(id, dto);
  }

  @Delete(':id')
  @UseGuards(PermissionsGuard)
  @RequirePermissions('user.manage')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.modesService.remove(id);
  }
}