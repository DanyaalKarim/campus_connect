import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/event_model.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/admin_dialogs.dart';
import '../../widgets/admin_empty_state.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_poster_thumb.dart';
import '../../widgets/admin_status_badge.dart';
import '../../theme/admin_theme.dart';

/// Full submission review with approval / rejection actions.
class AdminEventDetailsScreen extends StatelessWidget {
  final String eventId;

  const AdminEventDetailsScreen({super.key, required this.eventId});

  Future<void> _approve(BuildContext context) async {
    final admin = context.read<AdminProvider>();
    final event = admin.events.firstWhere((e) => e.eventId == eventId);
    final result = await showAdminConfirmDialog(
      context: context,
      title: 'Approve event?',
      message: '"${event.title}" will be visible to students and registration '
          'will open according to its schedule.',
      confirmLabel: 'Approve',
    );
    if (result?.confirmed != true) return;
    final error = await admin.approveEvent(eventId);
    if (error == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event approved successfully')),
      );
    }
  }

  Future<void> _reject(BuildContext context) async {
    final admin = context.read<AdminProvider>();
    final event = admin.events.firstWhere((e) => e.eventId == eventId);
    final result = await showAdminConfirmDialog(
      context: context,
      title: 'Reject event?',
      message: '"${event.title}" will be marked as rejected. The organizer can '
          'see the reason you provide.',
      confirmLabel: 'Reject event',
      destructive: true,
      askForReason: true,
    );
    if (result?.confirmed != true) return;
    final error = await admin.rejectEvent(eventId, result!.reason);
    if (error == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event rejected')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    EventModel? event;
    for (final candidate in admin.events) {
      if (candidate.eventId == eventId) {
        event = candidate;
        break;
      }
    }

    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.surface,
        foregroundColor: AdminColors.navy,
        elevation: 0,
        title: const Text(
          'Event review',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: event == null
          ? const AdminEmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Event not found',
              message: 'It may have been removed or is no longer available.',
            )
          : _EventDetails(
              event: event,
              isActing: admin.isActing,
              error: admin.errorMessage,
              onClearError: admin.clearError,
              onApprove: () => _approve(context),
              onReject: () => _reject(context),
            ),
    );
  }
}

class _EventDetails extends StatelessWidget {
  final EventModel event;
  final bool isActing;
  final String? error;
  final VoidCallback onClearError;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _EventDetails({
    required this.event,
    required this.isActing,
    required this.error,
    required this.onClearError,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: AdminErrorBanner(
                      message: error!, onDismiss: onClearError),
                ),
              AdminPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdminPosterThumb(url: event.posterUrl, size: 96),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: AdminColors.navy),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  AdminStatusBadge.event(event.status),
                                  Chip(
                                    label: Text(event.category),
                                    labelStyle: const TextStyle(fontSize: 11),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      event.description.isEmpty
                          ? 'No description provided.'
                          : event.description,
                      style: const TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: AdminColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AdminPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminPanelHeader(title: 'Event details'),
                    const SizedBox(height: 16),
                    _InfoGrid(event: event),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AdminPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminPanelHeader(
                      title: 'Submitted by',
                      subtitle: 'Organizer information',
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(label: 'Name', value: event.organizerName),
                    _InfoRow(label: 'Organizer ID', value: event.organizerId),
                    _InfoRow(
                        label: 'Submitted',
                        value: event.createdAt.toString().split('.').first),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isActing ? null : onReject,
                      icon: const Icon(Icons.close, size: 17),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.danger,
                        side: BorderSide(
                            color: AdminColors.danger.withValues(alpha: 0.4)),
                        minimumSize: const Size(0, 46),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isActing ? null : onApprove,
                      icon: isActing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check, size: 17),
                      label: const Text('Approve event'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 46),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final EventModel event;

  const _InfoGrid({required this.event});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = constraints.maxWidth < 600
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            SizedBox(
              width: tileWidth,
              child: _InfoRow(
                  label: 'Date', value: event.formattedDate),
            ),
            SizedBox(
              width: tileWidth,
              child: _InfoRow(label: 'Time', value: event.time),
            ),
            SizedBox(
              width: tileWidth,
              child: _InfoRow(label: 'Venue', value: event.venue),
            ),
            SizedBox(
              width: tileWidth,
              child: _InfoRow(
                  label: 'Capacity',
                  value: '${event.registeredCount} / ${event.capacity}'),
            ),
            SizedBox(
              width: tileWidth,
              child: _InfoRow(
                  label: 'Registration deadline',
                  value: event.formattedDeadline),
            ),
            SizedBox(
              width: tileWidth,
              child: _InfoRow(
                  label: 'Speaker',
                  value: event.speaker.isEmpty ? '—' : event.speaker),
            ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AdminColors.textMuted),
        ),
        const SizedBox(height: 5),
        Text(
          value.isEmpty ? '—' : value,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminColors.navy),
        ),
      ],
    );
  }
}
