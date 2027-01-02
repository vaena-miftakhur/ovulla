import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Users } from '../users/entities/users-entity.js';
import { Konsultasi } from './entities/konsultasi.entity.js';
import { KonsultasiController } from './konsultasi.controller.js';
import { KonsultasiService } from './konsultasi.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([Konsultasi, Users])],
  controllers: [KonsultasiController],
  providers: [KonsultasiService],
})
export class KonsultasiModule {}