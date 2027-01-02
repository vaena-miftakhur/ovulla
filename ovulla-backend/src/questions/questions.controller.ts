import { Body, Controller, Delete, Get, Param, ParseIntPipe, Post, Put, UseGuards, UsePipes, ValidationPipe } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CreateQuestionsDto } from './dto/create-questions.dto.js';
import { QuestionsService } from './questions.service.js';

@Controller('questions')
@UseGuards(JwtAuthGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class QuestionsController {
  constructor(private readonly questionsService: QuestionsService) {}

  // semua yang login boleh membaca (dipakai APK)
  @Get()
  findAll() {
    return this.questionsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.questionsService.findOne(id);
  }

  // ubah data hanya admin
  @Post()
  @UseGuards(PermissionsGuard)
  @RequirePermissions('user.manage')
  create(@Body() dto: CreateQuestionsDto) {
    return this.questionsService.create(dto);
  }

  @Put(':id')
  @UseGuards(PermissionsGuard)
  @RequirePermissions('user.manage')
  update(@Param('id', ParseIntPipe) id: number, @Body() dto: CreateQuestionsDto) {
    return this.questionsService.update(id, dto);
  }

  @Delete(':id')
  @UseGuards(PermissionsGuard)
  @RequirePermissions('user.manage')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.questionsService.remove(id);
  }
}