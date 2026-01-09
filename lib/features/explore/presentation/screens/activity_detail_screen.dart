import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/activity_model.dart';
import '../../providers/activity_providers.dart';
import '../widgets/info_chip.dart';

/// Activity Detail Screen - Connected to Firestore
class ActivityDetailScreen extends ConsumerWidget {
  final String activityId;

  const ActivityDetailScreen({super.key, required this.activityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityAsync = ref.watch(activityProvider(activityId));

    return activityAsync.when(
      data: (activity) {
        if (activity == null) {
          return _buildNotFound(context);
        }
        return _ActivityDetailContent(activity: activity);
      },
      loading: () => Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _buildError(context, e.toString()),
    );
  }

  Widget _buildNotFound(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            const Text('Activity not found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text('Error: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityDetailContent extends StatelessWidget {
  final Activity activity;

  const _ActivityDetailContent({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMainInfo(),
                const SizedBox(height: AppDimensions.spaceM),
                _buildQuickInfo(),
                const SizedBox(height: AppDimensions.spaceL),
                _buildDescription(),
                const SizedBox(height: AppDimensions.spaceL),
                if (activity.highlights.isNotEmpty) ...[
                  _buildHighlights(),
                  const SizedBox(height: AppDimensions.spaceL),
                ],
                if (activity.included.isNotEmpty) ...[
                  _buildIncluded(),
                  const SizedBox(height: AppDimensions.spaceL),
                ],
                if (activity.requirements.isNotEmpty) ...[
                  _buildRequirements(),
                  const SizedBox(height: AppDimensions.spaceL),
                ],
                _buildHostSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.darkBackground,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: AppColors.black.withValues(alpha: 0.3),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: AppColors.black.withValues(alpha: 0.3),
            child: IconButton(
              icon: const Icon(Icons.share_outlined, color: AppColors.white),
              onPressed: () => _shareActivity(context),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: CircleAvatar(
            backgroundColor: AppColors.black.withValues(alpha: 0.3),
            child: IconButton(
              icon: const Icon(Icons.favorite_border, color: AppColors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to favorites'), duration: Duration(seconds: 1)),
                );
              },
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            activity.imageUrl.startsWith('http')
                ? Image.network(activity.imageUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholderImage())
                : Image.asset(activity.imageUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholderImage()),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      activity.category.toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activity.title,
                    style: AppTextStyles.h3.copyWith(color: AppColors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: AppColors.white),
                      const SizedBox(width: 4),
                      Text(activity.location, style: AppTextStyles.bodySmall.copyWith(color: AppColors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: AppColors.primaryGold.withValues(alpha: 0.3),
      child: const Center(child: Icon(Icons.image, size: 64, color: AppColors.white)),
    );
  }

  Widget _buildMainInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spaceL),
      child: Row(
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: AppColors.primaryGold, size: 20),
              const SizedBox(width: 4),
              Text(
                activity.rating.toStringAsFixed(1),
                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              Text('(${activity.reviewCount} reviews)', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          const Spacer(),
          Text(
            'RM ${activity.price.toStringAsFixed(0)}',
            style: AppTextStyles.h4.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold),
          ),
          Text(' /person', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildQuickInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Wrap(
        spacing: AppDimensions.spaceS,
        runSpacing: AppDimensions.spaceS,
        children: [
          InfoChip(icon: Icons.schedule, label: '${activity.durationMinutes} min', sublabel: 'Duration'),
          InfoChip(icon: Icons.group, label: 'Max ${activity.maxParticipants}', sublabel: 'Group Size'),
          const InfoChip(icon: Icons.language, label: 'English', sublabel: 'Language'),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About', style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppDimensions.spaceS),
          Text(activity.description, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildHighlights() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Highlights', style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppDimensions.spaceS),
          ...activity.highlights.map((h) => _buildListItem(h, Icons.check_circle, AppColors.success)),
        ],
      ),
    );
  }

  Widget _buildIncluded() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What's Included", style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppDimensions.spaceS),
          ...activity.included.map((i) => _buildListItem(i, Icons.add_circle, AppColors.primaryTeal)),
        ],
      ),
    );
  }

  Widget _buildRequirements() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Requirements', style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppDimensions.spaceS),
          ...activity.requirements.map((r) => _buildListItem(r, Icons.info, AppColors.accentCoral)),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
        ],
      ),
    );
  }

  Widget _buildHostSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Host', style: AppTextStyles.h5.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppDimensions.spaceM),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceM),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusL),
              boxShadow: [BoxShadow(color: AppColors.shadow.withValues(alpha: 0.1), blurRadius: 10)],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primaryGold.withValues(alpha: 0.2),
                  child: Text(
                    activity.hostName.isNotEmpty ? activity.hostName[0].toUpperCase() : 'H',
                    style: AppTextStyles.h4.copyWith(color: AppColors.primaryGold),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(activity.hostName, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Local Expert', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.message_outlined, color: AppColors.primaryGold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [BoxShadow(color: AppColors.shadow.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('From', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  Text(
                    'RM ${activity.price.toStringAsFixed(0)}',
                    style: AppTextStyles.h4.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: () => context.push('/book/${activity.id}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGold,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM)),
                ),
                child: const Text('Book Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareActivity(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing: ${activity.title}')),
    );
  }
}
