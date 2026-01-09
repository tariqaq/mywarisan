/// App asset paths for CulturaMY heritage experiences.
class AppAssets {
  AppAssets._();

  // ==================== LOGOS & BRANDING ====================

  static const String logoIconMain = 'assets/images/logo_icon_main.png';
  static const String logoWithText = 'assets/images/logo_with_text.png';
    static const String batikBackground = 'assets/images/batik_bg.png';
  static const String batikPattern = 'assets/images/batik_pattern_seamless.png';

  // ==================== ACTIVITY PHOTOS ====================

  static const String activityBatikMaking =
      'assets/images/activities/activity_batik_making.png';
  static const String activityCookingClass =
      'assets/images/activities/activity_cooking_class.png';
  static const String activityHeritageWalk =
      'assets/images/activities/activity_heritage_walk.png';
  static const String activityWayangKulit =
      'assets/images/activities/activity_wayang_kulit.png';
  static const String activityRainforestTour =
      'assets/images/activities/activity_rainforest_tour.png';
  static const String activitySongketWeaving =
      'assets/images/activities/activity_songket_weaving.png';

  static const List<String> allActivities = [
    activityBatikMaking,
    activityCookingClass,
    activityHeritageWalk,
    activityWayangKulit,
    activityRainforestTour,
    activitySongketWeaving,
  ];

  // ==================== CATEGORY ICONS ====================

  static const String iconHeritageHouse =
      'assets/images/icons/icon_heritage_house.png';
  static const String iconHeritageBuilding =
      'assets/images/icons/icon_heritage_building.png';
  static const String iconHeritagePath =
      'assets/images/icons/icon_heritage_path.png';
  static const String iconHeritageCamera =
      'assets/images/icons/icon_heritage_camera.png';

  static const String iconCulinaryMortar =
      'assets/images/icons/icon_culinary_mortar.png';
  static const String iconCulinaryPot =
      'assets/images/icons/icon_culinary_pot.png';
  static const String iconCulinaryLeaf =
      'assets/images/icons/icon_culinary_leaf.png';
  static const String iconCulinaryKettle =
      'assets/images/icons/icon_culinary_kettle.png';

  static const String iconCraftsBatik =
      'assets/images/icons/icon_crafts_batik.png';
  static const String iconCraftsPottery =
      'assets/images/icons/icon_crafts_pottery.png';
  static const String iconCraftsWeaving =
      'assets/images/icons/icon_crafts_weaving.png';
  static const String iconCraftsCarving =
      'assets/images/icons/icon_crafts_carving.png';

  // ==================== EMPTY STATE ILLUSTRATIONS ====================

  static const String emptyNoBookings =
      'assets/images/illustrations/empty_no_bookings.png';
  static const String emptyNoResults =
      'assets/images/illustrations/empty_no_results.png';
  static const String emptyError =
      'assets/images/illustrations/empty_error.png';

  // ==================== SUCCESS ELEMENTS ====================

  static const String successCheckmark =
      'assets/images/illustrations/success_checkmark.png';
  static const String successConfetti =
      'assets/images/illustrations/success_confetti.png';
  static const String successSparkles =
      'assets/images/illustrations/success_sparkles.png';
  static const String successCelebration =
      'assets/images/illustrations/success_celebration.png';

  // ==================== ANIMATIONS ====================

  static const String splashRevealAnimation =
      'assets/animations/splash_reveal.json';

  static String getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'heritage':
      case 'tour':
        return iconHeritageHouse;
      case 'culinary':
      case 'cooking':
      case 'food':
        return iconCulinaryMortar;
      case 'craft':
      case 'workshop':
      case 'arts':
        return iconCraftsBatik;
      default:
        return iconHeritageCamera;
    }
  }

  static String getActivityByIndex(int index) {
    if (index >= 0 && index < allActivities.length) {
      return allActivities[index];
    }
    return allActivities.first;
  }

  static String getRandomActivity() {
    final random = DateTime.now().millisecond % allActivities.length;
    return allActivities[random];
  }
}
