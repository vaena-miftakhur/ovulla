import { Injectable } from '@nestjs/common';
import { UpdateUserModeDto } from '../users/dto/update-user-mode.dto.js';
import { UsersService } from '../users/users.service.js';

@Injectable()
export class ProfileService {
  constructor(private readonly usersService: UsersService) {}

  getProfile(userId: string) {
    return this.usersService.getMe(userId);
  }

  updateMode(userId: string, dto: UpdateUserModeDto) {
    return this.usersService.updateUserMode(userId, dto);
  }
}
