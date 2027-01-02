import {
  Injectable,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { DataSource } from 'typeorm';

@Injectable()
export class RolesService {
  constructor(private readonly dataSource: DataSource) {}

  async findAll() {
    const roles = await this.dataSource.query(
      `SELECT id, name, description, "isActive", created_at, updated_at
       FROM roles
       WHERE deleted_at IS NULL
       ORDER BY name ASC`,
    );

    const permissions = await this.dataSource.query(
      `SELECT rp.role_id, p.id, p.name, p.description, p."isActive"
       FROM role_permissions rp
       JOIN permissions p ON p.id = rp.permission_id
       WHERE p.deleted_at IS NULL`,
    );

    const map = new Map<string, any[]>();
    for (const row of permissions) {
      const list = map.get(row.role_id) ?? [];
      list.push({
        id: row.id,
        name: row.name,
        description: row.description,
        isActive: row.isActive,
      });
      map.set(row.role_id, list);
    }

    return roles.map((r: any) => ({
      ...r,
      permissions: map.get(r.id) ?? [],
    }));
  }

  async getPermissions(roleId: string) {
    await this.ensureRoleExists(roleId);

    return this.dataSource.query(
      `SELECT p.id, p.name, p.description, p."isActive"
       FROM role_permissions rp
       JOIN permissions p ON p.id = rp.permission_id
       WHERE rp.role_id = $1 AND p.deleted_at IS NULL
       ORDER BY p.name ASC`,
      [roleId],
    );
  }

  async assignPermission(roleId: string, permissionId: string) {
    await this.ensureRoleExists(roleId);
    await this.ensurePermissionExists(permissionId);

    const existing = await this.dataSource.query(
      `SELECT 1 FROM role_permissions WHERE role_id = $1 AND permission_id = $2`,
      [roleId, permissionId],
    );
    if (existing.length > 0) {
      throw new ConflictException('Permission sudah terpasang pada role ini');
    }

    await this.dataSource.query(
      `INSERT INTO role_permissions (role_id, permission_id) VALUES ($1, $2)`,
      [roleId, permissionId],
    );

    return {
      message: 'Permission berhasil ditambahkan ke role',
      roleId,
      permissionId,
    };
  }

  async removePermission(roleId: string, permissionId: string) {
    await this.ensureRoleExists(roleId);

    const result = await this.dataSource.query(
      `DELETE FROM role_permissions
       WHERE role_id = $1 AND permission_id = $2
       RETURNING role_id, permission_id`,
      [roleId, permissionId],
    );

    if (result.length === 0) {
      throw new NotFoundException('Relasi role_permissions tidak ditemukan');
    }

    return {
      message: 'Permission berhasil dilepas dari role',
      roleId,
      permissionId,
    };
  }

  private async ensureRoleExists(roleId: string) {
    const rows = await this.dataSource.query(
      `SELECT id FROM roles WHERE id = $1 AND deleted_at IS NULL`,
      [roleId],
    );
    if (rows.length === 0) {
      throw new NotFoundException('Role tidak ditemukan');
    }
  }

  private async ensurePermissionExists(permissionId: string) {
    const rows = await this.dataSource.query(
      `SELECT id FROM permissions WHERE id = $1 AND deleted_at IS NULL`,
      [permissionId],
    );
    if (rows.length === 0) {
      throw new NotFoundException('Permission tidak ditemukan');
    }
  }
}
