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
import { IsIn, IsInt, IsString, MaxLength, Min } from 'class-validator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { ScreeningsService } from './screenings.service.js';
import { BidanVerifiedGuard } from '../common/guards/bidan-verified.guard.js';

class SaveScreeningDto {
  @IsString()
  @MaxLength(100)
  label: string;

  @IsInt()
  @Min(0)
  skor: number;

  @IsInt()
  @Min(1)
  skorMaks: number;

  @IsIn(['rendah', 'sedang', 'tinggi'])
  tingkatRisiko: string;
}

@Controller('screenings')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class ScreeningsController {
  constructor(private readonly screeningsService: ScreeningsService) {}

  // simpan hasil milik user yang login
  @Post('me')
  saveMine(@Req() req: any, @Body() dto: SaveScreeningDto) {
    const userId = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!userId) throw new UnauthorizedException();
    return this.screeningsService.save(userId, dto);
  }

  // riwayat milik user yang login
  @Get('me')
  findMine(@Req() req: any) {
    const userId = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    if (!userId) throw new UnauthorizedException();
    return this.screeningsService.findByUser(userId);
  }

  @Get('bidan')
    @UseGuards(BidanVerifiedGuard)
    @RequirePermissions('screening.read')
    findForBidan(@Req() req: any) {
  }
}