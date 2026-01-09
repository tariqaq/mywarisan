import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../services/firestore_service.dart';
import '../../data/models/booking_model.dart';

/// Booking Confirmation Screen
/// Success page shown after payment with confetti animation
/// Saves booking to Firestore on display
class ConfirmationScreen extends ConsumerStatefulWidget {
  final Booking booking;

  const ConfirmationScreen({
    super.key,
    required this.booking,
  });

  @override
  ConsumerState<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends ConsumerState<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _bookingSaved = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    // Save booking to Firestore
    _saveBookingToFirestore();
  }

  Future<void> _saveBookingToFirestore() async {
    try {
      final firestoreService = FirestoreService();
      final user = FirebaseAuth.instance.currentUser;
      final confirmedBooking = widget.booking.copyWith(
        status: BookingStatus.confirmed,
        confirmedAt: DateTime.now(),
        userId: widget.booking.userId ?? user?.uid,
        userName: widget.booking.userName ?? user?.displayName ?? user?.email?.split('@').first,
        userEmail: widget.booking.userEmail ?? user?.email,
        userPhone: widget.booking.userPhone ?? user?.phoneNumber,
      );
      await firestoreService.createBooking(confirmedBooking);

      if (mounted) {
        setState(() {
          _bookingSaved = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: SafeArea(
          child: Stack(
            children: [
              // Confetti Background
              _ConfettiBackground(),

              // Content
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.spaceL),
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // Success Icon
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: _SuccessIcon(),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Success Text
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Text(
                            'Booking Confirmed!',
                            style: AppTextStyles.h2.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppDimensions.spaceS),
                          Text(
                            'Your heritage experience awaits!',
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          // Status indicator
                          if (!_bookingSaved && _error == null)
                            Padding(
                              padding: const EdgeInsets.only(top: AppDimensions.spaceS),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primaryTeal,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Saving booking...',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: AppDimensions.spaceS),
                              child: Text(
                                'Warning: Could not save booking online',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceXL),

                    // Booking Details Card
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: _BookingConfirmationCard(booking: widget.booking),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Next Steps
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: _NextStepsCard(),
                    ),

                    const SizedBox(height: AppDimensions.spaceXL),

                    // Action Buttons
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          // View My Bookings
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                context.go('/bookings');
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
                                'View My Bookings',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppDimensions.spaceM),

                          // Continue Exploring
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                context.go('/');
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryTeal,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                side: const BorderSide(color: AppColors.primaryTeal),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                                ),
                              ),
                              child: Text(
                                'Continue Exploring',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success,
            AppColors.success.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.4),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(
        Icons.check_rounded,
        size: 60,
        color: AppColors.white,
      ),
    );
  }
}

class _BookingConfirmationCard extends StatelessWidget {
  final Booking booking;

  const _BookingConfirmationCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceL),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Booking ID
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                size: 20,
                color: AppColors.primaryGold,
              ),
              const SizedBox(width: AppDimensions.spaceS),
              Text(
                'Booking ID: ${booking.id.substring(0, 8).toUpperCase()}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primaryGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const Divider(height: 32),

          // Activity Name
          Text(
            booking.activityName,
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppDimensions.spaceL),

          // Details Grid
          Row(
            children: [
              Expanded(
                child: _DetailItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: _formatDate(booking.selectedDate),
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: AppColors.border,
              ),
              Expanded(
                child: _DetailItem(
                  icon: Icons.access_time_outlined,
                  label: 'Time',
                  value: booking.selectedTimeSlot?.displayTime ?? '-',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spaceM),

          Row(
            children: [
              Expanded(
                child: _DetailItem(
                  icon: Icons.people_outline,
                  label: 'Guests',
                  value:
                      '${booking.numberOfParticipants} ${booking.numberOfParticipants == 1 ? 'person' : 'people'}',
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: AppColors.border,
              ),
              Expanded(
                child: _DetailItem(
                  icon: Icons.payments_outlined,
                  label: 'Total Paid',
                  value: 'RM ${booking.totalAmount.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: 24,
          color: AppColors.primaryTeal,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _NextStepsCard extends StatelessWidget {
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
                Icons.tips_and_updates_outlined,
                size: 20,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: AppDimensions.spaceS),
              Text(
                'What\'s Next?',
                style: AppTextStyles.h6.copyWith(
                  color: AppColors.primaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceM),
          const _NextStepItem(
            number: '1',
            text: 'You\'ll receive a confirmation email shortly',
          ),
          const _NextStepItem(
            number: '2',
            text: 'The host will contact you with meeting details',
          ),
          const _NextStepItem(
            number: '3',
            text: 'Arrive 10 minutes early on the day',
          ),
        ],
      ),
    );
  }
}

class _NextStepItem extends StatelessWidget {
  final String number;
  final String text;

  const _NextStepItem({
    required this.number,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryTeal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceS),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ConfettiPainter(),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      AppColors.primaryGold,
      AppColors.primaryTeal,
      AppColors.accentCoral,
      AppColors.success,
    ];

    final random = [0.1, 0.3, 0.5, 0.7, 0.9, 0.15, 0.45, 0.75, 0.85, 0.25];

    for (int i = 0; i < 20; i++) {
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;

      final x = size.width * random[i % 10];
      final y = size.height * random[(i + 5) % 10] * 0.5;

      // Draw small circles
      canvas.drawCircle(
        Offset(x, y),
        4 + (i % 3) * 2,
        paint,
      );

      // Draw small rectangles
      if (i % 2 == 0) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x + 20, y + 30),
            width: 8,
            height: 4,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
