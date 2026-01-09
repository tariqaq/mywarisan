import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/app_router.dart';
import '../../providers/activity_providers.dart';
import '../widgets/activity_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/featured_carousel.dart';
import '../widgets/section_header.dart';

/// Home Screen - Main exploration page
/// Connected to Firestore for real data
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'craft',
    'culinary',
    'tour',
    'cultural',
  ];

  @override
  Widget build(BuildContext context) {
    final featuredActivitiesAsync = ref.watch(featuredActivitiesProvider);
    final activitiesAsync = ref.watch(activitiesByCategoryProvider(
      _selectedCategory == 'All' ? null : _selectedCategory.toLowerCase(),
    ));

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(featuredActivitiesProvider);
            ref.invalidate(activitiesProvider);
          },
          child: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(child: _buildSearchBar()),

              // Featured Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppDimensions.spaceL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Featured Experiences',
                        subtitle: 'Handpicked cultural journeys',
                      ),
                      const SizedBox(height: AppDimensions.spaceM),
                      featuredActivitiesAsync.when(
                        data: (activities) => activities.isEmpty
                            ? _buildEmptyFeatured()
                            : FeaturedCarousel(activities: activities),
                        loading: () => const SizedBox(
                          height: 200,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (e, _) => _buildErrorWidget(e.toString()),
                      ),
                    ],
                  ),
                ),
              ),

              // Categories
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppDimensions.spaceXL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Explore Categories',
                        subtitle: 'Find your perfect experience',
                      ),
                      const SizedBox(height: AppDimensions.spaceM),
                      _buildCategoryChips(),
                    ],
                  ),
                ),
              ),

              // Activities Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimensions.spaceXL,
                    bottom: AppDimensions.spaceM,
                  ),
                  child: SectionHeader(
                    title: _selectedCategory == 'All'
                        ? 'All Activities'
                        : '${_selectedCategory[0].toUpperCase()}${_selectedCategory.substring(1)} Activities',
                    subtitle: 'Discover experiences nearby',
                    showSeeAll: true,
                    onSeeAllTap: () => context.push(AppRouter.explore),
                  ),
                ),
              ),

              // Activity Grid
              activitiesAsync.when(
                data: (activities) => _buildActivityGrid(activities),
                loading: () => const SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: _buildErrorWidget(e.toString()),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: AppDimensions.spaceXXL),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyFeatured() {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_outlined, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: AppDimensions.spaceS),
            Text(
              'No featured activities yet',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceL),
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: AppDimensions.spaceS),
          Expanded(
            child: Text(
              'Error: $error',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: AppColors.lightBackground,
      elevation: 0,
      toolbarHeight: 70,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang! 👋',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Discover Malaysia',
            style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => context.push(AppRouter.notifications),
          icon: Stack(
            children: [
              const Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 28),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: AppColors.accentCoral, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppDimensions.spaceM),
          child: GestureDetector(
            onTap: () => context.push(AppRouter.profile),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primaryGold.withValues(alpha: 0.2),
              child: const Icon(Icons.person, color: AppColors.primaryGold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      child: GestureDetector(
        onTap: () => context.push(AppRouter.search),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM, vertical: AppDimensions.spaceM),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            boxShadow: [
              BoxShadow(color: AppColors.shadow.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: AppColors.textSecondary.withValues(alpha: 0.7)),
              const SizedBox(width: AppDimensions.spaceS),
              Text(
                'Search activities, places...',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary.withValues(alpha: 0.7)),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: const Icon(Icons.tune, color: AppColors.primaryGold, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;
          final displayName = category == 'All' ? 'All' : '${category[0].toUpperCase()}${category.substring(1)}';
          return Padding(
            padding: const EdgeInsets.only(right: AppDimensions.spaceS),
            child: CategoryChip(
              label: displayName,
              isSelected: isSelected,
              onTap: () => setState(() => _selectedCategory = category),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivityGrid(List activities) {
    if (activities.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceXL),
          child: Column(
            children: [
              Icon(Icons.search_off, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.5)),
              const SizedBox(height: AppDimensions.spaceM),
              Text('No activities found', style: AppTextStyles.h5.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppDimensions.spaceS),
              Text('Try selecting a different category', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppDimensions.spaceM,
          crossAxisSpacing: AppDimensions.spaceM,
          childAspectRatio: 0.75,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final activity = activities[index];
            return ActivityCard(
              activity: activity,
              onTap: () => context.push('/activity/${activity.id}'),
            );
          },
          childCount: activities.length,
        ),
      ),
    );
  }
}
