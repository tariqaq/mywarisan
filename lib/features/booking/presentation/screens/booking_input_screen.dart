import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../explore/data/models/activity_model.dart';
import '../../../explore/providers/activity_providers.dart';
import '../../data/models/booking_model.dart';
import '../widgets/date_selector.dart';
import '../widgets/time_slot_selector.dart';
import '../widgets/participant_counter.dart';

/// Booking Input Screen - Connected to Firestore
class BookingInputScreen extends ConsumerStatefulWidget {
  final String activityId;

  const BookingInputScreen({super.key, required this.activityId});

  @override
  ConsumerState<BookingInputScreen> createState() => _BookingInputScreenState();
}

class _BookingInputScreenState extends ConsumerState<BookingInputScreen> {
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  int _participants = 1;
  final TextEditingController _specialRequestsController = TextEditingController();

  final List<TimeSlot> _timeSlots = const [
    TimeSlot(id: '1', time: '9:00 AM', spotsLeft: 6),
    TimeSlot(id: '2', time: '10:30 AM', spotsLeft: 4),
    TimeSlot(id: '3', time: '2:00 PM', spotsLeft: 8),
    TimeSlot(id: '4', time: '4:00 PM', spotsLeft: 2),
  ];

  @override
  void dispose() {
    _specialRequestsController.dispose();
    super.dispose();
  }

  bool get _canProceed => _selectedDate != null && _selectedTimeSlot != null;

  double _getSubtotal(double price) => price * _participants;
  double _getServiceFee(double subtotal) => subtotal * 0.05;
  double _getTotal(double price) {
    final subtotal = _getSubtotal(price);
    return subtotal + _getServiceFee(subtotal);
  }

  @override
  Widget build(BuildContext context) {
    final activityAsync = ref.watch(activityProvider(widget.activityId));

    return activityAsync.when(
      data: (activity) {
        if (activity == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Activity Not Found')),
            body: const Center(child: Text('Activity not found')),
          );
        }
        return _buildContent(activity);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildContent(Activity activity) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Book Experience', style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildActivitySummary(activity),
            const SizedBox(height: AppDimensions.spaceL),
            _buildDateSection(),
            const SizedBox(height: AppDimensions.spaceL),
            _buildTimeSection(),
            const SizedBox(height: AppDimensions.spaceL),
            _buildParticipantsSection(activity),
            const SizedBox(height: AppDimensions.spaceL),
            _buildSpecialRequestsSection(),
            const SizedBox(height: AppDimensions.spaceL),
            _buildPriceSummary(activity),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(activity),
    );
  }

  Widget _buildActivitySummary(Activity activity) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.screenPaddingH),
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [BoxShadow(color: AppColors.shadow.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            child: activity.imageUrl.startsWith('http')
                ? Image.network(activity.imageUrl, width: 80, height: 80, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder())
                : Image.asset(activity.imageUrl, width: 80, height: 80, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder()),
          ),
          const SizedBox(width: AppDimensions.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.title, style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary.withValues(alpha: 0.7)),
                    const SizedBox(width: 4),
                    Expanded(child: Text(activity.location, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: AppColors.primaryGold),
                    const SizedBox(width: 4),
                    Text('${activity.rating}', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
                    Text(' (${activity.reviewCount})', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(width: 80, height: 80, color: AppColors.lightBackground, child: const Icon(Icons.image, color: AppColors.textSecondary));
  }

  Widget _buildDateSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Date', style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppDimensions.spaceS),
          DateSelector(
            selectedDate: _selectedDate,
            onDateSelected: (date) => setState(() => _selectedDate = date),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Time', style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppDimensions.spaceS),
          TimeSlotSelector(
            timeSlots: _timeSlots,
            selectedSlotId: _selectedTimeSlot,
            onSlotSelected: (id) => setState(() => _selectedTimeSlot = id),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsSection(Activity activity) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Number of Participants', style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppDimensions.spaceS),
          ParticipantCounter(
            count: _participants,
            maxCount: activity.maxParticipants,
            pricePerPerson: activity.price,
            onChanged: (count) => setState(() => _participants = count),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialRequestsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Special Requests (Optional)', style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppDimensions.spaceS),
          TextField(
            controller: _specialRequestsController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Any dietary requirements, accessibility needs, etc.',
              hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary.withValues(alpha: 0.5)),
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummary(Activity activity) {
    final subtotal = _getSubtotal(activity.price);
    final serviceFee = _getServiceFee(subtotal);
    final total = _getTotal(activity.price);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimensions.screenPaddingH),
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Column(
        children: [
          _buildPriceRow('RM ${activity.price.toStringAsFixed(0)} × $_participants', 'RM ${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          _buildPriceRow('Service fee (5%)', 'RM ${serviceFee.toStringAsFixed(0)}'),
          const Divider(height: 24),
          _buildPriceRow('Total', 'RM ${total.toStringAsFixed(0)}', isTotal: true),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: isTotal ? AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold) : AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        Text(value, style: isTotal ? AppTextStyles.h5.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold) : AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildBottomBar(Activity activity) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [BoxShadow(color: AppColors.shadow.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _canProceed ? () => _proceedToReview(activity) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _canProceed ? AppColors.primaryGold : AppColors.textSecondary.withValues(alpha: 0.3),
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM)),
            ),
            child: Text(_canProceed ? 'Continue to Review' : 'Select date and time', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ),
    );
  }

  void _proceedToReview(Activity activity) {
    final user = FirebaseAuth.instance.currentUser;
    final selectedSlot = _timeSlots.firstWhere((s) => s.id == _selectedTimeSlot);
    final booking = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      activityId: activity.id,
      activityName: activity.title,
      activityImage: activity.imageUrl,
      userId: user?.uid,
      userName: user?.displayName ?? user?.email?.split('@').first,
      userEmail: user?.email,
      userPhone: user?.phoneNumber,
      selectedDate: _selectedDate!,
      selectedTimeSlot: selectedSlot,
      numberOfParticipants: _participants,
      pricePerPerson: activity.price,
      totalAmount: _getTotal(activity.price),
      specialRequests: _specialRequestsController.text.trim().isNotEmpty ? _specialRequestsController.text.trim() : null,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
    );
    context.push('/review-booking', extra: booking);
  }
}
