import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';

/// Participant Counter Widget
/// Increment/decrement counter for number of participants
class ParticipantCounter extends StatelessWidget {
  final int count;
  final int minCount;
  final int maxCount;
  final double pricePerPerson;
  final Function(int) onChanged;

  const ParticipantCounter({
    super.key,
    required this.count,
    this.minCount = 1,
    required this.maxCount,
    required this.pricePerPerson,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      color: AppColors.primaryGold,
                      size: 20,
                    ),
                    const SizedBox(width: AppDimensions.spaceS),
                    Text(
                      'RM ${pricePerPerson.toStringAsFixed(0)} per person',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Maximum $maxCount participants',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Counter
          Row(
            children: [
              // Decrement
              _CounterButton(
                icon: Icons.remove,
                enabled: count > minCount,
                onTap: () => onChanged(count - 1),
              ),

              // Count
              Container(
                width: 50,
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: AppTextStyles.h4.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // Increment
              _CounterButton(
                icon: Icons.add,
                enabled: count < maxCount,
                onTap: () => onChanged(count + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CounterButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primaryGold.withValues(alpha: 0.1)
              : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          border: Border.all(
            color: enabled ? AppColors.primaryGold : AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          color: enabled ? AppColors.primaryGold : AppColors.textSecondary,
          size: 20,
        ),
      ),
    );
  }
}
