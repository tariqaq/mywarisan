import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/booking_model.dart';

/// Time Slot Selector Widget
/// Grid of available time slots
class TimeSlotSelector extends StatelessWidget {
  final List<TimeSlot> timeSlots;
  final String? selectedSlotId;
  final bool enabled;
  final Function(String) onSlotSelected;

  const TimeSlotSelector({
    super.key,
    required this.timeSlots,
    this.selectedSlotId,
    this.enabled = true,
    required this.onSlotSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: AbsorbPointer(
        absorbing: !enabled,
        child: Wrap(
          spacing: AppDimensions.spaceS,
          runSpacing: AppDimensions.spaceS,
          children: timeSlots.map((slot) {
            final isSelected = selectedSlotId == slot.id;
            final isAvailable = slot.isAvailable && slot.spotsLeft > 0;

            return _TimeSlotCard(
              slot: slot,
              isSelected: isSelected,
              isAvailable: isAvailable,
              onTap: isAvailable ? () => onSlotSelected(slot.id) : null,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _TimeSlotCard extends StatelessWidget {
  final TimeSlot slot;
  final bool isSelected;
  final bool isAvailable;
  final VoidCallback? onTap;

  const _TimeSlotCard({
    required this.slot,
    required this.isSelected,
    required this.isAvailable,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceM,
          vertical: AppDimensions.spaceS,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGold
              : isAvailable
                  ? AppColors.white
                  : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryGold
                : isAvailable
                    ? AppColors.border
                    : AppColors.border.withValues(alpha: 0.5),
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
          children: [
            // Time
            Text(
              slot.time,
              style: AppTextStyles.labelLarge.copyWith(
                color: isSelected
                    ? AppColors.white
                    : isAvailable
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            // Spots left
            Text(
              isAvailable ? '${slot.spotsLeft} spots left' : 'Full',
              style: AppTextStyles.caption.copyWith(
                color: isSelected
                    ? AppColors.white.withValues(alpha: 0.8)
                    : isAvailable
                        ? slot.spotsLeft <= 3
                            ? AppColors.warning
                            : AppColors.textSecondary
                        : AppColors.error,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
