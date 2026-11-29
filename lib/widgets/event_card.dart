import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../theme/app_theme.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkDivider : Colors.transparent;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor,
          width: isDark ? 0.8 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================== POSTER / GRADIENT BANNER ====================
              _buildPoster(primaryColor, isDark),

              // ==================== CONTENT ====================
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Badge + Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCategoryBadge(),
                        _buildStatusBadge(textSecondary),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Title
                    Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                        letterSpacing: -0.3,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 14),

                    // Info Rows
                    _buildInfoRow(
                      icon: Icons.calendar_today_rounded,
                      text: '${event.formattedDate} • ${event.time}',
                      color: textSecondary,
                    ),

                    const SizedBox(height: 6),

                    _buildInfoRow(
                      icon: Icons.location_on_rounded,
                      text: event.venue,
                      color: textSecondary,
                    ),

                    const SizedBox(height: 14),

                    // Registration Progress
                    _buildProgressBar(primaryColor, textSecondary, isDark),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== POSTER ====================
  Widget _buildPoster(Color primaryColor, bool isDark) {
    if (event.posterUrl.isEmpty) {
      return Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    AppColors.darkPrimary.withValues(alpha: 0.8),
                    AppColors.darkSurface,
                  ]
                : [
                    AppColors.primary,
                    AppColors.primaryLight,
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(
            _getCategoryIcon(event.category),
            size: 56,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      );
    }

    return Image.network(
      event.posterUrl,
      height: 145,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 140,
          color: primaryColor.withValues(alpha: 0.15),
          child: const Center(
            child: Icon(Icons.broken_image_rounded, size: 50),
          ),
        );
      },
    );
  }

  // ==================== CATEGORY BADGE ====================
  Widget _buildCategoryBadge() {
    final color = _getCategoryColor(event.category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            event.category,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== INFO ROW ====================
  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ==================== PROGRESS BAR ====================
  Widget _buildProgressBar(
      Color primaryColor, Color textColor, bool isDark) {
    final progress = event.registrationProgress;
    final percentage = (progress * 100).toStringAsFixed(0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${event.registeredCount} / ${event.capacity} registered',
              style: TextStyle(
                fontSize: 12,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 12,
                color: progress >= 0.9 ? AppColors.error : primaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 0.9
                  ? AppColors.error
                  : progress >= 0.7
                  ? AppColors.warning
                  : AppColors.success,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== STATUS BADGE ====================
  Widget _buildStatusBadge(Color textColor) {
    if (event.isPast) {
      return _badge(text: 'Completed', color: textColor);
    }
    if (event.isFull) {
      return _badge(text: 'Full', color: AppColors.error);
    }
    if (event.isDeadlinePassed) {
      return _badge(text: 'Closed', color: AppColors.warning);
    }
    return _badge(text: 'Open', color: AppColors.success);
  }

  Widget _badge({required String text, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Seminars':
        return Icons.mic_none_rounded;
      case 'Workshops':
        return Icons.build_outlined;
      case 'Competitions':
        return Icons.emoji_events_outlined;
      case 'Sports':
        return Icons.sports_basketball_outlined;
      case 'Career':
        return Icons.work_outline_rounded;
      case 'Academic':
        return Icons.school_outlined;
      case 'Society':
        return Icons.groups_outlined;
      case 'Cultural':
        return Icons.theater_comedy_outlined;
      default:
        return Icons.event_outlined;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Seminars':
        return const Color(0xFF6366F1);
      case 'Workshops':
        return const Color(0xFF14B8A6);
      case 'Competitions':
        return const Color(0xFFF97316);
      case 'Sports':
        return const Color(0xFF10B981);
      case 'Career':
        return const Color(0xFFA855F7);
      case 'Academic':
        return const Color(0xFF2563EB);
      case 'Society':
        return const Color(0xFFD97706);
      case 'Cultural':
        return const Color(0xFFEC4899);
      default:
        return const Color(0xFF6B7280);
    }
  }
}
