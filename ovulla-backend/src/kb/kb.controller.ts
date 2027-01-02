import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseIntPipe,
  Post,
  Put,
  Req,
  UseGuards,
  UsePipes,
  ValidationPipe,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreateKbDto } from './dto/create-kb.dto.js';
import { KbService } from './kb.service.js';

@Controller('kb')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class KbController {
  constructor(private readonly kbService: KbService) {}

  @Get()
  @RequirePermissions('kb.read')
  findAll() {
    return this.kbService.findAll();
  }

  @Get(':id')
  @RequirePermissions('kb.read')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.kbService.findOne(id);
  }

  @Post()
  @RequirePermissions('kb.manage')
  create(@Body() dto: CreateKbDto, @Req() req: any) {
    const userId = req.user?.userId ?? req.user?.sub ?? req.user?.id;
    return this.kbService.create(dto, userId);
  }

  @Put(':id')
  @RequirePermissions('kb.manage')
  update(@Param('id', ParseIntPipe) id: number, @Body() dto: CreateKbDto) {
    return this.kbService.update(id, dto);
  }

  @Delete(':id')
  @RequirePermissions('kb.manage')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.kbService.remove(id);
  }
}
