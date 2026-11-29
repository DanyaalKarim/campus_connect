import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';

class AdminConfirmResult {
  final bool confirmed;
  final String reason;

  const AdminConfirmResult({required this.confirmed, required this.reason});
}

/// Confirmation dialog used for approvals, rejections, blocking and deletion.
Future<AdminConfirmResult?> showAdminConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
  bool askForReason = false,
}) {
  final reasonController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  return showDialog<AdminConfirmResult>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: const TextStyle(fontSize: 13, height: 1.5)),
              if (askForReason) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Reason',
                    hintText: 'Explain why this event is being rejected',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'A rejection reason is required'
                      : null,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(
              const AdminConfirmResult(confirmed: false, reason: ''),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: destructive
                  ? AdminColors.danger
                  : AdminColors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              if (askForReason &&
                  !(formKey.currentState?.validate() ?? false)) {
                return;
              }
              Navigator.of(dialogContext).pop(
                AdminConfirmResult(
                  confirmed: true,
                  reason: reasonController.text.trim(),
                ),
              );
            },
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  ).whenComplete(reasonController.dispose);
}
