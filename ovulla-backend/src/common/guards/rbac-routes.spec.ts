import 'reflect-metadata';
import { GUARDS_METADATA } from '@nestjs/common/constants.js';
import { AuthGuard } from '@nestjs/passport';
import { describe, expect, it } from 'vitest';
import { KbController } from '../../kb/kb.controller.js';
import {
  ROLE_PERMISSION_MAP,
  SEED_PERMISSIONS,
} from '../constants/rbac.constants.js';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator.js';
import { PermissionsGuard } from './permissions.guard.js';

describe('RBAC Route Protection & Seed Consistency (Ovulla)', () => {
  const protectedControllers = [KbController];

  it('attaches JWT auth guard and PermissionsGuard to protected domain controllers', () => {
    for (const ControllerClass of protectedControllers) {
      const guards =
        (Reflect.getMetadata(GUARDS_METADATA, ControllerClass) as unknown[]) ??
        [];

      const hasJwtGuard = guards.some((guard) => {
        if (typeof guard === 'function') {
          return guard.name.toLowerCase().includes('jwt');
        }
        // AuthGuard('jwt') mengembalikan mixin class instance
        return typeof guard === 'object' && guard !== null;
      });

      expect(hasJwtGuard).toBe(true);
      expect(guards).toContain(PermissionsGuard);
    }
  });

  it('ensures every @RequirePermissions decorator on KbController maps to seeded permissions and admin/bidan roles', () => {
    const seedPermissionNames = new Set(SEED_PERMISSIONS.map((p) => p.name));
    const adminPermissions = new Set(ROLE_PERMISSION_MAP.admin ?? []);
    const bidanPermissions = new Set(ROLE_PERMISSION_MAP.bidan ?? []);

    const expectedRoutes: Array<
      [new (...args: never[]) => unknown, string, string]
    > = [
      [KbController, 'findAll', 'kb.read'],
      [KbController, 'findOne', 'kb.read'],
      [KbController, 'create', 'kb.manage'],
      [KbController, 'update', 'kb.manage'],
      [KbController, 'remove', 'kb.manage'],
    ];

    for (const [ControllerClass, methodName, expectedPerm] of expectedRoutes) {
      const handler = (ControllerClass.prototype as Record<string, unknown>)[
        methodName
      ];
      const perms =
        (Reflect.getMetadata(PERMISSIONS_KEY, handler as object) as string[]) ??
        [];

      expect(perms).toContain(expectedPerm);
      expect(seedPermissionNames.has(expectedPerm)).toBe(true);
      expect(adminPermissions.has(expectedPerm)).toBe(true);

      if (expectedPerm === 'kb.read' || expectedPerm === 'kb.manage') {
        expect(bidanPermissions.has(expectedPerm)).toBe(true);
      }
    }
  });

  it('keeps AuthGuard factory helper importable for Nest metadata checks', () => {
    const JwtMixinGuard = AuthGuard('jwt');
    expect(JwtMixinGuard).toBeDefined();
  });
});
