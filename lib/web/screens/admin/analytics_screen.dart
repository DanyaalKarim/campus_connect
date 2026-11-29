import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/admin_provider.dart';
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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Platform analytics',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF17233A)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Real-time figures from users, events, registrations and attendance.',
            style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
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
                      label: 'Students',
                      value: '${stats.students}',
                      icon: Icons.school_outlined,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Organizers',
                      value: '${stats.organizers}',
                      icon: Icons.event_note_outlined,
                      color: const Color(0xFF7C3AED),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Registrations',
                      value: '${stats.totalRegistrations}',
                      icon: Icons.app_registration_outlined,
                      color: const Color(0xFF059669),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: AdminStatCard(
                      label: 'Attendance rate',
                      value: stats.formattedAttendanceRate,
                      subtitle: '${stats.presentAttendance} present',
                      icon: Icons.fact_check_outlined,
                      color: const Color(0xFFF59E0B),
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
                            title: 'Events by status',
                            subtitle: 'Approval pipeline overview',
                          ),
                          const SizedBox(height: 18),
                          AdminDonutChart(
                            labels: const [
                              'Approved',
                              'Pending',
                              'Rejected',
                              'Other',
                            ],
                            values: [
                              stats.approvedEvents,
                              stats.pendingEvents,
                              stats.rejectedEvents,
                              stats.otherEvents,
                            ],
                            colors: const [
                              Color(0xFF16A34A),
                              Color(0xFFF59E0B),
                              Color(0xFFDC2626),
                              Color(0xFF94A3B8),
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
                            title: 'Events by category',
                            subtitle: 'Top categories',
                          ),
                          const SizedBox(height: 20),
                          AdminBarChart(data: stats.eventsByCategory),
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
                          backgroundColor: const Color(0xFFEEF2F7),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF16A34A)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      stats.formattedAttendanceRate,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${stats.presentAttendance} present out of ${stats.totalAttendance} attendance records and ${stats.totalRegistrations} registrations.',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
