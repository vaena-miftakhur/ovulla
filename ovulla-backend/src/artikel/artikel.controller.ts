import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { Public } from '../common/decorators/public.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { ArtikelService } from './artikel.service.js';
import { CreateArtikelDto } from './dto/create-artikel.dto.js';
import { UpdateArtikelDto } from './dto/update-artikel.dto.js';
import type { ModeKode } from './entities/artikel-entity.js';

@Controller('artikel')
export class ArtikelController {
  constructor(private readonly artikelService: ArtikelService) {}

  @Public()
  @Get()
  findAll(@Query('mode_kode') modeKode?: ModeKode) {
    return this.artikelService.findAll(modeKode);
  }

  @Public()
  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.artikelService.findOne(id);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('artikel.manage')
  @Post()
  create(@Body() dto: CreateArtikelDto) {
    return this.artikelService.create(dto);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('artikel.manage')
  @Patch(':id')
  update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateArtikelDto,
  ) {
    return this.artikelService.update(id, dto);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('artikel.manage')
  @Delete(':id')
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.artikelService.remove(id);
  }
}
