import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/booking_model.dart';

/// Price Review Screen
/// Shows booking summary before proceeding to payment
class PriceReviewScreen extends StatelessWidget {
  final Booking booking;

  const PriceReviewScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Review Booking'),
        centerTitle: true,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Activity Summary Card
            _ActivitySummaryCard(booking: booking),

            const SizedBox(height: AppDimensions.spaceL),

            // Booking Details Card
            _BookingDetailsCard(booking: booking),

            const SizedBox(height: AppDimensions.spaceL),

            // Price Breakdown Card
            _PriceBreakdownCard(booking: booking),

            const SizedBox(height: AppDimensions.spaceL),

            // Cancellation Policy
            _PolicyCard(),

            const SizedBox(height: 100), // Space for bottom button
          ],
        ),
      ),
      bottomSheet: _BottomPaymentBar(booking: booking),
    );
  }
}

class _ActivitySummaryCard extends StatelessWidget {
  final Booking booking;

  const _ActivitySummaryCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Activity Image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            child: Container(
              width: 80,
              height: 80,
              color: AppColors.lightBackground,
              child: const Icon(
                Icons.landscape_outlined,
                size: 32,
                color: AppColors.primaryTeal,
              ),
            ),
          ),

          const SizedBox(width: AppDimensions.spaceM),

          // Activity Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.activityName,
                  style: AppTextStyles.h5.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Kuala Lumpur, Malaysia',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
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
    );
  }
}

class _BookingDetailsCard extends StatelessWidget {
  final Booking booking;

  const _BookingDetailsCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Details',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: AppDimensions.spaceM),

          // Date
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: _formatDate(booking.selectedDate),
          ),

          const Divider(height: 24),

          // Time
          _DetailRow(
            icon: Icons.access_time_outlined,
            label: 'Time',
            value: booking.selectedTimeSlot?.displayTime ?? 'Not selected',
          ),

          const Divider(height: 24),

          // Participants
          _DetailRow(
            icon: Icons.people_outline,
            label: 'Participants',
            value:
                '${booking.numberOfParticipants} ${booking.numberOfParticipants == 1 ? 'person' : 'people'}',
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];

    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primaryGold,
        ),
        const SizedBox(width: AppDimensions.spaceM),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PriceBreakdownCard extends StatelessWidget {
  final Booking booking;

  const _PriceBreakdownCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final subtotal = booking.pricePerPerson * booking.numberOfParticipants;
    final serviceFee = subtotal * 0.05; // 5% service fee
    final total = subtotal + serviceFee;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Details',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: AppDimensions.spaceM),

          // Per person
          _PriceRow(
            label:
                'RM ${booking.pricePerPerson.toStringAsFixed(0)} × ${booking.numberOfParticipants} ${booking.numberOfParticipants == 1 ? 'person' : 'people'}',
            price: subtotal,
          ),

          const SizedBox(height: AppDimensions.spaceS),

          // Service fee
          _PriceRow(
            label: 'Service fee',
            price: serviceFee,
            isSubtle: true,
          ),

          const Divider(height: 24),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'RM ${total.toStringAsFixed(2)}',
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.primaryGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double price;
  final bool isSubtle;

  const _PriceRow({
    required this.label,
    required this.price,
    this.isSubtle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: isSubtle ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
        Text(
          'RM ${price.toStringAsFixed(2)}',
          style: AppTextStyles.bodyMedium.copyWith(
            color: isSubtle ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _PolicyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(
          color: AppColors.primaryTeal.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: AppDimensions.spaceS),
              Text(
                'Cancellation Policy',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceS),
          Text(
            'Free cancellation up to 24 hours before the experience. Cancel within 24 hours for a 50% refund.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomPaymentBar extends StatelessWidget {
  final Booking booking;

  const _BottomPaymentBar({required this.booking});

  @override
  Widget build(BuildContext context) {
    final subtotal = booking.pricePerPerson * booking.numberOfParticipants;
    final serviceFee = subtotal * 0.05;
    final total = subtotal + serviceFee;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.spaceL,
        AppDimensions.spaceM,
        AppDimensions.spaceL,
        AppDimensions.spaceM + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Price
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'RM ${total.toStringAsFixed(2)}',
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.primaryGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(width: AppDimensions.spaceL),

          // Pay Button
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                context.push('/payment',
                    extra: booking.copyWith(
                      totalAmount: total,
                    ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGold,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                ),
                elevation: 0,
              ),
              child: Text(
                'Proceed to Payment',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
