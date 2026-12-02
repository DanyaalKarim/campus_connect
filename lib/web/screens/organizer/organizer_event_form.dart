import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/organizer_provider.dart';
import '../../theme/admin_theme.dart';

/// Opens the create-event dialog. Returns true when the event was saved.
///
/// The dialog is pushed on the root navigator, above the organizer shell, so
/// the provider is handed to it explicitly instead of being looked up from a
/// context that cannot see it.
Future<bool> showOrganizerEventForm(BuildContext context) async {
  final provider = context.read<OrganizerProvider>();
  final created = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ChangeNotifierProvider<OrganizerProvider>.value(
      value: provider,
      child: const _OrganizerEventFormDialog(),
    ),
  );
  return created ?? false;
}

class _OrganizerEventFormDialog extends StatefulWidget {
  const _OrganizerEventFormDialog();

  @override
  State<_OrganizerEventFormDialog> createState() =>
      _OrganizerEventFormDialogState();
}

class _OrganizerEventFormDialogState extends State<_OrganizerEventFormDialog> {
  static const _categories = [
    'Seminars',
    'Workshops',
    'Competitions',
    'Sports',
    'Career',
    'Academic',
    'Society',
    'Cultural',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _venueController = TextEditingController();
  final _capacityController = TextEditingController(text: '50');
  final _timeController = TextEditingController(text: '10:00');
  final _speakerController = TextEditingController();
  final _posterController = TextEditingController();

  String _category = _categories.first;
  DateTime _date = DateTime.now().add(const Duration(days: 7));
  DateTime _deadline = DateTime.now().add(const Duration(days: 5));
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _capacityController.dispose();
    _timeController.dispose();
    _speakerController.dispose();
    _posterController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool deadline}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: deadline ? _deadline : _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null) return;
    setState(() {
      if (deadline) {
        _deadline = picked;
      } else {
        _date = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<OrganizerProvider>();
    setState(() => _error = null);

    final error = await provider.createEvent(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _category,
      date: _date,
      time: _timeController.text,
      venue: _venueController.text,
      capacity: int.tryParse(_capacityController.text.trim()) ?? 0,
      registrationDeadline: _deadline,
      speaker: _speakerController.text,
      posterUrl: _posterController.text,
    );

    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  String _formatDate(DateTime value) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${value.day} ${months[value.month - 1]} ${value.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrganizerProvider>();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'New event',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Events are submitted for administrator approval before they '
                  'appear in the student app.',
                  style: TextStyle(fontSize: 12, color: AdminColors.textMuted),
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.dangerSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                          fontSize: 12, color: AdminColors.danger),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Event title'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter an event title'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration:
                      const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: _categories
                            .map((value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ))
                            .toList(),
                        onChanged: (value) => setState(
                            () => _category = value ?? _categories.first),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _capacityController,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Capacity'),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          return (parsed == null || parsed <= 0)
                              ? 'Enter a capacity above zero'
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DateField(
                        label: 'Event date',
                        value: _formatDate(_date),
                        onTap: () => _pickDate(deadline: false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _timeController,
                        decoration: const InputDecoration(
                            labelText: 'Time', hintText: '18:00'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DateField(
                        label: 'Registration deadline',
                        value: _formatDate(_deadline),
                        onTap: () => _pickDate(deadline: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _venueController,
                        decoration: const InputDecoration(labelText: 'Venue'),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                                ? 'Enter a venue'
                                : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _speakerController,
                        decoration: const InputDecoration(
                            labelText: 'Speaker / host (optional)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _posterController,
                        decoration: const InputDecoration(
                            labelText: 'Poster image URL (optional)'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: provider.isSaving
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: provider.isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AdminColors.blue),
          child: provider.isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('Submit for approval'),
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16),
        ),
        child: Text(value, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}
