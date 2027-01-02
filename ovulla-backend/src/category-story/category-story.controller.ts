import {
  Body,
  Controller,
  Get,
  ParseIntPipe,
  Param,
  Post,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { Public } from '../common/decorators/public.decorator.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { CategoryStoryService } from './category-story.service.js';
import { CreateCategoryStoryDto } from './dto/create-category-story.dto.js';

@Controller('category-story')
export class CategoryStoryController {
  constructor(private readonly categoryStoryService: CategoryStoryService) {}

  @Public()
  @Get()
  findAll() {
    return this.categoryStoryService.findAll();
  }

  @Public()
  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.categoryStoryService.findOne(id);
  }

  @UseGuards(JwtAuthGuard, PermissionsGuard)
  @RequirePermissions('category_story.manage')
  @Post()
  create(@Body() dto: CreateCategoryStoryDto) {
    return this.categoryStoryService.create(dto);
  }
}
