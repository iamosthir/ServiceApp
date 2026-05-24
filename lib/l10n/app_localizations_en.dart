// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'بخدمتك';

  @override
  String get appTagline => 'Find trusted professionals nearby';

  @override
  String appVersionLabel(String version) {
    return 'v$version';
  }

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonDone => 'Done';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonError => 'Something went wrong';

  @override
  String get commonEmpty => 'Nothing here yet';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonAll => 'All';

  @override
  String get onboarding1Title => 'Find professionals\nnear you instantly';

  @override
  String get onboarding1Body =>
      'Discover trusted mechanics, electricians, and skilled experts right in your area using GPS.';

  @override
  String get onboarding2Title => 'Request service\nin one tap';

  @override
  String get onboarding2Body =>
      'Describe what you need, send the request, and get matched with the right professional fast.';

  @override
  String get onboarding3Title => 'Track your\nprofessional live';

  @override
  String get onboarding3Body =>
      'Watch their location in real-time on the map and know exactly when they’ll arrive.';

  @override
  String get authGetStarted => 'Get started';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authLogout => 'Log out';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authSignInSubtitle => 'Sign in to continue';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authRegisterSubtitle => 'Fill in your details to get started';

  @override
  String get authTabPhone => 'Phone';

  @override
  String get authTabEmail => 'Email';

  @override
  String get authFieldFullName => 'Full name';

  @override
  String get authHintFullName => 'Ahmed Hassan';

  @override
  String get authFieldPhone => 'Phone number';

  @override
  String get authHintPhone => '770 XXX XXXX';

  @override
  String get authFieldEmail => 'Email address';

  @override
  String get authHintEmail => 'you@example.com';

  @override
  String get authFieldPassword => 'Password';

  @override
  String get authHintPassword => 'Enter password';

  @override
  String get authFieldConfirmPassword => 'Confirm password';

  @override
  String get authHintConfirmPassword => 'Re-enter password';

  @override
  String get authFieldNewPassword => 'New password';

  @override
  String get authFieldConfirmNewPassword => 'Confirm new password';

  @override
  String get authRememberMe => 'Remember me';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authSendOtp => 'Send OTP code';

  @override
  String get authOrContinueWith => 'or continue with';

  @override
  String get authSocialGoogle => 'Google';

  @override
  String get authSocialApple => 'Apple';

  @override
  String get authNoAccount => 'Don’t have an account?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authTerms =>
      'By signing up you agree to our Terms and Privacy Policy';

  @override
  String get authAddPhoto => 'Add photo';

  @override
  String get authAddPhotoHint => 'Optional — tap to upload';

  @override
  String get authOtpTitle => 'Verify your phone';

  @override
  String get authOtpSubtitle => 'We’ve sent a 6-digit code to';

  @override
  String get authOtpEdit => 'Edit';

  @override
  String get authVerify => 'Verify';

  @override
  String get authTryAgain => 'Try again';

  @override
  String get authResendCode => 'Resend code';

  @override
  String authResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get authInvalidCode => 'Invalid code. Please check and try again.';

  @override
  String get authIncorrectCode => 'Incorrect code';

  @override
  String get authIncorrectCodeSubtitle => 'The code you entered is invalid';

  @override
  String get authPhoneVerified => 'Phone verified!';

  @override
  String get authPhoneVerifiedSubtitle =>
      'Your account has been created successfully';

  @override
  String get authForgotTitle => 'Reset password';

  @override
  String get authForgotSubtitle =>
      'Enter your phone number and we’ll send you a verification code to reset your password.';

  @override
  String get authForgotHint => 'We’ll send a 6-digit code via SMS';

  @override
  String get authSendVerificationCode => 'Send verification code';

  @override
  String get authResetTitle => 'Create new password';

  @override
  String get authResetSubtitle =>
      'Your new password must be different from your previously used password.';

  @override
  String get authResetAction => 'Reset password';

  @override
  String get authPasswordTopBar => 'New password';

  @override
  String get authRuleMinChars => 'At least 8 characters';

  @override
  String get authRuleNumber => 'Contains a number';

  @override
  String get authRuleSpecial => 'Contains a special character';

  @override
  String get authRuleMatch => 'Passwords match';

  @override
  String get authErrorRequired => 'This field is required';

  @override
  String get authErrorInvalidEmail => 'Enter a valid email address';

  @override
  String get authErrorPhoneLength => 'Enter a valid phone number';

  @override
  String get authErrorPasswordShort => 'Password must be at least 8 characters';

  @override
  String get authErrorPasswordMismatch => 'Passwords don’t match';

  @override
  String get navHome => 'Home';

  @override
  String get navCategories => 'Categories';

  @override
  String get navChat => 'Chat';

  @override
  String get navMarketplace => 'Market';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeSearchHint => 'Search services, professionals…';

  @override
  String get homeSectionLocation => 'Location';

  @override
  String get homeSectionCategories => 'Categories';

  @override
  String get homeSectionNearby => 'Nearby professionals';

  @override
  String get homeSectionFeatured => 'Featured skills';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeMyLocation => 'My location';

  @override
  String get homeSpecialOffer => 'Special offer';

  @override
  String get homeBannerTitle => '50% off your first service';

  @override
  String get homeBannerSubtitle => 'Limited time — new users only';

  @override
  String get homeBannerBookNow => 'Book now';

  @override
  String get homeBadgeVerified => 'Verified';

  @override
  String get homeActionRequest => 'Request';

  @override
  String homeOrders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString orders';
  }

  @override
  String homeDistanceKm(String value) {
    return '$value km';
  }

  @override
  String get categoryCars => 'Cars';

  @override
  String get categoryHomes => 'Homes';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryTech => 'Tech';

  @override
  String get categoryBeauty => 'Beauty';

  @override
  String get categoryDelivery => 'Delivery';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryMore => 'More';

  @override
  String get governorateBaghdad => 'Baghdad';

  @override
  String get governorateErbil => 'Erbil';

  @override
  String get governorateBasra => 'Basra';

  @override
  String get governorateNajaf => 'Najaf';

  @override
  String get governorateSulaymaniyah => 'Sulaymaniyah';

  @override
  String get categoriesScreenTitle => 'Categories';

  @override
  String get chatScreenTitle => 'Messages';

  @override
  String get marketplaceScreenTitle => 'Market';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get categoriesSearchHint => 'Search categories…';

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String categorySubcategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
    );
    return '$_temp0';
  }

  @override
  String subcategorySearchHint(String category) {
    return 'Search in $category…';
  }

  @override
  String get subcategorySectionTitle => 'Subcategories';

  @override
  String subcategoryProsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count professionals',
      one: '1 professional',
    );
    return '$_temp0';
  }

  @override
  String subcategoryNearest(String value) {
    return 'Nearest: $value km';
  }

  @override
  String get subcategoryTopRated => 'Top rated near you';

  @override
  String get proListSearchHint => 'Search professionals…';

  @override
  String get proListResultCountSuffix => 'found near you';

  @override
  String get proListSortNearest => 'Nearest';

  @override
  String get proListSortTopRated => 'Top rated';

  @override
  String get proListActionRequest => 'Request';

  @override
  String get proListActionProfile => 'Profile';

  @override
  String get proTagAvailable => 'Available';

  @override
  String get proTagBusy => 'Busy';

  @override
  String get proTagMobile => 'Mobile';

  @override
  String proTagExpYears(int years) {
    return '$years yr exp';
  }

  @override
  String get proDetailAbout => 'About';

  @override
  String get proDetailGallery => 'Gallery';

  @override
  String get proDetailLocation => 'Location';

  @override
  String get proDetailContact => 'Contact';

  @override
  String get proDetailCall => 'Call';

  @override
  String get proDetailWhatsApp => 'WhatsApp';

  @override
  String get proDetailChat => 'Chat';

  @override
  String proDetailReviewsTitle(int count) {
    return 'Reviews ($count)';
  }

  @override
  String get proDetailRequestService => 'Request service';

  @override
  String get proDetailStatRating => 'Rating';

  @override
  String get proDetailStatOrders => 'Orders';

  @override
  String get proDetailStatKmAway => 'km away';

  @override
  String get proDetailStatMember => 'Member';

  @override
  String get filterTitle => 'Filters';

  @override
  String get filterResetAll => 'Reset all';

  @override
  String get filterMaxDistance => 'Maximum distance';

  @override
  String get filterMinRating => 'Minimum rating';

  @override
  String get filterRatingAny => 'Any';

  @override
  String get filterRatingThreePlus => '3+';

  @override
  String get filterRatingFourPlus => '4+';

  @override
  String get filterRatingFourFivePlus => '4.5+';

  @override
  String get filterAvailability => 'Availability';

  @override
  String get filterAvailableNow => 'Available now';

  @override
  String get filterAvailableNowSub =>
      'Only show professionals accepting orders';

  @override
  String get filterMobileService => 'Mobile service';

  @override
  String get filterMobileServiceSub => 'Can travel to your location';

  @override
  String get filterExperience => 'Experience';

  @override
  String get filterExp1to3 => '1-3 years';

  @override
  String get filterExp3to5 => '3-5 years';

  @override
  String get filterExp5plus => '5+ years';

  @override
  String get filterExp10plus => '10+ years';

  @override
  String get filterApply => 'Apply filters';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get chatListTitle => 'Chats';

  @override
  String chatListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
    );
    return '$_temp0';
  }

  @override
  String get chatListSearchHint => 'Search conversations…';

  @override
  String get chatFilterAll => 'All';

  @override
  String get chatFilterActiveOrders => 'Active orders';

  @override
  String get chatFilterUnread => 'Unread';

  @override
  String get chatStatusTyping => 'Typing';

  @override
  String get chatPreviewPhoto => 'Photo';

  @override
  String chatPreviewYouPrefix(String text) {
    return 'You: $text';
  }

  @override
  String chatRelativeMin(int value) {
    return '$value min';
  }

  @override
  String chatRelativeHour(int value) {
    return '$value h';
  }

  @override
  String get chatRelativeYesterday => 'Yesterday';

  @override
  String get chatActiveOrderTag => 'Active order';

  @override
  String get chatNewConversation => 'New conversation';

  @override
  String get chatEmptyTitle => 'No conversations yet';

  @override
  String get chatEmptyBody => 'Your chats with professionals will appear here.';

  @override
  String get chatDeleteAction => 'Delete';

  @override
  String get chatDeleteConfirmTitle => 'Delete conversation?';

  @override
  String get chatDeleteConfirmBody => 'This can\'t be undone.';

  @override
  String get chatActionsSheetTitle => 'Conversation options';

  @override
  String get chatBlockAction => 'Block';

  @override
  String chatBlockConfirmTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get chatBlockConfirmBody =>
      'They won\'t be able to message you again and this conversation will be removed.';

  @override
  String chatBlockSuccess(String name) {
    return '$name blocked';
  }

  @override
  String get chatBlockFailed => 'Couldn\'t block user. Please try again.';

  @override
  String get chatBlockedBadge => 'Blocked';

  @override
  String get chatRoomBlockedBanner => 'You can\'t reply to this conversation';

  @override
  String get chatRoomOnline => 'Online';

  @override
  String chatRoomLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String chatRoomOrderTitle(String id, String status) {
    return 'Order #$id — $status';
  }

  @override
  String get chatRoomOrderSubtitle => 'Tap to track live location';

  @override
  String get chatRoomOrderStatusOnTheWay => 'On the way';

  @override
  String get chatRoomDateToday => 'Today';

  @override
  String get chatRoomDateYesterday => 'Yesterday';

  @override
  String get chatRoomSharedLocation => 'Shared location';

  @override
  String get chatRoomInputHint => 'Type a message…';

  @override
  String get chatRoomCall => 'Call';

  @override
  String get chatRoomWhatsApp => 'WhatsApp';

  @override
  String get chatRoomInfo => 'Chat info';

  @override
  String get chatInfoTitle => 'Chat info';

  @override
  String get chatInfoOnline => 'Online';

  @override
  String get chatInfoOffline => 'Offline';

  @override
  String get chatInfoLinkedOrder => 'Linked order';

  @override
  String chatInfoOrderId(String id) {
    return 'Order #$id';
  }

  @override
  String get chatInfoSafetyTitle => 'Safety & privacy';

  @override
  String get chatInfoOrderActionsTitle => 'Order actions';

  @override
  String get chatInfoReport => 'Report';

  @override
  String get chatInfoReportSubtitle =>
      'Tell us about unsafe or abusive behavior';

  @override
  String get chatInfoBlock => 'Block';

  @override
  String chatInfoBlockSubtitle(String name) {
    return '$name won\'t be able to message you';
  }

  @override
  String get chatInfoUnblock => 'Unblock';

  @override
  String chatInfoUnblockSubtitle(String name) {
    return 'Allow $name to message you again';
  }

  @override
  String get chatInfoCancelOrder => 'Cancel order';

  @override
  String get chatInfoCancelOrderSubtitle =>
      'Stop work on this order immediately';

  @override
  String get chatInfoQuickCall => 'Call';

  @override
  String get chatInfoQuickWhatsApp => 'WhatsApp';

  @override
  String get chatInfoQuickViewOrder => 'Order';

  @override
  String get chatInfoOrderLabel => 'Linked service';

  @override
  String get reportScreenTitle => 'Report';

  @override
  String reportIntro(String name) {
    return 'Why are you reporting $name?';
  }

  @override
  String get reportSelectReason => 'Select a reason';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonSpamDesc => 'Unwanted or repetitive messages';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonInappropriateDesc => 'Offensive language or imagery';

  @override
  String get reportReasonFraud => 'Fraud or scam';

  @override
  String get reportReasonFraudDesc => 'Suspicious or deceptive behavior';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get reportReasonHarassmentDesc => 'Bullying, threats or abuse';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get reportReasonOtherDesc => 'Tell us more below';

  @override
  String get reportDetailsLabel => 'Additional details';

  @override
  String get reportDetailsHint => 'Share more context (optional)';

  @override
  String get reportSubmitButton => 'Submit report';

  @override
  String get reportSubmitSuccess => 'Report submitted. Thank you.';

  @override
  String get reportSubmitFailed => 'Couldn\'t submit report. Please try again.';

  @override
  String get reportReasonRequired => 'Please pick a reason to continue.';

  @override
  String get reportOtherDescriptionRequired => 'Please describe the issue.';

  @override
  String get reportUserBadge => 'User';

  @override
  String get chatInfoCancelOrderTitle => 'Cancel order?';

  @override
  String get chatInfoCancelOrderHint => 'Reason for cancellation…';

  @override
  String get chatInfoCancelOrderSubmit => 'Confirm cancellation';

  @override
  String get chatInfoCancelOrderSuccess => 'Order cancelled';

  @override
  String get chatInfoCancelOrderFailed =>
      'Couldn\'t cancel the order. Please try again.';

  @override
  String get chatInfoCancelReasonRequired => 'A reason is required to cancel.';

  @override
  String chatInfoUnblockSuccess(String name) {
    return '$name unblocked';
  }

  @override
  String get chatInfoUnblockFailed => 'Couldn\'t unblock. Please try again.';

  @override
  String get chatAttachTitle => 'Share';

  @override
  String get chatAttachCamera => 'Camera';

  @override
  String get chatAttachGallery => 'Gallery';

  @override
  String get chatAttachLocation => 'Location';

  @override
  String get chatAttachDocument => 'Document';

  @override
  String get chatAttachDocumentComingSoon => 'Documents coming soon';

  @override
  String get chatAttachQuickReplies => 'Quick replies';

  @override
  String get chatQuickReplyOnMyWay => 'On my way!';

  @override
  String get chatQuickReplyLate => 'I\'ll be 10 min late';

  @override
  String get chatQuickReplyShareLocation => 'Can you share your location?';

  @override
  String get chatQuickReplyCost => 'How much will it cost?';

  @override
  String get chatQuickReplyThanks => 'Thank you!';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsDarkModeOff => 'Off';

  @override
  String get settingsDarkModeOn => 'On';

  @override
  String get settingsLangCodeEn => 'EN';

  @override
  String get settingsLangCodeAr => 'عر';

  @override
  String get settingsChangePassword => 'Change Password';

  @override
  String get settingsStoreList => 'Store List';

  @override
  String get settingsSkillShowcase => 'Skill Showcase';

  @override
  String get settingsMyFavorites => 'My Favorites';

  @override
  String get settingsMyOrders => 'My Orders';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsBlockedUsers => 'Blocked Users';

  @override
  String get settingsApplyProfessional => 'Apply as Professional';

  @override
  String get settingsProProfile => 'Professional Profile';

  @override
  String get settingsApplicationPending =>
      'Your professional application is under review. This usually takes 1–3 business days. We\'ll notify you once it\'s approved.';

  @override
  String get settingsLogout => 'Log Out';

  @override
  String settingsAppNameVersion(String version) {
    return 'Hirfli v$version';
  }

  @override
  String get profileTitle => 'Profile Details';

  @override
  String get profileChangePhoto => 'Change Photo';

  @override
  String get profileCamera => 'Camera';

  @override
  String get profileGallery => 'Gallery';

  @override
  String get profileFullName => 'Full Name';

  @override
  String get profileFullNameHint => 'Enter your full name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailHint => 'Enter your email';

  @override
  String get profilePhone => 'Phone Number';

  @override
  String get profileGovernorate => 'Governorate';

  @override
  String get profileGovernorateHint => 'Select your governorate';

  @override
  String get profileSave => 'Save Changes';

  @override
  String get profileUpdateSuccess => 'Profile updated successfully';

  @override
  String get profileUpdateFailed => 'Failed to update profile';

  @override
  String get profileAvatarUpdated => 'Photo updated successfully';

  @override
  String get profileNameRequired => 'Name is required';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get changePasswordSecurityTip =>
      'Choose a strong password with at least 8 characters, including a number and a symbol.';

  @override
  String get changePasswordCurrent => 'Current Password';

  @override
  String get changePasswordCurrentHint => 'Enter current password';

  @override
  String get changePasswordNew => 'New Password';

  @override
  String get changePasswordNewHint => 'Enter new password';

  @override
  String get changePasswordConfirm => 'Confirm New Password';

  @override
  String get changePasswordConfirmHint => 'Confirm new password';

  @override
  String get passwordStrengthWeak => 'Weak strength';

  @override
  String get passwordStrengthMedium => 'Medium strength';

  @override
  String get passwordStrengthStrong => 'Strong strength';

  @override
  String get changePasswordCta => 'UPDATE PASSWORD';

  @override
  String get changePasswordAllFieldsRequired => 'Please fill in all fields.';

  @override
  String get changePasswordMinLength =>
      'Password must be at least 8 characters.';

  @override
  String get changePasswordMismatch =>
      'New password and confirmation do not match.';

  @override
  String get changePasswordSuccess => 'Password changed successfully.';

  @override
  String get changePasswordFailed =>
      'Failed to change password. Please try again.';

  @override
  String get favoritesTitle => 'My Favorites';

  @override
  String get favoritesFilterAll => 'All';

  @override
  String get favoritesFilterProfessionals => 'Professionals';

  @override
  String get favoritesFilterStores => 'Stores';

  @override
  String get favoritesFilterSkills => 'Skills';

  @override
  String favoritesProductsCount(int count) {
    return '$count products';
  }

  @override
  String favoritesReviewsCount(int count) {
    return '($count)';
  }

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart icon to save professionals, stores, and skills here.';

  @override
  String get myOrdersTitle => 'My Orders';

  @override
  String get ordersFilterAll => 'All';

  @override
  String get ordersFilterActive => 'Active';

  @override
  String get ordersFilterCompleted => 'Completed';

  @override
  String get ordersFilterCancelled => 'Cancelled';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusInProgress => 'In Progress';

  @override
  String get orderStatusOnTheWay => 'On the Way';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderRateNow => 'Rate Now';

  @override
  String orderPriceIqd(String amount) {
    return '$amount IQD';
  }

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusAccepted => 'Accepted';

  @override
  String get orderStatusArrived => 'Arrived';

  @override
  String get orderStatusRejected => 'Rejected';

  @override
  String get orderTimeJustNow => 'Just now';

  @override
  String orderTimeMinutesAgo(int n) {
    return '${n}m ago';
  }

  @override
  String orderTimeHoursAgo(int n) {
    return '${n}h ago';
  }

  @override
  String orderTimeDaysAgo(int n) {
    return '${n}d ago';
  }

  @override
  String orderPhotosMore(int n) {
    return '+$n';
  }

  @override
  String get orderDetailTitle => 'Order Details';

  @override
  String get orderDetailCustomer => 'Customer';

  @override
  String get orderDetailProfessional => 'Professional';

  @override
  String get orderDetailDescription => 'Description';

  @override
  String get orderDetailLocation => 'Location';

  @override
  String get orderDetailTimeline => 'Timeline';

  @override
  String get orderDetailPhotos => 'Photos';

  @override
  String get orderDetailNotes => 'Notes';

  @override
  String get orderDetailCategory => 'Category';

  @override
  String get orderDetailEstPrice => 'Estimated Price';

  @override
  String get orderDetailFinalPrice => 'Final Price';

  @override
  String get orderDetailRejectionReason => 'Rejection Reason';

  @override
  String get orderDetailCancellationReason => 'Cancellation Reason';

  @override
  String get orderDetailCreatedAt => 'Created';

  @override
  String get orderDetailAcceptedAt => 'Accepted';

  @override
  String get orderDetailStartedAt => 'Started';

  @override
  String get orderDetailCompletedAt => 'Completed';

  @override
  String get orderDetailAcceptBtn => 'Accept';

  @override
  String get orderDetailRejectBtn => 'Reject';

  @override
  String get orderDetailChatBtn => 'Chat';

  @override
  String get orderDetailAcceptSuccess => 'Order accepted';

  @override
  String get orderDetailRejectSuccess => 'Order rejected';

  @override
  String get orderDetailTrackLive => 'Track Live';

  @override
  String get orderRejectDialogTitle => 'Reject Request';

  @override
  String get orderRejectDialogHint => 'Reason for rejection';

  @override
  String get orderRejectDialogSubmit => 'Submit';

  @override
  String get orderRejectReasonRequired => 'Please provide a reason';

  @override
  String get orderChatErrorGeneric => 'Could not open chat';

  @override
  String get orderDetailAdvanceToOnTheWay => 'Start Trip';

  @override
  String get orderDetailAdvanceToArrived => 'Mark as Arrived';

  @override
  String get orderDetailAdvanceToInProgress => 'Start Work';

  @override
  String get orderDetailAdvanceToCompleted => 'Complete Order';

  @override
  String get orderDetailAdvanceSuccess => 'Status updated';

  @override
  String get orderDetailCancelBtn => 'Cancel Order';

  @override
  String get orderDetailCancelSuccess => 'Order cancelled';

  @override
  String get orderCancelDialogTitle => 'Cancel Order';

  @override
  String get orderCancelDialogHint => 'Reason for cancellation';

  @override
  String get orderCancelDialogSubmit => 'Confirm';

  @override
  String get orderCancelReasonRequired => 'Please provide a reason';

  @override
  String get orderCompleteDialogTitle => 'Complete Order';

  @override
  String get orderCompleteDialogHint => 'Final price (IQD)';

  @override
  String get orderCompleteDialogSubmit => 'Complete';

  @override
  String get orderCompletePriceRequired => 'Please enter the final price';

  @override
  String get orderCompletePriceInvalid => 'Enter a valid amount';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportHeroTitle => 'Need Help?';

  @override
  String get supportHeroBody =>
      'Create a support ticket and our team will get back to you within 24 hours.';

  @override
  String get supportNewTicket => 'New Ticket';

  @override
  String get supportRecentTickets => 'Recent Tickets';

  @override
  String get ticketPriorityHigh => 'High';

  @override
  String get ticketPriorityMedium => 'Medium';

  @override
  String get ticketPriorityLow => 'Low';

  @override
  String get ticketPriorityUrgent => 'Urgent';

  @override
  String get ticketStatusOpen => 'Open';

  @override
  String get ticketStatusInProgress => 'In Progress';

  @override
  String get ticketStatusResolved => 'Resolved';

  @override
  String get ticketSummaryAwaitingAdmin => 'Awaiting admin response';

  @override
  String get ticketSummaryReviewing => 'We\'re reviewing your case';

  @override
  String get ticketSummaryFixed => 'Fixed in latest update';

  @override
  String get createTicketTitle => 'New Ticket';

  @override
  String get createTicketSubject => 'Subject';

  @override
  String get createTicketSubjectHint => 'Brief description of your issue';

  @override
  String get createTicketRelatedOrder => 'Related Order (Optional)';

  @override
  String get createTicketRelatedOrderHint => 'Select order…';

  @override
  String get createTicketPriority => 'Priority';

  @override
  String get createTicketDescription => 'Description';

  @override
  String get createTicketDescriptionHint => 'Describe your issue in detail…';

  @override
  String get createTicketAttach => 'Attach file (optional)';

  @override
  String get createTicketSubmit => 'SUBMIT TICKET';

  @override
  String get ticketDetailTitle => 'Ticket Detail';

  @override
  String get ticketHighPriorityLabel => 'High Priority';

  @override
  String ticketOrderRef(String id) {
    return 'Order: $id';
  }

  @override
  String get ticketSupportTeam => 'Support Team';

  @override
  String get ticketReplyHint => 'Type your reply…';

  @override
  String get blockedUsersTitle => 'Blocked Users';

  @override
  String get blockedUnblock => 'Unblock';

  @override
  String get blockedReasonInappropriate => 'Inappropriate messages';

  @override
  String get blockedReasonSpam => 'Spam';

  @override
  String blockedOnDate(String date) {
    return 'Blocked on $date';
  }

  @override
  String get blockedEmptyHint =>
      'Unblocking a user will allow them to contact you again.';

  @override
  String blockedConfirmTitle(String name) {
    return 'Unblock $name?';
  }

  @override
  String get blockedConfirmBody => 'They\'ll be able to contact you again.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutTagline => 'Your Trusted Services Marketplace';

  @override
  String get aboutTerms => 'Terms of Service';

  @override
  String get aboutPrivacy => 'Privacy Policy';

  @override
  String get aboutLicenses => 'Licenses';

  @override
  String get aboutCredits =>
      'Built with care for service professionals and customers across Iraq.';

  @override
  String get aboutCopyright => '© 2025 Hirfli. All rights reserved.';

  @override
  String get logoutSheetTitle => 'Log Out?';

  @override
  String get logoutSheetBody =>
      'Are you sure you want to log out of your account?';

  @override
  String get logoutSheetConfirm => 'Log Out';

  @override
  String get proDetailAvailableNow => 'Available Now';

  @override
  String proDetailStatReviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get proDetailStatOrdersDone => 'Orders done';

  @override
  String get proDetailStatYearsExp => 'yrs exp.';

  @override
  String get proDetailSpecialization => 'Specialization';

  @override
  String get proDetailGallerySection => 'Gallery';

  @override
  String get proDetailViewAll => 'View All';

  @override
  String get proDetailReviewsSection => 'Reviews';

  @override
  String proDetailReviewsSeeAll(int count) {
    return 'See All ($count)';
  }

  @override
  String get proDetailLocationSection => 'Location';

  @override
  String get proDetailOpenMaps => 'Open in Maps';

  @override
  String proDetailDistanceFromYou(String address, String km) {
    return '$address — $km km from you';
  }

  @override
  String get proDetailRequestCta => 'REQUEST SERVICE';

  @override
  String proDetailGalleryMore(int count) {
    return '+$count';
  }

  @override
  String get proDetailSpecTagEngine => 'Engine Repair';

  @override
  String get proDetailSpecTagTransmission => 'Transmission';

  @override
  String get proDetailSpecTagAmericanCars => 'American Cars';

  @override
  String get proDetailSpecTagAc => 'AC Systems';

  @override
  String get proDetailSpecTagDiagnostics => 'Diagnostics';

  @override
  String get proDetailNoBio => 'This professional hasn\'t added a bio yet.';

  @override
  String get proDetailNoGallery => 'No gallery photos yet.';

  @override
  String get proDetailNoReviews =>
      'No reviews yet — be the first to leave one.';

  @override
  String get proDetailTagAvailable => 'Available';

  @override
  String get proDetailTagMobile => 'Mobile Service';

  @override
  String proDetailTagExperience(int years) {
    return '$years+ years';
  }

  @override
  String get requestServiceTitle => 'Request Service';

  @override
  String get requestServiceCategory => 'Service Category';

  @override
  String get requestServiceTitleLabel => 'Request Title';

  @override
  String get requestServiceTitleHint => 'e.g. Ford F-150 engine check';

  @override
  String get requestServiceDescription => 'Description';

  @override
  String get requestServiceDescriptionHint =>
      'Describe the issue in detail — what happened, when, any symptoms...';

  @override
  String requestServiceCharCounter(int current, int max) {
    return '$current / $max';
  }

  @override
  String get requestServicePhotos => 'Photos (Optional)';

  @override
  String get requestServicePhotoThumbnail => 'Thumbnail';

  @override
  String get requestServicePhotoAdd => 'Add Photo';

  @override
  String requestServicePhotoCount(int current, int max) {
    return '$current / $max';
  }

  @override
  String get requestServiceLocation => 'Your Location';

  @override
  String get requestServiceLocationChange => 'Change';

  @override
  String get requestServiceWhenLabel => 'When do you need this?';

  @override
  String get requestServiceWhenNow => 'Now';

  @override
  String get requestServiceWhenToday => 'Today Later';

  @override
  String get requestServiceWhenSchedule => 'Schedule';

  @override
  String get requestServiceEstimatedPrice => 'Estimated Price (IQD)';

  @override
  String get requestServiceEstimatedPriceHint => 'e.g. 25000';

  @override
  String get requestServiceNotes => 'Notes (Optional)';

  @override
  String get requestServiceNotesHint =>
      'Any additional details for the professional...';

  @override
  String get requestServiceNotice =>
      'The professional will review your request and may provide a price estimate before accepting.';

  @override
  String get requestServiceSubmit => 'SUBMIT REQUEST';

  @override
  String get requestServiceSubmitting => 'Submitting...';

  @override
  String get requestServiceSuccess => 'Service request submitted successfully!';

  @override
  String get requestServiceErrorGeneric =>
      'Failed to submit request. Please try again.';

  @override
  String get requestServiceDefaultAddressTitle => 'Al-Karadah District';

  @override
  String get requestServiceDefaultAddressSubtitle => 'Baghdad, Iraq';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsReadAll => 'Read All';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationsGroupToday => 'Today';

  @override
  String get notificationsGroupYesterday => 'Yesterday';

  @override
  String get notificationsGroupEarlierWeek => 'Earlier This Week';

  @override
  String get notifAcceptedTitle => 'Request Accepted';

  @override
  String get notifAcceptedBody =>
      'Hassan Mechanic accepted your service request for Ford F-150 engine repair.';

  @override
  String get notifOnTheWayTitle => 'On The Way';

  @override
  String get notifOnTheWayBody => 'Hassan is heading to you — ETA 12 minutes.';

  @override
  String get notifNewMessageTitle => 'New Message';

  @override
  String get notifNewMessageBody =>
      'Hassan: I\'m bringing the diagnostic tool, should be there soon.';

  @override
  String get notifCompletedTitle => 'Service Completed';

  @override
  String get notifCompletedBody =>
      'Your AC repair with Omar HVAC has been completed. Rate your experience!';

  @override
  String get notifArrivedTitle => 'They\'re Here';

  @override
  String get notifArrivedBody => 'Omar HVAC has arrived at your location.';

  @override
  String get notifRatePromptTitle => 'Rate Your Experience';

  @override
  String get notifRatePromptBody =>
      'How was your service with Omar HVAC? Tap to leave a review.';

  @override
  String get notifStoreApprovedTitle => 'Store Approved';

  @override
  String get notifStoreApprovedBody =>
      'Your store \"Noor Handicrafts\" is now live and visible to customers.';

  @override
  String get notifProApprovedTitle => 'Welcome';

  @override
  String get notifProApprovedBody =>
      'Your professional account has been approved. You can now receive service requests.';

  @override
  String notifTimeMinutesAgo(int count) {
    return '$count minutes ago';
  }

  @override
  String notifTimeYesterdayAt(String time) {
    return 'Yesterday, $time';
  }

  @override
  String notifTimeWeekday(String weekday, String time) {
    return '$weekday, $time';
  }

  @override
  String get trackingTitle => 'Order Tracking';

  @override
  String get trackingStepPending => 'Pending';

  @override
  String get trackingStepAccepted => 'Accepted';

  @override
  String get trackingStepOnTheWay => 'On the Way';

  @override
  String get trackingStepArrived => 'Arrived';

  @override
  String get trackingStepWorking => 'Working';

  @override
  String get trackingStepDone => 'Done';

  @override
  String get trackingMarkerYou => 'You';

  @override
  String get trackingEtaLabel => 'ETA';

  @override
  String get trackingEtaUnit => 'minutes';

  @override
  String get trackingDistanceLabel => 'Distance';

  @override
  String get trackingDistanceUnit => 'kilometers';

  @override
  String get trackingChat => 'Chat';

  @override
  String get trackingCall => 'Call';

  @override
  String get trackingOrderDetails => 'Order Details';

  @override
  String get trackingService => 'Service';

  @override
  String get trackingCategory => 'Category';

  @override
  String get trackingEstimatedPrice => 'Estimated Price';

  @override
  String get trackingRequested => 'Requested';

  @override
  String trackingRequestedAt(String time) {
    return 'Today, $time';
  }

  @override
  String get trackingCancelOrder => 'Cancel Order';

  @override
  String get reviewTitle => 'Leave a Review';

  @override
  String get reviewCompleted => 'Service Completed!';

  @override
  String get reviewHowWas => 'How was the service?';

  @override
  String get reviewLabelPoor => 'Poor';

  @override
  String get reviewLabelFair => 'Fair';

  @override
  String get reviewLabelGood => 'Good';

  @override
  String get reviewLabelGreat => 'Great!';

  @override
  String get reviewLabelExcellent => 'Excellent!';

  @override
  String get reviewWhatWentWell => 'What went well?';

  @override
  String get reviewTagOnTime => 'On Time';

  @override
  String get reviewTagProfessional => 'Professional';

  @override
  String get reviewTagFairPrice => 'Fair Price';

  @override
  String get reviewTagGoodQuality => 'Good Quality';

  @override
  String get reviewTagFriendly => 'Friendly';

  @override
  String get reviewTagCleanWork => 'Clean Work';

  @override
  String get reviewCommentLabel => 'Write a review (optional)';

  @override
  String get reviewCommentHint => 'Share your experience with others...';

  @override
  String get reviewSubmit => 'SUBMIT REVIEW';

  @override
  String get reviewSubmitSuccess => 'Review submitted successfully!';

  @override
  String get proRegTitle => 'Become a Professional';

  @override
  String proRegStepCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String get proRegCategory => 'Category';

  @override
  String get proRegSubcategory => 'Subcategory';

  @override
  String get proRegCustomCategory => 'Category not listed? Write your own';

  @override
  String get proRegFullName => 'Full Name';

  @override
  String get proRegFullNameHint => 'Your display name';

  @override
  String get proRegPhone => 'Phone Number';

  @override
  String get proRegPhoneHint => '770 123 4567';

  @override
  String get proRegExperience => 'Years of Experience';

  @override
  String get proRegExp0to2 => '0-2';

  @override
  String get proRegExp3to5 => '3-5';

  @override
  String get proRegExp6to10 => '6-10';

  @override
  String get proRegExp10plus => '10+';

  @override
  String get proRegSpecialization => 'Specialization';

  @override
  String get proRegSpecializationHint => 'e.g. Ford & Chevrolet engines';

  @override
  String get proRegWorkLocation => 'Work Location';

  @override
  String get proRegDragToSet => 'Drag to set location';

  @override
  String get proRegEditAddress => 'Edit';

  @override
  String get proRegBio => 'Bio / About You';

  @override
  String get proRegBioHint =>
      'Tell customers about your skills, experience, and what makes you different...';

  @override
  String get proRegNotice =>
      'Your application will be reviewed by our team. You\'ll be notified once approved (usually within 24 hours).';

  @override
  String get proRegSubmit => 'SUBMIT APPLICATION';

  @override
  String get proRegCategoryRequired =>
      'Please select a category and subcategory.';

  @override
  String get proRegSuccess => 'Your application has been submitted for review.';

  @override
  String get proRegFailed => 'Failed to submit application. Please try again.';

  @override
  String get skillShowcaseTitle => 'Skill Showcase';

  @override
  String get skillShowcaseSearchHint => 'Search skills...';

  @override
  String get skillFilterAll => 'All';

  @override
  String get skillFilterArt => 'Art & Design';

  @override
  String get skillFilterCrafts => 'Crafts';

  @override
  String get skillFilterTech => 'Tech';

  @override
  String get skillFilterFood => 'Food';

  @override
  String skillOrdersCount(int count) {
    return '$count orders';
  }

  @override
  String skillReviewsCount(int count) {
    return '($count reviews)';
  }

  @override
  String skillOrdersCompleted(int count) {
    return '$count orders completed';
  }

  @override
  String get skillAboutSection => 'About This Skill';

  @override
  String get skillWhatsIncluded => 'What\'s Included';

  @override
  String get skillCreatedBy => 'Created by';

  @override
  String get skillReviewsSection => 'Reviews';

  @override
  String get skillSeeAll => 'See All';

  @override
  String get skillRequestCta => 'REQUEST THIS SKILL';

  @override
  String get skillCreateTitle => 'Showcase Your Skill';

  @override
  String get skillCreatePhotos => 'Photos';

  @override
  String get skillCreateAddPhotos => 'Add Photos';

  @override
  String get skillCreatePhotoLimits => 'Min 1, Max 8';

  @override
  String get skillCreateSkillTitle => 'Skill Title';

  @override
  String get skillCreateSkillTitleHint => 'e.g. Modern Arabic Calligraphy';

  @override
  String get skillCreateCategory => 'Category';

  @override
  String get skillCreateCategoryHint => 'Select category...';

  @override
  String get skillCreateDescription => 'Description';

  @override
  String get skillCreateDescriptionHint =>
      'Describe what you offer, your experience, and what makes your skill special...';

  @override
  String get skillCreateIncluded => 'What\'s Included (Optional)';

  @override
  String get skillCreateIncludedHint =>
      'List what customers get — materials, delivery, revisions, etc.';

  @override
  String get skillCreateNotice =>
      'Your skill showcase will be reviewed before it appears publicly. You\'ll be notified once approved.';

  @override
  String get skillCreateSubmit => 'SUBMIT FOR REVIEW';

  @override
  String get skillEditTitle => 'Edit Skill Showcase';

  @override
  String get skillEditSubmit => 'SAVE CHANGES';

  @override
  String get skillEditNotice =>
      'Changes will be re-reviewed before they appear publicly. Photos can\'t be edited once a showcase is submitted.';

  @override
  String get skillEditPhotosReadOnly =>
      'Photos can\'t be changed after submission.';

  @override
  String get skillEditPhotosNone => 'No photos on file';

  @override
  String get mySkillsTitle => 'My Skill Showcase';

  @override
  String get mySkillsTotal => 'TOTAL';

  @override
  String get mySkillsActive => 'ACTIVE';

  @override
  String get mySkillsPending => 'PENDING';

  @override
  String get mySkillsRejected => 'REJECTED';

  @override
  String get mySkillsStatusApproved => 'Active';

  @override
  String get mySkillsStatusPending => 'Under Review';

  @override
  String get mySkillsStatusRejected => 'Rejected';

  @override
  String get mySkillsFilterButton => 'Filter by category';

  @override
  String get mySkillsFilterTitle => 'Filter Skills';

  @override
  String get mySkillsFilterCategorySection => 'Category';

  @override
  String get mySkillsAddNew => 'Add a new skill';

  @override
  String get mySkillsAddNewSub => 'Share another talent with customers';

  @override
  String get mySkillsEmptyTitle => 'No skill showcases yet';

  @override
  String get mySkillsEmptySubtitle =>
      'Share a skill you\'re proud of. Customers can request it directly.';

  @override
  String get mySkillsCreateFirst => 'Showcase Your First Skill';

  @override
  String get mySkillsNoMatch => 'No skills match this filter';

  @override
  String get deleteSkillTitle => 'Delete this showcase?';

  @override
  String deleteSkillBody(String title) {
    return '\"$title\" will be permanently removed. This can\'t be undone.';
  }

  @override
  String get commonView => 'View';

  @override
  String get proDashGreeting => 'Good morning';

  @override
  String get proDashAvailable => 'Available';

  @override
  String get proDashUnavailable => 'Unavailable';

  @override
  String get proDashStatThisMonth => 'This Month';

  @override
  String get proDashStatIqdEarned => 'IQD Earned';

  @override
  String get proDashStatRating => 'Rating';

  @override
  String get proDashActionHistory => 'History';

  @override
  String get proDashActionEarnings => 'Earnings';

  @override
  String get proDashActionProfile => 'Profile';

  @override
  String get proDashActionGallery => 'Gallery';

  @override
  String get proDashIncomingRequests => 'Incoming Requests';

  @override
  String get proDashSeeAll => 'See All';

  @override
  String get proDashRequestNew => 'New';

  @override
  String proDashTimeMinAgo(int count) {
    return '$count min ago';
  }

  @override
  String get proDashDecline => 'Decline';

  @override
  String get proDashAccept => 'Accept Request';

  @override
  String get proActiveTitle => 'Active Order';

  @override
  String get proActiveStatusOnTheWay => 'On the Way';

  @override
  String get proActiveDistance => 'Distance';

  @override
  String get proActiveEta => 'ETA';

  @override
  String get proActiveEstPrice => 'Est. Price';

  @override
  String get proActiveCategory => 'Category';

  @override
  String get proActiveLiveBroadcast => 'Live Location Broadcasting';

  @override
  String get proActiveBroadcastActive => 'Active — updating every 5s';

  @override
  String get proActiveOpenMaps => 'Open in Google Maps';

  @override
  String get proActiveUpdateStatus => 'Update Status';

  @override
  String get proActiveBtnArrived => 'I\'ve Arrived';

  @override
  String get proActiveBtnStartWorking => 'Start Working';

  @override
  String get proActiveBtnMarkComplete => 'Mark as Completed';

  @override
  String get proHistoryTitle => 'Order History';

  @override
  String proHistoryTabAll(int count) {
    return 'All ($count)';
  }

  @override
  String get proHistoryTabCompleted => 'Completed';

  @override
  String get proHistoryTabCancelled => 'Cancelled';

  @override
  String get proHistoryMonthApril => 'April 2025';

  @override
  String get proHistoryMonthMarch => 'March 2025';

  @override
  String get proHistoryCancelledLabel => 'Cancelled';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get earningsTotalLabel => 'Total Earnings (April)';

  @override
  String get earningsIqd => 'IQD';

  @override
  String get earningsStatOrders => 'Orders';

  @override
  String get earningsStatCommission => 'Commission';

  @override
  String get earningsStatRate => 'Rate';

  @override
  String get earningsPeriodWeek => 'Week';

  @override
  String get earningsPeriodMonth => 'Month';

  @override
  String get earningsPeriodYear => 'Year';

  @override
  String get earningsWeeklyBreakdown => 'Weekly Breakdown';

  @override
  String get earningsRecentTransactions => 'Recent Transactions';

  @override
  String earningsCommissionLabel(String date, String amount) {
    return '$date · Commission: $amount IQD';
  }

  @override
  String get proProfileTitle => 'My Profile';

  @override
  String get proProfileApproved => 'Approved';

  @override
  String get proProfileDisplayName => 'Display Name';

  @override
  String get proProfileSpecialization => 'Specialization';

  @override
  String get proProfileExperience => 'Experience';

  @override
  String get proProfileWorkLocation => 'Work Location';

  @override
  String get proProfileBio => 'Bio';

  @override
  String proProfileExpYearsValue(int years) {
    return '$years years';
  }

  @override
  String proProfileGallerySection(int count) {
    return 'Gallery ($count)';
  }

  @override
  String get proProfileCategory => 'Category';

  @override
  String get proProfileSubcategory => 'Subcategory';

  @override
  String get proProfileAddPhotos => 'Add Photos';

  @override
  String get proProfileManage => 'Manage';

  @override
  String get proProfileMobileService => 'Mobile Service';

  @override
  String get proProfileMobileDesc => 'I can travel to customers';

  @override
  String get ordersEmpty => 'You have no orders here yet';

  @override
  String get ordersErrorTitle => 'Couldn\'t load orders';

  @override
  String get incomingRequestsEmpty => 'No incoming requests right now';

  @override
  String get noActiveOrder => 'No active order at the moment';

  @override
  String get cancelOrderTitle => 'Cancel order';

  @override
  String get cancelOrderHint => 'Tell us why you\'re cancelling';

  @override
  String get cancelOrderConfirm => 'Cancel order';

  @override
  String get cancelOrderKeep => 'Keep order';

  @override
  String get rejectRequestTitle => 'Reject request';

  @override
  String get rejectRequestHint => 'Why are you rejecting this request?';

  @override
  String get rejectRequestConfirm => 'Reject';

  @override
  String get marketplaceTitle => 'Marketplace';

  @override
  String get marketplaceSubtitle => 'Discover handmade and unique work';

  @override
  String get marketplaceSearchHint => 'Search stores and products…';

  @override
  String get marketplaceMyStore => 'My store';

  @override
  String get marketplaceFilterAll => 'All stores';

  @override
  String get marketplaceFilterHandmade => 'Handmade';

  @override
  String get marketplaceFilterProducts => 'Products';

  @override
  String get marketplaceFilterTopRated => 'Top rated';

  @override
  String get marketplaceTypeHandmade => 'Handmade';

  @override
  String get marketplaceTypeNonHandmade => 'Non-handmade';

  @override
  String get marketplaceTypeMixed => 'Mixed';

  @override
  String marketplaceProductCount(int count) {
    return '$count products';
  }

  @override
  String get marketplacePendingApproval => 'Pending approval';

  @override
  String get marketplaceHandmadeCrafts => 'Handmade crafts';

  @override
  String get marketplaceNonHandmadeStore => 'Product store';

  @override
  String get marketplaceMixedStore => 'Mixed items';

  @override
  String get marketplaceStatRating => 'Rating';

  @override
  String get marketplaceStatProducts => 'Products';

  @override
  String get marketplaceStatSales => 'Sales';

  @override
  String get marketplaceStatActive => 'Active';

  @override
  String marketplaceYearsActiveShort(int years) {
    return '${years}y';
  }

  @override
  String get marketplaceActionCall => 'Call';

  @override
  String get marketplaceActionWhatsApp => 'WhatsApp';

  @override
  String get marketplaceActionChat => 'Chat';

  @override
  String get marketplaceProductsSection => 'Products';

  @override
  String get marketplaceProductSearchHint => 'Search in this store…';

  @override
  String get marketplaceContactForPrice => 'Contact for price';

  @override
  String marketplaceViewsCount(int count) {
    return '$count views';
  }

  @override
  String marketplacePostedAgo(int days) {
    return '$days days ago';
  }

  @override
  String get marketplaceDescriptionHeader => 'Description';

  @override
  String get marketplaceSellerHeader => 'Seller';

  @override
  String marketplaceSellerSummary(String rating, int count) {
    return '$rating rating · $count products';
  }

  @override
  String get marketplaceContactSeller => 'Contact seller';

  @override
  String get marketplaceCreateStoreTitle => 'Create your store';

  @override
  String get marketplaceUploadCoverTitle => 'Upload cover photo';

  @override
  String get marketplaceUploadCoverSub => 'Recommended: 1080 × 400px';

  @override
  String get marketplaceStoreLogo => 'Store logo';

  @override
  String get marketplaceStoreLogoSub => 'Square, min 200×200px';

  @override
  String get marketplaceFieldStoreName => 'Store name';

  @override
  String get marketplaceFieldStoreNameHint => 'Enter your store name';

  @override
  String get marketplaceFieldDescription => 'Description';

  @override
  String get marketplaceFieldDescriptionHint => 'Describe what you sell…';

  @override
  String get marketplaceFieldStoreType => 'Store type';

  @override
  String get marketplaceFieldGovernorate => 'Governorate';

  @override
  String get marketplaceFieldPhone => 'Phone number';

  @override
  String get marketplaceFieldWhatsApp => 'WhatsApp number';

  @override
  String get marketplacePhoneHintIq => '+964 XXX XXX XXXX';

  @override
  String get marketplaceReviewNotice =>
      'Your store will be reviewed by our team before it goes live. This usually takes 24-48 hours.';

  @override
  String get marketplaceEditStoreTitle => 'Edit Store';

  @override
  String get marketplaceUpdateStoreSubmit => 'Update Store';

  @override
  String get marketplaceCreateStoreSubmit => 'Submit for review';

  @override
  String get marketplaceAddProductTitle => 'Add product';

  @override
  String get marketplaceProductPhotosLabel => 'Product photos';

  @override
  String get marketplaceProductPhotosHint =>
      'First photo is the thumbnail. Max 6 photos, 10MB each.';

  @override
  String get marketplaceFieldProductName => 'Product name';

  @override
  String get marketplaceFieldProductNameHint => 'e.g. Crochet tote bag';

  @override
  String get marketplaceFieldPrice => 'Price';

  @override
  String get marketplacePriceHintOptional =>
      'Leave empty for \"Contact for price\"';

  @override
  String get marketplaceFieldCategory => 'Category';

  @override
  String get marketplaceProductReviewNotice =>
      'Products are reviewed before appearing in your store. Keep photos clear and descriptions accurate.';

  @override
  String get marketplaceAddProductSubmit => 'Add product';

  @override
  String get marketplaceValidationNameRequired => 'Product name is required';

  @override
  String get marketplaceValidationDescRequired => 'Description is required';

  @override
  String get marketplaceValidationPhotosRequired => 'Add at least one photo';

  @override
  String get marketplaceSelectGovernorate => 'Select governorate';

  @override
  String get marketplaceSelectCategory => 'Select category';

  @override
  String get marketplaceEmptyStores => 'No stores found yet';

  @override
  String get marketplaceEmptyProducts => 'No products yet';

  @override
  String get searchTypeProducts => 'Products';

  @override
  String get searchPromptTitle => 'Search for anything';

  @override
  String get searchPromptSubtitle =>
      'Find professionals, stores, products, and skills';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get searchNoResultsSubtitle => 'Try different keywords or filters';

  @override
  String get connectivityOffline => 'No internet connection';

  @override
  String get connectivityBack => 'Back online';

  @override
  String get sessionExpired => 'Session expired. Please sign in again.';

  @override
  String get connectionLost => 'Connection lost. Reconnecting…';

  @override
  String get connectionReconnected => 'Connection restored';

  @override
  String get connectionFailed =>
      'Unable to connect. Please check your network.';

  @override
  String get imageLoadError => 'Failed to load image';

  @override
  String get myStoresTitle => 'My Stores';

  @override
  String get myStoresTotal => 'TOTAL';

  @override
  String get myStoresActive => 'ACTIVE';

  @override
  String get myStoresPending => 'PENDING';

  @override
  String get myStoresRejected => 'REJECTED';

  @override
  String myStoresFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String get myStoresFilterActive => 'Active';

  @override
  String get myStoresFilterPending => 'Pending';

  @override
  String get myStoresFilterRejected => 'Rejected';

  @override
  String get myStoresStatusActive => 'Active';

  @override
  String get myStoresStatusUnderReview => 'Under Review';

  @override
  String get myStoresStatusRejected => 'Rejected';

  @override
  String get myStoresAwaitingReview => 'Awaiting Admin Review';

  @override
  String get myStoresSubmittedAgo => 'Usually approved within 24 hours';

  @override
  String get myStoresRejectionReason => 'Rejection Reason';

  @override
  String get myStoresEditSubmission => 'Edit Submission';

  @override
  String get myStoresFixResubmit => 'Fix & Resubmit';

  @override
  String get myStoresShowStore => 'Show Store';

  @override
  String get myStoresAddProduct => 'Add Product';

  @override
  String get myStoresManage => 'Manage';

  @override
  String get myStoresCreateNew => 'Create New Store';

  @override
  String get myStoresCreateNewSub => 'Start selling on Hirfli marketplace';

  @override
  String get myStoresQuickTip => 'Quick Tip';

  @override
  String get myStoresTip1 =>
      'Stores with high-quality cover images and logos get approved 3× faster.';

  @override
  String get myStoresTip2 =>
      'Add at least 5 products to increase your store visibility.';

  @override
  String get myStoresTip3 =>
      'Respond to customer messages quickly to boost your rating.';

  @override
  String get myStoresEmptyTitle => 'No Stores Yet';

  @override
  String get myStoresEmptySubtitle => 'Start your journey as a seller';

  @override
  String get myStoresCreateFirst => 'Create Your First Store';
}
