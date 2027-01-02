import { Body, Controller, Post, ValidationPipe } from '@nestjs/common';
import { RegisterBidanDto } from './dto/register-bidan.dto.js';
import { UsersService } from './users.service.js';

@Controller('register-bidan')
export class RegisterBidanController {
  constructor(private readonly usersService: UsersService) {}

  @Post()
  register(@Body(new ValidationPipe({ whitelist: true })) dto: RegisterBidanDto) {
    return this.usersService.registerBidan(dto);
  }
}