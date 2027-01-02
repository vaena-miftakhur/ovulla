import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common';
import { DataSource } from 'typeorm';
import { Users } from '../../users/entities/users-entity.js';

@Injectable()
export class BidanVerifiedGuard implements CanActivate {
  constructor(private readonly dataSource: DataSource) {}

  async canActivate(context: ExecutionContext) {
    const { user } = context.switchToHttp().getRequest();
    const id = user?.userId ?? user?.sub ?? user?.id;

    const ok = id && (await this.dataSource.getRepository(Users).existsBy({ id, isVerified: true }));
    if (!ok) throw new ForbiddenException('Akun bidan belum disetujui admin');
    return true;
  }
}