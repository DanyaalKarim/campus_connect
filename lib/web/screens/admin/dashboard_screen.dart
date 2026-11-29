import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/event_model.dart';
import '../../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/admin_charts.dart';
import '../../widgets/admin_empty_state.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_stat_card.dart';
import 'event_details_screen.dart';

/// Overview screen: all figures derive from live Firestore streams.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final auth = context.watch<AuthProvider>();
    final stats = admin.stats;
    final width = MediaQuery.of(context).size.width;

    if (admin.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Loading dashboard…',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, ${auth.getUserName()}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF17233A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Here is what is happening across CampusConnect today.',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 18),
          if (admin.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: AdminErrorBanner(
                message: admin.errorMessage!,
                onDismiss: admin.clearError,
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = width < 640
                  ? constraints.maxWidth
                  : width < 1200
                      ? (constraints.maxWidth - 16) / 2
                      : (constraints.maxWidth - 48) / 4;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Total users',
                      value: '${stats.totalUsers}',
                      subtitle: '${stats.activeUsers} active',
                      icon: Icons.people_alt_outlined,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Total events',
                      value: '${stats.totalEvents}',
                      subtitle: '${stats.approvedEvents} approved',
                      icon: Icons.event_available_outlined,
                      color: const Color(0xFF7C3AED),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Pending approvals',
                      value: '${stats.pendingEvents}',
                      subtitle: 'Need your review',
                      icon: Icons.pending_actions_outlined,
                      color: const Color(0xFFF59E0B),
                      onTap: stats.pendingEvents > 0
                          ? () => _openFirstPending(context, admin)
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Registrations',
                      value: '${stats.totalRegistrations}',
                      subtitle: '${stats.formattedAttendanceRate} attendance',
                      icon: Icons.how_to_reg_outlined,
                      color: const Color(0xFF059669),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = width < 1000
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 20) / 2;
              return Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  SizedBox(
                    width: panelWidth,
                    child: _PendingEventsPanel(
                      events: admin.pendingEvents.take(5).toList(),
                      totalPending: stats.pendingEvents,
                      onOpen: (eventId) {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              AdminEventDetailsScreen(eventId: eventId),
                        ));
                      },
                    ),
                  ),
                  SizedBox(
                    width: panelWidth,
                    child: AdminPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AdminPanelHeader(
                            title: 'User breakdown',
                            subtitle: 'Roles across the platform',
                          ),
                          const SizedBox(height: 18),
                          AdminDonutChart(
                            labels: const ['Students', 'Organizers', 'Admins'],
                            values: [
                              stats.students,
                              stats.organizers,
                              stats.admins,
                            ],
                            colors: const [
                              Color(0xFF2563EB),
                              Color(0xFF7C3AED),
                              Color(0xFF059669),
                            ],
                            centerLabel: 'users',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _openFirstPending(BuildContext context, AdminProvider admin) {
    final first = admin.pendingEvents.first;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AdminEventDetailsScreen(eventId: first.eventId),
    ));
  }
}

class _PendingEventsPanel extends StatelessWidget {
  final List<EventModel> events;
  final int totalPending;
  final void Function(String) onOpen;

  const _PendingEventsPanel({
    required this.events,
    required this.totalPending,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPanelHeader(
            title: 'Pending event approvals',
            subtitle: totalPending == 0
                ? 'Nothing waiting for review'
                : '$totalPending event(s) waiting for review',
          ),
          const SizedBox(height: 14),
          if (events.isEmpty)
            const AdminEmptyState(
              icon: Icons.check_circle_outline,
              title: 'All caught up',
              message: 'No events are waiting for approval right now.',
            )
          else
            for (final event in events)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Icon(Icons.event_outlined,
                        size: 18, color: Color(0xFFB45309)),
                  ),
                  title: Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${event.organizerName} · ${event.formattedDate}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () => onOpen(event.eventId),
                ),
              ),
        ],
      ),
    );
  }
}
