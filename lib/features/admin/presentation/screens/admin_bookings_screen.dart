import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../services/firestore_service.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../providers/admin_providers.dart';

/// Admin Bookings Management Screen
/// Fetches bookings from Firestore
class AdminBookingsScreen extends ConsumerStatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  ConsumerState<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends ConsumerState<AdminBookingsScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All';

  List<Booking> _filterBookings(List<Booking> bookings) {
    var filtered = bookings;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((b) =>
          (b.userName ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.activityName.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    if (_selectedFilter != 'All') {
      final status = BookingStatus.values.firstWhere(
        (s) => s.name.toLowerCase() == _selectedFilter.toLowerCase(),
        orElse: () => BookingStatus.pending,
      );
      filtered = filtered.where((b) => b.status == status).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(allBookingsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Manage Bookings'),
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(allBookingsStreamProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceM),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                hintText: 'Search by name, ID, or activity...',
                hintStyle: TextStyle(color: AppColors.white.withValues(alpha: 0.5)),
                prefixIcon: Icon(Icons.search, color: AppColors.white.withValues(alpha: 0.5)),
                filled: true,
                fillColor: AppColors.white.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
            child: Row(
              children: ['All', 'Pending', 'Confirmed', 'Completed', 'Cancelled']
                  .map((filter) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) =>
                              setState(() => _selectedFilter = filter),
                          selectedColor: AppColors.primaryGold,
                          checkmarkColor: AppColors.white,
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.7),
                          ),
                          backgroundColor: AppColors.white.withValues(alpha: 0.1),
                        ),
                      ))
                  .toList(),
            ),
          ),

          const SizedBox(height: AppDimensions.spaceM),

          // Content
          Expanded(
            child: bookingsAsync.when(
              data: (bookings) {
                final filteredBookings = _filterBookings(bookings);

                return Column(
                  children: [
                    // Stats Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
                      child: Row(
                        children: [
                          _MiniStat(label: 'Total', value: '${bookings.length}'),
                          _MiniStat(
                            label: 'Pending',
                            value: '${bookings.where((b) => b.status == BookingStatus.pending).length}',
                            color: AppColors.warning,
                          ),
                          _MiniStat(
                            label: 'Today',
                            value: '${bookings.where((b) => _isToday(b.selectedDate)).length}',
                            color: AppColors.primaryTeal,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceM),

                    // Bookings List
                    Expanded(
                      child: filteredBookings.isEmpty
                          ? Center(
                              child: Text(
                                'No bookings found',
                                style: TextStyle(color: AppColors.white.withValues(alpha: 0.5)),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () async {
                                ref.invalidate(allBookingsStreamProvider);
                              },
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
                                itemCount: filteredBookings.length,
                                itemBuilder: (context, index) {
                                  return _BookingCard(
                                    booking: filteredBookings[index],
                                    onTap: () => _showBookingDetails(filteredBookings[index]),
                                    onStatusChange: (status) => _updateStatus(filteredBookings[index], status),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGold),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load bookings',
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.5)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(allBookingsStreamProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  void _showBookingDetails(Booking booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.spaceL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #${booking.id.substring(0, 8).toUpperCase()}',
                  style: AppTextStyles.h4.copyWith(color: AppColors.white),
                ),
                _StatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceL),
            _DetailRow(label: 'Customer', value: booking.userName ?? 'Unknown'),
            _DetailRow(label: 'Email', value: booking.userEmail ?? 'N/A'),
            _DetailRow(label: 'Activity', value: booking.activityName),
            _DetailRow(label: 'Date', value: booking.formattedDate),
            _DetailRow(label: 'Participants', value: '${booking.numberOfParticipants}'),
            _DetailRow(label: 'Amount', value: booking.formattedTotal),
            const SizedBox(height: AppDimensions.spaceL),
            Row(
              children: [
                if (booking.status == BookingStatus.pending) ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _updateStatus(booking, BookingStatus.confirmed);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                      ),
                      child: const Text('Confirm'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _updateStatus(booking, BookingStatus.cancelled);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.white,
                        side: BorderSide(color: AppColors.white.withValues(alpha: 0.3)),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppDimensions.spaceM),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(Booking booking, BookingStatus newStatus) async {
    try {
      final firestoreService = FirestoreService();
      final updatedBooking = booking.copyWith(status: newStatus);
      await firestoreService.updateBooking(updatedBooking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking updated to ${newStatus.name}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update booking: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _MiniStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: (color ?? AppColors.primaryGold).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.h5.copyWith(
                color: color ?? AppColors.primaryGold,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.white.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  final Function(BookingStatus) onStatusChange;

  const _BookingCard({
    required this.booking,
    required this.onTap,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceS),
      color: AppColors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '#${booking.id.substring(0, 8).toUpperCase()}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _StatusBadge(status: booking.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                booking.userName ?? 'Unknown Customer',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                booking.activityName,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.white.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: AppColors.white.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    booking.formattedDate,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.people,
                    size: 14,
                    color: AppColors.white.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${booking.numberOfParticipants} pax',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    booking.formattedTotal,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primaryGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final BookingStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case BookingStatus.confirmed:
        color = AppColors.success;
        break;
      case BookingStatus.pending:
        color = AppColors.warning;
        break;
      case BookingStatus.completed:
        color = AppColors.primaryTeal;
        break;
      case BookingStatus.cancelled:
        color = AppColors.error;
        break;
      case BookingStatus.refunded:
        color = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.white.withValues(alpha: 0.6),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}
