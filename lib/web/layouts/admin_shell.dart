import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../providers/admin_provider.dart';
import '../screens/admin/analytics_screen.dart';
import '../screens/admin/announcements_screen.dart';
import '../screens/admin/dashboard_screen.dart';
import '../screens/admin/events_screen.dart';
import '../screens/admin/users_screen.dart';
import '../widgets/admin_dialogs.dart';

/// Responsive shared layout: fixed sidebar on wide screens, drawer on narrow.
/// Navigation is role-based and only mounted for signed-in admins.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminNavItem {
  const _AdminNavItem({
    required this.icon,
    required this.label,
    required this.screen,
  });

  final IconData icon;
  final String label;
  final Widget screen;
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<_AdminNavItem> _items;

  @override
  void initState() {
    super.initState();
    _items = const [
      _AdminNavItem(
        icon: Icons.dashboard_outlined,
        label: 'Dashboard',
        screen: AdminDashboardScreen(),
      ),
      _AdminNavItem(
        icon: Icons.event_outlined,
        label: 'Event Approvals',
        screen: AdminEventsScreen(),
      ),
      _AdminNavItem(
        icon: Icons.people_outline,
        label: 'User Management',
        screen: AdminUsersScreen(),
      ),
      _AdminNavItem(
        icon: Icons.campaign_outlined,
        label: 'Announcements',
        screen: AdminAnnouncementsScreen(),
      ),
      _AdminNavItem(
        icon: Icons.analytics_outlined,
        label: 'Analytics',
        screen: AdminAnalyticsScreen(),
      ),
    ];

    // All dashboard data comes from live Firestore streams.
    context.read<AdminProvider>().start();
  }

  void _select(int index) {
    setState(() => _selectedIndex = index);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> _logout() async {
    final result = await showAdminConfirmDialog(
      context: context,
      title: 'Log out?',
      message: 'You will need to sign in again to access the admin dashboard.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (result?.confirmed != true || !mounted) return;
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final admin = context.watch<AdminProvider>();
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 960;

    final sidebar = _AdminSidebar(
      items: _items,
      selectedIndex: _selectedIndex,
      onSelect: _select,
      onLogout: _logout,
      userName: auth.getUserName(),
      userEmail: auth.user?.email ?? '',
      pendingCount: admin.stats.pendingEvents,
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F8FB),
      drawer: isDesktop ? null : Drawer(child: sidebar),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isDesktop)
              SizedBox(width: 248, child: sidebar),
            Expanded(
              child: Column(
                children: [
                  _AdminTopBar(
                    title: _items[_selectedIndex].label,
                    userName: auth.getUserName(),
                    onMenu: isDesktop
                        ? null
                        : () => _scaffoldKey.currentState?.openDrawer(),
                    onRefresh: admin.refresh,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: KeyedSubtree(
                        key: ValueKey<int>(_selectedIndex),
                        child: _items[_selectedIndex].screen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  final List<_AdminNavItem> items;
  final int selectedIndex;
  final void Function(int) onSelect;
  final Future<void> Function() onLogout;
  final String userName;
  final String userEmail;
  final int pendingCount;

  const _AdminSidebar({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.onLogout,
    required this.userName,
    required this.userEmail,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF17233A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.school_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CampusConnect',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Admin Console',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF2B3A52)),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = index == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onSelect(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF2563EB)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 19,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                            ),
                            if (item.label == 'Event Approvals' &&
                                pendingCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$pendingCount',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? const Color(0xFF2563EB)
                                        : Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFF2B3A52)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: const Color(0xFF334155),
                  child: Text(
                    userName.isEmpty
                        ? 'A'
                        : userName.trim()[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                      Text(
                        userEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xFF94A3B8), fontSize: 10),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onLogout,
                  tooltip: 'Logout',
                  icon: const Icon(Icons.logout_rounded,
                      size: 18, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  final String title;
  final String userName;
  final VoidCallback? onMenu;
  final Future<void> Function() onRefresh;

  const _AdminTopBar({
    required this.title,
    required this.userName,
    required this.onMenu,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE6EAF0))),
      ),
      child: Row(
        children: [
          if (onMenu != null)
            IconButton(
              onPressed: onMenu,
              icon: const Icon(Icons.menu_rounded),
            ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF17233A),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onRefresh,
            tooltip: 'Refresh data',
            icon: const Icon(Icons.refresh_rounded,
                size: 20, color: Color(0xFF64748B)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2F7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 11,
                  backgroundColor: Color(0xFF2563EB),
                  child: Icon(Icons.admin_panel_settings_outlined,
                      size: 13, color: Colors.white),
                ),
                const SizedBox(width: 7),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
