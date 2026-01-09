import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/activity_model.dart';

/// Activity Card Widget
/// Displays an activity in a compact card format
class ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onTap;
  final bool showCategory;

  const ActivityCard({
    super.key,
    required this.activity,
    this.onTap,
    this.showCategory = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Expanded(
              flex: 3,
              child: _buildImageSection(),
            ),

            // Content Section
            Expanded(
              flex: 2,
              child: _buildContentSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Activity Image
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusM),
          ),
          child: _buildImage(activity.imageUrl),
        ),

        // Gradient Overlay
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDimensions.radiusM),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                ],
                stops: const [0.6, 1.0],
              ),
            ),
          ),
        ),

        // Category Badge
        if (showCategory)
          Positioned(
            top: AppDimensions.spaceS,
            left: AppDimensions.spaceS,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceS,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: _getCategoryColor().withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
              child: Text(
                activity.category,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

        // Favorite Button
        Positioned(
          top: AppDimensions.spaceS,
          right: AppDimensions.spaceS,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border,
              color: AppColors.accentCoral,
              size: 16,
            ),
          ),
        ),

        // Rating Badge
        Positioned(
          bottom: AppDimensions.spaceS,
          left: AppDimensions.spaceS,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceS,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star,
                  color: AppColors.primaryGold,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  activity.formattedRating,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentSection() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spaceS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Title
          Text(
            activity.title,
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          // Location
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  activity.location,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          // Price & Duration
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                activity.formattedPrice,
                style: AppTextStyles.priceSmall.copyWith(
                  fontSize: 14,
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    activity.formattedDuration,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor() {
    switch (activity.category.toLowerCase()) {
      case 'heritage':
        return AppColors.primaryTeal;
      case 'culinary':
        return AppColors.accentCoral;
      case 'crafts':
        return AppColors.primaryGold;
      case 'nature':
        return const Color(0xFF4CAF50);
      case 'culture':
        return const Color(0xFF9C27B0);
      default:
        return AppColors.primaryGold;
    }
  }

  Widget _buildImage(String imageUrl) {
    final isNetwork = imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.lightBackground,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryGold,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppColors.lightBackground,
            child: const Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.textSecondary,
                size: 32,
              ),
            ),
          );
        },
      );
    }

    return Image.asset(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppColors.lightBackground,
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.textSecondary,
              size: 32,
            ),
          ),
        );
      },
    );
  }
}
