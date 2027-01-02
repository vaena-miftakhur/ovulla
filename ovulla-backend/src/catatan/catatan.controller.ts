import {
  Body,
  Controller,
  Get,
  Post,
  Req,
  UnauthorizedException,
  UseGuards,
  UsePipes,
  ValidationPipe,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CatatanService } from './catatan.service.js';
import { CreateCatatanDto } from './dto/create-catatan.dto.js';
import { BidanVerifiedGuard } from '../common/guards/bidan-verified.guard.js';

@Controller('catatan')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class CatatanController {
  constructor(private readonly catatanService: CatatanService) {}

  // catatan untuk user yang login
  @Get('me')
  findForPasien(@Req() req: any) {
    return this.catatanService.findByPasien(this.getUserId(req));
  }

  @Get()
  @UseGuards(BidanVerifiedGuard)
  @RequirePermissions('catatan.read')
  findMine(@Req() req: any) {
    return this.catatanService.findByBidan(this.getUserId(req));
  }

  @Post()
  @UseGuards(BidanVerifiedGuard)
  @RequirePermissions('catatan.create')
  create(@Body() dto: CreateCatatanDto, @Req() req: any) {
    return this.catatanService.create(dto, this.getUserId(req));
  }

  private getUserId(req: any): string {
    const id = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!id) throw new UnauthorizedException();
    return id;
  }
}