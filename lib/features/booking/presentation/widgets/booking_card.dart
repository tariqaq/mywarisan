import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/booking_model.dart';

/// Booking Card Widget
/// Displays booking information in a card format
class BookingCard extends StatelessWidget {
  final Booking booking;
  final bool isUpcoming;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;
  final VoidCallback? onRebook;
  final VoidCallback? onReview;

  const BookingCard({
    super.key,
    required this.booking,
    required this.isUpcoming,
    this.onTap,
    this.onCancel,
    this.onRebook,
    this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header with image and info
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              child: Row(
                children: [
                  // Activity Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    child: Container(
                      width: 80,
                      height: 80,
                      color: AppColors.lightBackground,
                      child: Image.asset(
                        booking.activityImage ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.primaryTeal.withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.landscape_outlined,
                              color: AppColors.primaryTeal,
                              size: 32,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: AppDimensions.spaceM),

                  // Booking Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Badge
                        _BookingStatusBadge(status: booking.status),

                        const SizedBox(height: 6),

                        // Activity Name
                        Text(
                          booking.activityName,
                          style: AppTextStyles.h6.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        // Date & Time
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              booking.formattedDate,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.access_time_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              booking.selectedTimeSlot?.displayTime ?? '-',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Divider
            Divider(
              height: 1,
              color: AppColors.border.withValues(alpha: 0.5),
            ),

            // Bottom section with participants and price
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              child: Row(
                children: [
                  // Participants
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${booking.numberOfParticipants} ${booking.numberOfParticipants == 1 ? 'guest' : 'guests'}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Total Amount
                  Text(
                    'RM ${booking.totalAmount.toStringAsFixed(2)}',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.primaryGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Action Buttons
            if (_hasActions) ...[
              Divider(
                height: 1,
                color: AppColors.border.withValues(alpha: 0.5),
              ),
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceS),
                child: Row(
                  children: _buildActionButtons(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool get _hasActions =>
      onCancel != null || onRebook != null || onReview != null;

  List<Widget> _buildActionButtons() {
    final buttons = <Widget>[];

    if (onCancel != null) {
      buttons.add(
        Expanded(
          child: TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Cancel'),
          ),
        ),
      );
    }

    if (onRebook != null) {
      if (buttons.isNotEmpty) {
        buttons.add(
          Container(
            width: 1,
            height: 24,
            color: AppColors.border,
          ),
        );
      }
      buttons.add(
        Expanded(
          child: TextButton(
            onPressed: onRebook,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryTeal,
            ),
            child: const Text('Book Again'),
          ),
        ),
      );
    }

    if (onReview != null) {
      if (buttons.isNotEmpty) {
        buttons.add(
          Container(
            width: 1,
            height: 24,
            color: AppColors.border,
          ),
        );
      }
      buttons.add(
        Expanded(
          child: TextButton(
            onPressed: onReview,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryGold,
            ),
            child: const Text('Write Review'),
          ),
        ),
      );
    }

    return buttons;
  }
}

/// Booking Status Badge
class _BookingStatusBadge extends StatelessWidget {
  final BookingStatus status;

  const _BookingStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.displayName,
        style: AppTextStyles.caption.copyWith(
          color: _textColor,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }

  Color get _backgroundColor {
    switch (status) {
      case BookingStatus.pending:
        return AppColors.warning.withValues(alpha: 0.15);
      case BookingStatus.confirmed:
        return AppColors.success.withValues(alpha: 0.15);
      case BookingStatus.completed:
        return AppColors.primaryTeal.withValues(alpha: 0.15);
      case BookingStatus.cancelled:
        return AppColors.error.withValues(alpha: 0.15);
      case BookingStatus.refunded:
        return AppColors.textSecondary.withValues(alpha: 0.15);
    }
  }

  Color get _textColor {
    switch (status) {
      case BookingStatus.pending:
        return AppColors.warning;
      case BookingStatus.confirmed:
        return AppColors.success;
      case BookingStatus.completed:
        return AppColors.primaryTeal;
      case BookingStatus.cancelled:
        return AppColors.error;
      case BookingStatus.refunded:
        return AppColors.textSecondary;
    }
  }
}
