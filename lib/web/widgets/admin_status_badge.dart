import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';

/// Small coloured badge for event status, priority and user roles.
class AdminStatusBadge extends StatelessWidget {
  final String label;
  final AdminBadgeTone tone;

  const AdminStatusBadge({
    super.key,
    required this.label,
    this.tone = AdminBadgeTone.neutral,
  });

  factory AdminStatusBadge.event(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AdminStatusBadge(
            label: status.isEmpty ? '—' : _capitalize(status),
            tone: AdminBadgeTone.success);
      case 'pending':
        return AdminStatusBadge(
            label: status.isEmpty ? '—' : _capitalize(status),
            tone: AdminBadgeTone.warning);
      case 'rejected':
        return AdminStatusBadge(
            label: status.isEmpty ? '—' : _capitalize(status),
            tone: AdminBadgeTone.danger);
      default:
        return AdminStatusBadge(
            label: status.isEmpty ? '—' : _capitalize(status));
    }
  }

  factory AdminStatusBadge.priority(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const AdminStatusBadge(
            label: 'High', tone: AdminBadgeTone.danger);
      case 'medium':
        return const AdminStatusBadge(
            label: 'Medium', tone: AdminBadgeTone.warning);
      case 'low':
        return const AdminStatusBadge(label: 'Low', tone: AdminBadgeTone.info);
      default:
        return AdminStatusBadge(
            label: priority.isEmpty ? 'Normal' : _capitalize(priority));
    }
  }

  factory AdminStatusBadge.role(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return const AdminStatusBadge(label: 'Admin', tone: AdminBadgeTone.purple);
      case 'organizer':
        return const AdminStatusBadge(
            label: 'Organizer', tone: AdminBadgeTone.pink);
      case 'student':
        return const AdminStatusBadge(label: 'Student', tone: AdminBadgeTone.info);
      default:
        return AdminStatusBadge(
            label: role.isEmpty ? 'Unknown' : _capitalize(role));
    }
  }

  static String _capitalize(String value) =>
      value[0].toUpperCase() + value.substring(1);

  @override
  Widget build(BuildContext context) {
    final colors = switch (tone) {
      AdminBadgeTone.success => (
          fg: AdminColors.green,
          bg: AdminColors.greenSoft
        ),
      AdminBadgeTone.warning => (
          fg: const Color(0xFFC96A00),
          bg: AdminColors.orangeSoft
        ),
      AdminBadgeTone.danger => (fg: AdminColors.danger, bg: AdminColors.dangerSoft),
      AdminBadgeTone.info => (fg: AdminColors.blue, bg: AdminColors.blueSoft),
      AdminBadgeTone.purple => (fg: AdminColors.purple, bg: AdminColors.purpleSoft),
      AdminBadgeTone.pink => (fg: AdminColors.pink, bg: AdminColors.pinkSoft),
      AdminBadgeTone.neutral => (
          fg: AdminColors.textSecondary,
          bg: AdminColors.lightGrey
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: colors.fg,
        ),
      ),
    );
  }
}

enum AdminBadgeTone {
  success,
  warning,
  danger,
  info,
  purple,
  pink,
  neutral
}
