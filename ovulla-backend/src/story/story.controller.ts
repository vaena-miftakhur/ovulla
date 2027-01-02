import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseIntPipe,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { StoryService } from './story.service.js';
import type { UpdateStoryInput } from './story.service.js';
import { CreateStoryDto } from './dto/create-story.dto.js';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { Public } from '../common/decorators/public.decorator.js';

interface AuthenticatedRequest {
  user?: {
    sub?: string;
    id?: string;
  };
}

@Controller('story')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class StoryController {
  constructor(private readonly storyService: StoryService) {}

  @Public()
  @Get()
  findAll(
    @Query('category_id', new ParseIntPipe({ optional: true }))
    categoryId?: number,
  ) {
    return this.storyService.findAll(categoryId);
  }

  @Public()
  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.storyService.findOne(id);
  }

  @Post()
  create(@Body() dto: CreateStoryDto, @Req() req: AuthenticatedRequest) {
    const userId = req.user?.sub ?? req.user?.id;
    return this.storyService.create(dto, userId);
  }

  @Patch(':id')
  @RequirePermissions('category_story.manage')
  update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateStoryInput,
  ) {
    return this.storyService.update(id, dto);
  }

  @Delete(':id')
  @RequirePermissions('category_story.manage')
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.storyService.remove(id);
  }
}
