import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';

/// Filter Bottom Sheet
/// Shows filter options for search
class FilterBottomSheet extends StatefulWidget {
  final List<String> categories;
  final List<String> locations;
  final String? selectedCategory;
  final String? selectedLocation;
  final RangeValues priceRange;
  final double minRating;

  const FilterBottomSheet({
    super.key,
    required this.categories,
    required this.locations,
    this.selectedCategory,
    this.selectedLocation,
    required this.priceRange,
    required this.minRating,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late String? _selectedCategory;
  late String? _selectedLocation;
  late RangeValues _priceRange;
  late double _minRating;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _selectedLocation = widget.selectedLocation;
    _priceRange = widget.priceRange;
    _minRating = widget.minRating;
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedLocation = null;
      _priceRange = const RangeValues(0, 500);
      _minRating = 0;
    });
  }

  void _applyFilters() {
    Navigator.pop(context, {
      'category': _selectedCategory,
      'location': _selectedLocation,
      'priceRange': _priceRange,
      'minRating': _minRating,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusL),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceM),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _resetFilters,
                      child: Text(
                        'Reset',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    Text(
                      'Filters',
                      style: AppTextStyles.h5.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Close',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Filters
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppDimensions.spaceM),
                  children: [
                    // Category
                    _buildSectionTitle('Category'),
                    const SizedBox(height: AppDimensions.spaceS),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? category : null;
                            });
                          },
                          backgroundColor: AppColors.lightBackground,
                          selectedColor:
                              AppColors.primaryGold.withValues(alpha: 0.2),
                          labelStyle: AppTextStyles.bodySmall.copyWith(
                            color: isSelected
                                ? AppColors.primaryGold
                                : AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primaryGold
                                : AppColors.border,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Location
                    _buildSectionTitle('Location'),
                    const SizedBox(height: AppDimensions.spaceS),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusM),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedLocation ?? 'All Locations',
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down),
                          items: widget.locations.map((location) {
                            return DropdownMenuItem(
                              value: location,
                              child: Text(
                                location,
                                style: AppTextStyles.bodyMedium,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedLocation = value;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Price Range
                    _buildSectionTitle(
                      'Price Range (RM ${_priceRange.start.toInt()} - RM ${_priceRange.end.toInt()})',
                    ),
                    const SizedBox(height: AppDimensions.spaceS),
                    RangeSlider(
                      values: _priceRange,
                      min: 0,
                      max: 500,
                      divisions: 50,
                      activeColor: AppColors.primaryGold,
                      inactiveColor: AppColors.border,
                      labels: RangeLabels(
                        'RM ${_priceRange.start.toInt()}',
                        'RM ${_priceRange.end.toInt()}',
                      ),
                      onChanged: (values) {
                        setState(() {
                          _priceRange = values;
                        });
                      },
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Rating
                    _buildSectionTitle('Minimum Rating'),
                    const SizedBox(height: AppDimensions.spaceS),
                    Row(
                      children: [0, 3, 3.5, 4, 4.5].map((rating) {
                        final isSelected = _minRating == rating;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (rating > 0) ...[
                                  Icon(
                                    Icons.star,
                                    size: 16,
                                    color: isSelected
                                        ? AppColors.primaryGold
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  rating == 0 ? 'Any' : '$rating+',
                                ),
                              ],
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _minRating = selected ? rating.toDouble() : 0;
                              });
                            },
                            backgroundColor: AppColors.lightBackground,
                            selectedColor:
                                AppColors.primaryGold.withValues(alpha: 0.2),
                            labelStyle: AppTextStyles.bodySmall.copyWith(
                              color: isSelected
                                  ? AppColors.primaryGold
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primaryGold
                                  : AppColors.border,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppDimensions.spaceXL),
                  ],
                ),
              ),

              // Apply Button
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppDimensions.spaceM,
                  AppDimensions.spaceM,
                  AppDimensions.spaceM,
                  AppDimensions.spaceM + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGold,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusM),
                      ),
                    ),
                    child: Text(
                      'Apply Filters',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.h6.copyWith(
        color: AppColors.textPrimary,
      ),
    );
  }
}
