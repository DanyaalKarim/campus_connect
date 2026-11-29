import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/announcement_model.dart';
import '../../providers/announcement_provider.dart';
import '../../theme/app_theme.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnnouncementProvider>().loadAnnouncements();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<AnnouncementProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: const Text('Announcements'),
        centerTitle: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildCategoryChips(provider, isDark),
          Expanded(
            child: _buildAnnouncementsList(provider, isDark),
          ),
        ],
      ),
    );
  }

  // ==================== CATEGORY CHIPS ====================
  Widget _buildCategoryChips(AnnouncementProvider provider, bool isDark) {
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.surface;
    final chipBg = isDark ? AppColors.darkSurfaceVariant : AppColors.background;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Container(
      color: surfaceColor,
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: AnnouncementProvider.categories.length,
        itemBuilder: (context, index) {
          final category = AnnouncementProvider.categories[index];
          final isSelected = provider.selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) => provider.filterByCategory(category),
              backgroundColor: chipBg,
              selectedColor: primaryColor.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? primaryColor : textSecondary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(
                  color: isSelected
                      ? primaryColor.withValues(alpha: 0.4)
                      : Colors.transparent,
                ),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  // ==================== ANNOUNCEMENTS LIST ====================
  Widget _buildAnnouncementsList(AnnouncementProvider provider, bool isDark) {
    if (provider.isLoading && provider.announcements.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.announcements.isEmpty) {
      return _buildError(provider, isDark);
    }

    if (provider.filteredAnnouncements.isEmpty) {
      return _buildEmpty(provider, isDark);
    }

    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;

    return RefreshIndicator(
      onRefresh: () async => await provider.refreshAnnouncements(),
      color: primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: provider.filteredAnnouncements.length,
        itemBuilder: (context, index) {
          final announcement = provider.filteredAnnouncements[index];
          return _buildAnnouncementCard(announcement, isDark);
        },
      ),
    );
  }

  // ==================== ANNOUNCEMENT CARD ====================
  Widget _buildAnnouncementCard(
    AnnouncementModel announcement,
    bool isDark,
  ) {
    final categoryColor = _getCategoryColor(announcement.category);
    final categoryIcon = _getCategoryIcon(announcement.category);

    final cardBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkDivider : AppColors.divider;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: announcement.isImportant
              ? AppColors.error.withValues(alpha: 0.4)
              : borderColor,
          width: announcement.isImportant ? 1.5 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    categoryIcon,
                    size: 20,
                    color: categoryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            announcement.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: categoryColor,
                              letterSpacing: 0.8,
                            ),
                          ),
                          if (announcement.isImportant) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'IMPORTANT',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        announcement.timeAgo,
                        style: TextStyle(
                          fontSize: 11,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (announcement.isNew && !announcement.isImportant)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // Title
            Text(
              announcement.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textPrimary,
                height: 1.3,
                letterSpacing: -0.2,
              ),
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              announcement.description,
              style: TextStyle(
                fontSize: 13,
                color: textSecondary,
                height: 1.5,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),

            // Footer
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    announcement.createdByName.isEmpty
                        ? 'Admin'
                        : announcement.createdByName,
                    style: TextStyle(
                      fontSize: 11,
                      color: textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  announcement.formattedDate,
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
    );
  }

  // ==================== EMPTY ====================
  Widget _buildEmpty(AnnouncementProvider provider, bool isDark) {
    final hasFilter = provider.selectedCategory != 'All';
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
              hasFilter
                  ? Icons.filter_alt_off_outlined
                  : Icons.campaign_outlined,
              size: 80,
              color: textSecondary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter
                  ? 'No ${provider.selectedCategory} announcements'
                  : 'No announcements yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for updates',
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

  // ==================== ERROR ====================
  Widget _buildError(AnnouncementProvider provider, bool isDark) {
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load announcements',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                provider.clearError();
                provider.refreshAnnouncements();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'University':
        return Icons.school_outlined;
      case 'Department':
        return Icons.business_outlined;
      case 'Society':
        return Icons.groups_outlined;
      case 'Academic':
        return Icons.menu_book_outlined;
      case 'Event':
        return Icons.event_outlined;
      case 'Important':
        return Icons.warning_amber_rounded;
      default:
        return Icons.campaign_outlined;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'University':
        return const Color(0xFF6366F1);
      case 'Department':
        return const Color(0xFF14B8A6);
      case 'Society':
        return const Color(0xFFD97706);
      case 'Academic':
        return const Color(0xFF2563EB);
      case 'Event':
        return const Color(0xFFA855F7);
      case 'Important':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }
}
