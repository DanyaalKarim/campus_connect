import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/event_model.dart';
import '../../providers/admin_provider.dart';
import '../../theme/admin_theme.dart';
import '../../widgets/admin_charts.dart';
import '../../widgets/admin_empty_state.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_line_chart.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_stat_card.dart';
import 'event_details_screen.dart';

/// Overview screen: all figures derive from live Firestore streams.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final stats = admin.stats;
    final width = MediaQuery.of(context).size.width;

    if (admin.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AdminColors.blue),
            SizedBox(height: 14),
            Text('Loading dashboard…',
                style: TextStyle(fontSize: 13, color: AdminColors.textMuted)),
          ],
        ),
      );
    }

    final trend = _EventTrend(admin.events);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminPageHeader(
            title: 'Dashboard overview',
            subtitle: 'Live platform activity across CampusConnect',
          ),
          if (admin.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: AdminErrorBanner(
                message: admin.errorMessage!,
                onDismiss: admin.clearError,
              ),
            ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = width < 640
                  ? constraints.maxWidth
                  : width < 1100
                      ? (constraints.maxWidth - 16) / 2
                      : (constraints.maxWidth - 32) / 3;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Total Users',
                      value: '${stats.totalUsers}',
                      subtitle: '${stats.activeUsers} active',
                      icon: Icons.people_alt_outlined,
                      color: AdminColors.blue,
                      tint: AdminColors.blueSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Total Students',
                      value: '${stats.students}',
                      subtitle: '${stats.blockedUsers} blocked',
                      icon: Icons.school_outlined,
                      color: AdminColors.purple,
                      tint: AdminColors.purpleSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Total Organizers',
                      value: '${stats.organizers}',
                      subtitle: '${stats.admins} administrators',
                      icon: Icons.event_note_outlined,
                      color: AdminColors.pink,
                      tint: AdminColors.pinkSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Total Events',
                      value: '${stats.totalEvents}',
                      subtitle: '${stats.rejectedEvents} rejected',
                      icon: Icons.event_outlined,
                      color: AdminColors.blue,
                      tint: AdminColors.blueSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Pending Events',
                      value: '${stats.pendingEvents}',
                      subtitle: 'Need your review',
                      icon: Icons.pending_actions_outlined,
                      color: AdminColors.orange,
                      tint: AdminColors.orangeSoft,
                      onTap: stats.pendingEvents > 0
                          ? () => _openFirstPending(context, admin)
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Approved Events',
                      value: '${stats.approvedEvents}',
                      subtitle: 'Visible to students',
                      icon: Icons.event_available_outlined,
                      color: AdminColors.green,
                      tint: AdminColors.greenSoft,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Event statistics over time — derived from event createdAt fields.
          AdminPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminPanelHeader(
                  title: 'Event statistics',
                  subtitle: 'Events submitted over the last 6 months',
                  actions: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AdminColors.blueSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Last 6 months',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AdminColors.blue),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AdminLineChart(
                  labels: trend.labels,
                  series: trend.series,
                ),
              ],
            ),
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
                            title: 'User statistics',
                            subtitle: 'Students, organizers and administrators',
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
                              AdminColors.blue,
                              AdminColors.purple,
                              AdminColors.pink,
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
                    child: AdminPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AdminPanelHeader(
                            title: 'Event status distribution',
                            subtitle: 'Approval pipeline overview',
                          ),
                          const SizedBox(height: 18),
                          AdminDonutChart(
                            labels: const ['Approved', 'Pending', 'Rejected'],
                            values: [
                              stats.approvedEvents,
                              stats.pendingEvents,
                              stats.rejectedEvents,
                            ],
                            colors: const [
                              AdminColors.green,
                              AdminColors.orange,
                              AdminColors.danger,
                            ],
                            centerLabel: 'events',
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: panelWidth,
                    child: AdminPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AdminPanelHeader(
                            title: 'Attendance statistics',
                            subtitle: 'Registrations vs. recorded attendance',
                          ),
                          const SizedBox(height: 20),
                          AdminBarChart(
                            data: {
                              'Registrations': stats.totalRegistrations,
                              'Attendance records': stats.totalAttendance,
                              'Present': stats.presentAttendance,
                            },
                            colors: const [
                              AdminColors.blue,
                              AdminColors.purple,
                              AdminColors.green,
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Attendance rate: ${stats.formattedAttendanceRate}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AdminColors.textMuted,
                            ),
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

/// Monthly breakdown built only from existing event records.
class _EventTrend {
  static const int _months = 6;
  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  late final List<String> labels;
  late final List<AdminLineSeries> series;

  _EventTrend(List<EventModel> events) {
    final now = DateTime.now();
    labels = List.generate(_months, (index) {
      final date = DateTime(now.year, now.month - (_months - 1 - index), 1);
      return _monthNames[date.month - 1];
    });

    final totals = List<int>.filled(_months, 0);
    final approved = List<int>.filled(_months, 0);
    final pending = List<int>.filled(_months, 0);

    for (final event in events) {
      final offset = (now.year - event.createdAt.year) * 12 +
          now.month -
          event.createdAt.month;
      if (offset < 0 || offset >= _months) continue;
      final index = _months - 1 - offset;
      totals[index] += 1;
      if (event.status == 'approved') approved[index] += 1;
      if (event.status == 'pending') pending[index] += 1;
    }

    series = [
      AdminLineSeries(
        name: 'Total events',
        color: AdminColors.blue,
        values: totals.map((v) => v.toDouble()).toList(),
      ),
      AdminLineSeries(
        name: 'Approved',
        color: AdminColors.green,
        values: approved.map((v) => v.toDouble()).toList(),
      ),
      AdminLineSeries(
        name: 'Pending',
        color: AdminColors.orange,
        values: pending.map((v) => v.toDouble()).toList(),
      ),
    ];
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
      accent: AdminColors.orange,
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
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AdminColors.orangeSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.event_outlined,
                        size: 18, color: AdminColors.orange),
                  ),
                  title: Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.navy),
                  ),
                  subtitle: Text(
                    '${event.organizerName} · ${event.formattedDate}',
                    style: const TextStyle(
                        fontSize: 11, color: AdminColors.textMuted),
                  ),
                  trailing: const Icon(Icons.chevron_right,
                      size: 18, color: AdminColors.textMuted),
                  onTap: () => onOpen(event.eventId),
                ),
              ),
        ],
      ),
    );
  }
}
