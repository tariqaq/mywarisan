import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../services/firestore_service.dart';
import '../../../explore/data/models/activity_model.dart';
import '../../providers/admin_providers.dart';

/// Admin Activities Management Screen
/// Fetches activities from Firestore
class AdminActivitiesScreen extends ConsumerStatefulWidget {
  const AdminActivitiesScreen({super.key});

  @override
  ConsumerState<AdminActivitiesScreen> createState() => _AdminActivitiesScreenState();
}

class _AdminActivitiesScreenState extends ConsumerState<AdminActivitiesScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<Activity> _filterActivities(List<Activity> activities) {
    var filtered = activities;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((a) =>
              a.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              a.location.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_selectedCategory != 'All') {
      filtered = filtered.where((a) =>
          a.category.toLowerCase() == _selectedCategory.toLowerCase()
      ).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(allActivitiesStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Manage Activities'),
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(allActivitiesStreamProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceM),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Search activities...',
                hintStyle: TextStyle(color: AppColors.white.withValues(alpha: 0.5)),
                prefixIcon: Icon(Icons.search, color: AppColors.white.withValues(alpha: 0.5)),
                filled: true,
                fillColor: AppColors.white.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Category Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
            child: Row(
              children: ['All', 'Heritage', 'Culinary', 'Crafts', 'Nature', 'Culture']
                  .map((cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (selected) =>
                              setState(() => _selectedCategory = cat),
                          selectedColor: AppColors.primaryGold,
                          checkmarkColor: AppColors.white,
                          labelStyle: TextStyle(
                            color: _selectedCategory == cat
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.7),
                          ),
                          backgroundColor: AppColors.white.withValues(alpha: 0.1),
                        ),
                      ))
                  .toList(),
            ),
          ),

          const SizedBox(height: AppDimensions.spaceM),

          // Activities List
          Expanded(
            child: activitiesAsync.when(
              data: (activities) {
                final filteredActivities = _filterActivities(activities);

                if (filteredActivities.isEmpty) {
                  return Center(
                    child: Text(
                      'No activities found',
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.5)),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(allActivitiesStreamProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
                    itemCount: filteredActivities.length,
                    itemBuilder: (context, index) {
                      return _ActivityCard(
                        activity: filteredActivities[index],
                        onEdit: () => _editActivity(filteredActivities[index]),
                        onToggle: () => _toggleActivity(filteredActivities[index]),
                        onDelete: () => _deleteActivity(filteredActivities[index]),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGold),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load activities',
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.5)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(allActivitiesStreamProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/activities/add'),
        backgroundColor: AppColors.primaryGold,
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
      ),
    );
  }

  void _editActivity(Activity activity) {
    context.push('/admin/activities/edit/${activity.id}');
  }

  Future<void> _toggleActivity(Activity activity) async {
    try {
      final firestoreService = FirestoreService();
      final updatedActivity = activity.copyWith(isFeatured: !activity.isFeatured);
      await firestoreService.updateActivity(updatedActivity);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              activity.isFeatured
                  ? '${activity.title} removed from featured'
                  : '${activity.title} added to featured',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update activity: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteActivity(Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text('Are you sure you want to delete "${activity.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final firestoreService = FirestoreService();
        await firestoreService.deleteActivity(activity.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${activity.title} deleted'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ActivityCard({
    required this.activity,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceS),
      color: AppColors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              activity.title,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (activity.isFeatured)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Featured',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryGold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              activity.category,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryTeal,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.location_on,
                            size: 12,
                            color: AppColors.white.withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              activity.location,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.white.withValues(alpha: 0.6),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatChip(
                  icon: Icons.attach_money,
                  value: 'RM ${activity.price.toStringAsFixed(0)}',
                ),
                const SizedBox(width: 12),
                _StatChip(
                  icon: Icons.star,
                  value: activity.rating.toString(),
                  color: AppColors.warning,
                ),
                const SizedBox(width: 12),
                _StatChip(
                  icon: Icons.rate_review,
                  value: '${activity.reviewCount} reviews',
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  color: AppColors.primaryTeal,
                  onPressed: onEdit,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                IconButton(
                  icon: Icon(
                    activity.isFeatured ? Icons.star : Icons.star_border,
                    size: 20,
                  ),
                  color: AppColors.primaryGold,
                  onPressed: onToggle,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  color: AppColors.error,
                  onPressed: onDelete,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color? color;

  const _StatChip({
    required this.icon,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: color ?? AppColors.white.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: AppTextStyles.caption.copyWith(
            color: color ?? AppColors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
