import { Body, Controller, Delete, Get, Param, ParseIntPipe, Patch, Post, Req, UnauthorizedException, UseGuards, UsePipes, ValidationPipe } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { BidanVerifiedGuard } from '../common/guards/bidan-verified.guard.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreateKonsultasiDto } from './dto/create-konsultasi.dto.js';
import { KonsultasiService } from './konsultasi.service.js';

@Controller('konsultasi')
@UseGuards(JwtAuthGuard, PermissionsGuard, BidanVerifiedGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class KonsultasiController {
  constructor(private readonly service: KonsultasiService) {}

  @Get()
  @RequirePermissions('konsultasi.read')
  findMine(@Req() req: any) {
    return this.service.findByBidan(this.bidanId(req));
  }

  @Post()
  @RequirePermissions('konsultasi.manage')
  create(@Body() dto: CreateKonsultasiDto, @Req() req: any) {
    return this.service.create(dto, this.bidanId(req));
  }

  @Patch(':id')
  @RequirePermissions('konsultasi.manage')
  update(@Param('id', ParseIntPipe) id: number, @Body() dto: CreateKonsultasiDto, @Req() req: any) {
    return this.service.update(id, dto, this.bidanId(req));
  }

  @Delete(':id')
  @RequirePermissions('konsultasi.manage')
  remove(@Param('id', ParseIntPipe) id: number, @Req() req: any) {
    return this.service.remove(id, this.bidanId(req));
  }

  private bidanId(req: any): string {
    const id = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!id) throw new UnauthorizedException();
    return id;
  }
}