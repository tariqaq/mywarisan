import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:culturamy_app/core/constants/app_colors.dart';
import 'package:culturamy_app/core/constants/app_dimensions.dart';
import 'package:culturamy_app/core/constants/app_text_styles.dart';
import 'package:culturamy_app/core/router/app_router.dart';
import 'package:culturamy_app/features/admin/providers/admin_providers.dart';
import 'package:culturamy_app/features/auth/providers/auth_providers.dart';
import 'package:culturamy_app/features/booking/data/models/booking_model.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends ConsumerState<AdminDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 0;
  static const int _rowsPerPage = 8;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(allBookingsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: bookingsAsync.when(
          data: (bookings) => _buildDashboard(context, bookings),
          loading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryGold,
            ),
          ),
          error: (_, __) => _ErrorState(
            message: 'Failed to load bookings',
            onRetry: () =>
                ref.invalidate(allBookingsStreamProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(
      BuildContext context, List<Booking> bookings) {
    final query = _searchController.text.toLowerCase();
    final filtered = bookings.where((b) {
      if (query.isEmpty) return true;
      return b.id.toLowerCase().contains(query) ||
          (b.userName ?? '').toLowerCase().contains(query) ||
          b.activityName.toLowerCase().contains(query) ||
          b.status.displayName.toLowerCase().contains(query);
    }).toList();

    final totalPages =
        filtered.isEmpty ? 1 : (filtered.length / _rowsPerPage).ceil();
    _currentPage =
        _currentPage.clamp(0, totalPages - 1);

    final visible = filtered.isEmpty
        ? <Booking>[]
        : filtered
            .skip(_currentPage * _rowsPerPage)
            .take(_rowsPerPage)
            .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          const SizedBox(height: AppDimensions.spaceM),
          _buildSearchBar(),
          const SizedBox(height: AppDimensions.spaceM),
          _buildManagementCard(visible, filtered.isEmpty),
          const SizedBox(height: AppDimensions.spaceM),
          _buildPagination(
            _currentPage + 1,
            totalPages,
            filtered.length,
          ),
        ],
      ),
    );
  }

  // ================= HEADER =================

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Admin Panel',
            style: AppTextStyles.h3,
          ),
        ),
        TextButton.icon(
          onPressed: () => _showLogoutDialog(context),
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text('Logout', style: TextStyle(color: Colors.white)),
          style: TextButton.styleFrom(
            backgroundColor: AppColors.error,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
      ],
    );
  }

  // ================= SEARCH =================

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Search bookings...',
        border: OutlineInputBorder(),
      ),
    );
  }

  // ================= TABLE =================

  Widget _buildManagementCard(
      List<Booking> bookings, bool isEmpty) {
    return Card(
      child: Column(
        children: [
          _buildTableHeader(),
          const Divider(),
          if (isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No bookings found'),
            )
          else
            for (final booking in bookings) ...[
              _buildBookingRow(booking),
              if (booking != bookings.last)
                const Divider(height: 1),
            ],
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: const [
          Expanded(flex: 2, child: Text('ID')),
          Expanded(flex: 2, child: Text('User')),
          Expanded(flex: 3, child: Text('Activity')),
          Expanded(flex: 2, child: Text('Status')),
          SizedBox(width: 60, child: Text('Actions')),
        ],
      ),
    );
  }

  Widget _buildBookingRow(Booking booking) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('#${booking.id.substring(0, 6)}')),
          Expanded(
            flex: 2,
            child: Text(booking.userName ?? 'Guest'),
          ),
          Expanded(flex: 3, child: Text(booking.activityName)),
          Expanded(
            flex: 2,
            child: _StatusChip(status: booking.status),
          ),
          SizedBox(
            width: 60,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _handleEdit(booking),
                  child: const Icon(Icons.edit, size: 18),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _handleDelete(booking),
                  child: Icon(Icons.delete, size: 18, color: AppColors.error),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= PAGINATION =================

  Widget _buildPagination(
      int current, int total, int count) {
    return Row(
      children: [
        Text('Page $current of $total · $count bookings'),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed:
              current <= 1 ? null : () => setState(() => _currentPage--),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: current >= total
              ? null
              : () => setState(() => _currentPage++),
        ),
      ],
    );
  }

  // ================= EDIT =================

  void _handleEdit(Booking booking) {
    BookingStatus selected = booking.status;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Booking Status'),
        content: DropdownButtonFormField<BookingStatus>(
          value: selected,
          items: BookingStatus.values
              .map(
                (s) => DropdownMenuItem(
                  value: s,
                  child: Text(s.displayName),
                ),
              )
              .toList(),
          onChanged: (v) => selected = v!,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(adminBookingProvider.notifier).updateBooking(
                    booking.copyWith(status: selected),
                  );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Booking updated')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================

  void _handleDelete(Booking booking) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Booking'),
        content: Text(
          'Delete booking for "${booking.activityName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(adminBookingProvider.notifier)
                  .deleteBooking(booking.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Booking deleted')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ================= LOGOUT =================

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Sign out from admin panel?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authServiceProvider).signOut();
              if (mounted) context.go(AppRouter.login);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

// ================= STATUS CHIP =================

class _StatusChip extends StatelessWidget {
  final BookingStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(color: color),
      ),
    );
  }
}

Color _statusColor(BookingStatus status) {
  switch (status) {
    case BookingStatus.pending:
      return Colors.orange;
    case BookingStatus.confirmed:
      return Colors.green;
    case BookingStatus.completed:
      return Colors.blue;
    case BookingStatus.cancelled:
      return Colors.red;
    case BookingStatus.refunded:
      return Colors.purple;
  }
}

// ================= ERROR =================

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
