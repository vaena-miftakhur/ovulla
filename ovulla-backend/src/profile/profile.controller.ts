import {
  Body,
  Controller,
  Get,
  Patch,
  Req,
  UseGuards,
  UsePipes,
  ValidationPipe,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { UpdateProfileDto } from '../users/dto/update-profile.dto.js';
import { UpdateUserModeDto } from '../users/dto/update-user-mode.dto.js';
import { UsersService } from '../users/users.service.js';
import { IsString, MinLength } from 'class-validator';

class ChangePasswordDto {
  @IsString()
  kata_sandi_lama: string;

  @IsString()
  @MinLength(8)
  kata_sandi_baru: string;
}

@Controller('profile')
@UseGuards(JwtAuthGuard)
@UsePipes(new ValidationPipe({ whitelist: true, transform: true }))
export class ProfileController {
  constructor(private readonly usersService: UsersService) {}

  @Get()
  getProfile(@Req() req: { user: { id?: string; sub?: string; userId?: string } }) {
    const userId = req.user.id ?? req.user.sub ?? req.user.userId!;
    return this.usersService.getMe(userId);
  }

  @Patch()
  updateProfile(
    @Req() req: { user: { id?: string; sub?: string; userId?: string } },
    @Body() dto: UpdateProfileDto,
  ) {
    const userId = req.user.id ?? req.user.sub ?? req.user.userId!;
    return this.usersService.updateMe(userId, dto);
  }

  @Patch('mode')
  updateMode(
    @Req() req: { user: { id?: string; sub?: string; userId?: string } },
    @Body() dto: UpdateUserModeDto,
  ) {
    const userId = req.user.id ?? req.user.sub ?? req.user.userId!;
    return this.usersService.updateUserMode(userId, dto);
  }

  @Patch('password')
  changePassword(
    @Req() req: { user: { id?: string; sub?: string; userId?: string } },
    @Body() dto: ChangePasswordDto,
  ) {
    const userId = req.user.id ?? req.user.sub ?? req.user.userId!;
    return this.usersService.changePassword(
      userId,
      dto.kata_sandi_lama,
      dto.kata_sandi_baru,
    );
  }
}