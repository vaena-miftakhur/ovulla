import { Body, Controller, Delete, Get, Param, ParseIntPipe, Patch, Post, Req, UnauthorizedException, UseGuards, UsePipes, ValidationPipe } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { BidanVerifiedGuard } from '../common/guards/bidan-verified.guard.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreateRekomendasiKbDto } from './dto/create-rekomendasi-kb.dto.js';
import { RekomendasiKbService } from './rekomendasi-kb.service.js';

@Controller('rekomendasi-kb')
@UseGuards(JwtAuthGuard, PermissionsGuard, BidanVerifiedGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class RekomendasiKbController {
  constructor(private readonly service: RekomendasiKbService) {}

  @Get()
  @RequirePermissions('rekomendasi.read')
  findMine(@Req() req: any) {
    return this.service.findByBidan(this.bidanId(req));
  }

  @Post()
  @RequirePermissions('rekomendasi.manage')
  create(@Body() dto: CreateRekomendasiKbDto, @Req() req: any) {
    return this.service.create(dto, this.bidanId(req));
  }

  @Patch(':id')
  @RequirePermissions('rekomendasi.manage')
  update(@Param('id', ParseIntPipe) id: number, @Body() dto: CreateRekomendasiKbDto, @Req() req: any) {
    return this.service.update(id, dto, this.bidanId(req));
  }

  @Delete(':id')
  @RequirePermissions('rekomendasi.manage')
  remove(@Param('id', ParseIntPipe) id: number, @Req() req: any) {
    return this.service.remove(id, this.bidanId(req));
  }

  // metode KB dari admin, untuk isi dropdown bidan
  private bidanId(req: any): string {
    const id = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!id) throw new UnauthorizedException();
    return id;
  }
}