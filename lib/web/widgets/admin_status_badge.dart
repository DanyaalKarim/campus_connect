import 'package:flutter/material.dart';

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
        return const AdminStatusBadge(label: 'High', tone: AdminBadgeTone.danger);
      case 'medium':
        return const AdminStatusBadge(label: 'Medium', tone: AdminBadgeTone.warning);
      case 'low':
        return const AdminStatusBadge(label: 'Low', tone: AdminBadgeTone.info);
      default:
        return AdminStatusBadge(
            label: priority.isEmpty ? 'Normal' : _capitalize(priority));
    }
  }

  static String _capitalize(String value) =>
      value[0].toUpperCase() + value.substring(1);

  @override
  Widget build(BuildContext context) {
    final colors = switch (tone) {
      AdminBadgeTone.success => (fg: const Color(0xFF15803D), bg: const Color(0xFFDCFCE7)),
      AdminBadgeTone.warning => (fg: const Color(0xFFB45309), bg: const Color(0xFFFEF3C7)),
      AdminBadgeTone.danger => (fg: const Color(0xFFB91C1C), bg: const Color(0xFFFEE2E2)),
      AdminBadgeTone.info => (fg: const Color(0xFF1D4ED8), bg: const Color(0xFFDBEAFE)),
      AdminBadgeTone.neutral => (fg: const Color(0xFF475569), bg: const Color(0xFFF1F5F9)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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

enum AdminBadgeTone { success, warning, danger, info, neutral }
