import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/organizer_provider.dart';
import '../../theme/admin_theme.dart';
import '../../widgets/organizer_event_tile.dart';
import 'organizer_event_form.dart';

/// The organizer's own events, filterable by approval status and title.
class OrganizerEventsScreen extends StatefulWidget {
  const OrganizerEventsScreen({super.key});

  @override
  State<OrganizerEventsScreen> createState() => _OrganizerEventsScreenState();
}

class _OrganizerEventsScreenState extends State<OrganizerEventsScreen> {
  static const _filters = ['all', 'pending', 'approved', 'rejected'];

  String _filter = 'all';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrganizerProvider>();
    final events = provider
        .eventsByStatus(_filter)
        .where((event) =>
            _query.isEmpty ||
            event.title.toLowerCase().contains(_query.toLowerCase()) ||
            event.venue.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        AdminPageHeader(
          title: 'My events',
          subtitle: 'Every event you submitted, with its approval status',
          actions: [
            FilledButton.icon(
              onPressed: () async {
                final created = await showOrganizerEventForm(context);
                if (created && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Event submitted. An administrator will review it.'),
                    ),
                  );
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: AdminColors.blue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New event'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(AdminRadii.small),
            border: Border.all(color: AdminColors.border),
          ),
          child: TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: const InputDecoration(
              hintText: 'Search your events',
              icon: Icon(Icons.search_rounded, size: 19),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in _filters)
              ChoiceChip(
                label: Text(_label(filter)),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _filter == filter
                      ? AdminColors.blue
                      : AdminColors.textSecondary,
                ),
                selectedColor: AdminColors.blueSoft,
                backgroundColor: AdminColors.surface,
                side: const BorderSide(color: AdminColors.border),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (provider.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (events.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 46, horizontal: 20),
            decoration: BoxDecoration(
              color: AdminColors.surface,
              borderRadius: BorderRadius.circular(AdminRadii.medium),
              border: Border.all(color: AdminColors.border),
            ),
            child: Column(
              children: [
                const Icon(Icons.inbox_outlined,
                    size: 30, color: AdminColors.textMuted),
                const SizedBox(height: 10),
                Text(
                  _query.isEmpty
                      ? 'No ${_filter == 'all' ? '' : '$_filter '}events yet'
                      : 'No events match "$_query"',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.navy,
                  ),
                ),
              ],
            ),
          )
        else
          for (final event in events) ...[
            OrganizerEventTile(event: event),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  String _label(String filter) {
    if (filter == 'all') return 'All';
    return filter[0].toUpperCase() + filter.substring(1);
  }
}
