export interface SeedPermissionDefinition {
  name: string;
  description: string;
}

export interface SeedRoleDefinition {
  name: string;
  description: string;
}

export const DEFAULT_USER_ROLE = 'user';

export const SEED_PERMISSIONS: SeedPermissionDefinition[] = [
  // KB / Kontrasepsi
  { name: 'kb.read', description: 'Melihat daftar dan detail data KB' },
  { name: 'kb.manage', description: 'Membuat, mengubah, dan menghapus data KB' },

  // Fase / Siklus
  { name: 'fase.read', description: 'Melihat daftar dan detail data fase' },
  { name: 'fase.manage', description: 'Membuat, mengubah, dan menghapus data fase' },

  // Category Story / Edukasi
  { name: 'category_story.read', description: 'Melihat kategori cerita' },
  { name: 'category_story.manage', description: 'Mengelola kategori cerita' },

  // Administrasi Sistem & RBAC
  { name: 'user.manage', description: 'Mengelola pengguna dan assignment role' },
  { name: 'role.manage', description: 'Mengelola role dan permission' },
  { name: 'permission.manage', description: 'Mengelola daftar permission' },
];

export const SEED_ROLES: SeedRoleDefinition[] = [
  {
    name: 'admin',
    description: 'Administrator dengan akses penuh ke seluruh sistem',
  },
  {
    name: 'bidan',
    description: 'Tenaga kesehatan untuk mengelola layanan, fase, dan data KB',
  },
  {
    name: 'user',
    description: 'Pengguna terdaftar dengan akses baca dasar',
  },
];

export const ROLE_PERMISSION_MAP: Record<string, string[]> = {
  admin: SEED_PERMISSIONS.map((p) => p.name),
  bidan: [
    'kb.read',
    'kb.manage',
    'fase.read',
    'fase.manage',
    'category_story.read',
    'category_story.manage',
  ],
  user: [
    'kb.read',
    'fase.read',
    'category_story.read',
  ],
};
