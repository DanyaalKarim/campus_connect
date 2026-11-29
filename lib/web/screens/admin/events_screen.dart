import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/event_model.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/admin_empty_state.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_poster_thumb.dart';
import '../../widgets/admin_status_badge.dart';
import 'event_details_screen.dart';

/// Lists every event with status filtering. Approvals happen in the detail
/// screen after the administrator has reviewed the full submission.
class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  String _status = 'pending';
  final _searchController = TextEditingController();

  static const _filters = ['pending', 'approved', 'rejected', 'all'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final all = admin.eventsByStatus(_status);
    final query = _searchController.text.trim().toLowerCase();
    final events = query.isEmpty
        ? all
        : all
            .where((event) =>
                event.title.toLowerCase().contains(query) ||
                event.organizerName.toLowerCase().contains(query) ||
                event.category.toLowerCase().contains(query))
            .toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: AdminPanel(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search events or organizers',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final filter in _filters)
                      ChoiceChip(
                        label: Text(
                          filter[0].toUpperCase() + filter.substring(1),
                        ),
                        selected: _status == filter,
                        onSelected: (_) => setState(() => _status = filter),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (admin.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AdminErrorBanner(
                      message: admin.errorMessage!,
                      onDismiss: admin.clearError,
                    ),
                  ),
                Text(
                  '${events.length} event(s)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 12),
                if (events.isEmpty)
                  AdminPanel(
                    child: AdminEmptyState(
                      icon: Icons.event_available_outlined,
                      title: 'No events found',
                      message: _status == 'pending'
                          ? 'There are no events awaiting approval.'
                          : 'Try a different filter or search term.',
                    ),
                  )
                else
                  AdminPanel(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    child: Column(
                      children: [
                        for (final event in events)
                          _EventRow(
                            event: event,
                            onOpen: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => AdminEventDetailsScreen(
                                    eventId: event.eventId),
                              ));
                            },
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
}

class _EventRow extends StatelessWidget {
  final EventModel event;
  final VoidCallback onOpen;

  const _EventRow({required this.event, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
        ),
        child: Row(
          children: [
            AdminPosterThumb(url: event.posterUrl),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.category} · ${event.formattedDate} · ${event.organizerName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11.5, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AdminStatusBadge.event(event.status),
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
