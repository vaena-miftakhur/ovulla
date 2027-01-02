import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  Put,
  Req,
  UseGuards,
  UsePipes,
  ValidationPipe,
  Patch,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreateTransactionsDto } from './dto/create-transactions.dto.js';
import { OnboardingDto } from './dto/onboarding.dto.js';
import { TransactionsService } from './transactions.service.js';
import { IsInt, Max, Min } from 'class-validator';

class SiklusDto {
  @IsInt()
  @Min(21)
  @Max(35)
  lama_siklus: number;

  @IsInt()
  @Min(1)
  @Max(14)
  durasi_menstruasi: number;
}

@Controller('transactions')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class TransactionsController {
  constructor(private readonly transactionsService: TransactionsService) {}

  // cukup login, userId diambil dari token
  @Post('onboarding')
  saveOnboarding(@Req() req: any, @Body() dto: OnboardingDto) {
    return this.transactionsService.saveOnboarding(req.user.id, dto);
  }

  // harus di atas @Get(':id')
  @Get('onboarding')
  getOnboarding(@Req() req: any) {
    return this.transactionsService.getOnboarding(req.user.id);
  }

  @Patch('onboarding')
  updateSiklus(@Req() req: any, @Body() dto: SiklusDto) {
    return this.transactionsService.updateSiklus(
      req.user.id,
      dto.lama_siklus,
      dto.durasi_menstruasi,
    );
  }

  @Get()
  @RequirePermissions('user.manage')
  findAll() {
    return this.transactionsService.findAll();
  }

  @Get(':id')
  @RequirePermissions('user.manage')
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.transactionsService.findOne(id);
  }

  @Post()
  @RequirePermissions('user.manage')
  create(@Body() dto: CreateTransactionsDto) {
    return this.transactionsService.create(dto);
  }

  @Put(':id')
  @RequirePermissions('user.manage')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: CreateTransactionsDto) {
    return this.transactionsService.update(id, dto);
  }

  @Delete(':id')
  @RequirePermissions('user.manage')
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.transactionsService.remove(id);
  }
}