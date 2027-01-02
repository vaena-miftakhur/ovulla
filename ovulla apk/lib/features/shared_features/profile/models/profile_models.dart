import 'package:flutter/material.dart';

class ProfileMenuItem {
  final String id;
  final String title;
  final IconData icon;
  final String? trailingText;
  final bool isDestructive;
  final VoidCallback onTap;

  const ProfileMenuItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.onTap,
    this.trailingText,
    this.isDestructive = false,
  });
}

class ReminderItem {
  final String id;
  final String title;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  const ReminderItem({
    required this.id,
    required this.title,
    required this.isEnabled,
    required this.onChanged,
  });
}