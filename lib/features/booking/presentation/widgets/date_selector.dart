import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';

/// Date Selector Widget
/// Horizontal scrolling date picker for the next 14 days
class DateSelector extends StatefulWidget {
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;
  final int daysToShow;

  const DateSelector({
    super.key,
    this.selectedDate,
    required this.onDateSelected,
    this.daysToShow = 14,
  });

  @override
  State<DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<DateSelector> {
  late List<DateTime> _dates;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _generateDates();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _generateDates() {
    final today = DateTime.now();
    _dates = List.generate(
      widget.daysToShow,
      (index) => today.add(Duration(days: index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: _dates.length,
        itemBuilder: (context, index) {
          final date = _dates[index];
          final isSelected = widget.selectedDate != null &&
              _isSameDay(date, widget.selectedDate!);
          final isToday = _isSameDay(date, DateTime.now());

          return Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : AppDimensions.spaceS,
              right: index == _dates.length - 1 ? 0 : 0,
            ),
            child: _DateCard(
              date: date,
              isSelected: isSelected,
              isToday: isToday,
              onTap: () => widget.onDateSelected(date),
            ),
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DateCard extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  const _DateCard({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 65,
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.spaceS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGold : AppColors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryGold
                : isToday
                    ? AppColors.primaryGold.withValues(alpha: 0.5)
                    : AppColors.border,
            width: isToday && !isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryGold.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Day name
            Text(
              dayNames[date.weekday - 1],
              style: AppTextStyles.caption.copyWith(
                color: isSelected ? AppColors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            // Day number
            Text(
              '${date.day}',
              style: AppTextStyles.h4.copyWith(
                color: isSelected ? AppColors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            // Month
            Text(
              monthNames[date.month - 1],
              style: AppTextStyles.caption.copyWith(
                color: isSelected
                    ? AppColors.white.withValues(alpha: 0.8)
                    : AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
