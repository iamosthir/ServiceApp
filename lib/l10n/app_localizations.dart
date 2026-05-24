import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'بخدمتك'**
  String get appName;

  /// Short tagline under the app name
  ///
  /// In en, this message translates to:
  /// **'Find trusted professionals nearby'**
  String get appTagline;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String appVersionLabel(String version);

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonError;

  /// No description provided for @commonEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get commonEmpty;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Find professionals\nnear you instantly'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Discover trusted mechanics, electricians, and skilled experts right in your area using GPS.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Request service\nin one tap'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need, send the request, and get matched with the right professional fast.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Track your\nprofessional live'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Watch their location in real-time on the map and know exactly when they’ll arrive.'**
  String get onboarding3Body;

  /// No description provided for @authGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get authGetStarted;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get authLogout;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get authSignInSubtitle;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in your details to get started'**
  String get authRegisterSubtitle;

  /// No description provided for @authTabPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get authTabPhone;

  /// No description provided for @authTabEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authTabEmail;

  /// No description provided for @authFieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFieldFullName;

  /// No description provided for @authHintFullName.
  ///
  /// In en, this message translates to:
  /// **'Ahmed Hassan'**
  String get authHintFullName;

  /// No description provided for @authFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authFieldPhone;

  /// No description provided for @authHintPhone.
  ///
  /// In en, this message translates to:
  /// **'770 XXX XXXX'**
  String get authHintPhone;

  /// No description provided for @authFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authFieldEmail;

  /// No description provided for @authHintEmail.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authHintEmail;

  /// No description provided for @authFieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authFieldPassword;

  /// No description provided for @authHintPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get authHintPassword;

  /// No description provided for @authFieldConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authFieldConfirmPassword;

  /// No description provided for @authHintConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get authHintConfirmPassword;

  /// No description provided for @authFieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authFieldNewPassword;

  /// No description provided for @authFieldConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authFieldConfirmNewPassword;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get authRememberMe;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP code'**
  String get authSendOtp;

  /// No description provided for @authOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get authOrContinueWith;

  /// No description provided for @authSocialGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get authSocialGoogle;

  /// No description provided for @authSocialApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get authSocialApple;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authTerms.
  ///
  /// In en, this message translates to:
  /// **'By signing up you agree to our Terms and Privacy Policy'**
  String get authTerms;

  /// No description provided for @authAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get authAddPhoto;

  /// No description provided for @authAddPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — tap to upload'**
  String get authAddPhotoHint;

  /// No description provided for @authOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get authOtpTitle;

  /// No description provided for @authOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We’ve sent a 6-digit code to'**
  String get authOtpSubtitle;

  /// No description provided for @authOtpEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get authOtpEdit;

  /// No description provided for @authVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authVerify;

  /// No description provided for @authTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get authTryAgain;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String authResendIn(String time);

  /// No description provided for @authInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid code. Please check and try again.'**
  String get authInvalidCode;

  /// No description provided for @authIncorrectCode.
  ///
  /// In en, this message translates to:
  /// **'Incorrect code'**
  String get authIncorrectCode;

  /// No description provided for @authIncorrectCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The code you entered is invalid'**
  String get authIncorrectCodeSubtitle;

  /// No description provided for @authPhoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Phone verified!'**
  String get authPhoneVerified;

  /// No description provided for @authPhoneVerifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your account has been created successfully'**
  String get authPhoneVerifiedSubtitle;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotTitle;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number and we’ll send you a verification code to reset your password.'**
  String get authForgotSubtitle;

  /// No description provided for @authForgotHint.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a 6-digit code via SMS'**
  String get authForgotHint;

  /// No description provided for @authSendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get authSendVerificationCode;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Create new password'**
  String get authResetTitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your new password must be different from your previously used password.'**
  String get authResetSubtitle;

  /// No description provided for @authResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetAction;

  /// No description provided for @authPasswordTopBar.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authPasswordTopBar;

  /// No description provided for @authRuleMinChars.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authRuleMinChars;

  /// No description provided for @authRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'Contains a number'**
  String get authRuleNumber;

  /// No description provided for @authRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'Contains a special character'**
  String get authRuleSpecial;

  /// No description provided for @authRuleMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get authRuleMatch;

  /// No description provided for @authErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get authErrorRequired;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorPhoneLength.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get authErrorPhoneLength;

  /// No description provided for @authErrorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authErrorPasswordShort;

  /// No description provided for @authErrorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don’t match'**
  String get authErrorPasswordMismatch;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get navMarketplace;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search services, professionals…'**
  String get homeSearchHint;

  /// No description provided for @homeSectionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get homeSectionLocation;

  /// No description provided for @homeSectionCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get homeSectionCategories;

  /// No description provided for @homeSectionNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby professionals'**
  String get homeSectionNearby;

  /// No description provided for @homeSectionFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured skills'**
  String get homeSectionFeatured;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get homeMyLocation;

  /// No description provided for @homeSpecialOffer.
  ///
  /// In en, this message translates to:
  /// **'Special offer'**
  String get homeSpecialOffer;

  /// No description provided for @homeBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'50% off your first service'**
  String get homeBannerTitle;

  /// No description provided for @homeBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Limited time — new users only'**
  String get homeBannerSubtitle;

  /// No description provided for @homeBannerBookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get homeBannerBookNow;

  /// No description provided for @homeBadgeVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get homeBadgeVerified;

  /// No description provided for @homeActionRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get homeActionRequest;

  /// No description provided for @homeOrders.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String homeOrders(int count);

  /// No description provided for @homeDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String homeDistanceKm(String value);

  /// No description provided for @categoryCars.
  ///
  /// In en, this message translates to:
  /// **'Cars'**
  String get categoryCars;

  /// No description provided for @categoryHomes.
  ///
  /// In en, this message translates to:
  /// **'Homes'**
  String get categoryHomes;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryTech.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get categoryTech;

  /// No description provided for @categoryBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty'**
  String get categoryBeauty;

  /// No description provided for @categoryDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get categoryDelivery;

  /// No description provided for @categoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// No description provided for @categoryMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get categoryMore;

  /// No description provided for @governorateBaghdad.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get governorateBaghdad;

  /// No description provided for @governorateErbil.
  ///
  /// In en, this message translates to:
  /// **'Erbil'**
  String get governorateErbil;

  /// No description provided for @governorateBasra.
  ///
  /// In en, this message translates to:
  /// **'Basra'**
  String get governorateBasra;

  /// No description provided for @governorateNajaf.
  ///
  /// In en, this message translates to:
  /// **'Najaf'**
  String get governorateNajaf;

  /// No description provided for @governorateSulaymaniyah.
  ///
  /// In en, this message translates to:
  /// **'Sulaymaniyah'**
  String get governorateSulaymaniyah;

  /// No description provided for @categoriesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesScreenTitle;

  /// No description provided for @chatScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatScreenTitle;

  /// No description provided for @marketplaceScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get marketplaceScreenTitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @categoriesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories…'**
  String get categoriesSearchHint;

  /// No description provided for @categoriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 category} other{{count} categories}}'**
  String categoriesCount(int count);

  /// No description provided for @categorySubcategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 subcategory} other{{count} subcategories}}'**
  String categorySubcategoryCount(int count);

  /// No description provided for @subcategorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in {category}…'**
  String subcategorySearchHint(String category);

  /// No description provided for @subcategorySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get subcategorySectionTitle;

  /// No description provided for @subcategoryProsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 professional} other{{count} professionals}}'**
  String subcategoryProsCount(int count);

  /// No description provided for @subcategoryNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest: {value} km'**
  String subcategoryNearest(String value);

  /// No description provided for @subcategoryTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated near you'**
  String get subcategoryTopRated;

  /// No description provided for @proListSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search professionals…'**
  String get proListSearchHint;

  /// No description provided for @proListResultCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'found near you'**
  String get proListResultCountSuffix;

  /// No description provided for @proListSortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get proListSortNearest;

  /// No description provided for @proListSortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get proListSortTopRated;

  /// No description provided for @proListActionRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get proListActionRequest;

  /// No description provided for @proListActionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get proListActionProfile;

  /// No description provided for @proTagAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get proTagAvailable;

  /// No description provided for @proTagBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get proTagBusy;

  /// No description provided for @proTagMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get proTagMobile;

  /// No description provided for @proTagExpYears.
  ///
  /// In en, this message translates to:
  /// **'{years} yr exp'**
  String proTagExpYears(int years);

  /// No description provided for @proDetailAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get proDetailAbout;

  /// No description provided for @proDetailGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get proDetailGallery;

  /// No description provided for @proDetailLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get proDetailLocation;

  /// No description provided for @proDetailContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get proDetailContact;

  /// No description provided for @proDetailCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get proDetailCall;

  /// No description provided for @proDetailWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get proDetailWhatsApp;

  /// No description provided for @proDetailChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get proDetailChat;

  /// No description provided for @proDetailReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews ({count})'**
  String proDetailReviewsTitle(int count);

  /// No description provided for @proDetailRequestService.
  ///
  /// In en, this message translates to:
  /// **'Request service'**
  String get proDetailRequestService;

  /// No description provided for @proDetailStatRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get proDetailStatRating;

  /// No description provided for @proDetailStatOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get proDetailStatOrders;

  /// No description provided for @proDetailStatKmAway.
  ///
  /// In en, this message translates to:
  /// **'km away'**
  String get proDetailStatKmAway;

  /// No description provided for @proDetailStatMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get proDetailStatMember;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterTitle;

  /// No description provided for @filterResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get filterResetAll;

  /// No description provided for @filterMaxDistance.
  ///
  /// In en, this message translates to:
  /// **'Maximum distance'**
  String get filterMaxDistance;

  /// No description provided for @filterMinRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get filterMinRating;

  /// No description provided for @filterRatingAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterRatingAny;

  /// No description provided for @filterRatingThreePlus.
  ///
  /// In en, this message translates to:
  /// **'3+'**
  String get filterRatingThreePlus;

  /// No description provided for @filterRatingFourPlus.
  ///
  /// In en, this message translates to:
  /// **'4+'**
  String get filterRatingFourPlus;

  /// No description provided for @filterRatingFourFivePlus.
  ///
  /// In en, this message translates to:
  /// **'4.5+'**
  String get filterRatingFourFivePlus;

  /// No description provided for @filterAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get filterAvailability;

  /// No description provided for @filterAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get filterAvailableNow;

  /// No description provided for @filterAvailableNowSub.
  ///
  /// In en, this message translates to:
  /// **'Only show professionals accepting orders'**
  String get filterAvailableNowSub;

  /// No description provided for @filterMobileService.
  ///
  /// In en, this message translates to:
  /// **'Mobile service'**
  String get filterMobileService;

  /// No description provided for @filterMobileServiceSub.
  ///
  /// In en, this message translates to:
  /// **'Can travel to your location'**
  String get filterMobileServiceSub;

  /// No description provided for @filterExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get filterExperience;

  /// No description provided for @filterExp1to3.
  ///
  /// In en, this message translates to:
  /// **'1-3 years'**
  String get filterExp1to3;

  /// No description provided for @filterExp3to5.
  ///
  /// In en, this message translates to:
  /// **'3-5 years'**
  String get filterExp3to5;

  /// No description provided for @filterExp5plus.
  ///
  /// In en, this message translates to:
  /// **'5+ years'**
  String get filterExp5plus;

  /// No description provided for @filterExp10plus.
  ///
  /// In en, this message translates to:
  /// **'10+ years'**
  String get filterExp10plus;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get filterApply;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @chatListTitle.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chatListTitle;

  /// No description provided for @chatListCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation} other{{count} conversations}}'**
  String chatListCount(int count);

  /// No description provided for @chatListSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations…'**
  String get chatListSearchHint;

  /// No description provided for @chatFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chatFilterAll;

  /// No description provided for @chatFilterActiveOrders.
  ///
  /// In en, this message translates to:
  /// **'Active orders'**
  String get chatFilterActiveOrders;

  /// No description provided for @chatFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get chatFilterUnread;

  /// No description provided for @chatStatusTyping.
  ///
  /// In en, this message translates to:
  /// **'Typing'**
  String get chatStatusTyping;

  /// No description provided for @chatPreviewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPreviewPhoto;

  /// No description provided for @chatPreviewYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String chatPreviewYouPrefix(String text);

  /// No description provided for @chatRelativeMin.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String chatRelativeMin(int value);

  /// No description provided for @chatRelativeHour.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String chatRelativeHour(int value);

  /// No description provided for @chatRelativeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatRelativeYesterday;

  /// No description provided for @chatActiveOrderTag.
  ///
  /// In en, this message translates to:
  /// **'Active order'**
  String get chatActiveOrderTag;

  /// No description provided for @chatNewConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get chatNewConversation;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your chats with professionals will appear here.'**
  String get chatEmptyBody;

  /// No description provided for @chatDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDeleteAction;

  /// No description provided for @chatDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get chatDeleteConfirmTitle;

  /// No description provided for @chatDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get chatDeleteConfirmBody;

  /// No description provided for @chatActionsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get chatActionsSheetTitle;

  /// No description provided for @chatBlockAction.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get chatBlockAction;

  /// No description provided for @chatBlockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String chatBlockConfirmTitle(String name);

  /// No description provided for @chatBlockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to message you again and this conversation will be removed.'**
  String get chatBlockConfirmBody;

  /// No description provided for @chatBlockSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} blocked'**
  String chatBlockSuccess(String name);

  /// No description provided for @chatBlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t block user. Please try again.'**
  String get chatBlockFailed;

  /// No description provided for @chatBlockedBadge.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get chatBlockedBadge;

  /// No description provided for @chatRoomBlockedBanner.
  ///
  /// In en, this message translates to:
  /// **'You can\'t reply to this conversation'**
  String get chatRoomBlockedBanner;

  /// No description provided for @chatRoomOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get chatRoomOnline;

  /// No description provided for @chatRoomLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String chatRoomLastSeen(String time);

  /// No description provided for @chatRoomOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order #{id} — {status}'**
  String chatRoomOrderTitle(String id, String status);

  /// No description provided for @chatRoomOrderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to track live location'**
  String get chatRoomOrderSubtitle;

  /// No description provided for @chatRoomOrderStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get chatRoomOrderStatusOnTheWay;

  /// No description provided for @chatRoomDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatRoomDateToday;

  /// No description provided for @chatRoomDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatRoomDateYesterday;

  /// No description provided for @chatRoomSharedLocation.
  ///
  /// In en, this message translates to:
  /// **'Shared location'**
  String get chatRoomSharedLocation;

  /// No description provided for @chatRoomInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get chatRoomInputHint;

  /// No description provided for @chatRoomCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get chatRoomCall;

  /// No description provided for @chatRoomWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get chatRoomWhatsApp;

  /// No description provided for @chatRoomInfo.
  ///
  /// In en, this message translates to:
  /// **'Chat info'**
  String get chatRoomInfo;

  /// No description provided for @chatInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat info'**
  String get chatInfoTitle;

  /// No description provided for @chatInfoOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get chatInfoOnline;

  /// No description provided for @chatInfoOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get chatInfoOffline;

  /// No description provided for @chatInfoLinkedOrder.
  ///
  /// In en, this message translates to:
  /// **'Linked order'**
  String get chatInfoLinkedOrder;

  /// No description provided for @chatInfoOrderId.
  ///
  /// In en, this message translates to:
  /// **'Order #{id}'**
  String chatInfoOrderId(String id);

  /// No description provided for @chatInfoSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety & privacy'**
  String get chatInfoSafetyTitle;

  /// No description provided for @chatInfoOrderActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order actions'**
  String get chatInfoOrderActionsTitle;

  /// No description provided for @chatInfoReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatInfoReport;

  /// No description provided for @chatInfoReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about unsafe or abusive behavior'**
  String get chatInfoReportSubtitle;

  /// No description provided for @chatInfoBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get chatInfoBlock;

  /// No description provided for @chatInfoBlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be able to message you'**
  String chatInfoBlockSubtitle(String name);

  /// No description provided for @chatInfoUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get chatInfoUnblock;

  /// No description provided for @chatInfoUnblockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow {name} to message you again'**
  String chatInfoUnblockSubtitle(String name);

  /// No description provided for @chatInfoCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get chatInfoCancelOrder;

  /// No description provided for @chatInfoCancelOrderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stop work on this order immediately'**
  String get chatInfoCancelOrderSubtitle;

  /// No description provided for @chatInfoQuickCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get chatInfoQuickCall;

  /// No description provided for @chatInfoQuickWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get chatInfoQuickWhatsApp;

  /// No description provided for @chatInfoQuickViewOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get chatInfoQuickViewOrder;

  /// No description provided for @chatInfoOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Linked service'**
  String get chatInfoOrderLabel;

  /// No description provided for @reportScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportScreenTitle;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting {name}?'**
  String reportIntro(String name);

  /// No description provided for @reportSelectReason.
  ///
  /// In en, this message translates to:
  /// **'Select a reason'**
  String get reportSelectReason;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonSpamDesc.
  ///
  /// In en, this message translates to:
  /// **'Unwanted or repetitive messages'**
  String get reportReasonSpamDesc;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonInappropriateDesc.
  ///
  /// In en, this message translates to:
  /// **'Offensive language or imagery'**
  String get reportReasonInappropriateDesc;

  /// No description provided for @reportReasonFraud.
  ///
  /// In en, this message translates to:
  /// **'Fraud or scam'**
  String get reportReasonFraud;

  /// No description provided for @reportReasonFraudDesc.
  ///
  /// In en, this message translates to:
  /// **'Suspicious or deceptive behavior'**
  String get reportReasonFraudDesc;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonHarassmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Bullying, threats or abuse'**
  String get reportReasonHarassmentDesc;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// No description provided for @reportReasonOtherDesc.
  ///
  /// In en, this message translates to:
  /// **'Tell us more below'**
  String get reportReasonOtherDesc;

  /// No description provided for @reportDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional details'**
  String get reportDetailsLabel;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Share more context (optional)'**
  String get reportDetailsHint;

  /// No description provided for @reportSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportSubmitButton;

  /// No description provided for @reportSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report submitted. Thank you.'**
  String get reportSubmitSuccess;

  /// No description provided for @reportSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t submit report. Please try again.'**
  String get reportSubmitFailed;

  /// No description provided for @reportReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please pick a reason to continue.'**
  String get reportReasonRequired;

  /// No description provided for @reportOtherDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe the issue.'**
  String get reportOtherDescriptionRequired;

  /// No description provided for @reportUserBadge.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get reportUserBadge;

  /// No description provided for @chatInfoCancelOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel order?'**
  String get chatInfoCancelOrderTitle;

  /// No description provided for @chatInfoCancelOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for cancellation…'**
  String get chatInfoCancelOrderHint;

  /// No description provided for @chatInfoCancelOrderSubmit.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation'**
  String get chatInfoCancelOrderSubmit;

  /// No description provided for @chatInfoCancelOrderSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get chatInfoCancelOrderSuccess;

  /// No description provided for @chatInfoCancelOrderFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cancel the order. Please try again.'**
  String get chatInfoCancelOrderFailed;

  /// No description provided for @chatInfoCancelReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'A reason is required to cancel.'**
  String get chatInfoCancelReasonRequired;

  /// No description provided for @chatInfoUnblockSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} unblocked'**
  String chatInfoUnblockSuccess(String name);

  /// No description provided for @chatInfoUnblockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unblock. Please try again.'**
  String get chatInfoUnblockFailed;

  /// No description provided for @chatAttachTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get chatAttachTitle;

  /// No description provided for @chatAttachCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get chatAttachCamera;

  /// No description provided for @chatAttachGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get chatAttachGallery;

  /// No description provided for @chatAttachLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get chatAttachLocation;

  /// No description provided for @chatAttachDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get chatAttachDocument;

  /// No description provided for @chatAttachDocumentComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Documents coming soon'**
  String get chatAttachDocumentComingSoon;

  /// No description provided for @chatAttachQuickReplies.
  ///
  /// In en, this message translates to:
  /// **'Quick replies'**
  String get chatAttachQuickReplies;

  /// No description provided for @chatQuickReplyOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'On my way!'**
  String get chatQuickReplyOnMyWay;

  /// No description provided for @chatQuickReplyLate.
  ///
  /// In en, this message translates to:
  /// **'I\'ll be 10 min late'**
  String get chatQuickReplyLate;

  /// No description provided for @chatQuickReplyShareLocation.
  ///
  /// In en, this message translates to:
  /// **'Can you share your location?'**
  String get chatQuickReplyShareLocation;

  /// No description provided for @chatQuickReplyCost.
  ///
  /// In en, this message translates to:
  /// **'How much will it cost?'**
  String get chatQuickReplyCost;

  /// No description provided for @chatQuickReplyThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get chatQuickReplyThanks;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsDarkModeOff;

  /// No description provided for @settingsDarkModeOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsDarkModeOn;

  /// No description provided for @settingsLangCodeEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get settingsLangCodeEn;

  /// No description provided for @settingsLangCodeAr.
  ///
  /// In en, this message translates to:
  /// **'عر'**
  String get settingsLangCodeAr;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get settingsChangePassword;

  /// No description provided for @settingsStoreList.
  ///
  /// In en, this message translates to:
  /// **'Store List'**
  String get settingsStoreList;

  /// No description provided for @settingsSkillShowcase.
  ///
  /// In en, this message translates to:
  /// **'Skill Showcase'**
  String get settingsSkillShowcase;

  /// No description provided for @settingsMyFavorites.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get settingsMyFavorites;

  /// No description provided for @settingsMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get settingsMyOrders;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked Users'**
  String get settingsBlockedUsers;

  /// No description provided for @settingsApplyProfessional.
  ///
  /// In en, this message translates to:
  /// **'Apply as Professional'**
  String get settingsApplyProfessional;

  /// No description provided for @settingsProProfile.
  ///
  /// In en, this message translates to:
  /// **'Professional Profile'**
  String get settingsProProfile;

  /// No description provided for @settingsApplicationPending.
  ///
  /// In en, this message translates to:
  /// **'Your professional application is under review. This usually takes 1–3 business days. We\'ll notify you once it\'s approved.'**
  String get settingsApplicationPending;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get settingsLogout;

  /// No description provided for @settingsAppNameVersion.
  ///
  /// In en, this message translates to:
  /// **'Hirfli v{version}'**
  String settingsAppNameVersion(String version);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Details'**
  String get profileTitle;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get profileChangePhoto;

  /// No description provided for @profileCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get profileCamera;

  /// No description provided for @profileGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get profileGallery;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileFullName;

  /// No description provided for @profileFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get profileFullNameHint;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get profileEmailHint;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get profilePhone;

  /// No description provided for @profileGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get profileGovernorate;

  /// No description provided for @profileGovernorateHint.
  ///
  /// In en, this message translates to:
  /// **'Select your governorate'**
  String get profileGovernorateHint;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSave;

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdateSuccess;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get profileUpdateFailed;

  /// No description provided for @profileAvatarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Photo updated successfully'**
  String get profileAvatarUpdated;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get profileNameRequired;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSecurityTip.
  ///
  /// In en, this message translates to:
  /// **'Choose a strong password with at least 8 characters, including a number and a symbol.'**
  String get changePasswordSecurityTip;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordCurrentHint.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get changePasswordCurrentHint;

  /// No description provided for @changePasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get changePasswordNew;

  /// No description provided for @changePasswordNewHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get changePasswordNewHint;

  /// No description provided for @changePasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get changePasswordConfirm;

  /// No description provided for @changePasswordConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmHint;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak strength'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium strength'**
  String get passwordStrengthMedium;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong strength'**
  String get passwordStrengthStrong;

  /// No description provided for @changePasswordCta.
  ///
  /// In en, this message translates to:
  /// **'UPDATE PASSWORD'**
  String get changePasswordCta;

  /// No description provided for @changePasswordAllFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields.'**
  String get changePasswordAllFieldsRequired;

  /// No description provided for @changePasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get changePasswordMinLength;

  /// No description provided for @changePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'New password and confirmation do not match.'**
  String get changePasswordMismatch;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully.'**
  String get changePasswordSuccess;

  /// No description provided for @changePasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password. Please try again.'**
  String get changePasswordFailed;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get favoritesFilterAll;

  /// No description provided for @favoritesFilterProfessionals.
  ///
  /// In en, this message translates to:
  /// **'Professionals'**
  String get favoritesFilterProfessionals;

  /// No description provided for @favoritesFilterStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get favoritesFilterStores;

  /// No description provided for @favoritesFilterSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get favoritesFilterSkills;

  /// No description provided for @favoritesProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String favoritesProductsCount(int count);

  /// No description provided for @favoritesReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'({count})'**
  String favoritesReviewsCount(int count);

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon to save professionals, stores, and skills here.'**
  String get favoritesEmptyBody;

  /// No description provided for @myOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrdersTitle;

  /// No description provided for @ordersFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ordersFilterAll;

  /// No description provided for @ordersFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ordersFilterActive;

  /// No description provided for @ordersFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ordersFilterCompleted;

  /// No description provided for @ordersFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersFilterCancelled;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get orderStatusInProgress;

  /// No description provided for @orderStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get orderStatusOnTheWay;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderRateNow.
  ///
  /// In en, this message translates to:
  /// **'Rate Now'**
  String get orderRateNow;

  /// No description provided for @orderPriceIqd.
  ///
  /// In en, this message translates to:
  /// **'{amount} IQD'**
  String orderPriceIqd(String amount);

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get orderStatusAccepted;

  /// No description provided for @orderStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get orderStatusArrived;

  /// No description provided for @orderStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get orderStatusRejected;

  /// No description provided for @orderTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get orderTimeJustNow;

  /// No description provided for @orderTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String orderTimeMinutesAgo(int n);

  /// No description provided for @orderTimeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String orderTimeHoursAgo(int n);

  /// No description provided for @orderTimeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String orderTimeDaysAgo(int n);

  /// No description provided for @orderPhotosMore.
  ///
  /// In en, this message translates to:
  /// **'+{n}'**
  String orderPhotosMore(int n);

  /// No description provided for @orderDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailTitle;

  /// No description provided for @orderDetailCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get orderDetailCustomer;

  /// No description provided for @orderDetailProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get orderDetailProfessional;

  /// No description provided for @orderDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get orderDetailDescription;

  /// No description provided for @orderDetailLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get orderDetailLocation;

  /// No description provided for @orderDetailTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get orderDetailTimeline;

  /// No description provided for @orderDetailPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get orderDetailPhotos;

  /// No description provided for @orderDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get orderDetailNotes;

  /// No description provided for @orderDetailCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get orderDetailCategory;

  /// No description provided for @orderDetailEstPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated Price'**
  String get orderDetailEstPrice;

  /// No description provided for @orderDetailFinalPrice.
  ///
  /// In en, this message translates to:
  /// **'Final Price'**
  String get orderDetailFinalPrice;

  /// No description provided for @orderDetailRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason'**
  String get orderDetailRejectionReason;

  /// No description provided for @orderDetailCancellationReason.
  ///
  /// In en, this message translates to:
  /// **'Cancellation Reason'**
  String get orderDetailCancellationReason;

  /// No description provided for @orderDetailCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get orderDetailCreatedAt;

  /// No description provided for @orderDetailAcceptedAt.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get orderDetailAcceptedAt;

  /// No description provided for @orderDetailStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get orderDetailStartedAt;

  /// No description provided for @orderDetailCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderDetailCompletedAt;

  /// No description provided for @orderDetailAcceptBtn.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get orderDetailAcceptBtn;

  /// No description provided for @orderDetailRejectBtn.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get orderDetailRejectBtn;

  /// No description provided for @orderDetailChatBtn.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get orderDetailChatBtn;

  /// No description provided for @orderDetailAcceptSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order accepted'**
  String get orderDetailAcceptSuccess;

  /// No description provided for @orderDetailRejectSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order rejected'**
  String get orderDetailRejectSuccess;

  /// No description provided for @orderDetailTrackLive.
  ///
  /// In en, this message translates to:
  /// **'Track Live'**
  String get orderDetailTrackLive;

  /// No description provided for @orderRejectDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Request'**
  String get orderRejectDialogTitle;

  /// No description provided for @orderRejectDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get orderRejectDialogHint;

  /// No description provided for @orderRejectDialogSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get orderRejectDialogSubmit;

  /// No description provided for @orderRejectReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please provide a reason'**
  String get orderRejectReasonRequired;

  /// No description provided for @orderChatErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not open chat'**
  String get orderChatErrorGeneric;

  /// No description provided for @orderDetailAdvanceToOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Start Trip'**
  String get orderDetailAdvanceToOnTheWay;

  /// No description provided for @orderDetailAdvanceToArrived.
  ///
  /// In en, this message translates to:
  /// **'Mark as Arrived'**
  String get orderDetailAdvanceToArrived;

  /// No description provided for @orderDetailAdvanceToInProgress.
  ///
  /// In en, this message translates to:
  /// **'Start Work'**
  String get orderDetailAdvanceToInProgress;

  /// No description provided for @orderDetailAdvanceToCompleted.
  ///
  /// In en, this message translates to:
  /// **'Complete Order'**
  String get orderDetailAdvanceToCompleted;

  /// No description provided for @orderDetailAdvanceSuccess.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get orderDetailAdvanceSuccess;

  /// No description provided for @orderDetailCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get orderDetailCancelBtn;

  /// No description provided for @orderDetailCancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderDetailCancelSuccess;

  /// No description provided for @orderCancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get orderCancelDialogTitle;

  /// No description provided for @orderCancelDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for cancellation'**
  String get orderCancelDialogHint;

  /// No description provided for @orderCancelDialogSubmit.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get orderCancelDialogSubmit;

  /// No description provided for @orderCancelReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please provide a reason'**
  String get orderCancelReasonRequired;

  /// No description provided for @orderCompleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Order'**
  String get orderCompleteDialogTitle;

  /// No description provided for @orderCompleteDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Final price (IQD)'**
  String get orderCompleteDialogHint;

  /// No description provided for @orderCompleteDialogSubmit.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get orderCompleteDialogSubmit;

  /// No description provided for @orderCompletePriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the final price'**
  String get orderCompletePriceRequired;

  /// No description provided for @orderCompletePriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get orderCompletePriceInvalid;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Need Help?'**
  String get supportHeroTitle;

  /// No description provided for @supportHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Create a support ticket and our team will get back to you within 24 hours.'**
  String get supportHeroBody;

  /// No description provided for @supportNewTicket.
  ///
  /// In en, this message translates to:
  /// **'New Ticket'**
  String get supportNewTicket;

  /// No description provided for @supportRecentTickets.
  ///
  /// In en, this message translates to:
  /// **'Recent Tickets'**
  String get supportRecentTickets;

  /// No description provided for @ticketPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get ticketPriorityHigh;

  /// No description provided for @ticketPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get ticketPriorityMedium;

  /// No description provided for @ticketPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get ticketPriorityLow;

  /// No description provided for @ticketPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get ticketPriorityUrgent;

  /// No description provided for @ticketStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ticketStatusOpen;

  /// No description provided for @ticketStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get ticketStatusInProgress;

  /// No description provided for @ticketStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get ticketStatusResolved;

  /// No description provided for @ticketSummaryAwaitingAdmin.
  ///
  /// In en, this message translates to:
  /// **'Awaiting admin response'**
  String get ticketSummaryAwaitingAdmin;

  /// No description provided for @ticketSummaryReviewing.
  ///
  /// In en, this message translates to:
  /// **'We\'re reviewing your case'**
  String get ticketSummaryReviewing;

  /// No description provided for @ticketSummaryFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed in latest update'**
  String get ticketSummaryFixed;

  /// No description provided for @createTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'New Ticket'**
  String get createTicketTitle;

  /// No description provided for @createTicketSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get createTicketSubject;

  /// No description provided for @createTicketSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Brief description of your issue'**
  String get createTicketSubjectHint;

  /// No description provided for @createTicketRelatedOrder.
  ///
  /// In en, this message translates to:
  /// **'Related Order (Optional)'**
  String get createTicketRelatedOrder;

  /// No description provided for @createTicketRelatedOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Select order…'**
  String get createTicketRelatedOrderHint;

  /// No description provided for @createTicketPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get createTicketPriority;

  /// No description provided for @createTicketDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get createTicketDescription;

  /// No description provided for @createTicketDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your issue in detail…'**
  String get createTicketDescriptionHint;

  /// No description provided for @createTicketAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach file (optional)'**
  String get createTicketAttach;

  /// No description provided for @createTicketSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT TICKET'**
  String get createTicketSubmit;

  /// No description provided for @ticketDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket Detail'**
  String get ticketDetailTitle;

  /// No description provided for @ticketHighPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'High Priority'**
  String get ticketHighPriorityLabel;

  /// No description provided for @ticketOrderRef.
  ///
  /// In en, this message translates to:
  /// **'Order: {id}'**
  String ticketOrderRef(String id);

  /// No description provided for @ticketSupportTeam.
  ///
  /// In en, this message translates to:
  /// **'Support Team'**
  String get ticketSupportTeam;

  /// No description provided for @ticketReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Type your reply…'**
  String get ticketReplyHint;

  /// No description provided for @blockedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked Users'**
  String get blockedUsersTitle;

  /// No description provided for @blockedUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedUnblock;

  /// No description provided for @blockedReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate messages'**
  String get blockedReasonInappropriate;

  /// No description provided for @blockedReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get blockedReasonSpam;

  /// No description provided for @blockedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Blocked on {date}'**
  String blockedOnDate(String date);

  /// No description provided for @blockedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Unblocking a user will allow them to contact you again.'**
  String get blockedEmptyHint;

  /// No description provided for @blockedConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String blockedConfirmTitle(String name);

  /// No description provided for @blockedConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They\'ll be able to contact you again.'**
  String get blockedConfirmBody;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Trusted Services Marketplace'**
  String get aboutTagline;

  /// No description provided for @aboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get aboutTerms;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutCredits.
  ///
  /// In en, this message translates to:
  /// **'Built with care for service professionals and customers across Iraq.'**
  String get aboutCredits;

  /// No description provided for @aboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2025 Hirfli. All rights reserved.'**
  String get aboutCopyright;

  /// No description provided for @logoutSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out?'**
  String get logoutSheetTitle;

  /// No description provided for @logoutSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your account?'**
  String get logoutSheetBody;

  /// No description provided for @logoutSheetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutSheetConfirm;

  /// No description provided for @proDetailAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available Now'**
  String get proDetailAvailableNow;

  /// No description provided for @proDetailStatReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String proDetailStatReviewsCount(int count);

  /// No description provided for @proDetailStatOrdersDone.
  ///
  /// In en, this message translates to:
  /// **'Orders done'**
  String get proDetailStatOrdersDone;

  /// No description provided for @proDetailStatYearsExp.
  ///
  /// In en, this message translates to:
  /// **'yrs exp.'**
  String get proDetailStatYearsExp;

  /// No description provided for @proDetailSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get proDetailSpecialization;

  /// No description provided for @proDetailGallerySection.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get proDetailGallerySection;

  /// No description provided for @proDetailViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get proDetailViewAll;

  /// No description provided for @proDetailReviewsSection.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get proDetailReviewsSection;

  /// No description provided for @proDetailReviewsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All ({count})'**
  String proDetailReviewsSeeAll(int count);

  /// No description provided for @proDetailLocationSection.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get proDetailLocationSection;

  /// No description provided for @proDetailOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get proDetailOpenMaps;

  /// No description provided for @proDetailDistanceFromYou.
  ///
  /// In en, this message translates to:
  /// **'{address} — {km} km from you'**
  String proDetailDistanceFromYou(String address, String km);

  /// No description provided for @proDetailRequestCta.
  ///
  /// In en, this message translates to:
  /// **'REQUEST SERVICE'**
  String get proDetailRequestCta;

  /// No description provided for @proDetailGalleryMore.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String proDetailGalleryMore(int count);

  /// No description provided for @proDetailSpecTagEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine Repair'**
  String get proDetailSpecTagEngine;

  /// No description provided for @proDetailSpecTagTransmission.
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get proDetailSpecTagTransmission;

  /// No description provided for @proDetailSpecTagAmericanCars.
  ///
  /// In en, this message translates to:
  /// **'American Cars'**
  String get proDetailSpecTagAmericanCars;

  /// No description provided for @proDetailSpecTagAc.
  ///
  /// In en, this message translates to:
  /// **'AC Systems'**
  String get proDetailSpecTagAc;

  /// No description provided for @proDetailSpecTagDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get proDetailSpecTagDiagnostics;

  /// No description provided for @proDetailNoBio.
  ///
  /// In en, this message translates to:
  /// **'This professional hasn\'t added a bio yet.'**
  String get proDetailNoBio;

  /// No description provided for @proDetailNoGallery.
  ///
  /// In en, this message translates to:
  /// **'No gallery photos yet.'**
  String get proDetailNoGallery;

  /// No description provided for @proDetailNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet — be the first to leave one.'**
  String get proDetailNoReviews;

  /// No description provided for @proDetailTagAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get proDetailTagAvailable;

  /// No description provided for @proDetailTagMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Service'**
  String get proDetailTagMobile;

  /// No description provided for @proDetailTagExperience.
  ///
  /// In en, this message translates to:
  /// **'{years}+ years'**
  String proDetailTagExperience(int years);

  /// No description provided for @requestServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Service'**
  String get requestServiceTitle;

  /// No description provided for @requestServiceCategory.
  ///
  /// In en, this message translates to:
  /// **'Service Category'**
  String get requestServiceCategory;

  /// No description provided for @requestServiceTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Title'**
  String get requestServiceTitleLabel;

  /// No description provided for @requestServiceTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ford F-150 engine check'**
  String get requestServiceTitleHint;

  /// No description provided for @requestServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get requestServiceDescription;

  /// No description provided for @requestServiceDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue in detail — what happened, when, any symptoms...'**
  String get requestServiceDescriptionHint;

  /// No description provided for @requestServiceCharCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {max}'**
  String requestServiceCharCounter(int current, int max);

  /// No description provided for @requestServicePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos (Optional)'**
  String get requestServicePhotos;

  /// No description provided for @requestServicePhotoThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail'**
  String get requestServicePhotoThumbnail;

  /// No description provided for @requestServicePhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get requestServicePhotoAdd;

  /// No description provided for @requestServicePhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{current} / {max}'**
  String requestServicePhotoCount(int current, int max);

  /// No description provided for @requestServiceLocation.
  ///
  /// In en, this message translates to:
  /// **'Your Location'**
  String get requestServiceLocation;

  /// No description provided for @requestServiceLocationChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get requestServiceLocationChange;

  /// No description provided for @requestServiceWhenLabel.
  ///
  /// In en, this message translates to:
  /// **'When do you need this?'**
  String get requestServiceWhenLabel;

  /// No description provided for @requestServiceWhenNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get requestServiceWhenNow;

  /// No description provided for @requestServiceWhenToday.
  ///
  /// In en, this message translates to:
  /// **'Today Later'**
  String get requestServiceWhenToday;

  /// No description provided for @requestServiceWhenSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get requestServiceWhenSchedule;

  /// No description provided for @requestServiceEstimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated Price (IQD)'**
  String get requestServiceEstimatedPrice;

  /// No description provided for @requestServiceEstimatedPriceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 25000'**
  String get requestServiceEstimatedPriceHint;

  /// No description provided for @requestServiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get requestServiceNotes;

  /// No description provided for @requestServiceNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Any additional details for the professional...'**
  String get requestServiceNotesHint;

  /// No description provided for @requestServiceNotice.
  ///
  /// In en, this message translates to:
  /// **'The professional will review your request and may provide a price estimate before accepting.'**
  String get requestServiceNotice;

  /// No description provided for @requestServiceSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT REQUEST'**
  String get requestServiceSubmit;

  /// No description provided for @requestServiceSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get requestServiceSubmitting;

  /// No description provided for @requestServiceSuccess.
  ///
  /// In en, this message translates to:
  /// **'Service request submitted successfully!'**
  String get requestServiceSuccess;

  /// No description provided for @requestServiceErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit request. Please try again.'**
  String get requestServiceErrorGeneric;

  /// No description provided for @requestServiceDefaultAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Al-Karadah District'**
  String get requestServiceDefaultAddressTitle;

  /// No description provided for @requestServiceDefaultAddressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Baghdad, Iraq'**
  String get requestServiceDefaultAddressSubtitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsReadAll.
  ///
  /// In en, this message translates to:
  /// **'Read All'**
  String get notificationsReadAll;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmpty;

  /// No description provided for @notificationsGroupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsGroupToday;

  /// No description provided for @notificationsGroupYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsGroupYesterday;

  /// No description provided for @notificationsGroupEarlierWeek.
  ///
  /// In en, this message translates to:
  /// **'Earlier This Week'**
  String get notificationsGroupEarlierWeek;

  /// No description provided for @notifAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Accepted'**
  String get notifAcceptedTitle;

  /// No description provided for @notifAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'Hassan Mechanic accepted your service request for Ford F-150 engine repair.'**
  String get notifAcceptedBody;

  /// No description provided for @notifOnTheWayTitle.
  ///
  /// In en, this message translates to:
  /// **'On The Way'**
  String get notifOnTheWayTitle;

  /// No description provided for @notifOnTheWayBody.
  ///
  /// In en, this message translates to:
  /// **'Hassan is heading to you — ETA 12 minutes.'**
  String get notifOnTheWayBody;

  /// No description provided for @notifNewMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New Message'**
  String get notifNewMessageTitle;

  /// No description provided for @notifNewMessageBody.
  ///
  /// In en, this message translates to:
  /// **'Hassan: I\'m bringing the diagnostic tool, should be there soon.'**
  String get notifNewMessageBody;

  /// No description provided for @notifCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Completed'**
  String get notifCompletedTitle;

  /// No description provided for @notifCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'Your AC repair with Omar HVAC has been completed. Rate your experience!'**
  String get notifCompletedBody;

  /// No description provided for @notifArrivedTitle.
  ///
  /// In en, this message translates to:
  /// **'They\'re Here'**
  String get notifArrivedTitle;

  /// No description provided for @notifArrivedBody.
  ///
  /// In en, this message translates to:
  /// **'Omar HVAC has arrived at your location.'**
  String get notifArrivedBody;

  /// No description provided for @notifRatePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate Your Experience'**
  String get notifRatePromptTitle;

  /// No description provided for @notifRatePromptBody.
  ///
  /// In en, this message translates to:
  /// **'How was your service with Omar HVAC? Tap to leave a review.'**
  String get notifRatePromptBody;

  /// No description provided for @notifStoreApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Approved'**
  String get notifStoreApprovedTitle;

  /// No description provided for @notifStoreApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your store \"Noor Handicrafts\" is now live and visible to customers.'**
  String get notifStoreApprovedBody;

  /// No description provided for @notifProApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get notifProApprovedTitle;

  /// No description provided for @notifProApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your professional account has been approved. You can now receive service requests.'**
  String get notifProApprovedBody;

  /// No description provided for @notifTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes ago'**
  String notifTimeMinutesAgo(int count);

  /// No description provided for @notifTimeYesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String notifTimeYesterdayAt(String time);

  /// No description provided for @notifTimeWeekday.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {time}'**
  String notifTimeWeekday(String weekday, String time);

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Tracking'**
  String get trackingTitle;

  /// No description provided for @trackingStepPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get trackingStepPending;

  /// No description provided for @trackingStepAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get trackingStepAccepted;

  /// No description provided for @trackingStepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get trackingStepOnTheWay;

  /// No description provided for @trackingStepArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get trackingStepArrived;

  /// No description provided for @trackingStepWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get trackingStepWorking;

  /// No description provided for @trackingStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trackingStepDone;

  /// No description provided for @trackingMarkerYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get trackingMarkerYou;

  /// No description provided for @trackingEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get trackingEtaLabel;

  /// No description provided for @trackingEtaUnit.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get trackingEtaUnit;

  /// No description provided for @trackingDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get trackingDistanceLabel;

  /// No description provided for @trackingDistanceUnit.
  ///
  /// In en, this message translates to:
  /// **'kilometers'**
  String get trackingDistanceUnit;

  /// No description provided for @trackingChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get trackingChat;

  /// No description provided for @trackingCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get trackingCall;

  /// No description provided for @trackingOrderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get trackingOrderDetails;

  /// No description provided for @trackingService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get trackingService;

  /// No description provided for @trackingCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get trackingCategory;

  /// No description provided for @trackingEstimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated Price'**
  String get trackingEstimatedPrice;

  /// No description provided for @trackingRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get trackingRequested;

  /// No description provided for @trackingRequestedAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String trackingRequestedAt(String time);

  /// No description provided for @trackingCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get trackingCancelOrder;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave a Review'**
  String get reviewTitle;

  /// No description provided for @reviewCompleted.
  ///
  /// In en, this message translates to:
  /// **'Service Completed!'**
  String get reviewCompleted;

  /// No description provided for @reviewHowWas.
  ///
  /// In en, this message translates to:
  /// **'How was the service?'**
  String get reviewHowWas;

  /// No description provided for @reviewLabelPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get reviewLabelPoor;

  /// No description provided for @reviewLabelFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get reviewLabelFair;

  /// No description provided for @reviewLabelGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewLabelGood;

  /// No description provided for @reviewLabelGreat.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get reviewLabelGreat;

  /// No description provided for @reviewLabelExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent!'**
  String get reviewLabelExcellent;

  /// No description provided for @reviewWhatWentWell.
  ///
  /// In en, this message translates to:
  /// **'What went well?'**
  String get reviewWhatWentWell;

  /// No description provided for @reviewTagOnTime.
  ///
  /// In en, this message translates to:
  /// **'On Time'**
  String get reviewTagOnTime;

  /// No description provided for @reviewTagProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get reviewTagProfessional;

  /// No description provided for @reviewTagFairPrice.
  ///
  /// In en, this message translates to:
  /// **'Fair Price'**
  String get reviewTagFairPrice;

  /// No description provided for @reviewTagGoodQuality.
  ///
  /// In en, this message translates to:
  /// **'Good Quality'**
  String get reviewTagGoodQuality;

  /// No description provided for @reviewTagFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get reviewTagFriendly;

  /// No description provided for @reviewTagCleanWork.
  ///
  /// In en, this message translates to:
  /// **'Clean Work'**
  String get reviewTagCleanWork;

  /// No description provided for @reviewCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Write a review (optional)'**
  String get reviewCommentLabel;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Share your experience with others...'**
  String get reviewCommentHint;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT REVIEW'**
  String get reviewSubmit;

  /// No description provided for @reviewSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Review submitted successfully!'**
  String get reviewSubmitSuccess;

  /// No description provided for @proRegTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a Professional'**
  String get proRegTitle;

  /// No description provided for @proRegStepCount.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String proRegStepCount(int current, int total);

  /// No description provided for @proRegCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get proRegCategory;

  /// No description provided for @proRegSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get proRegSubcategory;

  /// No description provided for @proRegCustomCategory.
  ///
  /// In en, this message translates to:
  /// **'Category not listed? Write your own'**
  String get proRegCustomCategory;

  /// No description provided for @proRegFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get proRegFullName;

  /// No description provided for @proRegFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your display name'**
  String get proRegFullNameHint;

  /// No description provided for @proRegPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get proRegPhone;

  /// No description provided for @proRegPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'770 123 4567'**
  String get proRegPhoneHint;

  /// No description provided for @proRegExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of Experience'**
  String get proRegExperience;

  /// No description provided for @proRegExp0to2.
  ///
  /// In en, this message translates to:
  /// **'0-2'**
  String get proRegExp0to2;

  /// No description provided for @proRegExp3to5.
  ///
  /// In en, this message translates to:
  /// **'3-5'**
  String get proRegExp3to5;

  /// No description provided for @proRegExp6to10.
  ///
  /// In en, this message translates to:
  /// **'6-10'**
  String get proRegExp6to10;

  /// No description provided for @proRegExp10plus.
  ///
  /// In en, this message translates to:
  /// **'10+'**
  String get proRegExp10plus;

  /// No description provided for @proRegSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get proRegSpecialization;

  /// No description provided for @proRegSpecializationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ford & Chevrolet engines'**
  String get proRegSpecializationHint;

  /// No description provided for @proRegWorkLocation.
  ///
  /// In en, this message translates to:
  /// **'Work Location'**
  String get proRegWorkLocation;

  /// No description provided for @proRegDragToSet.
  ///
  /// In en, this message translates to:
  /// **'Drag to set location'**
  String get proRegDragToSet;

  /// No description provided for @proRegEditAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get proRegEditAddress;

  /// No description provided for @proRegBio.
  ///
  /// In en, this message translates to:
  /// **'Bio / About You'**
  String get proRegBio;

  /// No description provided for @proRegBioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell customers about your skills, experience, and what makes you different...'**
  String get proRegBioHint;

  /// No description provided for @proRegNotice.
  ///
  /// In en, this message translates to:
  /// **'Your application will be reviewed by our team. You\'ll be notified once approved (usually within 24 hours).'**
  String get proRegNotice;

  /// No description provided for @proRegSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT APPLICATION'**
  String get proRegSubmit;

  /// No description provided for @proRegCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a category and subcategory.'**
  String get proRegCategoryRequired;

  /// No description provided for @proRegSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your application has been submitted for review.'**
  String get proRegSuccess;

  /// No description provided for @proRegFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit application. Please try again.'**
  String get proRegFailed;

  /// No description provided for @skillShowcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill Showcase'**
  String get skillShowcaseTitle;

  /// No description provided for @skillShowcaseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search skills...'**
  String get skillShowcaseSearchHint;

  /// No description provided for @skillFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get skillFilterAll;

  /// No description provided for @skillFilterArt.
  ///
  /// In en, this message translates to:
  /// **'Art & Design'**
  String get skillFilterArt;

  /// No description provided for @skillFilterCrafts.
  ///
  /// In en, this message translates to:
  /// **'Crafts'**
  String get skillFilterCrafts;

  /// No description provided for @skillFilterTech.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get skillFilterTech;

  /// No description provided for @skillFilterFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get skillFilterFood;

  /// No description provided for @skillOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String skillOrdersCount(int count);

  /// No description provided for @skillReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'({count} reviews)'**
  String skillReviewsCount(int count);

  /// No description provided for @skillOrdersCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} orders completed'**
  String skillOrdersCompleted(int count);

  /// No description provided for @skillAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About This Skill'**
  String get skillAboutSection;

  /// No description provided for @skillWhatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s Included'**
  String get skillWhatsIncluded;

  /// No description provided for @skillCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get skillCreatedBy;

  /// No description provided for @skillReviewsSection.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get skillReviewsSection;

  /// No description provided for @skillSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get skillSeeAll;

  /// No description provided for @skillRequestCta.
  ///
  /// In en, this message translates to:
  /// **'REQUEST THIS SKILL'**
  String get skillRequestCta;

  /// No description provided for @skillCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Showcase Your Skill'**
  String get skillCreateTitle;

  /// No description provided for @skillCreatePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get skillCreatePhotos;

  /// No description provided for @skillCreateAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get skillCreateAddPhotos;

  /// No description provided for @skillCreatePhotoLimits.
  ///
  /// In en, this message translates to:
  /// **'Min 1, Max 8'**
  String get skillCreatePhotoLimits;

  /// No description provided for @skillCreateSkillTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill Title'**
  String get skillCreateSkillTitle;

  /// No description provided for @skillCreateSkillTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Modern Arabic Calligraphy'**
  String get skillCreateSkillTitleHint;

  /// No description provided for @skillCreateCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get skillCreateCategory;

  /// No description provided for @skillCreateCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select category...'**
  String get skillCreateCategoryHint;

  /// No description provided for @skillCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get skillCreateDescription;

  /// No description provided for @skillCreateDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you offer, your experience, and what makes your skill special...'**
  String get skillCreateDescriptionHint;

  /// No description provided for @skillCreateIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s Included (Optional)'**
  String get skillCreateIncluded;

  /// No description provided for @skillCreateIncludedHint.
  ///
  /// In en, this message translates to:
  /// **'List what customers get — materials, delivery, revisions, etc.'**
  String get skillCreateIncludedHint;

  /// No description provided for @skillCreateNotice.
  ///
  /// In en, this message translates to:
  /// **'Your skill showcase will be reviewed before it appears publicly. You\'ll be notified once approved.'**
  String get skillCreateNotice;

  /// No description provided for @skillCreateSubmit.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT FOR REVIEW'**
  String get skillCreateSubmit;

  /// No description provided for @skillEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Skill Showcase'**
  String get skillEditTitle;

  /// No description provided for @skillEditSubmit.
  ///
  /// In en, this message translates to:
  /// **'SAVE CHANGES'**
  String get skillEditSubmit;

  /// No description provided for @skillEditNotice.
  ///
  /// In en, this message translates to:
  /// **'Changes will be re-reviewed before they appear publicly. Photos can\'t be edited once a showcase is submitted.'**
  String get skillEditNotice;

  /// No description provided for @skillEditPhotosReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Photos can\'t be changed after submission.'**
  String get skillEditPhotosReadOnly;

  /// No description provided for @skillEditPhotosNone.
  ///
  /// In en, this message translates to:
  /// **'No photos on file'**
  String get skillEditPhotosNone;

  /// No description provided for @mySkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Skill Showcase'**
  String get mySkillsTitle;

  /// No description provided for @mySkillsTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get mySkillsTotal;

  /// No description provided for @mySkillsActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get mySkillsActive;

  /// No description provided for @mySkillsPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get mySkillsPending;

  /// No description provided for @mySkillsRejected.
  ///
  /// In en, this message translates to:
  /// **'REJECTED'**
  String get mySkillsRejected;

  /// No description provided for @mySkillsStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get mySkillsStatusApproved;

  /// No description provided for @mySkillsStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get mySkillsStatusPending;

  /// No description provided for @mySkillsStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get mySkillsStatusRejected;

  /// No description provided for @mySkillsFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Filter by category'**
  String get mySkillsFilterButton;

  /// No description provided for @mySkillsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Skills'**
  String get mySkillsFilterTitle;

  /// No description provided for @mySkillsFilterCategorySection.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get mySkillsFilterCategorySection;

  /// No description provided for @mySkillsAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add a new skill'**
  String get mySkillsAddNew;

  /// No description provided for @mySkillsAddNewSub.
  ///
  /// In en, this message translates to:
  /// **'Share another talent with customers'**
  String get mySkillsAddNewSub;

  /// No description provided for @mySkillsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No skill showcases yet'**
  String get mySkillsEmptyTitle;

  /// No description provided for @mySkillsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share a skill you\'re proud of. Customers can request it directly.'**
  String get mySkillsEmptySubtitle;

  /// No description provided for @mySkillsCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Showcase Your First Skill'**
  String get mySkillsCreateFirst;

  /// No description provided for @mySkillsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No skills match this filter'**
  String get mySkillsNoMatch;

  /// No description provided for @deleteSkillTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this showcase?'**
  String get deleteSkillTitle;

  /// No description provided for @deleteSkillBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently removed. This can\'t be undone.'**
  String deleteSkillBody(String title);

  /// No description provided for @commonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get commonView;

  /// No description provided for @proDashGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get proDashGreeting;

  /// No description provided for @proDashAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get proDashAvailable;

  /// No description provided for @proDashUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get proDashUnavailable;

  /// No description provided for @proDashStatThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get proDashStatThisMonth;

  /// No description provided for @proDashStatIqdEarned.
  ///
  /// In en, this message translates to:
  /// **'IQD Earned'**
  String get proDashStatIqdEarned;

  /// No description provided for @proDashStatRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get proDashStatRating;

  /// No description provided for @proDashActionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get proDashActionHistory;

  /// No description provided for @proDashActionEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get proDashActionEarnings;

  /// No description provided for @proDashActionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get proDashActionProfile;

  /// No description provided for @proDashActionGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get proDashActionGallery;

  /// No description provided for @proDashIncomingRequests.
  ///
  /// In en, this message translates to:
  /// **'Incoming Requests'**
  String get proDashIncomingRequests;

  /// No description provided for @proDashSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get proDashSeeAll;

  /// No description provided for @proDashRequestNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get proDashRequestNew;

  /// No description provided for @proDashTimeMinAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String proDashTimeMinAgo(int count);

  /// No description provided for @proDashDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get proDashDecline;

  /// No description provided for @proDashAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept Request'**
  String get proDashAccept;

  /// No description provided for @proActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Order'**
  String get proActiveTitle;

  /// No description provided for @proActiveStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get proActiveStatusOnTheWay;

  /// No description provided for @proActiveDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get proActiveDistance;

  /// No description provided for @proActiveEta.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get proActiveEta;

  /// No description provided for @proActiveEstPrice.
  ///
  /// In en, this message translates to:
  /// **'Est. Price'**
  String get proActiveEstPrice;

  /// No description provided for @proActiveCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get proActiveCategory;

  /// No description provided for @proActiveLiveBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Live Location Broadcasting'**
  String get proActiveLiveBroadcast;

  /// No description provided for @proActiveBroadcastActive.
  ///
  /// In en, this message translates to:
  /// **'Active — updating every 5s'**
  String get proActiveBroadcastActive;

  /// No description provided for @proActiveOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get proActiveOpenMaps;

  /// No description provided for @proActiveUpdateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update Status'**
  String get proActiveUpdateStatus;

  /// No description provided for @proActiveBtnArrived.
  ///
  /// In en, this message translates to:
  /// **'I\'ve Arrived'**
  String get proActiveBtnArrived;

  /// No description provided for @proActiveBtnStartWorking.
  ///
  /// In en, this message translates to:
  /// **'Start Working'**
  String get proActiveBtnStartWorking;

  /// No description provided for @proActiveBtnMarkComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get proActiveBtnMarkComplete;

  /// No description provided for @proHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order History'**
  String get proHistoryTitle;

  /// No description provided for @proHistoryTabAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String proHistoryTabAll(int count);

  /// No description provided for @proHistoryTabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get proHistoryTabCompleted;

  /// No description provided for @proHistoryTabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get proHistoryTabCancelled;

  /// No description provided for @proHistoryMonthApril.
  ///
  /// In en, this message translates to:
  /// **'April 2025'**
  String get proHistoryMonthApril;

  /// No description provided for @proHistoryMonthMarch.
  ///
  /// In en, this message translates to:
  /// **'March 2025'**
  String get proHistoryMonthMarch;

  /// No description provided for @proHistoryCancelledLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get proHistoryCancelledLabel;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// No description provided for @earningsTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings (April)'**
  String get earningsTotalLabel;

  /// No description provided for @earningsIqd.
  ///
  /// In en, this message translates to:
  /// **'IQD'**
  String get earningsIqd;

  /// No description provided for @earningsStatOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get earningsStatOrders;

  /// No description provided for @earningsStatCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get earningsStatCommission;

  /// No description provided for @earningsStatRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get earningsStatRate;

  /// No description provided for @earningsPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get earningsPeriodWeek;

  /// No description provided for @earningsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get earningsPeriodMonth;

  /// No description provided for @earningsPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get earningsPeriodYear;

  /// No description provided for @earningsWeeklyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Weekly Breakdown'**
  String get earningsWeeklyBreakdown;

  /// No description provided for @earningsRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get earningsRecentTransactions;

  /// No description provided for @earningsCommissionLabel.
  ///
  /// In en, this message translates to:
  /// **'{date} · Commission: {amount} IQD'**
  String earningsCommissionLabel(String date, String amount);

  /// No description provided for @proProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get proProfileTitle;

  /// No description provided for @proProfileApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get proProfileApproved;

  /// No description provided for @proProfileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get proProfileDisplayName;

  /// No description provided for @proProfileSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get proProfileSpecialization;

  /// No description provided for @proProfileExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get proProfileExperience;

  /// No description provided for @proProfileWorkLocation.
  ///
  /// In en, this message translates to:
  /// **'Work Location'**
  String get proProfileWorkLocation;

  /// No description provided for @proProfileBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get proProfileBio;

  /// No description provided for @proProfileExpYearsValue.
  ///
  /// In en, this message translates to:
  /// **'{years} years'**
  String proProfileExpYearsValue(int years);

  /// No description provided for @proProfileGallerySection.
  ///
  /// In en, this message translates to:
  /// **'Gallery ({count})'**
  String proProfileGallerySection(int count);

  /// No description provided for @proProfileCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get proProfileCategory;

  /// No description provided for @proProfileSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get proProfileSubcategory;

  /// No description provided for @proProfileAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get proProfileAddPhotos;

  /// No description provided for @proProfileManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get proProfileManage;

  /// No description provided for @proProfileMobileService.
  ///
  /// In en, this message translates to:
  /// **'Mobile Service'**
  String get proProfileMobileService;

  /// No description provided for @proProfileMobileDesc.
  ///
  /// In en, this message translates to:
  /// **'I can travel to customers'**
  String get proProfileMobileDesc;

  /// No description provided for @ordersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no orders here yet'**
  String get ordersEmpty;

  /// No description provided for @ordersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load orders'**
  String get ordersErrorTitle;

  /// No description provided for @incomingRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No incoming requests right now'**
  String get incomingRequestsEmpty;

  /// No description provided for @noActiveOrder.
  ///
  /// In en, this message translates to:
  /// **'No active order at the moment'**
  String get noActiveOrder;

  /// No description provided for @cancelOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrderTitle;

  /// No description provided for @cancelOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us why you\'re cancelling'**
  String get cancelOrderHint;

  /// No description provided for @cancelOrderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrderConfirm;

  /// No description provided for @cancelOrderKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get cancelOrderKeep;

  /// No description provided for @rejectRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequestTitle;

  /// No description provided for @rejectRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Why are you rejecting this request?'**
  String get rejectRequestHint;

  /// No description provided for @rejectRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectRequestConfirm;

  /// No description provided for @marketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplaceTitle;

  /// No description provided for @marketplaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover handmade and unique work'**
  String get marketplaceSubtitle;

  /// No description provided for @marketplaceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search stores and products…'**
  String get marketplaceSearchHint;

  /// No description provided for @marketplaceMyStore.
  ///
  /// In en, this message translates to:
  /// **'My store'**
  String get marketplaceMyStore;

  /// No description provided for @marketplaceFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All stores'**
  String get marketplaceFilterAll;

  /// No description provided for @marketplaceFilterHandmade.
  ///
  /// In en, this message translates to:
  /// **'Handmade'**
  String get marketplaceFilterHandmade;

  /// No description provided for @marketplaceFilterProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get marketplaceFilterProducts;

  /// No description provided for @marketplaceFilterTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get marketplaceFilterTopRated;

  /// No description provided for @marketplaceTypeHandmade.
  ///
  /// In en, this message translates to:
  /// **'Handmade'**
  String get marketplaceTypeHandmade;

  /// No description provided for @marketplaceTypeNonHandmade.
  ///
  /// In en, this message translates to:
  /// **'Non-handmade'**
  String get marketplaceTypeNonHandmade;

  /// No description provided for @marketplaceTypeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get marketplaceTypeMixed;

  /// No description provided for @marketplaceProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String marketplaceProductCount(int count);

  /// No description provided for @marketplacePendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get marketplacePendingApproval;

  /// No description provided for @marketplaceHandmadeCrafts.
  ///
  /// In en, this message translates to:
  /// **'Handmade crafts'**
  String get marketplaceHandmadeCrafts;

  /// No description provided for @marketplaceNonHandmadeStore.
  ///
  /// In en, this message translates to:
  /// **'Product store'**
  String get marketplaceNonHandmadeStore;

  /// No description provided for @marketplaceMixedStore.
  ///
  /// In en, this message translates to:
  /// **'Mixed items'**
  String get marketplaceMixedStore;

  /// No description provided for @marketplaceStatRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get marketplaceStatRating;

  /// No description provided for @marketplaceStatProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get marketplaceStatProducts;

  /// No description provided for @marketplaceStatSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get marketplaceStatSales;

  /// No description provided for @marketplaceStatActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get marketplaceStatActive;

  /// No description provided for @marketplaceYearsActiveShort.
  ///
  /// In en, this message translates to:
  /// **'{years}y'**
  String marketplaceYearsActiveShort(int years);

  /// No description provided for @marketplaceActionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get marketplaceActionCall;

  /// No description provided for @marketplaceActionWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get marketplaceActionWhatsApp;

  /// No description provided for @marketplaceActionChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get marketplaceActionChat;

  /// No description provided for @marketplaceProductsSection.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get marketplaceProductsSection;

  /// No description provided for @marketplaceProductSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in this store…'**
  String get marketplaceProductSearchHint;

  /// No description provided for @marketplaceContactForPrice.
  ///
  /// In en, this message translates to:
  /// **'Contact for price'**
  String get marketplaceContactForPrice;

  /// No description provided for @marketplaceViewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String marketplaceViewsCount(int count);

  /// No description provided for @marketplacePostedAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String marketplacePostedAgo(int days);

  /// No description provided for @marketplaceDescriptionHeader.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get marketplaceDescriptionHeader;

  /// No description provided for @marketplaceSellerHeader.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get marketplaceSellerHeader;

  /// No description provided for @marketplaceSellerSummary.
  ///
  /// In en, this message translates to:
  /// **'{rating} rating · {count} products'**
  String marketplaceSellerSummary(String rating, int count);

  /// No description provided for @marketplaceContactSeller.
  ///
  /// In en, this message translates to:
  /// **'Contact seller'**
  String get marketplaceContactSeller;

  /// No description provided for @marketplaceCreateStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your store'**
  String get marketplaceCreateStoreTitle;

  /// No description provided for @marketplaceUploadCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload cover photo'**
  String get marketplaceUploadCoverTitle;

  /// No description provided for @marketplaceUploadCoverSub.
  ///
  /// In en, this message translates to:
  /// **'Recommended: 1080 × 400px'**
  String get marketplaceUploadCoverSub;

  /// No description provided for @marketplaceStoreLogo.
  ///
  /// In en, this message translates to:
  /// **'Store logo'**
  String get marketplaceStoreLogo;

  /// No description provided for @marketplaceStoreLogoSub.
  ///
  /// In en, this message translates to:
  /// **'Square, min 200×200px'**
  String get marketplaceStoreLogoSub;

  /// No description provided for @marketplaceFieldStoreName.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get marketplaceFieldStoreName;

  /// No description provided for @marketplaceFieldStoreNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your store name'**
  String get marketplaceFieldStoreNameHint;

  /// No description provided for @marketplaceFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get marketplaceFieldDescription;

  /// No description provided for @marketplaceFieldDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you sell…'**
  String get marketplaceFieldDescriptionHint;

  /// No description provided for @marketplaceFieldStoreType.
  ///
  /// In en, this message translates to:
  /// **'Store type'**
  String get marketplaceFieldStoreType;

  /// No description provided for @marketplaceFieldGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get marketplaceFieldGovernorate;

  /// No description provided for @marketplaceFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get marketplaceFieldPhone;

  /// No description provided for @marketplaceFieldWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get marketplaceFieldWhatsApp;

  /// No description provided for @marketplacePhoneHintIq.
  ///
  /// In en, this message translates to:
  /// **'+964 XXX XXX XXXX'**
  String get marketplacePhoneHintIq;

  /// No description provided for @marketplaceReviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Your store will be reviewed by our team before it goes live. This usually takes 24-48 hours.'**
  String get marketplaceReviewNotice;

  /// No description provided for @marketplaceEditStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Store'**
  String get marketplaceEditStoreTitle;

  /// No description provided for @marketplaceUpdateStoreSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update Store'**
  String get marketplaceUpdateStoreSubmit;

  /// No description provided for @marketplaceCreateStoreSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get marketplaceCreateStoreSubmit;

  /// No description provided for @marketplaceAddProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get marketplaceAddProductTitle;

  /// No description provided for @marketplaceProductPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Product photos'**
  String get marketplaceProductPhotosLabel;

  /// No description provided for @marketplaceProductPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'First photo is the thumbnail. Max 6 photos, 10MB each.'**
  String get marketplaceProductPhotosHint;

  /// No description provided for @marketplaceFieldProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get marketplaceFieldProductName;

  /// No description provided for @marketplaceFieldProductNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Crochet tote bag'**
  String get marketplaceFieldProductNameHint;

  /// No description provided for @marketplaceFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get marketplaceFieldPrice;

  /// No description provided for @marketplacePriceHintOptional.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for \"Contact for price\"'**
  String get marketplacePriceHintOptional;

  /// No description provided for @marketplaceFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get marketplaceFieldCategory;

  /// No description provided for @marketplaceProductReviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Products are reviewed before appearing in your store. Keep photos clear and descriptions accurate.'**
  String get marketplaceProductReviewNotice;

  /// No description provided for @marketplaceAddProductSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get marketplaceAddProductSubmit;

  /// No description provided for @marketplaceValidationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Product name is required'**
  String get marketplaceValidationNameRequired;

  /// No description provided for @marketplaceValidationDescRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get marketplaceValidationDescRequired;

  /// No description provided for @marketplaceValidationPhotosRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo'**
  String get marketplaceValidationPhotosRequired;

  /// No description provided for @marketplaceSelectGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Select governorate'**
  String get marketplaceSelectGovernorate;

  /// No description provided for @marketplaceSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get marketplaceSelectCategory;

  /// No description provided for @marketplaceEmptyStores.
  ///
  /// In en, this message translates to:
  /// **'No stores found yet'**
  String get marketplaceEmptyStores;

  /// No description provided for @marketplaceEmptyProducts.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get marketplaceEmptyProducts;

  /// No description provided for @searchTypeProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get searchTypeProducts;

  /// No description provided for @searchPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Search for anything'**
  String get searchPromptTitle;

  /// No description provided for @searchPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find professionals, stores, products, and skills'**
  String get searchPromptSubtitle;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;

  /// No description provided for @searchNoResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try different keywords or filters'**
  String get searchNoResultsSubtitle;

  /// No description provided for @connectivityOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get connectivityOffline;

  /// No description provided for @connectivityBack.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get connectivityBack;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Reconnecting…'**
  String get connectionLost;

  /// No description provided for @connectionReconnected.
  ///
  /// In en, this message translates to:
  /// **'Connection restored'**
  String get connectionReconnected;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please check your network.'**
  String get connectionFailed;

  /// No description provided for @imageLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get imageLoadError;

  /// No description provided for @myStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'My Stores'**
  String get myStoresTitle;

  /// No description provided for @myStoresTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get myStoresTotal;

  /// No description provided for @myStoresActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get myStoresActive;

  /// No description provided for @myStoresPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get myStoresPending;

  /// No description provided for @myStoresRejected.
  ///
  /// In en, this message translates to:
  /// **'REJECTED'**
  String get myStoresRejected;

  /// No description provided for @myStoresFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String myStoresFilterAll(int count);

  /// No description provided for @myStoresFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myStoresFilterActive;

  /// No description provided for @myStoresFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get myStoresFilterPending;

  /// No description provided for @myStoresFilterRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get myStoresFilterRejected;

  /// No description provided for @myStoresStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myStoresStatusActive;

  /// No description provided for @myStoresStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get myStoresStatusUnderReview;

  /// No description provided for @myStoresStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get myStoresStatusRejected;

  /// No description provided for @myStoresAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Admin Review'**
  String get myStoresAwaitingReview;

  /// No description provided for @myStoresSubmittedAgo.
  ///
  /// In en, this message translates to:
  /// **'Usually approved within 24 hours'**
  String get myStoresSubmittedAgo;

  /// No description provided for @myStoresRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason'**
  String get myStoresRejectionReason;

  /// No description provided for @myStoresEditSubmission.
  ///
  /// In en, this message translates to:
  /// **'Edit Submission'**
  String get myStoresEditSubmission;

  /// No description provided for @myStoresFixResubmit.
  ///
  /// In en, this message translates to:
  /// **'Fix & Resubmit'**
  String get myStoresFixResubmit;

  /// No description provided for @myStoresShowStore.
  ///
  /// In en, this message translates to:
  /// **'Show Store'**
  String get myStoresShowStore;

  /// No description provided for @myStoresAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get myStoresAddProduct;

  /// No description provided for @myStoresManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get myStoresManage;

  /// No description provided for @myStoresCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create New Store'**
  String get myStoresCreateNew;

  /// No description provided for @myStoresCreateNewSub.
  ///
  /// In en, this message translates to:
  /// **'Start selling on Hirfli marketplace'**
  String get myStoresCreateNewSub;

  /// No description provided for @myStoresQuickTip.
  ///
  /// In en, this message translates to:
  /// **'Quick Tip'**
  String get myStoresQuickTip;

  /// No description provided for @myStoresTip1.
  ///
  /// In en, this message translates to:
  /// **'Stores with high-quality cover images and logos get approved 3× faster.'**
  String get myStoresTip1;

  /// No description provided for @myStoresTip2.
  ///
  /// In en, this message translates to:
  /// **'Add at least 5 products to increase your store visibility.'**
  String get myStoresTip2;

  /// No description provided for @myStoresTip3.
  ///
  /// In en, this message translates to:
  /// **'Respond to customer messages quickly to boost your rating.'**
  String get myStoresTip3;

  /// No description provided for @myStoresEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Stores Yet'**
  String get myStoresEmptyTitle;

  /// No description provided for @myStoresEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your journey as a seller'**
  String get myStoresEmptySubtitle;

  /// No description provided for @myStoresCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create Your First Store'**
  String get myStoresCreateFirst;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
