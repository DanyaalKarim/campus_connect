import 'package:flutter/material.dart';

import '../../models/event_model.dart';
import '../theme/admin_theme.dart';
import 'admin_status_badge.dart';

/// One organizer-owned event row: title, schedule, fill and approval status.
class OrganizerEventTile extends StatelessWidget {
  final EventModel event;

  const OrganizerEventTile({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final progress = event.capacity == 0
        ? 0.0
        : (event.registeredCount / event.capacity).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(AdminRadii.medium),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AdminColors.blueSoft,
              borderRadius: BorderRadius.circular(AdminRadii.small),
            ),
            child: const Icon(Icons.event_outlined,
                size: 20, color: AdminColors.blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title.isEmpty ? 'Untitled event' : event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AdminColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    event.formattedDate,
                    if (event.time.isNotEmpty) event.time,
                    if (event.venue.isNotEmpty) event.venue,
                  ].join('  ·  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AdminColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: AdminColors.lightGrey,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            event.isFull
                                ? AdminColors.orange
                                : AdminColors.blue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${event.registeredCount}/${event.capacity} registered',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AdminStatusBadge.event(event.status),
        ],
      ),
    );
  }
}
