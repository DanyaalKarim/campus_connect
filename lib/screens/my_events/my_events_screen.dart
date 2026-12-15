import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../providers/event_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/registration_utils.dart';
import 'qr_ticket_screen.dart';
import '../feedback/feedback_screen.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: const Text('My Events'),
        centerTitle: false,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: userId == null
          ? _buildNotLoggedIn()
          : TabBarView(
              controller: _tabController,
              children: [
                _buildRegistrationsList(userId, isUpcoming: true, isDark: isDark),
                _buildRegistrationsList(userId, isUpcoming: false, isDark: isDark),
              ],
            ),
    );
  }

  Widget _buildNotLoggedIn() {
    return const Center(
      child: Text(
        'Please login to view your events',
        style: TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildRegistrationsList(
    String userId, {
    required bool isUpcoming,
    required bool isDark,
  }) {
    final eventProvider = context.watch<EventProvider>();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('registrations')
          .where('studentId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildError('Failed to load registrations');
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmpty(isUpcoming, isDark);
        }

        // Event dates come from the event list, so wait until it is available
        if (eventProvider.events.isEmpty) {
          if (eventProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (eventProvider.errorMessage != null) {
            return _buildError('Failed to load events');
          }
        }

        final eventDates = {
          for (final event in eventProvider.events) event.eventId: event.date,
        };
        final now = DateTime.now();
        final registrations = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return isUpcomingRegistration(
                status: data['status'] ?? 'registered',
                eventDate: eventDates[data['eventId']],
                now: now,
              ) ==
              isUpcoming;
        }).toList();

        if (registrations.isEmpty) {
          return _buildEmpty(isUpcoming, isDark);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: registrations.length,
          itemBuilder: (context, index) {
            final regDoc = registrations[index];
            final data = regDoc.data() as Map<String, dynamic>;
            return _buildRegistrationCard(
              context,
              registrationId: regDoc.id,
              data: data,
              isUpcoming: isUpcoming,
              isDark: isDark,
            );
          },
        );
      },
    );
  }

  Widget _buildRegistrationCard(
    BuildContext context, {
    required String registrationId,
    required Map<String, dynamic> data,
    required bool isUpcoming,
    required bool isDark,
  }) {
    final eventTitle = data['eventTitle'] ?? 'Event';
    final status = data['status'] ?? 'registered';
    final qrCode = data['qrCode'] ?? '';
    final eventId = data['eventId'] ?? '';
    final organizerName = data['organizerName'] ?? 'CampusConnect';
    final hasFeedback = data['hasFeedback'] ?? false;

    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QrTicketScreen(
                    registrationId: registrationId,
                    eventId: eventId,
                    eventTitle: eventTitle,
                    qrCode: qrCode,
                    studentName: data['studentName'] ?? '',
                    studentNumber: data['studentNumber'] ?? '',
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isUpcoming
                          ? Icons.qr_code_2_rounded
                          : Icons.workspace_premium_outlined,
                      size: 30,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eventTitle,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildStatusBadge(status, primaryColor),
                            const SizedBox(width: 8),
                            if (isUpcoming)
                              Text(
                                'Tap for ticket',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (!isUpcoming && status == 'attended')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (hasFeedback) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('You have already submitted feedback'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FeedbackScreen(
                          eventId: eventId,
                          eventTitle: eventTitle,
                          organizerName: organizerName,
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    hasFeedback
                        ? Icons.check_circle_outline
                        : Icons.rate_review_outlined,
                    size: 18,
                  ),
                  label: Text(
                    hasFeedback ? 'Feedback Submitted' : 'Give Feedback',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        hasFeedback ? AppColors.success : primaryColor,
                    side: BorderSide(
                      color: hasFeedback ? AppColors.success : primaryColor,
                      width: 1.5,
                    ),
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color primaryColor) {
    Color color;
    String label;

    switch (status) {
      case 'attended':
        color = AppColors.success;
        label = 'Attended';
        break;
      case 'cancelled':
        color = AppColors.error;
        label = 'Cancelled';
        break;
      default:
        color = primaryColor;
        label = 'Registered';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmpty(bool isUpcoming, bool isDark) {
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUpcoming
                  ? Icons.event_note_outlined
                  : Icons.history_outlined,
              size: 72,
              color: textSecondary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              isUpcoming ? 'No upcoming events' : 'No completed events',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isUpcoming
                  ? 'Register for events to see them here'
                  : 'Your completed events will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: AppColors.error),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}
