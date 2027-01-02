import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ArtikelController } from './artikel.controller.js';
import { ArtikelService } from './artikel.service.js';
import { Artikel } from './entities/artikel-entity.js';

@Module({
  imports: [TypeOrmModule.forFeature([Artikel])],
  controllers: [ArtikelController],
  providers: [ArtikelService],
  exports: [ArtikelService],
})
export class ArtikelModule {}
