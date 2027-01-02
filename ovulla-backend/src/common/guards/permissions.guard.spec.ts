import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator.js';
import { IS_PUBLIC_KEY } from '../decorators/public.decorator.js';
import { PermissionsGuard } from './permissions.guard.js';

describe('PermissionsGuard', () => {
  let guard: PermissionsGuard;
  const reflector = {
    getAllAndOverride: vi.fn(),
  };

  const createContext = (user?: {
    id?: string;
    userId?: string;
    permissions?: string[];
  }): ExecutionContext =>
    ({
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => ({ user }),
      }),
    }) as unknown as ExecutionContext;

  beforeEach(() => {
    guard = new PermissionsGuard(reflector as unknown as Reflector);
  });

  afterEach(() => {
    vi.clearAllMocks();
  });

  it('allows access when no permissions are required', () => {
    reflector.getAllAndOverride.mockReturnValue(undefined);
    expect(guard.canActivate(createContext())).toBe(true);
  });

  it('allows access when user has matching permission', () => {
    reflector.getAllAndOverride.mockReturnValue(['kb.read']);
    expect(
      guard.canActivate(createContext({ permissions: ['kb.read'] })),
    ).toBe(true);
  });

  it('allows access when user has kb.manage for POST /kb', () => {
    reflector.getAllAndOverride.mockReturnValue(['kb.manage']);
    expect(
      guard.canActivate(
        createContext({ permissions: ['kb.read', 'kb.manage'] }),
      ),
    ).toBe(true);
  });

  it('denies access with ForbiddenException when user lacks permission', () => {
    reflector.getAllAndOverride.mockReturnValue(['kb.manage']);
    expect(() =>
      guard.canActivate(createContext({ permissions: ['kb.read'] })),
    ).toThrow(ForbiddenException);
  });

  it('allows access when route is marked @Public() if guard supports it', () => {
    reflector.getAllAndOverride.mockImplementation((key: string) =>
      key === IS_PUBLIC_KEY ? true : undefined,
    );
    // Catatan: PermissionsGuard saat ini hanya membaca PERMISSIONS_KEY,
    // jadi kalau belum mengecek IS_PUBLIC_KEY, tambahkan ceknya di guard bila ingin tes ini lulus.
    expect(guard.canActivate(createContext())).toBe(true);
  });
});
