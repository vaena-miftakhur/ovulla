import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Users } from './entities/users-entity.js';
import { UsersController } from './users.controller.js';
import { UsersService } from './users.service.js';
import { PasienController } from './pasien.controller.js';
import { BidanController } from './bidan.controller.js';
import { VerifikasiController } from './verifikasi.controller.js';
import { RegisterBidanController } from './register-bidan.controller.js';
import { PenggunaController } from './pengguna.controller.js';
import { PenggunaService } from './pengguna.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([Users])],
  controllers: [
    UsersController,
    PasienController,
    BidanController,
    VerifikasiController,
    RegisterBidanController,
    PenggunaController,
  ],
  providers: [UsersService, PenggunaService],
  exports: [UsersService],
})
export class UsersModule {}