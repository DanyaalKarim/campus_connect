import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/admin_provider.dart';
import '../../theme/admin_theme.dart';
import '../../widgets/admin_charts.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_stat_card.dart';

/// Platform analytics derived from live Firestore collections.
class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final stats = admin.stats;
    final width = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminPageHeader(
            title: 'Analytics',
            subtitle: 'Real-time figures from users, events, registrations and attendance',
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
                      label: 'Total users',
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
                      label: 'Total events',
                      value: '${stats.totalEvents}',
                      subtitle: '${stats.otherEvents} other status',
                      icon: Icons.event_outlined,
                      color: AdminColors.purple,
                      tint: AdminColors.purpleSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Approved events',
                      value: '${stats.approvedEvents}',
                      subtitle: 'Visible to students',
                      icon: Icons.event_available_outlined,
                      color: AdminColors.green,
                      tint: AdminColors.greenSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Pending events',
                      value: '${stats.pendingEvents}',
                      subtitle: 'Awaiting review',
                      icon: Icons.pending_actions_outlined,
                      color: AdminColors.orange,
                      tint: AdminColors.orangeSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Rejected events',
                      value: '${stats.rejectedEvents}',
                      subtitle: 'Not published',
                      icon: Icons.event_busy_outlined,
                      color: AdminColors.danger,
                      tint: AdminColors.dangerSoft,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Registrations',
                      value: '${stats.totalRegistrations}',
                      subtitle: '${stats.formattedAttendanceRate} attendance',
                      icon: Icons.app_registration_outlined,
                      color: AdminColors.pink,
                      tint: AdminColors.pinkSoft,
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
                            title: 'Event approval distribution',
                            subtitle: 'Approved, pending and rejected events',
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
                            title: 'User distribution',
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
                            title: 'Events by category',
                            subtitle: 'Top categories from event records',
                          ),
                          const SizedBox(height: 20),
                          AdminBarChart(
                            data: stats.eventsByCategory,
                            colors: const [
                              AdminColors.blue,
                              AdminColors.purple,
                              AdminColors.orange,
                              AdminColors.green,
                              AdminColors.pink,
                            ],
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
                            title: 'Registration & attendance',
                            subtitle: 'Recorded check-ins against registrations',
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
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          AdminPanel(
            accent: AdminColors.green,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminPanelHeader(
                  title: 'Attendance overview',
                  subtitle: 'Present check-ins vs. total registrations',
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: stats.attendanceRate,
                          minHeight: 14,
                          backgroundColor: AdminColors.lightGrey,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AdminColors.green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      stats.formattedAttendanceRate,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.navy),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${stats.presentAttendance} present out of ${stats.totalAttendance} attendance records and ${stats.totalRegistrations} registrations.',
                  style: const TextStyle(
                      fontSize: 12, color: AdminColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
