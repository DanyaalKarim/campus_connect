import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../models/admin_user.dart';
import '../../providers/admin_provider.dart';
import '../../theme/admin_theme.dart';
import '../../widgets/admin_dialogs.dart';
import '../../widgets/admin_empty_state.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_status_badge.dart';

/// User list with role and active-state management. The limitation notice is
/// intentionally shown in the UI: Firebase Auth disabling requires a backend.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchController = TextEditingController();
  String _roleFilter = 'all';

  static const _roles = ['all', 'student', 'organizer', 'admin'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final currentUid = context.watch<AuthProvider>().user?.uid;
    final query = _searchController.text.trim().toLowerCase();
    final users = admin.users.where((user) {
      final matchesRole = _roleFilter == 'all' || user.role == _roleFilter;
      final matchesQuery = query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.studentId.toLowerCase().contains(query);
      return matchesRole && matchesQuery;
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
              AdminSpacing.lg, AdminSpacing.lg, AdminSpacing.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdminPageHeader(
                title: 'User management',
                subtitle: 'Manage roles and account status',
              ),
              const SizedBox(height: 16),
              AdminPanel(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search name, email or student ID',
                          prefixIcon: const Icon(Icons.search,
                              size: 18, color: AdminColors.textMuted),
                          filled: true,
                          fillColor: AdminColors.background,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AdminRadii.small),
                            borderSide:
                                const BorderSide(color: AdminColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AdminRadii.small),
                            borderSide:
                                const BorderSide(color: AdminColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AdminRadii.small),
                            borderSide:
                                const BorderSide(color: AdminColors.blue),
                          ),
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final role in _roles)
                          ChoiceChip(
                            label: Text(
                              role == 'all' ? 'All' : role[0].toUpperCase() + role.substring(1),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: _roleFilter == role
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _roleFilter == role
                                    ? AdminColors.blue
                                    : AdminColors.textSecondary,
                              ),
                            ),
                            showCheckmark: false,
                            selected: _roleFilter == role,
                            selectedColor: AdminColors.blueSoft,
                            backgroundColor: AdminColors.background,
                            side: const BorderSide(color: AdminColors.border),
                            onSelected: (_) =>
                                setState(() => _roleFilter = role),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AdminSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AdminColors.blueSoft,
                    borderRadius: BorderRadius.circular(AdminRadii.small),
                    border: Border.all(color: AdminColors.blue.withValues(alpha: 0.25)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline,
                          size: 17, color: AdminColors.blue),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Blocking updates the users.isActive Firestore field; it '
                          'does not disable the Firebase Auth session. Disabling '
                          'sign-in requires an Admin SDK / Cloud Function and '
                          'updated Firestore rules. Your rules must also grant '
                          'admins write access to these fields.',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: AdminColors.navy,
                              height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
                if (admin.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AdminErrorBanner(
                      message: admin.errorMessage!,
                      onDismiss: admin.clearError,
                    ),
                  ),
                Text(
                  '${users.length} user(s)',
                  style: const TextStyle(
                      fontSize: 12, color: AdminColors.textMuted),
                ),
                const SizedBox(height: 12),
                if (users.isEmpty)
                  AdminPanel(
                    child: AdminEmptyState(
                      icon: Icons.people_outline,
                      title: 'No users found',
                      message: 'Try a different filter or search term.',
                    ),
                  )
                else
                  AdminPanel(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    child: Column(
                      children: [
                        for (final user in users)
                          _UserRow(
                            user: user,
                            isActing: admin.isActing,
                            isSelf: user.uid == currentUid,
                            onToggleActive: () =>
                                _toggleActive(context, admin, user),
                            onRoleChanged: (role) =>
                                _changeRole(context, admin, user, role),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleActive(
    BuildContext context,
    AdminProvider admin,
    AdminUser user,
  ) async {
    final next = !user.isActive;
    final result = await showAdminConfirmDialog(
      context: context,
      title: next ? 'Unblock user?' : 'Block user?',
      message: next
          ? '${user.name} will be marked active again.'
          : '${user.name} will be marked inactive in Firestore. This does not '
              'end an existing Firebase Auth session.',
      confirmLabel: next ? 'Unblock' : 'Block',
      destructive: !next,
    );
    if (result?.confirmed != true) return;
    final error = await admin.setUserActive(user.uid, next);
    if (error == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(next ? 'User unblocked' : 'User blocked')),
      );
    }
  }

  Future<void> _changeRole(
    BuildContext context,
    AdminProvider admin,
    AdminUser user,
    String role,
  ) async {
    if (role == user.role) return;
    final result = await showAdminConfirmDialog(
      context: context,
      title: 'Change role?',
      message: '${user.name} will become a $role.',
      confirmLabel: 'Change role',
      destructive: role == 'admin',
    );
    if (result?.confirmed != true) return;
    final error = await admin.setUserRole(user.uid, role);
    if (error == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Role updated to $role')),
      );
    }
  }
}

class _UserRow extends StatelessWidget {
  final AdminUser user;
  final bool isActing;
  final bool isSelf;
  final VoidCallback onToggleActive;
  final void Function(String) onRoleChanged;

  const _UserRow({
    required this.user,
    required this.isActing,
    required this.isSelf,
    required this.onToggleActive,
    required this.onRoleChanged,
  });

  Color get _avatarTint {
    switch (user.role) {
      case 'admin':
        return AdminColors.purpleSoft;
      case 'organizer':
        return AdminColors.pinkSoft;
      default:
        return AdminColors.blueSoft;
    }
  }

  Color get _avatarColor {
    switch (user.role) {
      case 'admin':
        return AdminColors.purple;
      case 'organizer':
        return AdminColors.pink;
      default:
        return AdminColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AdminColors.lightGrey)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          SizedBox(
            width: 260,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: _avatarTint,
                  child: Text(
                    user.initials,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _avatarColor),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name.isEmpty ? 'Unnamed user' : user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AdminColors.navy),
                            ),
                          ),
                          if (isSelf) ...[
                            const SizedBox(width: 6),
                            const AdminStatusBadge(
                                label: 'You', tone: AdminBadgeTone.info),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, color: AdminColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 130,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ID',
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textMuted)),
                const SizedBox(height: 3),
                Text(
                  user.studentId.isEmpty ? '—' : user.studentId,
                  style: const TextStyle(
                      fontSize: 12, color: AdminColors.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<String>(
              initialValue: const ['student', 'organizer', 'admin']
                      .contains(user.role)
                  ? user.role
                  : 'student',
              isDense: true,
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AdminRadii.small),
                  borderSide: const BorderSide(color: AdminColors.border),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'student', child: Text('Student')),
                DropdownMenuItem(value: 'organizer', child: Text('Organizer')),
                DropdownMenuItem(value: 'admin', child: Text('Admin')),
              ],
              onChanged: (isActing || isSelf)
                  ? null
                  : (value) {
                      if (value != null) onRoleChanged(value);
                    },
            ),
          ),
          SizedBox(
            width: 100,
            child: AdminStatusBadge(
              label: user.isActive ? 'Active' : 'Blocked',
              tone: user.isActive
                  ? AdminBadgeTone.success
                  : AdminBadgeTone.danger,
            ),
          ),
          SizedBox(
            width: 110,
            child: OutlinedButton(
              onPressed: (isActing || isSelf) ? null : onToggleActive,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 34),
                foregroundColor:
                    user.isActive ? AdminColors.danger : AdminColors.green,
                side: BorderSide(
                    color: user.isActive
                        ? AdminColors.danger.withValues(alpha: 0.4)
                        : AdminColors.green.withValues(alpha: 0.5)),
                textStyle: const TextStyle(fontSize: 11.5),
              ),
              child: Text(user.isActive ? 'Block' : 'Unblock'),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              user.formattedCreatedAt,
              style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
