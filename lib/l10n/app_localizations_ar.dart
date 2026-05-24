// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'بخدمتك';

  @override
  String get appTagline => 'اعثر على حرفيين موثوقين بالقرب منك';

  @override
  String appVersionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonSkip => 'تخطي';

  @override
  String get commonDone => 'تم';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonLoading => 'جاري التحميل…';

  @override
  String get commonError => 'حدث خطأ ما';

  @override
  String get commonEmpty => 'لا يوجد شيء بعد';

  @override
  String get commonOptional => 'اختياري';

  @override
  String get commonAll => 'الكل';

  @override
  String get onboarding1Title => 'اعثر على حرفيين\nبالقرب منك فوراً';

  @override
  String get onboarding1Body =>
      'اكتشف ميكانيكيين وكهربائيين وخبراء موثوقين في منطقتك باستخدام نظام تحديد المواقع.';

  @override
  String get onboarding2Title => 'اطلب الخدمة\nبلمسة واحدة';

  @override
  String get onboarding2Body =>
      'صف ما تحتاجه، أرسل الطلب، واحصل على الحرفي المناسب بسرعة.';

  @override
  String get onboarding3Title => 'تتبّع الحرفي\nمباشرة';

  @override
  String get onboarding3Body =>
      'شاهد موقعه على الخريطة لحظة بلحظة واعرف بالضبط متى سيصل.';

  @override
  String get authGetStarted => 'ابدأ الآن';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authLogout => 'تسجيل الخروج';

  @override
  String get authWelcomeBack => 'أهلاً بعودتك';

  @override
  String get authSignInSubtitle => 'سجّل الدخول للمتابعة';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authRegisterSubtitle => 'املأ بياناتك للبدء';

  @override
  String get authTabPhone => 'الهاتف';

  @override
  String get authTabEmail => 'البريد';

  @override
  String get authFieldFullName => 'الاسم الكامل';

  @override
  String get authHintFullName => 'أحمد حسن';

  @override
  String get authFieldPhone => 'رقم الهاتف';

  @override
  String get authHintPhone => '770 XXX XXXX';

  @override
  String get authFieldEmail => 'البريد الإلكتروني';

  @override
  String get authHintEmail => 'you@example.com';

  @override
  String get authFieldPassword => 'كلمة المرور';

  @override
  String get authHintPassword => 'أدخل كلمة المرور';

  @override
  String get authFieldConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authHintConfirmPassword => 'أعد إدخال كلمة المرور';

  @override
  String get authFieldNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authFieldConfirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get authRememberMe => 'تذكرني';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authSendOtp => 'إرسال رمز التحقق';

  @override
  String get authOrContinueWith => 'أو تابع باستخدام';

  @override
  String get authSocialGoogle => 'جوجل';

  @override
  String get authSocialApple => 'آبل';

  @override
  String get authNoAccount => 'ليس لديك حساب؟';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authTerms =>
      'بتسجيلك فإنك توافق على شروط الاستخدام وسياسة الخصوصية';

  @override
  String get authAddPhoto => 'إضافة صورة';

  @override
  String get authAddPhotoHint => 'اختياري — اضغط للتحميل';

  @override
  String get authOtpTitle => 'تحقق من رقمك';

  @override
  String get authOtpSubtitle => 'أرسلنا رمزاً مكوّناً من 6 أرقام إلى';

  @override
  String get authOtpEdit => 'تعديل';

  @override
  String get authVerify => 'تحقق';

  @override
  String get authTryAgain => 'حاول مرة أخرى';

  @override
  String get authResendCode => 'إعادة إرسال الرمز';

  @override
  String authResendIn(String time) {
    return 'إعادة الإرسال خلال $time';
  }

  @override
  String get authInvalidCode => 'رمز غير صحيح. تحقق وحاول مرة أخرى.';

  @override
  String get authIncorrectCode => 'رمز خاطئ';

  @override
  String get authIncorrectCodeSubtitle => 'الرمز الذي أدخلته غير صحيح';

  @override
  String get authPhoneVerified => 'تم التحقق من الهاتف!';

  @override
  String get authPhoneVerifiedSubtitle => 'تم إنشاء حسابك بنجاح';

  @override
  String get authForgotTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authForgotSubtitle =>
      'أدخل رقم هاتفك وسنرسل لك رمز التحقق لإعادة تعيين كلمة المرور.';

  @override
  String get authForgotHint =>
      'سنرسل رمزاً مكوّناً من 6 أرقام عبر الرسائل النصية';

  @override
  String get authSendVerificationCode => 'إرسال رمز التحقق';

  @override
  String get authResetTitle => 'أنشئ كلمة مرور جديدة';

  @override
  String get authResetSubtitle =>
      'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور السابقة.';

  @override
  String get authResetAction => 'إعادة تعيين كلمة المرور';

  @override
  String get authPasswordTopBar => 'كلمة مرور جديدة';

  @override
  String get authRuleMinChars => '٨ أحرف على الأقل';

  @override
  String get authRuleNumber => 'تحتوي على رقم';

  @override
  String get authRuleSpecial => 'تحتوي على رمز خاص';

  @override
  String get authRuleMatch => 'كلمتا المرور متطابقتان';

  @override
  String get authErrorRequired => 'هذا الحقل مطلوب';

  @override
  String get authErrorInvalidEmail => 'أدخل بريداً إلكترونياً صالحاً';

  @override
  String get authErrorPhoneLength => 'أدخل رقم هاتف صالحاً';

  @override
  String get authErrorPasswordShort =>
      'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل';

  @override
  String get authErrorPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCategories => 'الفئات';

  @override
  String get navChat => 'الدردشة';

  @override
  String get navMarketplace => 'المتجر';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeGreetingMorning => 'صباح الخير';

  @override
  String get homeGreetingAfternoon => 'مساء الخير';

  @override
  String get homeGreetingEvening => 'مساء الخير';

  @override
  String get homeSearchHint => 'ابحث عن خدمات، حرفيين…';

  @override
  String get homeSectionLocation => 'الموقع';

  @override
  String get homeSectionCategories => 'الفئات';

  @override
  String get homeSectionNearby => 'حرفيون بالقرب منك';

  @override
  String get homeSectionFeatured => 'مهارات مميزة';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeMyLocation => 'موقعي';

  @override
  String get homeSpecialOffer => 'عرض خاص';

  @override
  String get homeBannerTitle => 'خصم 50٪ على أول خدمة';

  @override
  String get homeBannerSubtitle => 'لوقت محدود — للمستخدمين الجدد فقط';

  @override
  String get homeBannerBookNow => 'احجز الآن';

  @override
  String get homeBadgeVerified => 'موثّق';

  @override
  String get homeActionRequest => 'اطلب';

  @override
  String homeOrders(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString طلب';
  }

  @override
  String homeDistanceKm(String value) {
    return '$value كم';
  }

  @override
  String get categoryCars => 'سيارات';

  @override
  String get categoryHomes => 'منازل';

  @override
  String get categoryHealth => 'صحة';

  @override
  String get categoryTech => 'تقنية';

  @override
  String get categoryBeauty => 'تجميل';

  @override
  String get categoryDelivery => 'توصيل';

  @override
  String get categoryEducation => 'تعليم';

  @override
  String get categoryMore => 'المزيد';

  @override
  String get governorateBaghdad => 'بغداد';

  @override
  String get governorateErbil => 'أربيل';

  @override
  String get governorateBasra => 'البصرة';

  @override
  String get governorateNajaf => 'النجف';

  @override
  String get governorateSulaymaniyah => 'السليمانية';

  @override
  String get categoriesScreenTitle => 'الفئات';

  @override
  String get chatScreenTitle => 'الرسائل';

  @override
  String get marketplaceScreenTitle => 'المتجر';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get categoriesSearchHint => 'ابحث في الفئات…';

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة',
      one: 'فئة واحدة',
    );
    return '$_temp0';
  }

  @override
  String categorySubcategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة فرعية',
      one: 'فئة فرعية واحدة',
    );
    return '$_temp0';
  }

  @override
  String subcategorySearchHint(String category) {
    return 'ابحث في $category…';
  }

  @override
  String get subcategorySectionTitle => 'الفئات الفرعية';

  @override
  String subcategoryProsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حرفي',
      one: 'حرفي واحد',
    );
    return '$_temp0';
  }

  @override
  String subcategoryNearest(String value) {
    return 'الأقرب: $value كم';
  }

  @override
  String get subcategoryTopRated => 'الأعلى تقييماً بالقرب منك';

  @override
  String get proListSearchHint => 'ابحث عن حرفيين…';

  @override
  String get proListResultCountSuffix => 'بالقرب منك';

  @override
  String get proListSortNearest => 'الأقرب';

  @override
  String get proListSortTopRated => 'الأعلى تقييماً';

  @override
  String get proListActionRequest => 'اطلب';

  @override
  String get proListActionProfile => 'الملف';

  @override
  String get proTagAvailable => 'متاح';

  @override
  String get proTagBusy => 'مشغول';

  @override
  String get proTagMobile => 'متنقل';

  @override
  String proTagExpYears(int years) {
    return 'خبرة $years سنة';
  }

  @override
  String get proDetailAbout => 'نبذة';

  @override
  String get proDetailGallery => 'المعرض';

  @override
  String get proDetailLocation => 'الموقع';

  @override
  String get proDetailContact => 'تواصل';

  @override
  String get proDetailCall => 'اتصال';

  @override
  String get proDetailWhatsApp => 'واتساب';

  @override
  String get proDetailChat => 'محادثة';

  @override
  String proDetailReviewsTitle(int count) {
    return 'التقييمات ($count)';
  }

  @override
  String get proDetailRequestService => 'طلب الخدمة';

  @override
  String get proDetailStatRating => 'التقييم';

  @override
  String get proDetailStatOrders => 'الطلبات';

  @override
  String get proDetailStatKmAway => 'كم بعيد';

  @override
  String get proDetailStatMember => 'عضو منذ';

  @override
  String get filterTitle => 'الفلاتر';

  @override
  String get filterResetAll => 'إعادة الكل';

  @override
  String get filterMaxDistance => 'أقصى مسافة';

  @override
  String get filterMinRating => 'أدنى تقييم';

  @override
  String get filterRatingAny => 'أي';

  @override
  String get filterRatingThreePlus => '+3';

  @override
  String get filterRatingFourPlus => '+4';

  @override
  String get filterRatingFourFivePlus => '+4.5';

  @override
  String get filterAvailability => 'التوفر';

  @override
  String get filterAvailableNow => 'متاح الآن';

  @override
  String get filterAvailableNowSub => 'فقط الحرفيون الذين يقبلون الطلبات';

  @override
  String get filterMobileService => 'خدمة متنقلة';

  @override
  String get filterMobileServiceSub => 'يستطيع الانتقال إلى موقعك';

  @override
  String get filterExperience => 'الخبرة';

  @override
  String get filterExp1to3 => '1-3 سنوات';

  @override
  String get filterExp3to5 => '3-5 سنوات';

  @override
  String get filterExp5plus => '+5 سنوات';

  @override
  String get filterExp10plus => '+10 سنوات';

  @override
  String get filterApply => 'تطبيق الفلاتر';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get chatListTitle => 'المحادثات';

  @override
  String chatListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      one: 'محادثة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get chatListSearchHint => 'ابحث في المحادثات…';

  @override
  String get chatFilterAll => 'الكل';

  @override
  String get chatFilterActiveOrders => 'الطلبات الجارية';

  @override
  String get chatFilterUnread => 'غير المقروءة';

  @override
  String get chatStatusTyping => 'يكتب';

  @override
  String get chatPreviewPhoto => 'صورة';

  @override
  String chatPreviewYouPrefix(String text) {
    return 'أنت: $text';
  }

  @override
  String chatRelativeMin(int value) {
    return '$value د';
  }

  @override
  String chatRelativeHour(int value) {
    return '$value س';
  }

  @override
  String get chatRelativeYesterday => 'أمس';

  @override
  String get chatActiveOrderTag => 'طلب جارٍ';

  @override
  String get chatNewConversation => 'محادثة جديدة';

  @override
  String get chatEmptyTitle => 'لا توجد محادثات بعد';

  @override
  String get chatEmptyBody => 'ستظهر محادثاتك مع الحرفيين هنا.';

  @override
  String get chatDeleteAction => 'حذف';

  @override
  String get chatDeleteConfirmTitle => 'حذف المحادثة؟';

  @override
  String get chatDeleteConfirmBody => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get chatActionsSheetTitle => 'خيارات المحادثة';

  @override
  String get chatBlockAction => 'حظر';

  @override
  String chatBlockConfirmTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get chatBlockConfirmBody =>
      'لن يتمكن من مراسلتك مجددًا، وسيتم حذف هذه المحادثة.';

  @override
  String chatBlockSuccess(String name) {
    return 'تم حظر $name';
  }

  @override
  String get chatBlockFailed => 'تعذر حظر المستخدم. حاول مجددًا.';

  @override
  String get chatBlockedBadge => 'محظور';

  @override
  String get chatRoomBlockedBanner => 'لا يمكنك الرد على هذه المحادثة';

  @override
  String get chatRoomOnline => 'متصل';

  @override
  String chatRoomLastSeen(String time) {
    return 'آخر ظهور $time';
  }

  @override
  String chatRoomOrderTitle(String id, String status) {
    return 'طلب #$id — $status';
  }

  @override
  String get chatRoomOrderSubtitle => 'اضغط لتتبع الموقع مباشرة';

  @override
  String get chatRoomOrderStatusOnTheWay => 'في الطريق';

  @override
  String get chatRoomDateToday => 'اليوم';

  @override
  String get chatRoomDateYesterday => 'أمس';

  @override
  String get chatRoomSharedLocation => 'موقع مشارَك';

  @override
  String get chatRoomInputHint => 'اكتب رسالة…';

  @override
  String get chatRoomCall => 'اتصال';

  @override
  String get chatRoomWhatsApp => 'واتساب';

  @override
  String get chatRoomInfo => 'معلومات المحادثة';

  @override
  String get chatInfoTitle => 'معلومات المحادثة';

  @override
  String get chatInfoOnline => 'متصل';

  @override
  String get chatInfoOffline => 'غير متصل';

  @override
  String get chatInfoLinkedOrder => 'الطلب المرتبط';

  @override
  String chatInfoOrderId(String id) {
    return 'طلب #$id';
  }

  @override
  String get chatInfoSafetyTitle => 'السلامة والخصوصية';

  @override
  String get chatInfoOrderActionsTitle => 'إجراءات الطلب';

  @override
  String get chatInfoReport => 'إبلاغ';

  @override
  String get chatInfoReportSubtitle => 'أخبرنا عن أي سلوك مسيء أو غير آمن';

  @override
  String get chatInfoBlock => 'حظر';

  @override
  String chatInfoBlockSubtitle(String name) {
    return 'لن يتمكن $name من مراسلتك';
  }

  @override
  String get chatInfoUnblock => 'إلغاء الحظر';

  @override
  String chatInfoUnblockSubtitle(String name) {
    return 'السماح لـ $name بمراسلتك مرة أخرى';
  }

  @override
  String get chatInfoCancelOrder => 'إلغاء الطلب';

  @override
  String get chatInfoCancelOrderSubtitle => 'إيقاف العمل على هذا الطلب فوراً';

  @override
  String get chatInfoQuickCall => 'اتصال';

  @override
  String get chatInfoQuickWhatsApp => 'واتساب';

  @override
  String get chatInfoQuickViewOrder => 'الطلب';

  @override
  String get chatInfoOrderLabel => 'خدمة مرتبطة';

  @override
  String get reportScreenTitle => 'إبلاغ';

  @override
  String reportIntro(String name) {
    return 'لماذا تُبلّغ عن $name؟';
  }

  @override
  String get reportSelectReason => 'اختر سبباً';

  @override
  String get reportReasonSpam => 'سبام';

  @override
  String get reportReasonSpamDesc => 'رسائل غير مرغوبة أو متكررة';

  @override
  String get reportReasonInappropriate => 'محتوى غير لائق';

  @override
  String get reportReasonInappropriateDesc => 'لغة أو صور مسيئة';

  @override
  String get reportReasonFraud => 'احتيال أو خداع';

  @override
  String get reportReasonFraudDesc => 'سلوك مريب أو مضلل';

  @override
  String get reportReasonHarassment => 'مضايقة';

  @override
  String get reportReasonHarassmentDesc => 'تنمّر أو تهديدات أو إساءة';

  @override
  String get reportReasonOther => 'شيء آخر';

  @override
  String get reportReasonOtherDesc => 'أخبرنا بمزيد من التفاصيل أدناه';

  @override
  String get reportDetailsLabel => 'تفاصيل إضافية';

  @override
  String get reportDetailsHint => 'شارك مزيداً من السياق (اختياري)';

  @override
  String get reportSubmitButton => 'إرسال البلاغ';

  @override
  String get reportSubmitSuccess => 'تم إرسال البلاغ. شكراً لك.';

  @override
  String get reportSubmitFailed =>
      'تعذّر إرسال البلاغ. يرجى المحاولة مرة أخرى.';

  @override
  String get reportReasonRequired => 'يرجى اختيار سبب للمتابعة.';

  @override
  String get reportOtherDescriptionRequired => 'يرجى وصف المشكلة.';

  @override
  String get reportUserBadge => 'مستخدم';

  @override
  String get chatInfoCancelOrderTitle => 'إلغاء الطلب؟';

  @override
  String get chatInfoCancelOrderHint => 'سبب الإلغاء…';

  @override
  String get chatInfoCancelOrderSubmit => 'تأكيد الإلغاء';

  @override
  String get chatInfoCancelOrderSuccess => 'تم إلغاء الطلب';

  @override
  String get chatInfoCancelOrderFailed =>
      'تعذّر إلغاء الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get chatInfoCancelReasonRequired => 'يلزم إدخال سبب للإلغاء.';

  @override
  String chatInfoUnblockSuccess(String name) {
    return 'تم إلغاء حظر $name';
  }

  @override
  String get chatInfoUnblockFailed =>
      'تعذّر إلغاء الحظر. يرجى المحاولة مرة أخرى.';

  @override
  String get chatAttachTitle => 'مشاركة';

  @override
  String get chatAttachCamera => 'الكاميرا';

  @override
  String get chatAttachGallery => 'المعرض';

  @override
  String get chatAttachLocation => 'الموقع';

  @override
  String get chatAttachDocument => 'مستند';

  @override
  String get chatAttachDocumentComingSoon => 'المستندات قريبًا';

  @override
  String get chatAttachQuickReplies => 'ردود سريعة';

  @override
  String get chatQuickReplyOnMyWay => 'أنا في الطريق!';

  @override
  String get chatQuickReplyLate => 'سأتأخر 10 دقائق';

  @override
  String get chatQuickReplyShareLocation => 'هل يمكنك مشاركة موقعك؟';

  @override
  String get chatQuickReplyCost => 'كم ستكون التكلفة؟';

  @override
  String get chatQuickReplyThanks => 'شكرًا لك!';

  @override
  String get settingsDarkMode => 'الوضع الداكن';

  @override
  String get settingsDarkModeOff => 'مطفأ';

  @override
  String get settingsDarkModeOn => 'مفعّل';

  @override
  String get settingsLangCodeEn => 'EN';

  @override
  String get settingsLangCodeAr => 'عر';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsStoreList => 'قائمة المتاجر';

  @override
  String get settingsSkillShowcase => 'عرض المهارات';

  @override
  String get settingsMyFavorites => 'المفضلة';

  @override
  String get settingsMyOrders => 'طلباتي';

  @override
  String get settingsSupport => 'الدعم';

  @override
  String get settingsBlockedUsers => 'المستخدمون المحظورون';

  @override
  String get settingsApplyProfessional => 'التقديم كمحترف';

  @override
  String get settingsProProfile => 'الملف المهني';

  @override
  String get settingsApplicationPending =>
      'طلبك قيد المراجعة. عادةً ما يستغرق ذلك من ١ إلى ٣ أيام عمل. سنُعلمك فور الموافقة عليه.';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String settingsAppNameVersion(String version) {
    return 'حِرفلي v$version';
  }

  @override
  String get profileTitle => 'تفاصيل الملف الشخصي';

  @override
  String get profileChangePhoto => 'تغيير الصورة';

  @override
  String get profileCamera => 'الكاميرا';

  @override
  String get profileGallery => 'المعرض';

  @override
  String get profileFullName => 'الاسم الكامل';

  @override
  String get profileFullNameHint => 'أدخل اسمك الكامل';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileEmailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get profilePhone => 'رقم الهاتف';

  @override
  String get profileGovernorate => 'المحافظة';

  @override
  String get profileGovernorateHint => 'اختر محافظتك';

  @override
  String get profileSave => 'حفظ التغييرات';

  @override
  String get profileUpdateSuccess => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get profileUpdateFailed => 'فشل تحديث الملف الشخصي';

  @override
  String get profileAvatarUpdated => 'تم تحديث الصورة بنجاح';

  @override
  String get profileNameRequired => 'الاسم مطلوب';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordSecurityTip =>
      'اختر كلمة مرور قوية لا تقل عن 8 أحرف وتحتوي على رقم ورمز.';

  @override
  String get changePasswordCurrent => 'كلمة المرور الحالية';

  @override
  String get changePasswordCurrentHint => 'أدخل كلمة المرور الحالية';

  @override
  String get changePasswordNew => 'كلمة المرور الجديدة';

  @override
  String get changePasswordNewHint => 'أدخل كلمة المرور الجديدة';

  @override
  String get changePasswordConfirm => 'تأكيد كلمة المرور الجديدة';

  @override
  String get changePasswordConfirmHint => 'أكد كلمة المرور الجديدة';

  @override
  String get passwordStrengthWeak => 'ضعيفة';

  @override
  String get passwordStrengthMedium => 'متوسطة';

  @override
  String get passwordStrengthStrong => 'قوية';

  @override
  String get changePasswordCta => 'تحديث كلمة المرور';

  @override
  String get changePasswordAllFieldsRequired => 'يرجى ملء جميع الحقول.';

  @override
  String get changePasswordMinLength =>
      'كلمة المرور يجب أن تكون 8 أحرف على الأقل.';

  @override
  String get changePasswordMismatch =>
      'كلمة المرور الجديدة وتأكيدها غير متطابقين.';

  @override
  String get changePasswordSuccess => 'تم تغيير كلمة المرور بنجاح.';

  @override
  String get changePasswordFailed =>
      'فشل تغيير كلمة المرور. يرجى المحاولة مرة أخرى.';

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get favoritesFilterAll => 'الكل';

  @override
  String get favoritesFilterProfessionals => 'الحرفيون';

  @override
  String get favoritesFilterStores => 'المتاجر';

  @override
  String get favoritesFilterSkills => 'المهارات';

  @override
  String favoritesProductsCount(int count) {
    return '$count منتج';
  }

  @override
  String favoritesReviewsCount(int count) {
    return '($count)';
  }

  @override
  String get favoritesEmptyTitle => 'لا توجد مفضلات بعد';

  @override
  String get favoritesEmptyBody =>
      'اضغط على القلب لحفظ الحرفيين والمتاجر والمهارات هنا.';

  @override
  String get myOrdersTitle => 'طلباتي';

  @override
  String get ordersFilterAll => 'الكل';

  @override
  String get ordersFilterActive => 'النشطة';

  @override
  String get ordersFilterCompleted => 'المكتملة';

  @override
  String get ordersFilterCancelled => 'الملغاة';

  @override
  String get orderStatusCompleted => 'مكتمل';

  @override
  String get orderStatusInProgress => 'قيد التنفيذ';

  @override
  String get orderStatusOnTheWay => 'في الطريق';

  @override
  String get orderStatusCancelled => 'ملغى';

  @override
  String get orderRateNow => 'قيّم الآن';

  @override
  String orderPriceIqd(String amount) {
    return '$amount د.ع';
  }

  @override
  String get orderStatusPending => 'قيد الانتظار';

  @override
  String get orderStatusAccepted => 'مقبول';

  @override
  String get orderStatusArrived => 'وصل';

  @override
  String get orderStatusRejected => 'مرفوض';

  @override
  String get orderTimeJustNow => 'الآن';

  @override
  String orderTimeMinutesAgo(int n) {
    return 'قبل $n د';
  }

  @override
  String orderTimeHoursAgo(int n) {
    return 'قبل $n س';
  }

  @override
  String orderTimeDaysAgo(int n) {
    return 'قبل $n ي';
  }

  @override
  String orderPhotosMore(int n) {
    return '+$n';
  }

  @override
  String get orderDetailTitle => 'تفاصيل الطلب';

  @override
  String get orderDetailCustomer => 'الزبون';

  @override
  String get orderDetailProfessional => 'الحرفي';

  @override
  String get orderDetailDescription => 'الوصف';

  @override
  String get orderDetailLocation => 'الموقع';

  @override
  String get orderDetailTimeline => 'الخط الزمني';

  @override
  String get orderDetailPhotos => 'الصور';

  @override
  String get orderDetailNotes => 'ملاحظات';

  @override
  String get orderDetailCategory => 'الفئة';

  @override
  String get orderDetailEstPrice => 'السعر التقديري';

  @override
  String get orderDetailFinalPrice => 'السعر النهائي';

  @override
  String get orderDetailRejectionReason => 'سبب الرفض';

  @override
  String get orderDetailCancellationReason => 'سبب الإلغاء';

  @override
  String get orderDetailCreatedAt => 'أُنشئ';

  @override
  String get orderDetailAcceptedAt => 'قُبل';

  @override
  String get orderDetailStartedAt => 'بدأ';

  @override
  String get orderDetailCompletedAt => 'اكتمل';

  @override
  String get orderDetailAcceptBtn => 'قبول';

  @override
  String get orderDetailRejectBtn => 'رفض';

  @override
  String get orderDetailChatBtn => 'محادثة';

  @override
  String get orderDetailAcceptSuccess => 'تم قبول الطلب';

  @override
  String get orderDetailRejectSuccess => 'تم رفض الطلب';

  @override
  String get orderDetailTrackLive => 'تتبع مباشر';

  @override
  String get orderRejectDialogTitle => 'رفض الطلب';

  @override
  String get orderRejectDialogHint => 'سبب الرفض';

  @override
  String get orderRejectDialogSubmit => 'إرسال';

  @override
  String get orderRejectReasonRequired => 'يرجى تقديم سبب';

  @override
  String get orderChatErrorGeneric => 'تعذّر فتح المحادثة';

  @override
  String get orderDetailAdvanceToOnTheWay => 'بدء الرحلة';

  @override
  String get orderDetailAdvanceToArrived => 'تم الوصول';

  @override
  String get orderDetailAdvanceToInProgress => 'بدء العمل';

  @override
  String get orderDetailAdvanceToCompleted => 'إنهاء الطلب';

  @override
  String get orderDetailAdvanceSuccess => 'تم تحديث الحالة';

  @override
  String get orderDetailCancelBtn => 'إلغاء الطلب';

  @override
  String get orderDetailCancelSuccess => 'تم إلغاء الطلب';

  @override
  String get orderCancelDialogTitle => 'إلغاء الطلب';

  @override
  String get orderCancelDialogHint => 'سبب الإلغاء';

  @override
  String get orderCancelDialogSubmit => 'تأكيد';

  @override
  String get orderCancelReasonRequired => 'يرجى تقديم سبب';

  @override
  String get orderCompleteDialogTitle => 'إنهاء الطلب';

  @override
  String get orderCompleteDialogHint => 'السعر النهائي (د.ع)';

  @override
  String get orderCompleteDialogSubmit => 'إنهاء';

  @override
  String get orderCompletePriceRequired => 'يرجى إدخال السعر النهائي';

  @override
  String get orderCompletePriceInvalid => 'أدخل مبلغاً صحيحاً';

  @override
  String get supportTitle => 'الدعم';

  @override
  String get supportHeroTitle => 'تحتاج مساعدة؟';

  @override
  String get supportHeroBody =>
      'أنشئ تذكرة دعم وسيرد عليك فريقنا خلال 24 ساعة.';

  @override
  String get supportNewTicket => 'تذكرة جديدة';

  @override
  String get supportRecentTickets => 'التذاكر الأخيرة';

  @override
  String get ticketPriorityHigh => 'عالية';

  @override
  String get ticketPriorityMedium => 'متوسطة';

  @override
  String get ticketPriorityLow => 'منخفضة';

  @override
  String get ticketPriorityUrgent => 'عاجلة';

  @override
  String get ticketStatusOpen => 'مفتوحة';

  @override
  String get ticketStatusInProgress => 'قيد المعالجة';

  @override
  String get ticketStatusResolved => 'تم الحل';

  @override
  String get ticketSummaryAwaitingAdmin => 'بانتظار رد الدعم';

  @override
  String get ticketSummaryReviewing => 'نحن نراجع حالتك';

  @override
  String get ticketSummaryFixed => 'تم الإصلاح في آخر تحديث';

  @override
  String get createTicketTitle => 'تذكرة جديدة';

  @override
  String get createTicketSubject => 'الموضوع';

  @override
  String get createTicketSubjectHint => 'وصف موجز لمشكلتك';

  @override
  String get createTicketRelatedOrder => 'الطلب المرتبط (اختياري)';

  @override
  String get createTicketRelatedOrderHint => 'اختر الطلب…';

  @override
  String get createTicketPriority => 'الأولوية';

  @override
  String get createTicketDescription => 'الوصف';

  @override
  String get createTicketDescriptionHint => 'صف المشكلة بالتفصيل…';

  @override
  String get createTicketAttach => 'إرفاق ملف (اختياري)';

  @override
  String get createTicketSubmit => 'إرسال التذكرة';

  @override
  String get ticketDetailTitle => 'تفاصيل التذكرة';

  @override
  String get ticketHighPriorityLabel => 'أولوية عالية';

  @override
  String ticketOrderRef(String id) {
    return 'الطلب: $id';
  }

  @override
  String get ticketSupportTeam => 'فريق الدعم';

  @override
  String get ticketReplyHint => 'اكتب ردك…';

  @override
  String get blockedUsersTitle => 'المستخدمون المحظورون';

  @override
  String get blockedUnblock => 'إلغاء الحظر';

  @override
  String get blockedReasonInappropriate => 'رسائل غير لائقة';

  @override
  String get blockedReasonSpam => 'رسائل مزعجة';

  @override
  String blockedOnDate(String date) {
    return 'تم الحظر بتاريخ $date';
  }

  @override
  String get blockedEmptyHint =>
      'إلغاء حظر المستخدم سيسمح له بالتواصل معك مجددًا.';

  @override
  String blockedConfirmTitle(String name) {
    return 'إلغاء حظر $name؟';
  }

  @override
  String get blockedConfirmBody => 'سيتمكن من التواصل معك مجددًا.';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get aboutTagline => 'سوقك الموثوق للخدمات';

  @override
  String get aboutTerms => 'شروط الخدمة';

  @override
  String get aboutPrivacy => 'سياسة الخصوصية';

  @override
  String get aboutLicenses => 'التراخيص';

  @override
  String get aboutCredits => 'صُمّم بعناية لحرفيي وعملاء العراق.';

  @override
  String get aboutCopyright => '© 2025 حِرفلي. جميع الحقوق محفوظة.';

  @override
  String get logoutSheetTitle => 'تسجيل الخروج؟';

  @override
  String get logoutSheetBody => 'هل أنت متأكد من تسجيل الخروج من حسابك؟';

  @override
  String get logoutSheetConfirm => 'تسجيل الخروج';

  @override
  String get proDetailAvailableNow => 'متاح الآن';

  @override
  String proDetailStatReviewsCount(int count) {
    return '$count تقييم';
  }

  @override
  String get proDetailStatOrdersDone => 'طلب مكتمل';

  @override
  String get proDetailStatYearsExp => 'سنة خبرة';

  @override
  String get proDetailSpecialization => 'التخصص';

  @override
  String get proDetailGallerySection => 'المعرض';

  @override
  String get proDetailViewAll => 'عرض الكل';

  @override
  String get proDetailReviewsSection => 'التقييمات';

  @override
  String proDetailReviewsSeeAll(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get proDetailLocationSection => 'الموقع';

  @override
  String get proDetailOpenMaps => 'فتح في الخرائط';

  @override
  String proDetailDistanceFromYou(String address, String km) {
    return '$address — $km كم منك';
  }

  @override
  String get proDetailRequestCta => 'طلب الخدمة';

  @override
  String proDetailGalleryMore(int count) {
    return '+$count';
  }

  @override
  String get proDetailSpecTagEngine => 'إصلاح المحركات';

  @override
  String get proDetailSpecTagTransmission => 'ناقل الحركة';

  @override
  String get proDetailSpecTagAmericanCars => 'سيارات أمريكية';

  @override
  String get proDetailSpecTagAc => 'مكيفات';

  @override
  String get proDetailSpecTagDiagnostics => 'تشخيص';

  @override
  String get proDetailNoBio => 'لم يُضف أي وصف شخصي بعد.';

  @override
  String get proDetailNoGallery => 'لا توجد صور في المعرض بعد.';

  @override
  String get proDetailNoReviews => 'لا توجد تقييمات بعد — كن أول من يقيّم.';

  @override
  String get proDetailTagAvailable => 'متاح';

  @override
  String get proDetailTagMobile => 'خدمة متنقلة';

  @override
  String proDetailTagExperience(int years) {
    return '$years+ سنوات';
  }

  @override
  String get requestServiceTitle => 'طلب خدمة';

  @override
  String get requestServiceCategory => 'فئة الخدمة';

  @override
  String get requestServiceTitleLabel => 'عنوان الطلب';

  @override
  String get requestServiceTitleHint => 'مثال: فحص محرك فورد F-150';

  @override
  String get requestServiceDescription => 'الوصف';

  @override
  String get requestServiceDescriptionHint =>
      'صف المشكلة بالتفصيل — ماذا حدث، ومتى، وما الأعراض...';

  @override
  String requestServiceCharCounter(int current, int max) {
    return '$current / $max';
  }

  @override
  String get requestServicePhotos => 'الصور (اختياري)';

  @override
  String get requestServicePhotoThumbnail => 'غلاف';

  @override
  String get requestServicePhotoAdd => 'إضافة صورة';

  @override
  String requestServicePhotoCount(int current, int max) {
    return '$current / $max';
  }

  @override
  String get requestServiceLocation => 'موقعك';

  @override
  String get requestServiceLocationChange => 'تغيير';

  @override
  String get requestServiceWhenLabel => 'متى تحتاج الخدمة؟';

  @override
  String get requestServiceWhenNow => 'الآن';

  @override
  String get requestServiceWhenToday => 'لاحقاً اليوم';

  @override
  String get requestServiceWhenSchedule => 'جدولة';

  @override
  String get requestServiceEstimatedPrice => 'السعر التقديري (د.ع)';

  @override
  String get requestServiceEstimatedPriceHint => 'مثال: 25000';

  @override
  String get requestServiceNotes => 'ملاحظات (اختياري)';

  @override
  String get requestServiceNotesHint => 'أي تفاصيل إضافية للحرفي...';

  @override
  String get requestServiceNotice =>
      'سيراجع الحرفي طلبك وقد يقدم تقديراً للسعر قبل القبول.';

  @override
  String get requestServiceSubmit => 'إرسال الطلب';

  @override
  String get requestServiceSubmitting => 'جاري الإرسال...';

  @override
  String get requestServiceSuccess => 'تم إرسال طلب الخدمة بنجاح!';

  @override
  String get requestServiceErrorGeneric =>
      'فشل إرسال الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get requestServiceDefaultAddressTitle => 'منطقة الكرادة';

  @override
  String get requestServiceDefaultAddressSubtitle => 'بغداد، العراق';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsReadAll => 'قراءة الكل';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات بعد';

  @override
  String get notificationsGroupToday => 'اليوم';

  @override
  String get notificationsGroupYesterday => 'أمس';

  @override
  String get notificationsGroupEarlierWeek => 'سابقًا هذا الأسبوع';

  @override
  String get notifAcceptedTitle => 'تم قبول الطلب';

  @override
  String get notifAcceptedBody =>
      'قَبِل حسن الميكانيكي طلب إصلاح محرك فورد F-150.';

  @override
  String get notifOnTheWayTitle => 'في الطريق';

  @override
  String get notifOnTheWayBody => 'حسن في طريقه إليك — الوصول خلال 12 دقيقة.';

  @override
  String get notifNewMessageTitle => 'رسالة جديدة';

  @override
  String get notifNewMessageBody => 'حسن: أحضر أداة التشخيص، سأصل قريبًا.';

  @override
  String get notifCompletedTitle => 'اكتملت الخدمة';

  @override
  String get notifCompletedBody =>
      'اكتمل إصلاح المكيف مع عمر HVAC. قيّم تجربتك!';

  @override
  String get notifArrivedTitle => 'وصل';

  @override
  String get notifArrivedBody => 'وصل عمر HVAC إلى موقعك.';

  @override
  String get notifRatePromptTitle => 'قيّم تجربتك';

  @override
  String get notifRatePromptBody =>
      'كيف كانت خدمتك مع عمر HVAC؟ اضغط لترك تقييم.';

  @override
  String get notifStoreApprovedTitle => 'تمت الموافقة على المتجر';

  @override
  String get notifStoreApprovedBody =>
      'متجرك «نور للحرف اليدوية» أصبح ظاهرًا للعملاء.';

  @override
  String get notifProApprovedTitle => 'مرحبًا';

  @override
  String get notifProApprovedBody =>
      'تمت الموافقة على حسابك المهني. يمكنك الآن استقبال طلبات الخدمة.';

  @override
  String notifTimeMinutesAgo(int count) {
    return 'قبل $count دقيقة';
  }

  @override
  String notifTimeYesterdayAt(String time) {
    return 'أمس، $time';
  }

  @override
  String notifTimeWeekday(String weekday, String time) {
    return '$weekday، $time';
  }

  @override
  String get trackingTitle => 'تتبع الطلب';

  @override
  String get trackingStepPending => 'قيد الانتظار';

  @override
  String get trackingStepAccepted => 'تم القبول';

  @override
  String get trackingStepOnTheWay => 'في الطريق';

  @override
  String get trackingStepArrived => 'وصل';

  @override
  String get trackingStepWorking => 'يعمل';

  @override
  String get trackingStepDone => 'منتهي';

  @override
  String get trackingMarkerYou => 'أنت';

  @override
  String get trackingEtaLabel => 'الوصول';

  @override
  String get trackingEtaUnit => 'دقيقة';

  @override
  String get trackingDistanceLabel => 'المسافة';

  @override
  String get trackingDistanceUnit => 'كم';

  @override
  String get trackingChat => 'محادثة';

  @override
  String get trackingCall => 'اتصال';

  @override
  String get trackingOrderDetails => 'تفاصيل الطلب';

  @override
  String get trackingService => 'الخدمة';

  @override
  String get trackingCategory => 'الفئة';

  @override
  String get trackingEstimatedPrice => 'السعر التقديري';

  @override
  String get trackingRequested => 'تم الطلب';

  @override
  String trackingRequestedAt(String time) {
    return 'اليوم، $time';
  }

  @override
  String get trackingCancelOrder => 'إلغاء الطلب';

  @override
  String get reviewTitle => 'اكتب تقييمًا';

  @override
  String get reviewCompleted => 'اكتملت الخدمة!';

  @override
  String get reviewHowWas => 'كيف كانت الخدمة؟';

  @override
  String get reviewLabelPoor => 'ضعيف';

  @override
  String get reviewLabelFair => 'مقبول';

  @override
  String get reviewLabelGood => 'جيد';

  @override
  String get reviewLabelGreat => 'رائع!';

  @override
  String get reviewLabelExcellent => 'ممتاز!';

  @override
  String get reviewWhatWentWell => 'ما الذي كان جيدًا؟';

  @override
  String get reviewTagOnTime => 'في الموعد';

  @override
  String get reviewTagProfessional => 'احترافي';

  @override
  String get reviewTagFairPrice => 'سعر مناسب';

  @override
  String get reviewTagGoodQuality => 'جودة عالية';

  @override
  String get reviewTagFriendly => 'لطيف';

  @override
  String get reviewTagCleanWork => 'عمل نظيف';

  @override
  String get reviewCommentLabel => 'اكتب مراجعة (اختياري)';

  @override
  String get reviewCommentHint => 'شارك تجربتك مع الآخرين...';

  @override
  String get reviewSubmit => 'إرسال التقييم';

  @override
  String get reviewSubmitSuccess => 'تم إرسال التقييم بنجاح!';

  @override
  String get proRegTitle => 'انضم كحرفي';

  @override
  String proRegStepCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String get proRegCategory => 'الفئة';

  @override
  String get proRegSubcategory => 'الفئة الفرعية';

  @override
  String get proRegCustomCategory => 'الفئة غير مدرجة؟ اكتبها بنفسك';

  @override
  String get proRegFullName => 'الاسم الكامل';

  @override
  String get proRegFullNameHint => 'اسمك الظاهر';

  @override
  String get proRegPhone => 'رقم الهاتف';

  @override
  String get proRegPhoneHint => '770 123 4567';

  @override
  String get proRegExperience => 'سنوات الخبرة';

  @override
  String get proRegExp0to2 => '0-2';

  @override
  String get proRegExp3to5 => '3-5';

  @override
  String get proRegExp6to10 => '6-10';

  @override
  String get proRegExp10plus => '10+';

  @override
  String get proRegSpecialization => 'التخصص';

  @override
  String get proRegSpecializationHint => 'مثال: محركات فورد وشيفروليه';

  @override
  String get proRegWorkLocation => 'موقع العمل';

  @override
  String get proRegDragToSet => 'اسحب لتحديد الموقع';

  @override
  String get proRegEditAddress => 'تعديل';

  @override
  String get proRegBio => 'نبذة عنك';

  @override
  String get proRegBioHint => 'أخبر العملاء عن مهاراتك وخبرتك وما يميزك...';

  @override
  String get proRegNotice =>
      'سيراجع فريقنا طلبك وسيتم إعلامك عند الموافقة (عادة خلال 24 ساعة).';

  @override
  String get proRegSubmit => 'إرسال الطلب';

  @override
  String get proRegCategoryRequired => 'يرجى اختيار الفئة والفئة الفرعية.';

  @override
  String get proRegSuccess => 'تم إرسال طلبك للمراجعة.';

  @override
  String get proRegFailed => 'فشل إرسال الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get skillShowcaseTitle => 'عرض المهارات';

  @override
  String get skillShowcaseSearchHint => 'ابحث عن مهارات...';

  @override
  String get skillFilterAll => 'الكل';

  @override
  String get skillFilterArt => 'فن وتصميم';

  @override
  String get skillFilterCrafts => 'حرف يدوية';

  @override
  String get skillFilterTech => 'تقنية';

  @override
  String get skillFilterFood => 'طعام';

  @override
  String skillOrdersCount(int count) {
    return '$count طلب';
  }

  @override
  String skillReviewsCount(int count) {
    return '($count تقييم)';
  }

  @override
  String skillOrdersCompleted(int count) {
    return '$count طلب مكتمل';
  }

  @override
  String get skillAboutSection => 'عن هذه المهارة';

  @override
  String get skillWhatsIncluded => 'ما المُتضمَّن';

  @override
  String get skillCreatedBy => 'صُنع بواسطة';

  @override
  String get skillReviewsSection => 'التقييمات';

  @override
  String get skillSeeAll => 'عرض الكل';

  @override
  String get skillRequestCta => 'اطلب هذه المهارة';

  @override
  String get skillCreateTitle => 'اعرض مهارتك';

  @override
  String get skillCreatePhotos => 'الصور';

  @override
  String get skillCreateAddPhotos => 'أضف صورًا';

  @override
  String get skillCreatePhotoLimits => 'من 1 إلى 8';

  @override
  String get skillCreateSkillTitle => 'عنوان المهارة';

  @override
  String get skillCreateSkillTitleHint => 'مثال: خط عربي حديث';

  @override
  String get skillCreateCategory => 'الفئة';

  @override
  String get skillCreateCategoryHint => 'اختر الفئة...';

  @override
  String get skillCreateDescription => 'الوصف';

  @override
  String get skillCreateDescriptionHint =>
      'صف ما تقدمه وخبرتك وما يميز مهارتك...';

  @override
  String get skillCreateIncluded => 'ما المُتضمَّن (اختياري)';

  @override
  String get skillCreateIncludedHint =>
      'اذكر ما يحصل عليه العميل — المواد، التوصيل، التعديلات...';

  @override
  String get skillCreateNotice =>
      'ستتم مراجعة عرض مهارتك قبل نشرها. سيتم إعلامك عند الموافقة.';

  @override
  String get skillCreateSubmit => 'إرسال للمراجعة';

  @override
  String get skillEditTitle => 'تعديل عرض المهارة';

  @override
  String get skillEditSubmit => 'حفظ التغييرات';

  @override
  String get skillEditNotice =>
      'ستتم إعادة مراجعة التغييرات قبل ظهورها للعامة. لا يمكن تعديل الصور بعد الإرسال.';

  @override
  String get skillEditPhotosReadOnly => 'لا يمكن تغيير الصور بعد الإرسال.';

  @override
  String get skillEditPhotosNone => 'لا توجد صور';

  @override
  String get mySkillsTitle => 'عرض مهاراتي';

  @override
  String get mySkillsTotal => 'الإجمالي';

  @override
  String get mySkillsActive => 'نشِط';

  @override
  String get mySkillsPending => 'قيد المراجعة';

  @override
  String get mySkillsRejected => 'مرفوض';

  @override
  String get mySkillsStatusApproved => 'نشِط';

  @override
  String get mySkillsStatusPending => 'قيد المراجعة';

  @override
  String get mySkillsStatusRejected => 'مرفوض';

  @override
  String get mySkillsFilterButton => 'التصفية حسب الفئة';

  @override
  String get mySkillsFilterTitle => 'تصفية المهارات';

  @override
  String get mySkillsFilterCategorySection => 'الفئة';

  @override
  String get mySkillsAddNew => 'أضف مهارة جديدة';

  @override
  String get mySkillsAddNewSub => 'شارك موهبة أخرى مع عملائك';

  @override
  String get mySkillsEmptyTitle => 'لا توجد عروض مهارات بعد';

  @override
  String get mySkillsEmptySubtitle =>
      'شارك مهارة تفخر بها — يمكن للعملاء طلبها مباشرة.';

  @override
  String get mySkillsCreateFirst => 'اعرض أول مهارة لك';

  @override
  String get mySkillsNoMatch => 'لا توجد مهارات تطابق هذه التصفية';

  @override
  String get deleteSkillTitle => 'حذف هذا العرض؟';

  @override
  String deleteSkillBody(String title) {
    return 'سيتم حذف \"$title\" نهائيًا. لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get commonView => 'عرض';

  @override
  String get proDashGreeting => 'صباح الخير';

  @override
  String get proDashAvailable => 'متاح';

  @override
  String get proDashUnavailable => 'غير متاح';

  @override
  String get proDashStatThisMonth => 'هذا الشهر';

  @override
  String get proDashStatIqdEarned => 'د.ع محققة';

  @override
  String get proDashStatRating => 'التقييم';

  @override
  String get proDashActionHistory => 'السجل';

  @override
  String get proDashActionEarnings => 'الأرباح';

  @override
  String get proDashActionProfile => 'الملف';

  @override
  String get proDashActionGallery => 'المعرض';

  @override
  String get proDashIncomingRequests => 'الطلبات الواردة';

  @override
  String get proDashSeeAll => 'عرض الكل';

  @override
  String get proDashRequestNew => 'جديد';

  @override
  String proDashTimeMinAgo(int count) {
    return 'قبل $count د';
  }

  @override
  String get proDashDecline => 'رفض';

  @override
  String get proDashAccept => 'قبول الطلب';

  @override
  String get proActiveTitle => 'الطلب النشط';

  @override
  String get proActiveStatusOnTheWay => 'في الطريق';

  @override
  String get proActiveDistance => 'المسافة';

  @override
  String get proActiveEta => 'الوصول';

  @override
  String get proActiveEstPrice => 'السعر التقديري';

  @override
  String get proActiveCategory => 'الفئة';

  @override
  String get proActiveLiveBroadcast => 'بث الموقع المباشر';

  @override
  String get proActiveBroadcastActive => 'نشط — يتحدث كل 5 ثوانٍ';

  @override
  String get proActiveOpenMaps => 'فتح في خرائط Google';

  @override
  String get proActiveUpdateStatus => 'تحديث الحالة';

  @override
  String get proActiveBtnArrived => 'لقد وصلت';

  @override
  String get proActiveBtnStartWorking => 'بدء العمل';

  @override
  String get proActiveBtnMarkComplete => 'وضع علامة مكتمل';

  @override
  String get proHistoryTitle => 'سجل الطلبات';

  @override
  String proHistoryTabAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String get proHistoryTabCompleted => 'مكتمل';

  @override
  String get proHistoryTabCancelled => 'ملغى';

  @override
  String get proHistoryMonthApril => 'أبريل 2025';

  @override
  String get proHistoryMonthMarch => 'مارس 2025';

  @override
  String get proHistoryCancelledLabel => 'ملغى';

  @override
  String get earningsTitle => 'الأرباح';

  @override
  String get earningsTotalLabel => 'إجمالي الأرباح (أبريل)';

  @override
  String get earningsIqd => 'د.ع';

  @override
  String get earningsStatOrders => 'الطلبات';

  @override
  String get earningsStatCommission => 'العمولة';

  @override
  String get earningsStatRate => 'النسبة';

  @override
  String get earningsPeriodWeek => 'أسبوع';

  @override
  String get earningsPeriodMonth => 'شهر';

  @override
  String get earningsPeriodYear => 'سنة';

  @override
  String get earningsWeeklyBreakdown => 'الإجمالي الأسبوعي';

  @override
  String get earningsRecentTransactions => 'المعاملات الأخيرة';

  @override
  String earningsCommissionLabel(String date, String amount) {
    return '$date · العمولة: $amount د.ع';
  }

  @override
  String get proProfileTitle => 'ملفي';

  @override
  String get proProfileApproved => 'معتمد';

  @override
  String get proProfileDisplayName => 'الاسم الظاهر';

  @override
  String get proProfileSpecialization => 'التخصص';

  @override
  String get proProfileExperience => 'الخبرة';

  @override
  String get proProfileWorkLocation => 'موقع العمل';

  @override
  String get proProfileBio => 'النبذة';

  @override
  String proProfileExpYearsValue(int years) {
    return '$years سنة';
  }

  @override
  String proProfileGallerySection(int count) {
    return 'المعرض ($count)';
  }

  @override
  String get proProfileCategory => 'الفئة';

  @override
  String get proProfileSubcategory => 'الفئة الفرعية';

  @override
  String get proProfileAddPhotos => 'إضافة صور';

  @override
  String get proProfileManage => 'إدارة';

  @override
  String get proProfileMobileService => 'خدمة متنقلة';

  @override
  String get proProfileMobileDesc => 'يمكنني السفر إلى العملاء';

  @override
  String get ordersEmpty => 'لا توجد طلبات هنا بعد';

  @override
  String get ordersErrorTitle => 'تعذر تحميل الطلبات';

  @override
  String get incomingRequestsEmpty => 'لا توجد طلبات واردة حالياً';

  @override
  String get noActiveOrder => 'لا يوجد طلب نشط حالياً';

  @override
  String get cancelOrderTitle => 'إلغاء الطلب';

  @override
  String get cancelOrderHint => 'أخبرنا لماذا تلغي الطلب';

  @override
  String get cancelOrderConfirm => 'إلغاء الطلب';

  @override
  String get cancelOrderKeep => 'الاحتفاظ بالطلب';

  @override
  String get rejectRequestTitle => 'رفض الطلب';

  @override
  String get rejectRequestHint => 'لماذا ترفض هذا الطلب؟';

  @override
  String get rejectRequestConfirm => 'رفض';

  @override
  String get marketplaceTitle => 'المتجر';

  @override
  String get marketplaceSubtitle => 'اكتشف الأعمال اليدوية والفريدة';

  @override
  String get marketplaceSearchHint => 'ابحث في المتاجر والمنتجات…';

  @override
  String get marketplaceMyStore => 'متجري';

  @override
  String get marketplaceFilterAll => 'كل المتاجر';

  @override
  String get marketplaceFilterHandmade => 'يدوية';

  @override
  String get marketplaceFilterProducts => 'منتجات';

  @override
  String get marketplaceFilterTopRated => 'الأعلى تقييماً';

  @override
  String get marketplaceTypeHandmade => 'يدوية';

  @override
  String get marketplaceTypeNonHandmade => 'غير يدوية';

  @override
  String get marketplaceTypeMixed => 'مختلط';

  @override
  String marketplaceProductCount(int count) {
    return '$count منتج';
  }

  @override
  String get marketplacePendingApproval => 'في انتظار الموافقة';

  @override
  String get marketplaceHandmadeCrafts => 'حرف يدوية';

  @override
  String get marketplaceNonHandmadeStore => 'متجر منتجات';

  @override
  String get marketplaceMixedStore => 'متجر متنوع';

  @override
  String get marketplaceStatRating => 'التقييم';

  @override
  String get marketplaceStatProducts => 'المنتجات';

  @override
  String get marketplaceStatSales => 'المبيعات';

  @override
  String get marketplaceStatActive => 'نشط منذ';

  @override
  String marketplaceYearsActiveShort(int years) {
    return '$years سنة';
  }

  @override
  String get marketplaceActionCall => 'اتصال';

  @override
  String get marketplaceActionWhatsApp => 'واتساب';

  @override
  String get marketplaceActionChat => 'محادثة';

  @override
  String get marketplaceProductsSection => 'المنتجات';

  @override
  String get marketplaceProductSearchHint => 'ابحث في هذا المتجر…';

  @override
  String get marketplaceContactForPrice => 'تواصل للسعر';

  @override
  String marketplaceViewsCount(int count) {
    return '$count مشاهدة';
  }

  @override
  String marketplacePostedAgo(int days) {
    return 'قبل $days يوم';
  }

  @override
  String get marketplaceDescriptionHeader => 'الوصف';

  @override
  String get marketplaceSellerHeader => 'البائع';

  @override
  String marketplaceSellerSummary(String rating, int count) {
    return '$rating تقييم · $count منتج';
  }

  @override
  String get marketplaceContactSeller => 'تواصل مع البائع';

  @override
  String get marketplaceCreateStoreTitle => 'أنشئ متجرك';

  @override
  String get marketplaceUploadCoverTitle => 'ارفع صورة الغلاف';

  @override
  String get marketplaceUploadCoverSub => 'المقاس المقترح: 1080 × 400';

  @override
  String get marketplaceStoreLogo => 'شعار المتجر';

  @override
  String get marketplaceStoreLogoSub => 'مربع، حد أدنى 200×200';

  @override
  String get marketplaceFieldStoreName => 'اسم المتجر';

  @override
  String get marketplaceFieldStoreNameHint => 'أدخل اسم متجرك';

  @override
  String get marketplaceFieldDescription => 'الوصف';

  @override
  String get marketplaceFieldDescriptionHint => 'اكتب ما تبيعه…';

  @override
  String get marketplaceFieldStoreType => 'نوع المتجر';

  @override
  String get marketplaceFieldGovernorate => 'المحافظة';

  @override
  String get marketplaceFieldPhone => 'رقم الهاتف';

  @override
  String get marketplaceFieldWhatsApp => 'رقم واتساب';

  @override
  String get marketplacePhoneHintIq => '+964 XXX XXX XXXX';

  @override
  String get marketplaceReviewNotice =>
      'سيتم مراجعة متجرك من قبل فريقنا قبل النشر. عادةً تستغرق 24-48 ساعة.';

  @override
  String get marketplaceEditStoreTitle => 'تعديل المتجر';

  @override
  String get marketplaceUpdateStoreSubmit => 'تحديث المتجر';

  @override
  String get marketplaceCreateStoreSubmit => 'إرسال للمراجعة';

  @override
  String get marketplaceAddProductTitle => 'إضافة منتج';

  @override
  String get marketplaceProductPhotosLabel => 'صور المنتج';

  @override
  String get marketplaceProductPhotosHint =>
      'الصورة الأولى هي الصورة المصغرة. حد أقصى 6 صور، 10 ميغابايت لكل صورة.';

  @override
  String get marketplaceFieldProductName => 'اسم المنتج';

  @override
  String get marketplaceFieldProductNameHint => 'مثال: حقيبة كروشيه';

  @override
  String get marketplaceFieldPrice => 'السعر';

  @override
  String get marketplacePriceHintOptional => 'اترك فارغاً لعرض \"تواصل للسعر\"';

  @override
  String get marketplaceFieldCategory => 'الفئة';

  @override
  String get marketplaceProductReviewNotice =>
      'تتم مراجعة المنتجات قبل ظهورها في متجرك. احرص على وضوح الصور ودقة الأوصاف.';

  @override
  String get marketplaceAddProductSubmit => 'إضافة منتج';

  @override
  String get marketplaceValidationNameRequired => 'اسم المنتج مطلوب';

  @override
  String get marketplaceValidationDescRequired => 'الوصف مطلوب';

  @override
  String get marketplaceValidationPhotosRequired => 'أضف صورة واحدة على الأقل';

  @override
  String get marketplaceSelectGovernorate => 'اختر المحافظة';

  @override
  String get marketplaceSelectCategory => 'اختر الفئة';

  @override
  String get marketplaceEmptyStores => 'لا توجد متاجر بعد';

  @override
  String get marketplaceEmptyProducts => 'لا توجد منتجات بعد';

  @override
  String get searchTypeProducts => 'المنتجات';

  @override
  String get searchPromptTitle => 'ابحث عن أي شيء';

  @override
  String get searchPromptSubtitle => 'ابحث عن محترفين، متاجر، منتجات، ومهارات';

  @override
  String get searchNoResults => 'لا توجد نتائج';

  @override
  String get searchNoResultsSubtitle => 'جرّب كلمات مفتاحية أو فلاتر مختلفة';

  @override
  String get connectivityOffline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get connectivityBack => 'عاد الاتصال';

  @override
  String get sessionExpired => 'انتهت الجلسة. الرجاء تسجيل الدخول مرة أخرى.';

  @override
  String get connectionLost => 'فُقد الاتصال. جاري إعادة الاتصال…';

  @override
  String get connectionReconnected => 'تم استعادة الاتصال';

  @override
  String get connectionFailed => 'تعذّر الاتصال. يرجى التحقق من شبكتك.';

  @override
  String get imageLoadError => 'فشل تحميل الصورة';

  @override
  String get myStoresTitle => 'متاجري';

  @override
  String get myStoresTotal => 'الإجمالي';

  @override
  String get myStoresActive => 'نشط';

  @override
  String get myStoresPending => 'قيد المراجعة';

  @override
  String get myStoresRejected => 'مرفوض';

  @override
  String myStoresFilterAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String get myStoresFilterActive => 'نشط';

  @override
  String get myStoresFilterPending => 'قيد المراجعة';

  @override
  String get myStoresFilterRejected => 'مرفوض';

  @override
  String get myStoresStatusActive => 'نشط';

  @override
  String get myStoresStatusUnderReview => 'قيد المراجعة';

  @override
  String get myStoresStatusRejected => 'مرفوض';

  @override
  String get myStoresAwaitingReview => 'في انتظار مراجعة الإدارة';

  @override
  String get myStoresSubmittedAgo => 'عادةً تتم الموافقة خلال 24 ساعة';

  @override
  String get myStoresRejectionReason => 'سبب الرفض';

  @override
  String get myStoresEditSubmission => 'تعديل الطلب';

  @override
  String get myStoresFixResubmit => 'إصلاح وإعادة الإرسال';

  @override
  String get myStoresShowStore => 'عرض المتجر';

  @override
  String get myStoresAddProduct => 'إضافة منتج';

  @override
  String get myStoresManage => 'إدارة';

  @override
  String get myStoresCreateNew => 'إنشاء متجر جديد';

  @override
  String get myStoresCreateNewSub => 'ابدأ البيع على سوق حِرفلي';

  @override
  String get myStoresQuickTip => 'نصيحة سريعة';

  @override
  String get myStoresTip1 =>
      'المتاجر ذات صور الغلاف والشعارات عالية الجودة تتم الموافقة عليها أسرع بـ 3 مرات.';

  @override
  String get myStoresTip2 => 'أضف 5 منتجات على الأقل لزيادة ظهور متجرك.';

  @override
  String get myStoresTip3 => 'استجب لرسائل العملاء بسرعة لتعزيز تقييمك.';

  @override
  String get myStoresEmptyTitle => 'لا توجد متاجر بعد';

  @override
  String get myStoresEmptySubtitle => 'ابدأ رحلتك كبائع';

  @override
  String get myStoresCreateFirst => 'أنشئ متجرك الأول';
}
