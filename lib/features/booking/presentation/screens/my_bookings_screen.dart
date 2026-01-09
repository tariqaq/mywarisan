import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../services/firestore_service.dart';
import '../../data/models/booking_model.dart';
import '../../providers/booking_providers.dart';
import '../widgets/booking_card.dart';

/// My Bookings Screen
/// Shows upcoming and past bookings from Firestore
class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(userBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('My Bookings'),
        centerTitle: true,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryGold,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryGold,
          indicatorWeight: 3,
          labelStyle: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: AppTextStyles.bodyMedium,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Upcoming'),
                  bookingsAsync.when(
                    data: (bookings) {
                      final upcomingCount = bookings
                          .where((b) => _isUpcoming(b))
                          .length;
                      if (upcomingCount > 0) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGold,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$upcomingCount',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const Tab(text: 'Past'),
          ],
        ),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          final upcomingBookings = bookings.where((b) => _isUpcoming(b)).toList();
          final pastBookings = bookings.where((b) => !_isUpcoming(b)).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildBookingsList(upcomingBookings, isUpcoming: true),
              _buildBookingsList(pastBookings, isUpcoming: false),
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
                  'Failed to load bookings',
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
                  onPressed: () => ref.invalidate(userBookingsProvider),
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
      ),
    );
  }

  /// Check if booking is upcoming
  bool _isUpcoming(Booking booking) {
    final isNotCancelledOrCompleted = booking.status != BookingStatus.cancelled &&
        booking.status != BookingStatus.completed;
    final isFutureDate = booking.selectedDate.isAfter(DateTime.now());
    return isNotCancelledOrCompleted && isFutureDate;
  }

  Widget _buildBookingsList(List<Booking> bookings, {required bool isUpcoming}) {
    if (bookings.isEmpty) {
      return _buildEmptyState(isUpcoming);
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(userBookingsProvider);
      },
      color: AppColors.primaryGold,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppDimensions.spaceM),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spaceM),
            child: BookingCard(
              booking: bookings[index],
              isUpcoming: isUpcoming,
              onTap: () => _showBookingDetails(bookings[index]),
              onCancel: isUpcoming && bookings[index].status != BookingStatus.cancelled
                  ? () => _cancelBooking(bookings[index])
                  : null,
              onRebook: !isUpcoming ? () => _rebookActivity(bookings[index]) : null,
              onReview: !isUpcoming && bookings[index].status == BookingStatus.completed
                  ? () => _writeReview(bookings[index])
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isUpcoming) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUpcoming ? Icons.calendar_today_outlined : Icons.history_outlined,
              size: 80,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppDimensions.spaceL),
            Text(
              isUpcoming ? 'No Upcoming Bookings' : 'No Past Bookings',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceS),
            Text(
              isUpcoming
                  ? 'Start exploring Malaysian heritage experiences!'
                  : 'Your completed experiences will appear here.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (isUpcoming) ...[
              const SizedBox(height: AppDimensions.spaceL),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGold,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceXL,
                    vertical: AppDimensions.spaceM,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                ),
                child: const Text('Explore Experiences'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showBookingDetails(Booking booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing: ${booking.activityName}')),
    );
  }

  Future<void> _cancelBooking(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: Text(
          'Are you sure you want to cancel your booking for "${booking.activityName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final firestoreService = FirestoreService();
        final cancelledBooking = booking.copyWith(
          status: BookingStatus.cancelled,
        );
        await firestoreService.updateBooking(cancelledBooking);

        // Refresh bookings list
        ref.invalidate(userBookingsProvider);

        // Switch to Past tab
        _tabController.animateTo(1);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking cancelled successfully'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to cancel booking: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  void _rebookActivity(Booking booking) {
    context.push('/book/${booking.activityId}');
  }

  void _writeReview(Booking booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Write review for: ${booking.activityName}')),
    );
  }
}
