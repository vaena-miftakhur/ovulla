import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator.js';

interface GuardUser {
  permissions?: string[];
  role?: string | { name?: string };
  roles?: Array<string | { name?: string }>;
}

@Injectable()
export class PermissionsGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredPermissions = this.reflector.getAllAndOverride<string[]>(
      PERMISSIONS_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (!requiredPermissions || requiredPermissions.length === 0) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{ user?: GuardUser }>();
    const user = request.user;

    const permissionSet = new Set<string>(user?.permissions ?? []);

    const roleNames = new Set<string>();
    if (typeof user?.role === 'string') {
      roleNames.add(user.role.toLowerCase());
    } else if (user?.role?.name) {
      roleNames.add(user.role.name.toLowerCase());
    }
    for (const r of user?.roles ?? []) {
      if (typeof r === 'string') roleNames.add(r.toLowerCase());
      else if (r?.name) roleNames.add(r.name.toLowerCase());
    }

    // Fallback konsisten jika token lama belum membawa array permissions
    if (roleNames.has('admin') || roleNames.has('bidan')) {
      permissionSet.add('category_story.manage');
    }
    if (roleNames.has('admin')) {
      permissionSet.add('ml_models.manage');
    }

    const hasAllPermissions = requiredPermissions.every((permission) =>
      permissionSet.has(permission),
    );

    if (!hasAllPermissions) {
      throw new ForbiddenException(
        'Kamu tidak memiliki izin untuk mengakses resource ini',
      );
    }

    return true;
  }
}
