import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/announcement_model.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/admin_dialogs.dart';
import '../../widgets/admin_empty_state.dart';
import '../../widgets/admin_error_banner.dart';
import '../../widgets/admin_panel.dart';
import '../../widgets/admin_status_badge.dart';

/// University-wide announcements. Society / event announcements are excluded.
class AdminAnnouncementsScreen extends StatelessWidget {
  const AdminAnnouncementsScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    AnnouncementModel? announcement,
  }) async {
    final admin = context.read<AdminProvider>();
    final values = await showDialog<_AnnouncementFormValue>(
      context: context,
      builder: (_) => _AnnouncementFormDialog(announcement: announcement),
    );
    if (values == null) return;

    final error = announcement == null
        ? await admin.publishAnnouncement(
            title: values.title,
            description: values.description,
            priority: values.priority,
          )
        : await admin.updateAnnouncement(
            announcement,
            title: values.title,
            description: values.description,
            priority: values.priority,
          );

    if (error == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(announcement == null
              ? 'Announcement published'
              : 'Announcement updated'),
        ),
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    AdminProvider admin,
    AnnouncementModel announcement,
  ) async {
    final result = await showAdminConfirmDialog(
      context: context,
      title: 'Delete announcement?',
      message: '"${announcement.title}" will be removed for everyone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (result?.confirmed != true) return;
    final error = await admin.deleteAnnouncement(announcement.announcementId);
    if (error == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcement deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final announcements = admin.globalAnnouncements;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: AdminPanel(
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Global announcements',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF17233A)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Visible to every user in the mobile app',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: admin.isActing
                      ? null
                      : () => _openForm(context),
                  icon: const Icon(Icons.add, size: 17),
                  label: const Text('New announcement'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    backgroundColor: const Color(0xFF2563EB),
                    textStyle: const TextStyle(fontSize: 12.5),
                  ),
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
                if (announcements.isEmpty)
                  AdminPanel(
                    child: AdminEmptyState(
                      icon: Icons.campaign_outlined,
                      title: 'No announcements yet',
                      message: 'Publish the first university-wide update.',
                      action: ElevatedButton.icon(
                        onPressed: () => _openForm(context),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('New announcement'),
                      ),
                    ),
                  )
                else
                  for (final announcement in announcements)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AdminPanel(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.campaign_outlined,
                                  size: 19, color: Color(0xFF2563EB)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        announcement.title,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF17233A)),
                                      ),
                                      AdminStatusBadge.priority(
                                          announcement.priority),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    announcement.description,
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        height: 1.5,
                                        color: Color(0xFF475569)),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${announcement.createdByName.isEmpty ? 'Admin' : announcement.createdByName} · ${announcement.timeAgo}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF94A3B8)),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _openForm(context,
                                      announcement: announcement);
                                } else if (value == 'delete') {
                                  _delete(context, admin, announcement);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit')),
                                PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete')),
                              ],
                            ),
                          ],
                        ),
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

class _AnnouncementFormValue {
  final String title;
  final String description;
  final String priority;

  const _AnnouncementFormValue({
    required this.title,
    required this.description,
    required this.priority,
  });
}

class _AnnouncementFormDialog extends StatefulWidget {
  final AnnouncementModel? announcement;

  const _AnnouncementFormDialog({this.announcement});

  @override
  State<_AnnouncementFormDialog> createState() =>
      _AnnouncementFormDialogState();
}

class _AnnouncementFormDialogState extends State<_AnnouncementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late String _priority;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.announcement?.title ?? '');
    _description =
        TextEditingController(text: widget.announcement?.description ?? '');
    _priority = widget.announcement?.priority ?? 'medium';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_AnnouncementFormValue(
      title: _title.text.trim(),
      description: _description.text.trim(),
      priority: _priority,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.announcement != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEditing ? 'Edit announcement' : 'New announcement'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Title is required'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _description,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: const [
                  DropdownMenuItem(value: 'low', child: Text('Low')),
                  DropdownMenuItem(value: 'medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'high', child: Text('High')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _priority = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save changes' : 'Publish'),
        ),
      ],
    );
  }
}
