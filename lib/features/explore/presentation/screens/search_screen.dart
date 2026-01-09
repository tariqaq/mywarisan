import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/activity_model.dart';
import '../../providers/activity_providers.dart';
import '../widgets/activity_card.dart';
import '../widgets/filter_bottom_sheet.dart';

/// Search Screen
/// Search and filter activities from Firestore
class SearchScreen extends ConsumerStatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _hasSearched = false;

  // Filter state
  String? _selectedCategory;
  RangeValues _priceRange = const RangeValues(0, 500);
  double _minRating = 0;
  String? _selectedLocation;

  // Categories
  final List<String> _categories = [
    'All',
    'Heritage',
    'Culinary',
    'Crafts',
    'Nature',
    'Adventure',
    'Cultural',
  ];

  // Locations
  final List<String> _locations = [
    'All Locations',
    'Kuala Lumpur',
    'Penang',
    'Malacca',
    'Terengganu',
    'Sarawak',
    'Sabah',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(searchQueryProvider.notifier).state = widget.initialQuery!;
        setState(() {
          _hasSearched = true;
        });
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    ref.read(searchQueryProvider.notifier).state = query;
    setState(() {
      _hasSearched = query.isNotEmpty;
    });
  }

  List<Activity> _applyLocalFilters(List<Activity> activities) {
    return activities.where((activity) {
      // Category filter
      final matchesCategory = _selectedCategory == null ||
          _selectedCategory == 'All' ||
          activity.category.toLowerCase() == _selectedCategory!.toLowerCase();

      // Price filter
      final matchesPrice = activity.price >= _priceRange.start &&
          activity.price <= _priceRange.end;

      // Rating filter
      final matchesRating = activity.rating >= _minRating;

      // Location filter
      final matchesLocation = _selectedLocation == null ||
          _selectedLocation == 'All Locations' ||
          activity.location.toLowerCase().contains(_selectedLocation!.toLowerCase());

      return matchesCategory && matchesPrice && matchesRating && matchesLocation;
    }).toList();
  }

  void _showFilters() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        categories: _categories,
        locations: _locations,
        selectedCategory: _selectedCategory,
        selectedLocation: _selectedLocation,
        priceRange: _priceRange,
        minRating: _minRating,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedCategory = result['category'];
        _selectedLocation = result['location'];
        _priceRange = result['priceRange'];
        _minRating = result['minRating'];
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedLocation = null;
      _priceRange = const RangeValues(0, 500);
      _minRating = 0;
    });
  }

  bool get _hasActiveFilters =>
      (_selectedCategory != null && _selectedCategory != 'All') ||
      (_selectedLocation != null && _selectedLocation != 'All Locations') ||
      _priceRange.start > 0 ||
      _priceRange.end < 500 ||
      _minRating > 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        titleSpacing: 0,
        title: _buildSearchBar(),
        actions: [
          IconButton(
            onPressed: _showFilters,
            icon: Badge(
              isLabelVisible: _hasActiveFilters,
              backgroundColor: AppColors.primaryGold,
              child: const Icon(Icons.tune_outlined),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Active Filters
          if (_hasActiveFilters) _buildActiveFilters(),

          // Category Pills
          _buildCategoryPills(),

          // Results
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(left: 8),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        textInputAction: TextInputAction.search,
        onSubmitted: _performSearch,
        onChanged: (value) {
          if (value.isEmpty) {
            ref.read(searchQueryProvider.notifier).state = '';
            setState(() {
              _hasSearched = false;
            });
          }
        },
        decoration: InputDecoration(
          hintText: 'Search experiences...',
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.textSecondary,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                    setState(() {
                      _hasSearched = false;
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.lightBackground,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceM,
        vertical: AppDimensions.spaceS,
      ),
      color: AppColors.white,
      child: Row(
        children: [
          const Icon(
            Icons.filter_alt_outlined,
            size: 16,
            color: AppColors.primaryGold,
          ),
          const SizedBox(width: 8),
          Text(
            'Filters applied',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primaryGold,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _clearFilters,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Clear all',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPills() {
    return Container(
      height: 50,
      color: AppColors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category ||
              (category == 'All' && _selectedCategory == null);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = selected ? category : null;
                });
              },
              backgroundColor: AppColors.lightBackground,
              selectedColor: AppColors.primaryGold.withValues(alpha: 0.2),
              labelStyle: AppTextStyles.caption.copyWith(
                color: isSelected
                    ? AppColors.primaryGold
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primaryGold : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResults() {
    final query = ref.watch(searchQueryProvider);

    // If no search and no category filter, show initial state
    if (!_hasSearched && query.isEmpty && !_hasActiveFilters) {
      return _buildInitialState();
    }

    // If searching, use searchedActivitiesProvider
    // If browsing with filters, use activitiesProvider
    final activitiesAsync = query.isNotEmpty
        ? ref.watch(searchedActivitiesProvider)
        : ref.watch(activitiesProvider);

    return activitiesAsync.when(
      data: (activities) {
        // Apply local filters
        final filteredResults = _applyLocalFilters(activities);

        if (filteredResults.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Results count
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              child: Text(
                '${filteredResults.length} ${filteredResults.length == 1 ? 'experience' : 'experiences'} found',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            // Results grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceM,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: filteredResults.length,
                itemBuilder: (context, index) {
                  return ActivityCard(
                    activity: filteredResults[index],
                    onTap: () {
                      context.push('/activity/${filteredResults[index].id}');
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryGold,
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.error,
              ),
              const SizedBox(height: AppDimensions.spaceM),
              Text(
                'Failed to search',
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceS),
              Text(
                error.toString(),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceL),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(searchedActivitiesProvider);
                  ref.invalidate(activitiesProvider);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGold,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Popular searches
          Text(
            'Popular Searches',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceM),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Batik',
              'Cooking',
              'Heritage',
              'Nature',
              'Penang',
              'Malacca',
            ].map((term) {
              return ActionChip(
                label: Text(term),
                onPressed: () {
                  _searchController.text = term;
                  _performSearch(term);
                },
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.border),
                labelStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: AppDimensions.spaceXL),

          // Suggested searches
          Text(
            'Try Searching For',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceM),
          ...['Traditional crafts', 'Walking tour', 'Cooking class'].map((term) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.search,
                color: AppColors.textSecondary,
              ),
              title: Text(
                term,
                style: AppTextStyles.bodyMedium,
              ),
              trailing: const Icon(
                Icons.north_west,
                size: 16,
                color: AppColors.textSecondary,
              ),
              onTap: () {
                _searchController.text = term;
                _performSearch(term);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 80,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppDimensions.spaceL),
            Text(
              'No Results Found',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceS),
            Text(
              'Try adjusting your search or filters',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(height: AppDimensions.spaceL),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
