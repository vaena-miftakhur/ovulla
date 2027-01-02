import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Users } from '../users/entities/users-entity.js';
import { RekomendasiKb } from './entities/rekomendasi-kb.entity.js';
import { RekomendasiKbController } from './rekomendasi-kb.controller.js';
import { RekomendasiKbService } from './rekomendasi-kb.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([RekomendasiKb, Users])],
  controllers: [RekomendasiKbController],
  providers: [RekomendasiKbService],
})
export class RekomendasiKbModule {}