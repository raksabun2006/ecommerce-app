import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'constants/app_colors.dart';

enum UserRole { guest, customer, staff, manager, admin }

extension UserRoleX on UserRole {
  static UserRole fromRaw(String? role, [List<String>? roles]) {
    final candidates = <String>[
      if (role != null && role.trim().isNotEmpty) role,
      ...?roles,
    ].map(_normalize).toSet();

    if (candidates.contains('ADMIN') || candidates.contains('SUPER_ADMIN')) {
      return UserRole.admin;
    }
    if (candidates.contains('MANAGER')) {
      return UserRole.manager;
    }
    if (candidates.contains('STAFF')) {
      return UserRole.staff;
    }
    if (candidates.contains('CUSTOMER') || candidates.contains('USER')) {
      return UserRole.customer;
    }
    return UserRole.customer;
  }

  static String _normalize(String raw) {
    return raw.trim().toUpperCase().replaceFirst('ROLE_', '');
  }

  bool get isBackoffice =>
      this == UserRole.staff ||
      this == UserRole.manager ||
      this == UserRole.admin;

  bool get canManageOrders => isBackoffice;
  bool get canManageStock => isBackoffice;
  bool get canViewCustomers => isBackoffice;
  bool get canCreateEditProducts =>
      this == UserRole.manager || this == UserRole.admin;
  bool get canDeleteProducts => this == UserRole.admin;
  bool get canManageStaff => this == UserRole.admin;
  bool get canViewReports => this == UserRole.manager || this == UserRole.admin;

  String label({required bool isKhmer}) {
    switch (this) {
      case UserRole.admin:
        return isKhmer ? 'អ្នកគ្រប់គ្រង (Admin)' : 'Admin';
      case UserRole.manager:
        return isKhmer ? 'ប្រធានគ្រប់គ្រង (Manager)' : 'Manager';
      case UserRole.staff:
        return isKhmer ? 'បុគ្គលិក (Staff)' : 'Staff';
      case UserRole.customer:
        return isKhmer ? 'អតិថិជន (Customer)' : 'Customer';
      case UserRole.guest:
        return isKhmer ? 'ភ្ញៀវ (Guest)' : 'Guest';
    }
  }

  Color get badgeColor {
    switch (this) {
      case UserRole.admin:
        return AppColors.crimson;
      case UserRole.manager:
        return const Color(0xFF6D28D9);
      case UserRole.staff:
        return AppColors.gold;
      case UserRole.customer:
        return AppColors.primary;
      case UserRole.guest:
        return AppColors.textMuted;
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.manager:
        return Icons.manage_accounts_rounded;
      case UserRole.staff:
        return Icons.badge_rounded;
      case UserRole.customer:
        return Icons.person_rounded;
      case UserRole.guest:
        return Icons.person_outline_rounded;
    }
  }
}
