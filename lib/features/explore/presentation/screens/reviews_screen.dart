import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';

/// Reviews Store - Singleton for managing reviews
class ReviewsStore {
  static final ReviewsStore _instance = ReviewsStore._internal();
  factory ReviewsStore() => _instance;
  ReviewsStore._internal() {
    _initializeMockData();
  }

  final List<Review> _reviews = [];
  bool _initialized = false;

  void _initializeMockData() {
    if (_initialized) return;
    _initialized = true;

    _reviews.addAll([
      Review(
        id: '1',
        activityId: '1',
        userId: 'u1',
        userName: 'Sarah L.',
        userAvatar: '',
        rating: 5.0,
        comment: 'Amazing experience! Mak Cik Fatimah is so patient and talented. I created my first batik piece and couldn\'t be prouder!',
        date: DateTime.now().subtract(const Duration(days: 5)),
        images: [],
      ),
      Review(
        id: '2',
        activityId: '1',
        userId: 'u2',
        userName: 'Ahmad R.',
        userAvatar: '',
        rating: 4.5,
        comment: 'Great workshop. Learned a lot about batik history and techniques. Highly recommend!',
        date: DateTime.now().subtract(const Duration(days: 12)),
        images: [],
      ),
      Review(
        id: '3',
        activityId: '2',
        userId: 'u3',
        userName: 'Emily C.',
        userAvatar: '',
        rating: 5.0,
        comment: 'The walking tour was incredible! Our guide knew every corner of George Town.',
        date: DateTime.now().subtract(const Duration(days: 3)),
        images: [],
      ),
    ]);
  }

  List<Review> getReviewsForActivity(String activityId) {
    return _reviews.where((r) => r.activityId == activityId).toList();
  }

  void addReview(Review review) {
    _reviews.insert(0, review);
  }

  double getAverageRating(String activityId) {
    final activityReviews = getReviewsForActivity(activityId);
    if (activityReviews.isEmpty) return 0;
    return activityReviews.map((r) => r.rating).reduce((a, b) => a + b) /
        activityReviews.length;
  }
}

class Review {
  final String id;
  final String activityId;
  final String userId;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final DateTime date;
  final List<String> images;

  const Review({
    required this.id,
    required this.activityId,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.date,
    required this.images,
  });
}

/// Write Review Screen
class WriteReviewScreen extends StatefulWidget {
  final String activityId;
  final String activityName;

  const WriteReviewScreen({
    super.key,
    required this.activityId,
    required this.activityName,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  double _rating = 5.0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    final review = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      activityId: widget.activityId,
      userId: 'current_user',
      userName: 'John D.',
      userAvatar: '',
      rating: _rating,
      comment: _commentController.text,
      date: DateTime.now(),
      images: [],
    );

    ReviewsStore().addReview(review);

    if (mounted) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Write Review'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceL),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Activity Name
              Text(
                'Reviewing',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.activityName,
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: AppDimensions.spaceL),

              // Rating
              Text(
                'Your Rating',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceS),
              _RatingSelector(
                rating: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),

              const SizedBox(height: AppDimensions.spaceL),

              // Comment
              Text(
                'Your Review',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceS),
              TextFormField(
                controller: _commentController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Share your experience...',
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    borderSide: const BorderSide(color: AppColors.primaryGold),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please write a review';
                  }
                  if (value.trim().length < 10) {
                    return 'Review must be at least 10 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spaceL),

              // Add Photos (placeholder)
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Photo upload coming soon!')),
                  );
                },
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Add Photos'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  side: const BorderSide(color: AppColors.primaryTeal),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),

              const SizedBox(height: AppDimensions.spaceXL),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text('Submit Review'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingSelector extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onChanged;

  const _RatingSelector({
    required this.rating,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        final starValue = index + 1.0;
        return GestureDetector(
          onTap: () => onChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              rating >= starValue ? Icons.star : Icons.star_border,
              size: 40,
              color: AppColors.primaryGold,
            ),
          ),
        );
      }),
    );
  }
}

/// All Reviews Screen
class AllReviewsScreen extends StatelessWidget {
  final String activityId;
  final String activityName;

  const AllReviewsScreen({
    super.key,
    required this.activityId,
    this.activityName = 'Activity',
  });

  @override
  Widget build(BuildContext context) {
    final reviews = ReviewsStore().getReviewsForActivity(activityId);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Reviews'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: reviews.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 80,
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No reviews yet',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Be the first to review this experience!',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                return _ReviewCard(review: reviews[index]);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          '/activity/$activityId/review',
          extra: {'activityName': activityName},
        ),
        backgroundColor: AppColors.primaryGold,
        icon: const Icon(Icons.edit),
        label: const Text('Write Review'),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceM),
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primaryGold.withValues(alpha: 0.2),
                child: Text(
                  review.userName[0],
                  style: TextStyle(
                    color: AppColors.primaryGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _formatDate(review.date),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: AppColors.primaryGold),
                    const SizedBox(width: 4),
                    Text(
                      review.rating.toString(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Comment
          Text(
            review.comment,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),

          // Images (if any)
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: review.images.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        review.images[index],
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
