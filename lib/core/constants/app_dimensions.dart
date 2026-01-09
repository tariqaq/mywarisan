/// Shared spacing, sizing, and animation constants for CulturaMY UI.
class AppDimensions {
  AppDimensions._();

  // ==================== SPACING (8px base) ====================
  static const double spaceXS = 4.0;
  static const double spaceS = 8.0;
  static const double spaceM = 16.0;
  static const double spaceL = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;

  // ==================== PADDING ====================
  static const double screenPaddingH = 16.0;
  static const double screenPaddingV = 24.0;
  static const double cardPadding = 16.0;
  static const double buttonPaddingH = 24.0;
  static const double buttonPaddingV = 16.0;
  static const double inputPadding = 16.0;

  // ==================== BUTTON DIMENSIONS ====================
  static const double buttonHeight = 48.0;
  static const double buttonHeightLarge = 56.0;
  static const double buttonHeightSmall = 40.0;
  static const double iconButtonSize = 48.0;
  static const double fabSize = 56.0;

  // ==================== ICON SIZES ====================
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  static const double iconXXL = 64.0;

  // ==================== BORDER RADIUS ====================
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 999.0;

  // ==================== CARD DIMENSIONS ====================
  static const double activityCardHeight = 220.0;
  static const double activityCardWidth = 320.0;
  static const double smallCardHeight = 140.0;
  static const double metricCardHeight = 100.0;

  // ==================== IMAGE DIMENSIONS ====================
  static const double heroImageHeight = 320.0;
  static const double thumbnailS = 60.0;
  static const double thumbnailM = 80.0;
  static const double thumbnailL = 120.0;
  static const double logoSize = 180.0;
  static const double avatarSize = 40.0;

  // ==================== APP BAR ====================
  static const double appBarHeight = 56.0;
  static const double appBarHeightLarge = 120.0;

  // ==================== BOTTOM NAVIGATION ====================
  static const double bottomNavHeight = 56.0;
  static const double bottomSheetMaxHeight = 0.9;

  // ==================== INPUT FIELDS ====================
  static const double textFieldHeight = 56.0;
  static const double textFieldBorderWidth = 1.5;
  static const double textAreaMinHeight = 120.0;

  // ==================== ELEVATION/SHADOW ====================
  static const double elevationNone = 0.0;
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double elevationXHigh = 16.0;

  // ==================== DIVIDER ====================
  static const double dividerThickness = 1.0;
  static const double dividerThin = 0.5;

  // ==================== LIST ITEMS ====================
  static const double listTileHeightS = 56.0;
  static const double listTileHeightM = 72.0;
  static const double listTileHeightL = 88.0;

  // ==================== TOUCH TARGETS ====================
  static const double touchTargetMin = 48.0;
  static const double touchTarget = 48.0;

  // ==================== CAROUSEL ====================
  static const double carouselHeight = 240.0;
  static const double carouselIndicatorSize = 8.0;
  static const double carouselIndicatorSpacing = 8.0;

  // ==================== DIALOG/MODAL ====================
  static const double dialogWidth = 0.85;
  static const double dialogMaxWidth = 400.0;
  static const double dialogPadding = 24.0;

  // ==================== GUEST COUNTER ====================
  static const double counterButtonSize = 48.0;
  static const double counterDisplayWidth = 60.0;

  // ==================== RATING ====================
  static const double starSizeS = 16.0;
  static const double starSizeM = 20.0;
  static const double starSizeL = 24.0;

  // ==================== ADMIN TABLE ====================
  static const double tableRowHeight = 72.0;
  static const double tableHeaderHeight = 56.0;
  static const double tableCellPadding = 16.0;

  // ==================== RESPONSIVE BREAKPOINTS ====================
  static const double mobileMaxWidth = 600.0;
  static const double tabletMinWidth = 600.0;
  static const double tabletMaxWidth = 840.0;
  static const double desktopMinWidth = 840.0;

  // ==================== ANIMATION DURATIONS ====================
  static const Duration durationFast = Duration(milliseconds: 100);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationSplash = Duration(milliseconds: 3000);

  static double responsivePadding(double screenWidth) {
    if (screenWidth < mobileMaxWidth) {
      return screenPaddingH;
    } else if (screenWidth < tabletMaxWidth) {
      return screenPaddingH * 1.5;
    } else {
      return screenPaddingH * 2;
    }
  }

  static double responsiveCardWidth(double screenWidth) {
    if (screenWidth < mobileMaxWidth) {
      return screenWidth * 0.85;
    } else if (screenWidth < tabletMaxWidth) {
      return activityCardWidth;
    } else {
      return activityCardWidth * 1.2;
    }
  }

  static bool isMobile(double width) => width < mobileMaxWidth;
  static bool isTablet(double width) => width >= tabletMinWidth && width < desktopMinWidth;
  static bool isDesktop(double width) => width >= desktopMinWidth;
}
