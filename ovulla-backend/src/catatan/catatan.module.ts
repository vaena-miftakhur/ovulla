import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Users } from '../users/entities/users-entity.js';
import { CatatanController } from './catatan.controller.js';
import { CatatanService } from './catatan.service.js';
import { Catatan } from './entities/catatan-entity.js';

@Module({
  imports: [TypeOrmModule.forFeature([Catatan, Users])],
  controllers: [CatatanController],
  providers: [CatatanService],
})
export class CatatanModule {}