import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { RequirePermissions } from '../common/decorators/permissions.decorator.js';
import { PermissionsGuard } from '../common/guards/permissions.guard.js';
import { RolesService } from './roles.service.js';

@Controller('roles')
@UseGuards(JwtAuthGuard, PermissionsGuard)
@RequirePermissions('user.manage')
export class RolesController {
  constructor(private readonly rolesService: RolesService) {}

  // GET /roles -> lihat semua role beserta permission-nya
  @Get()
  findAll() {
    return this.rolesService.findAll();
  }

  // GET /roles/:id/permissions -> lihat permission milik satu role
  @Get(':id/permissions')
  findPermissions(@Param('id', new ParseUUIDPipe()) id: string) {
    return this.rolesService.getPermissions(id);
  }

  // POST /roles/:id/permissions -> pasang permission ke role
  @Post(':id/permissions')
  assignPermission(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body('permissionId', new ParseUUIDPipe()) permissionId: string,
  ) {
    return this.rolesService.assignPermission(id, permissionId);
  }

  // DELETE /roles/:id/permissions/:permissionId -> lepas permission dari role
  @Delete(':id/permissions/:permissionId')
  removePermission(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Param('permissionId', new ParseUUIDPipe()) permissionId: string,
  ) {
    return this.rolesService.removePermission(id, permissionId);
  }
}
