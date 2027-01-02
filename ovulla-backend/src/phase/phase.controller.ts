import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseIntPipe,
  Patch,
  Post,
  Put,
  UseGuards,
  UsePipes,
  ValidationPipe,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreatePhaseDto } from './dto/create-phase.dto.js';
import { UpdatePhaseDto } from './dto/update-phase.dto.js';
import { PhaseService } from './phase.service.js';

@Controller('phase')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class PhaseController {
  constructor(private readonly phaseService: PhaseService) {}

  @Get()
  @RequirePermissions('fase.read')
  findAll() {
    return this.phaseService.findAll();
  }

  @Get(':id')
  @RequirePermissions('fase.read')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.phaseService.findOne(id);
  }

  @Post()
  @RequirePermissions('fase.manage')
  create(@Body() dto: CreatePhaseDto) {
    return this.phaseService.create(dto);
  }

  @Put(':id')
  @RequirePermissions('fase.manage')
  update(@Param('id', ParseIntPipe) id: number, @Body() dto: CreatePhaseDto) {
    return this.phaseService.update(id, dto);
  }

  @Patch(':id')
  @RequirePermissions('fase.manage')
  patch(@Param('id', ParseIntPipe) id: number, @Body() dto: UpdatePhaseDto) {
    return this.phaseService.update(id, dto);
  }

  @Delete(':id')
  @RequirePermissions('fase.manage')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.phaseService.remove(id);
  }
}
