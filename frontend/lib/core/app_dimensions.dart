import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppDimensions {
  AppDimensions._();

  // ==========================================
  // REFERENCE DEVICE
  // ==========================================

  static const double designWidth = 423.5;
  static const double designHeight = 941.2;

  // ==========================================
  // RESPONSIVE HELPERS
  // ==========================================

  static double w(double value) => value.w;
  static double h(double value) => value.h;
  static double r(double value) => value.r;

  static double screenWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  // ==========================================
  // DEVICE CLASSIFICATION
  // ==========================================

  static bool isCompactPhone(BuildContext context) =>
      screenWidth(context) < 360;

  static bool isTablet(BuildContext context) => screenWidth(context) >= 600;

  static bool isLargePhone(BuildContext context) =>
      screenWidth(context) >= 430 && screenWidth(context) < 600;

  // ==========================================
  // GLOBAL PAGE DIMENSIONS
  // ==========================================

  static double pagePadding(BuildContext context) {
    final width = screenWidth(context);

    if (width < 360) return 14;
    if (width >= 600) return 24;

    return 20.w;
  }

  static double contentMaxWidth(BuildContext context) {
    final width = screenWidth(context);

    if (width >= 900) return 720;
    if (width >= 600) return 600;

    return double.infinity;
  }

  // ==========================================
  // CUSTOMER HOME PAGE
  // ==========================================

  static double homeHeaderIconBox = 42;
  static double homeHeaderIcon = 22;

  static double homeHeaderGap = 11;

  static double searchHeight = 49;
  static double searchHorizontalPadding = 17;
  static double searchIconSize = 23;

  static double heroHorizontalPadding = 19;
  static double heroTopPadding = 9;
  static double heroBottomPadding = 24;
  static double heroBorderRadius = 28;

  static double homeSectionGap = 28;

  static double manageBannerPadding = 19;
  static double manageBannerRadius = 22;
  static double manageBannerImageHeight = 75;
  static double manageBannerImageWidth = 65;

  // ==========================================
  // COMMON COMPONENTS
  // ==========================================

  static double buttonHeight = 48;
  static double buttonRadius = 14;

  static double inputHeight = 55;
  static double cardRadius = 16;

  static double bottomNavigationHeight = 80;
  static double iconSize = 22;

  // ==========================================
  // VENDOR DASHBOARD
  // ==========================================

  static double vendorHeaderButtonSize = 36;
  static double vendorHeaderIconSize = 19;

  static double vendorCardPadding = 14;
  static double vendorCardRadius = 16;

  static double vendorSectionGap = 15;
  static double vendorQuickActionGap = 8;

  // =========================================================
  // SPLASH SCREEN
  // =========================================================

  static double splashHorizontalPadding(double width) => width * 0.095;

  static double splashLogoSize(double width) =>
      (width * 0.19).clamp(65.0, 88.0).toDouble();

  static double splashVerticalPadding(double height) => height * 0.025;

  static double splashBrandStatementGap(double height) => height * 0.045;

  static double splashLogoContentGap(double height) => height * 0.065;
  static double splashBrandSize(double width) =>
      (width * 0.105).clamp(36.0, 48.0).toDouble();

  static const double splashLogoNameGap = 5;
  static const double splashDividerWidth = 48;
  static const double splashDividerHeight = 1;
  static const double splashDividerTextGap = 16;
  static const double splashSupportingTextGap = 13;
  static const double splashBottomTextGap = 8;

  static const double splashContentMaxWidth = 520;
  static const double splashDescriptionMaxWidth = 285;

  // =========================================================
  // LOGIN SCREEN
  // =========================================================

  // Page spacing
  static double get loginHorizontalPadding => w(28);
  static double get loginTopPadding => h(45);
  static double get loginBottomPadding => h(25);

  // Logo
  static double get loginLogoHeight => h(70);

  // Vertical gaps
  static double get loginLogoTitleGap => h(28);
  static double get loginTitleSubtitleGap => h(7);
  static double get loginSubtitleRoleGap => h(35);
  static double get loginRoleTitleGap => h(14);
  static double get loginRoleFieldsGap => h(28);
  static double get loginFieldGap => h(14);
  static double get loginPasswordButtonGap => h(25);
  static double get loginButtonRegisterGap => h(18);

  // Role selection cards
  static double get loginRoleCardHeight => h(70);
  static double get loginRoleCardGap => w(14);
  static double get loginRoleCardRadius => r(16);
  static double get loginRoleIconSize => r(23);
  static double get loginRoleIconTextGap => w(9);
  static double get loginRoleSelectedGap => w(7);
  static double get loginRoleSelectedIconSize => r(17);

  // Input fields
  static double get loginFieldRadius => r(16);
  static double get loginFieldBorderWidth => 1;
  static double get loginFieldFocusedBorderWidth => 1.2;
  static double get loginPasswordInfoIconSize => r(21);

  // Login button
  static double get loginButtonHeight => h(54);
  static double get loginButtonRadius => r(18);
  static double get loginButtonBorderWidth => 1.5;
  static double get loginLoaderSize => r(22);
  static double get loginLoaderStrokeWidth => 2;

  // Password information popup
  static double get loginPasswordPopupRadius => r(18);
  static double get loginPopupIconGap => w(10);

  // =========================================================
  // REGISTER SCREEN
  // =========================================================

  // Page spacing
  static double get registerHorizontalPadding => w(28);
  static double get registerTopPadding => h(35);
  static double get registerContentBottomPadding => h(10);

  // Logo and heading
  static double get registerLogoHeight => h(70);
  static double get registerLogoTitleGap => h(24);
  static double get registerTitleSubtitleGap => h(6);
  static double get registerSubtitleFieldsGap => h(28);

  // Form field spacing
  static double get registerFieldGap => h(14);
  static double get registerStoreQuestionGap => h(22);
  static double get registerStoreOptionTopGap => h(10);
  static double get registerStoreDetailsGap => h(28);
  static double get registerStoreDescriptionGap => h(6);
  static double get registerStoreFirstFieldGap => h(18);
  static double get registerFormBottomGap => h(20);

  // Input fields
  static double get registerFieldRadius => r(16);
  static double get registerFieldBorderWidth => 1;
  static double get registerFieldFocusedBorderWidth => 1.2;
  static double get registerFieldHorizontalPadding => w(16);
  static double get registerDateVerticalPadding => h(17);
  static double get registerInputIconSize => r(20);
  static double get registerPasswordInfoIconSize => r(21);

  // Store selection
  static double get registerStoreOptionHeight => h(52);
  static double get registerStoreOptionRadius => r(16);
  static double get registerStoreOptionGap => w(12);
  static double get registerStoreOptionIconSize => r(20);
  static double get registerStoreOptionIconTextGap => w(8);

  // Fixed bottom section
  static double get registerBottomHorizontalPadding => w(28);
  static double get registerBottomTopPadding => h(4);
  static double get registerBottomPadding => h(12);
  static double get registerButtonHeight => h(54);
  static double get registerButtonRadius => r(18);
  static double get registerButtonBorderWidth => 1.5;
  static double get registerLoaderSize => r(22);
  static double get registerLoaderStrokeWidth => 2;
  static double get registerButtonLoginGap => h(4);

  // Password popup
  static double get registerPasswordPopupRadius => r(18);
  static double get registerPopupIconGap => w(10);
  // =========================================================
  // ADD ACCESSORIES SCREEN
  // =========================================================

  // Page layout
  static double get accessoriesPageHorizontalPadding => w(20);
  static double get accessoriesPageTopPadding => h(8);
  static double get accessoriesPageBottomPadding => h(24);

  // Top bar
  static double get accessoriesTopBarLeftPadding => w(8);
  static double get accessoriesTopBarRightPadding => w(18);
  static double get accessoriesTopBarVerticalPadding => h(8);
  static double get accessoriesTopBarIconSize => r(19);
  static double get accessoriesTopBarTitleSize => r(17);
  static double get accessoriesTopBarTrailingSpace => w(48);

  // Hero section
  static double get accessoriesHeroPadding => w(18);
  static double get accessoriesHeroRadius => r(18);
  static double get accessoriesHeroTitleSize => r(23);
  static double get accessoriesHeroIconSize => r(51);
  static double get accessoriesHeroEyebrowSize => r(10);
  static double get accessoriesHeroSubtitleSize => r(11);
  static double get accessoriesHeroTextGap => h(7);
  static double get accessoriesHeroLetterSpacing => r(1.8);
  static double get accessoriesHeroProgressGap => h(22);

  // Step progress
  static double get accessoriesProgressTopGap => h(24);
  static double get accessoriesProgressHorizontalPadding => w(13);
  static double get accessoriesProgressVerticalPadding => h(14);
  static double get accessoriesProgressRadius => r(14);
  static double get accessoriesProgressBarHeight => h(4);
  static double get accessoriesProgressBarGap => w(6);
  static double get accessoriesProgressBarRadius => r(10);
  static double get accessoriesProgressLabelGap => h(10);
  static double get accessoriesProgressLabelSize => r(9);

  // Section headings and form spacing
  static double get accessoriesSectionEyebrowSize => r(9);
  static double get accessoriesSectionTitleSize => r(21);
  static double get accessoriesSectionSubtitleSize => r(11);
  static double get accessoriesSectionEyebrowGap => h(5);
  static double get accessoriesSectionTitleGap => h(5);
  static double get accessoriesSectionContentGap => h(18);
  static double get accessoriesSectionSubtitleLineHeight => 1.4;
  static double get accessoriesFieldGap => h(14);
  static double get accessoriesFieldGroupGap => h(16);
  static double get accessoriesPriceFieldGap => w(12);
  static double get accessoriesLabelBottomGap => h(7);
  static double get accessoriesLabelFontSize => r(12);

  // Photo upload and thumbnails
  static double get accessoriesPhotoUploadRadius => r(15);
  static double get accessoriesPhotoUploadHeight => h(155);
  static double get accessoriesPhotoUploadIconSize => r(32);
  static double get accessoriesPhotoUploadIconGap => h(10);
  static double get accessoriesPhotoUploadTitleSize => r(13);
  static double get accessoriesPhotoUploadSubtitleGap => h(5);
  static double get accessoriesPhotoUploadSubtitleSize => r(10);
  static double get accessoriesPhotoListTopGap => h(13);
  static double get accessoriesPhotoListHeight => h(91);
  static double get accessoriesPhotoListGap => w(9);
  static double get accessoriesPhotoThumbnailSize => w(82);
  static double get accessoriesPhotoThumbnailRadius => r(10);

  // Input fields and dropdowns
  static double get accessoriesInputFontSize => r(13);
  static double get accessoriesInputHintFontSize => r(12);
  static double get accessoriesInputHorizontalPadding => w(14);
  static double get accessoriesInputVerticalPadding => h(13);
  static double get accessoriesInputRadius => r(11);
  static double get accessoriesInputFocusedBorderWidth => 1.4;
  static double get accessoriesDropdownMaxHeight => h(320);

  // Choice chips
  static double get accessoriesChipGap => w(8);
  static double get accessoriesChipRunGap => h(8);
  static double get accessoriesChipFontSize => r(11);
  static double get accessoriesChipRadius => r(9);

  // Hint cards
  static double get accessoriesHintCardPadding => w(14);
  static double get accessoriesHintCardRadius => r(12);
  static double get accessoriesHintIconSize => r(20);
  static double get accessoriesHintIconTextGap => w(10);
  static double get accessoriesHintTitleSize => r(12);
  static double get accessoriesHintMessageSize => r(10);
  static double get accessoriesHintMessageLineHeight => 1.45;
  static double get accessoriesHintTextGap => h(4);

  // Review section
  static double get accessoriesReviewCardPadding => w(15);
  static double get accessoriesReviewCardRadius => r(14);
  static double get accessoriesReviewTitleSize => r(13);
  static double get accessoriesReviewCardInnerGap => h(10);
  static double get accessoriesReviewCardGap => h(12);
  static double get accessoriesReviewRowVerticalPadding => h(5);
  static double get accessoriesReviewRowFontSize => r(11);
  static double get accessoriesReviewRowColumnGap => w(12);

  // Navigation and loading
  static double get accessoriesNavigationTopGap => h(24);
  static double get accessoriesNavigationButtonHeight => h(51);
  static double get accessoriesNavigationButtonRadius => r(12);
  static double get accessoriesNavigationButtonGap => w(10);
  static double get accessoriesNavigationIconGap => w(8);
  static double get accessoriesNavigationIconSize => r(17);
  static double get accessoriesLoaderSize => r(20);
  static double get accessoriesLoaderStrokeWidth => 2;
  static double get accessoriesPreviewGap => h(10);
  static double get accessoriesPreviewFontSize => r(10);

  // Dialog
  static double get accessoriesDialogRadius => r(18);
  static double get accessoriesDialogIconSize => r(48);

  // =========================================================
  // ADD ADDRESS SCREEN
  // =========================================================

  // Page layout
  static double get addressPagePadding => w(18);

  // Section headings and spacing
  static double get addressSectionTitleSize => r(17);
  static double get addressSectionTitleBottomGap => h(16);
  static double get addressSectionGap => h(8);

  // Input fields
  static double get addressFieldBottomGap => h(16);
  static double get addressInputFontSize => r(14);
  static double get addressLabelFontSize => r(14);
  static double get addressFieldRadius => r(12);
  static double get addressInputHorizontalPadding => w(14);
  static double get addressInputVerticalPadding => h(16);

  // Address type chips
  static double get addressTypeTitleBottomGap => h(12);
  static double get addressTypeChipGap => w(10);
  static double get addressTypeChipRunGap => h(8);
  static double get addressChipFontSize => r(13);

  // Map section
  static double get addressMapSectionTopGap => h(24);
  static double get addressMapTitleBottomGap => h(8);
  static double get addressDescriptionFontSize => r(14);
  static double get addressMapDescriptionBottomGap => h(14);

  // Map selection button
  static double get addressMapButtonHeight => h(52);
  static double get addressMapButtonRadius => r(12);
  static double get addressMapButtonIconSize => r(20);
  static double get addressMapButtonFontSize => r(14);

  // Selected location card
  static double get addressLocationCardTopGap => h(12);
  static double get addressLocationCardPadding => w(12);
  static double get addressLocationCardRadius => r(10);
  static double get addressLocationIconSize => r(22);
  static double get addressLocationIconTextGap => w(10);
  static double get addressLocationTextSize => r(13);

  // Save button
  static double get addressSaveButtonTopGap => h(30);
  static double get addressSaveButtonHeight => h(54);
  static double get addressSaveButtonRadius => r(12);
  static double get addressSaveButtonFontSize => r(16);
  static double get addressLoaderSize => r(22);

  // =========================================================
  // ADD KIDS OUTFIT SCREEN
  // =========================================================

  // Page layout
  static double get kidsPageHorizontalPadding => w(19);
  static double get kidsPageTopPadding => h(10);
  static double get kidsPageBottomPadding => h(30);

  // Top navigation
  static double get kidsTopBarLeftPadding => w(8);
  static double get kidsTopBarRightPadding => w(17);
  static double get kidsTopBarVerticalPadding => h(7);
  static double get kidsTopBarIconButtonSize => r(40);
  static double get kidsTopBarIconSize => r(19);
  static double get kidsTopBarTitleSize => r(17);
  static double get kidsTopBarTrailingSpace => w(48);

  // Hero banner
  static double get kidsHeroPadding => w(19);
  static double get kidsHeroRadius => r(18);
  static double get kidsHeroTitleSize => r(23);
  static double get kidsHeroIconSize => r(52);
  static double get kidsHeroEyebrowSize => r(10);
  static double get kidsHeroSubtitleSize => r(10);
  static double get kidsHeroLetterSpacing => r(1.8);
  static double get kidsHeroTextGap => h(8);
  static double get kidsHeroSubtitleGap => h(7);
  static double get kidsHeroSectionGap => h(25);

  // Section headings
  static double get kidsSectionNumberSize => r(31);
  static double get kidsSectionNumberRadius => r(9);
  static double get kidsSectionNumberFontSize => r(11);
  static double get kidsSectionNumberTextGap => w(10);
  static double get kidsSectionTitleSize => r(16);
  static double get kidsSectionSubtitleSize => r(11);
  static double get kidsSectionSubtitleGap => h(3);
  static double get kidsSectionContentGap => h(13);
  static double get kidsSectionGap => h(27);

  // Photo upload
  static double get kidsPhotoUploadRadius => r(14);
  static double get kidsPhotoUploadHeight => h(130);
  static double get kidsPhotoUploadIconSize => r(32);
  static double get kidsPhotoUploadIconGap => h(9);
  static double get kidsPhotoUploadTitleSize => r(13);
  static double get kidsPhotoUploadTextGap => h(5);
  static double get kidsPhotoUploadSubtitleSize => r(10);
  static double get kidsPhotoListTopGap => h(12);
  static double get kidsPhotoListHeight => h(88);
  static double get kidsPhotoListGap => w(9);
  static double get kidsPhotoThumbnailSize => w(82);
  static double get kidsPhotoThumbnailRadius => r(10);
  static double get kidsPhotoRemoveOffset => w(2);
  static double get kidsPhotoRemoveRadius => r(10);
  static double get kidsPhotoRemoveIconSize => r(12);
  static double get kidsCoverLeftOffset => w(4);
  static double get kidsCoverBottomOffset => h(4);
  static double get kidsCoverRadius => r(4);
  static double get kidsCoverHorizontalPadding => w(5);
  static double get kidsCoverVerticalPadding => h(2);
  static double get kidsCoverFontSize => r(8);

  // Form labels and fields
  static double get kidsLabelBottomGap => h(7);
  static double get kidsLabelFontSize => r(12);
  static double get kidsRequiredMarkFontSize => r(12);
  static double get kidsFieldGap => h(15);
  static double get kidsInputFontSize => r(12);
  static double get kidsHintFontSize => r(11);
  static double get kidsInputHorizontalPadding => w(13);
  static double get kidsInputVerticalPadding => h(14);
  static double get kidsInputRadius => r(12);
  static double get kidsInputFocusedBorderWidth => 1.3;

  // Publish section
  static double get kidsPublishTopGap => h(28);
  static double get kidsPublishButtonHeight => h(53);
  static double get kidsPublishButtonRadius => r(13);
  static double get kidsPublishButtonBorderWidth => 1;
  static double get kidsPublishButtonFontSize => r(14);
  static double get kidsPublishIconSize => r(17);
  static double get kidsPublishIconTextGap => w(9);
  static double get kidsLoaderSize => r(21);
  static double get kidsLoaderStrokeWidth => 2;

  // Footer
  static double get kidsFooterTopGap => h(12);
  static double get kidsFooterFontSize => r(10);
}
