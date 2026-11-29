import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';

/// Event poster thumbnail with a safe placeholder when no URL is available
/// or the image cannot be loaded.
class AdminPosterThumb extends StatelessWidget {
  final String url;
  final double size;

  const AdminPosterThumb({
    super.key,
    required this.url,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AdminColors.lightGrey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.event_outlined,
        size: size * 0.45,
        color: AdminColors.textMuted,
      ),
    );

    if (url.trim().isEmpty) return placeholder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AdminColors.lightGrey,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      ),
    );
  }
}
