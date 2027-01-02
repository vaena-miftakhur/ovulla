import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Story } from './entities/story-entity.js';
import { StoryService } from './story.service.js';
import { StoryController } from './story.controller.js';

@Module({
  imports: [TypeOrmModule.forFeature([Story])],
  providers: [StoryService],
  controllers: [StoryController],
  exports: [StoryService],
})
export class StoryModule {}
