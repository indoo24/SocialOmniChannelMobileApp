// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get newActivityBannerTitle => 'نشاط جديد';

  @override
  String get tabChannels => 'القنوات';

  @override
  String get tabProfile => 'الملف الشخصي';

  @override
  String get tabSecurity => 'الأمان';

  @override
  String get tabAssignment => 'التوجيه';

  @override
  String get signOutDialogTitle => 'تسجيل الخروج؟';

  @override
  String get signOutDialogMessage => 'لن تتلقى محادثات جديدة على هذا الجهاز.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get availabilitySectionTitle => 'الحالة';

  @override
  String get availabilityHint =>
      'يتم توزيع المحادثات تلقائيًا فقط على من هو متصل.';

  @override
  String get availabilityOnline => 'متصل';

  @override
  String get availabilityAway => 'غائب';

  @override
  String get availabilityOnBreak => 'في استراحة';

  @override
  String get availabilityOffline => 'غير متصل';

  @override
  String get organizationLabel => 'المؤسسة';

  @override
  String visibilityLabel(String scope) {
    return 'مستوى الرؤية: $scope';
  }

  @override
  String get preferencesSectionTitle => 'التفضيلات';

  @override
  String get securitySectionTitle => 'الأمان';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get currentPasswordLabel => 'كلمة المرور الحالية';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get newPasswordHint => '10 أحرف على الأقل';

  @override
  String get passwordChangedMessage => 'تم تغيير كلمة المرور';

  @override
  String get updatePasswordButton => 'تحديث كلمة المرور';

  @override
  String get sessionInfoTitle => 'كيف تعمل جلستك';

  @override
  String get sessionInfoBody =>
      'يسجّل هذا التطبيق الدخول باستخدام كوكي جلسة httpOnly، وهو نفس بيانات الاعتماد التي يستخدمها تطبيق الويب. تبقى رموز الوصول الخاصة بـ Meta وWhatsApp مشفّرة على الخادم ولا تُرسل أبدًا إلى هذا الجهاز.';

  @override
  String get noChannelsTitle => 'لا توجد قنوات متصلة';

  @override
  String get noChannelsMessage => 'لا توجد قنوات مسجلة لهذا العميل بعد.';

  @override
  String get channelStatusConnected => 'متصل';

  @override
  String get channelStatusDegraded => 'أداء متدهور';

  @override
  String get channelStatusError => 'خطأ';

  @override
  String get channelStatusDisconnected => 'غير متصل';

  @override
  String get channelStatusPending => 'بانتظار الإعداد';

  @override
  String channelConversationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'بدون محادثات',
    );
    return '$_temp0';
  }

  @override
  String get muteChannelAction => 'كتم';

  @override
  String get unmuteChannelAction => 'إلغاء الكتم';

  @override
  String get testChannelAction => 'اختبار';

  @override
  String get channelMutedLabel => 'مكتوم';

  @override
  String channelMutedByLabel(String name) {
    return 'كتمه $name';
  }

  @override
  String get hideChannelAction => 'إخفاء';

  @override
  String get showChannelAction => 'إظهار';

  @override
  String hiddenChannelsSectionTitle(int count) {
    return 'مخفية ($count)';
  }

  @override
  String get disconnectChannelAction => 'قطع الاتصال';

  @override
  String get reconnectChannelAction => 'إعادة الاتصال';

  @override
  String get checkStatusChannelAction => 'التحقق من الحالة';

  @override
  String get connectAnotherNumberAction => 'ربط رقم آخر';

  @override
  String get connectAnotherAccountAction => 'ربط حساب آخر';

  @override
  String get moreActionsTooltip => 'المزيد من الإجراءات';

  @override
  String channelIdentifierLabel(String value) {
    return 'المعرّف: $value';
  }

  @override
  String channelConnectedLabel(String when) {
    return 'تم الربط $when';
  }

  @override
  String channelLastActivityLabel(String when) {
    return 'آخر نشاط $when';
  }

  @override
  String get channelNoActivityLabel => 'لا يوجد نشاط بعد';

  @override
  String disconnectChannelDialogTitle(String channel) {
    return 'قطع الاتصال بـ $channel؟';
  }

  @override
  String get disconnectChannelDialogBody =>
      'سيؤدي هذا إلى إزالة بيانات الاعتماد المخزّنة. يبقى سجل المحادثات، لكن لا يمكن إرسال أو استقبال رسائل جديدة على هذه القناة حتى تتم إعادة ربطها.';

  @override
  String channelDisconnectedSnackbar(String channel) {
    return 'تم قطع الاتصال بـ $channel.';
  }

  @override
  String get deleteChannelAction => 'حذف';

  @override
  String deleteChannelDialogTitle(String channel) {
    return 'حذف $channel؟';
  }

  @override
  String get deleteChannelDialogBody =>
      'سيؤدي هذا إلى إزالة الحساب غير المتصل نهائياً من قنواتك المتصلة.';

  @override
  String channelDeletedSnackbar(String channel) {
    return 'تمت إزالة $channel.';
  }

  @override
  String get openingBrowserMessage => 'جارٍ فتح المتصفح…';

  @override
  String get couldNotOpenBrowserError => 'تعذّر فتح المتصفح لإتمام هذا الربط.';

  @override
  String get manageFromWebOnlyAction => 'إدارة من تطبيق الويب';

  @override
  String get manageFromWebOnlyHint => 'هذا الإجراء متاح فقط من تطبيق الويب.';

  @override
  String get updateTokenAction => 'تحديث الرمز';

  @override
  String get updateTokenSheetTitle => 'تحديث رمز الوصول';

  @override
  String get updateTokenSheetDescription =>
      'استبدل رمز الوصول لهذا الرقم إذا انتهت صلاحيته أو تم إنشاؤه من جديد في لوحة تحكم Meta.';

  @override
  String get otherWaysToConnectSection => 'طرق أخرى للربط';

  @override
  String get addAnotherNumberAction => 'إضافة رقم آخر';

  @override
  String get addAnotherNumberHint => 'عبر معرّف رقم الهاتف ورمز الوصول';

  @override
  String get addAnotherNumberSheetTitle => 'إضافة رقم واتساب';

  @override
  String get useInstagramTokenAction => 'استخدام رمز إنستغرام';

  @override
  String get useInstagramTokenSheetTitle => 'الربط باستخدام رمز إنستغرام';

  @override
  String get useInstagramTokenSheetDescription =>
      'الصق رمز مستخدم إنستغرام الذي تم إنشاؤه من لوحة تحكم Meta. سيتم ربط الحساب الذي يحدده الرمز.';

  @override
  String get manageFacebookPagesAction => 'إدارة صفحات فيسبوك';

  @override
  String get phoneNumberIdFieldLabel => 'معرّف رقم الهاتف';

  @override
  String get accessTokenFieldLabel => 'رمز الوصول';

  @override
  String get wabaIdFieldLabel => 'معرّف حساب واتساب للأعمال';

  @override
  String get wabaIdFieldOptionalHint =>
      'اختياري — يُستنتج من الرمز إذا تُرك فارغًا.';

  @override
  String get instagramTokenFieldLabel => 'رمز وصول إنستغرام';

  @override
  String get fieldRequiredError => 'هذا الحقل مطلوب.';

  @override
  String channelConnectedSnackbar(String channel) {
    return 'تم ربط $channel.';
  }

  @override
  String get channelTokenUpdatedSnackbar => 'تم تحديث رمز الوصول.';

  @override
  String get connectAction => 'ربط';

  @override
  String get updateAction => 'تحديث';

  @override
  String get channelStatusNotConnected => 'غير متصل';

  @override
  String get channelStatusComingSoon => 'قريبًا';

  @override
  String get connectWhatsAppAction => 'ربط WhatsApp';

  @override
  String get connectInstagramAction => 'ربط Instagram';

  @override
  String get connectTikTokAction => 'ربط TikTok';

  @override
  String get enterDetailsManuallyAction => 'إدخال البيانات يدويًا';

  @override
  String get viaManualTokenHint => 'عبر معرّف رقم الهاتف ورمز الوصول';

  @override
  String get legacyViaPageHint => 'الطريقة القديمة — عبر صفحة Facebook مرتبطة';

  @override
  String get tiktokComingSoon => 'نعمل على إتاحة تكامل TikTok قريبًا.';

  @override
  String get adminOnlyConnectChannels => 'لا يمكن ربط القنوات إلا لمدير.';

  @override
  String get channelDescWhatsApp =>
      'استقبال والرد على رسائل واتساب المرسلة إلى رقم نشاطك التجاري.';

  @override
  String get channelDescFacebook =>
      'استقبال والرد على الرسائل المرسلة إلى صفحتك على فيسبوك.';

  @override
  String get channelDescInstagram =>
      'استقبال والرد على الرسائل المباشرة عبر صفحة فيسبوك المرتبطة أو تسجيل دخول إنستغرام.';

  @override
  String get channelDescTiktok =>
      'الرد على الرسائل المباشرة في TikTok من صندوق الوارد المشترك.';

  @override
  String get noConnectionTitle => 'لا يوجد اتصال';

  @override
  String get genericErrorTitle => 'حدث خطأ ما';

  @override
  String get genericErrorFallbackMessage => 'يرجى المحاولة مرة أخرى.';

  @override
  String get loginInvalidCredentialsError =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى التحقق من بياناتك والمحاولة مرة أخرى.';

  @override
  String get retryButton => 'إعادة المحاولة';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonCloseSearch => 'إغلاق البحث';

  @override
  String get timeNow => 'الآن';

  @override
  String get dayToday => 'اليوم';

  @override
  String get dayYesterday => 'أمس';

  @override
  String get navDashboard => 'لوحة التحكم';

  @override
  String get navInbox => 'صندوق الوارد';

  @override
  String get navCustomers => 'العملاء';

  @override
  String get navEmployees => 'الموظفون';

  @override
  String get navTeams => 'الفرق';

  @override
  String get navAnalytics => 'التحليلات';

  @override
  String get navTemplates => 'القوالب';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get noAccessTitle => 'لا تملك صلاحية الوصول';

  @override
  String noAccessMessage(String section) {
    return 'دورك لا يشمل $section. اطلب من أحد المسؤولين إن كنت بحاجة إليه.';
  }

  @override
  String get reconnecting => 'جارٍ إعادة الاتصال…';

  @override
  String get notFoundTitle => 'غير موجود';

  @override
  String get notFoundMessage => 'هذه الشاشة غير موجودة.';

  @override
  String get backToInbox => 'العودة إلى صندوق الوارد';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInSubtitle => 'استخدم حساب الموظف الخاص بك في Scenario.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'you@company.com';

  @override
  String get emailValidationError => 'أدخل عنوان بريدك الإلكتروني.';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordValidationError => 'أدخل كلمة المرور.';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get inboxTitle => 'صندوق الوارد';

  @override
  String get searchConversationsHint => 'ابحث في المحادثات...';

  @override
  String get inboxScrollToTop => 'العودة إلى الأعلى';

  @override
  String get inboxLoadMoreFailed => 'تعذّر تحميل المزيد من المحادثات';

  @override
  String get inboxNewActivity => 'نشاط جديد';

  @override
  String get filtersTooltip => 'التصفية';

  @override
  String get noConversationsTitle => 'لا توجد محادثات بعد';

  @override
  String get noConversationsMessage =>
      'ستظهر رسائل العملاء الجديدة هنا فور وصولها.';

  @override
  String get noFilterMatchesTitle => 'لا توجد نتائج مطابقة لهذه الفلاتر';

  @override
  String get noFilterMatchesMessage => 'حاول توسيع الفلاتر أو مسحها.';

  @override
  String noSearchResultsTitle(String query) {
    return 'لا توجد نتائج لـ «$query»';
  }

  @override
  String get noSearchResultsMessage => 'جرّب اسمًا أو رقمًا أو كلمة أخرى.';

  @override
  String get clearSearchButton => 'مسح البحث';

  @override
  String get clearFiltersButton => 'مسح الفلاتر';

  @override
  String get channelsAndAccountsTitle => 'القنوات والحسابات';

  @override
  String get allChannelsFilter => 'كل القنوات';

  @override
  String get channelFilterTooltip => 'تصفية حسب القناة';

  @override
  String get accountFilterTooltip => 'تصفية حسب الحساب';

  @override
  String accountsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حساب',
      many: '$count حسابًا',
      few: '$count حسابات',
      two: 'حسابان',
      one: 'حساب واحد',
      zero: 'لا حسابات',
    );
    return '$_temp0';
  }

  @override
  String unreadMessagesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة غير مقروءة',
      many: '$count رسالة غير مقروءة',
      few: '$count رسائل غير مقروءة',
      two: 'رسالتان غير مقروءتين',
      one: 'رسالة واحدة غير مقروءة',
      zero: 'لا رسائل غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String assignedToSemantics(String name) {
    return 'مُسنَدة إلى $name';
  }

  @override
  String employeeInboxBanner(String name) {
    return 'المحادثات الخاصة بـ $name';
  }

  @override
  String get employeeInboxClear => 'إزالة فلتر الموظف';

  @override
  String employeeInboxEmptyTitle(String name) {
    return 'لا توجد محادثات مُسنَدة إلى $name';
  }

  @override
  String get employeeInboxEmptyMessage =>
      'ستظهر هنا المحادثات المُسنَدة إلى هذا الموظف والتي يمكنك الاطلاع عليها.';

  @override
  String get noMessagesYetPreview => 'لا توجد رسائل بعد';

  @override
  String get unassignedBadge => 'غير مُسنَدة';

  @override
  String get youBadge => 'أنت';

  @override
  String get filtersTitle => 'الفلاتر';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get allFilter => 'الكل';

  @override
  String get mineFilter => 'لي';

  @override
  String get openFilter => 'مفتوحة';

  @override
  String get assignmentSection => 'الإسناد';

  @override
  String get assignedToMeFilter => 'مُسندة إليّ';

  @override
  String get unassignedFilter => 'غير مُسندة';

  @override
  String get unreadFilter => 'غير مقروءة';

  @override
  String get statusSection => 'الحالة';

  @override
  String get prioritySection => 'الأولوية';

  @override
  String get categorySection => 'الفئة';

  @override
  String get channelSection => 'القناة';

  @override
  String get showResultsButton => 'عرض النتائج';

  @override
  String get statusNew => 'جديدة';

  @override
  String get statusOpen => 'مفتوحة';

  @override
  String get statusWaitingCustomer => 'بانتظار العميل';

  @override
  String get statusWaitingInternal => 'بانتظار داخلي';

  @override
  String get statusResolved => 'تم الحل';

  @override
  String get statusClosed => 'مغلقة';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get priorityHigh => 'مرتفعة';

  @override
  String get priorityNormal => 'عادية';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get providerWhatsapp => 'واتساب';

  @override
  String get providerFacebook => 'ماسنجر';

  @override
  String get providerInstagram => 'إنستغرام';

  @override
  String get providerTiktok => 'تيك توك';

  @override
  String get providerSandbox => 'بيئة تجريبية';

  @override
  String get actionsTitle => 'الإجراءات';

  @override
  String get assignToMe => 'إسناد إليّ';

  @override
  String get assignedToYouMessage => 'تم الإسناد إليك';

  @override
  String get unassignAction => 'إلغاء الإسناد';

  @override
  String get unassignedMessage => 'تم إلغاء الإسناد';

  @override
  String get assignAction => 'إسناد';

  @override
  String get assignSheetTitle => 'إسناد';

  @override
  String get releaseToQueueAction => 'إرجاع إلى قائمة الانتظار';

  @override
  String get releasedToQueueMessage => 'تم الإرجاع إلى قائمة الانتظار';

  @override
  String get assignSearchEmployeeHint => 'بحث عن موظف…';

  @override
  String assignedToEmployeeMessage(String name) {
    return 'تم الإسناد إلى $name';
  }

  @override
  String get assignNoEmployeesFound => 'لا يوجد موظفون';

  @override
  String get assignCurrentAssigneeLabel => 'المسؤول الحالي';

  @override
  String get statusUpdatedMessage => 'تم تحديث الحالة';

  @override
  String get priorityUpdatedMessage => 'تم تحديث الأولوية';

  @override
  String get categoryUpdatedMessage => 'تم تحديث الفئة';

  @override
  String get categoryNoneOption => 'بدون فئة';

  @override
  String get noPermissionToChange => 'ليس لديك صلاحية تعديل هذه المحادثة.';

  @override
  String get conversationHistoryAction => 'عرض السجل';

  @override
  String get conversationHistoryTitle => 'السجل';

  @override
  String get conversationHistoryEmpty => 'لا يوجد نشاط مسجل بعد.';

  @override
  String get conversionsAction => 'التحويلات';

  @override
  String get conversionsEmpty => 'لم يتم إرسال أي شيء إلى Meta بعد.';

  @override
  String get reportConversionAction => 'إرسال الآن';

  @override
  String conversionsTruncatedNote(int shown, int total) {
    return 'عرض أحدث $shown من أصل $total.';
  }

  @override
  String get internalNotesAction => 'الملاحظات الداخلية';

  @override
  String get internalNotesTitle => 'الملاحظات الداخلية';

  @override
  String get internalNotesEmpty => 'لا توجد ملاحظات داخلية بعد.';

  @override
  String get internalNoteInputHint => 'أضف ملاحظة لفريقك…';

  @override
  String get addNoteAction => 'إضافة ملاحظة';

  @override
  String get replyTab => 'رد';

  @override
  String get internalNoteTab => 'ملاحظة داخلية';

  @override
  String get templateTab => 'قالب';

  @override
  String get notVisibleToCustomer => 'غير مرئي للعميل';

  @override
  String get notSentToCustomer => 'لن تُرسل للعميل';

  @override
  String get saveNote => 'حفظ الملاحظة';

  @override
  String get approvedTemplate => 'قالب معتمد';

  @override
  String get chooseTemplate => 'اختر قالباً…';

  @override
  String get sendTemplate => 'إرسال القالب';

  @override
  String get conversationFallbackTitle => 'المحادثة';

  @override
  String get customerDetailsTooltip => 'بيانات العميل';

  @override
  String get actionsTooltip => 'الإجراءات';

  @override
  String get ordersTooltip => 'الطلبات وبيانات العميل';

  @override
  String get intelligenceTooltip => 'ذكاء المحادثة';

  @override
  String get followUpTooltip => 'متابعة';

  @override
  String get markFollowUpTitle => 'متابعة المحادثة';

  @override
  String get editFollowUpTitle => 'تعديل المتابعة';

  @override
  String get followUpSwitchLabel => 'تحديد للمتابعة';

  @override
  String get followUpDateLabel => 'تاريخ المتابعة';

  @override
  String get noFollowUpDate => 'لم يُحدَّد تاريخ';

  @override
  String get clearDate => 'مسح التاريخ';

  @override
  String get removeFollowUp => 'إلغاء المتابعة';

  @override
  String get saveFollowUp => 'حفظ';

  @override
  String get followUpUpdatedMessage => 'تم تحديث المتابعة';

  @override
  String get followUpClearedMessage => 'تمت إزالة المتابعة';

  @override
  String get selectDate => 'اختيار تاريخ';

  @override
  String get loadingConversation => 'جارٍ تحميل المحادثة…';

  @override
  String get noMessagesYetTitle => 'لا توجد رسائل بعد';

  @override
  String get noMessagesYetMessage => 'لا يوجد سجل لهذه المحادثة.';

  @override
  String get writeReplyHint => 'اكتب ردًا…';

  @override
  String get readOnlyLabel => 'للقراءة فقط';

  @override
  String get attachmentTooltip => 'إرفاق';

  @override
  String get attachDocumentAction => 'مستند';

  @override
  String get attachFromGalleryAction => 'صورة من المعرض';

  @override
  String get attachFromCameraAction => 'التقاط صورة';

  @override
  String get removeAttachmentTooltip => 'إزالة المرفق';

  @override
  String get attachmentUploadingLabel => 'جارٍ الرفع…';

  @override
  String uploadingAttachmentsProgress(int current, int total) {
    return 'جارٍ الرفع $current من $total…';
  }

  @override
  String get attachmentLimitReached => 'يمكنك إرفاق حتى 10 ملفات لكل رسالة.';

  @override
  String get attachmentPartialUploadError =>
      'تعذّر رفع بعض الملفات. حاول مرة أخرى.';

  @override
  String get attachmentUploadFailedError => 'تعذّر رفع الملف. حاول مرة أخرى.';

  @override
  String get attachmentTooLargeError => 'هذا الملف أكبر من أن يُرسل.';

  @override
  String get cancelUploadTooltip => 'إلغاء الرفع';

  @override
  String get retryUploadTooltip => 'إعادة محاولة الرفع';

  @override
  String get attachmentUploadFailedLabel => 'فشل الرفع';

  @override
  String get attachmentUploadedLabel => 'تم الرفع';

  @override
  String attachmentUploadPercent(int percent) {
    return '$percent%';
  }

  @override
  String get attachmentPermissionDeniedError =>
      'تم رفض الإذن. فعّله من إعدادات جهازك لإرفاق الصور.';

  @override
  String get recordVoiceTooltip => 'تسجيل رسالة صوتية';

  @override
  String recordingLabel(String duration) {
    return 'جارٍ التسجيل $duration';
  }

  @override
  String get cancelRecordingTooltip => 'إلغاء التسجيل';

  @override
  String get stopRecordingTooltip => 'إيقاف وإرسال';

  @override
  String get microphonePermissionDeniedError =>
      'تم رفض الوصول إلى الميكروفون. فعّله من إعدادات جهازك لتسجيل رسالة صوتية.';

  @override
  String get recordingFailedError => 'تعذّر بدء التسجيل. حاول مرة أخرى.';

  @override
  String get voiceMessageLabel => 'رسالة صوتية';

  @override
  String get voiceNoteLabel => 'تسجيل صوتي';

  @override
  String get playbackSpeedTooltip => 'سرعة التشغيل';

  @override
  String get recordingText => 'تسجيل';

  @override
  String get playVoiceMessageTooltip => 'تشغيل الرسالة الصوتية';

  @override
  String get pauseVoiceMessageTooltip => 'إيقاف الرسالة الصوتية مؤقتًا';

  @override
  String get voiceMessagePlaybackFailedError =>
      'تعذّر تشغيل هذه الرسالة الصوتية.';

  @override
  String get imageLoadFailedLabel => 'تعذّر تحميل الصورة';

  @override
  String get notDeliveredFallback => 'لم يتم التسليم.';

  @override
  String get discardAction => 'تجاهل';

  @override
  String get retryMessageAction => 'إعادة المحاولة';

  @override
  String get deleteMessageAction => 'حذف الرسالة';

  @override
  String get deleteMessageConfirmTitle => 'هل تريد حذف هذه الرسالة؟';

  @override
  String get deleteMessageConfirmBody =>
      'سيؤدي هذا إلى إزالتها من السجل للجميع. لن يتم إلغاء إرسالها على المنصة — ستظل لدى العميل.';

  @override
  String get deleteMessageReasonLabel => 'السبب (اختياري)';

  @override
  String get deleteMessageDeletedSnackbar => 'تم حذف الرسالة';

  @override
  String get replyMessageAction => 'رد';

  @override
  String get copyMessageAction => 'نسخ';

  @override
  String get messageCopiedSnackbar => 'تم النسخ';

  @override
  String replyingToLabel(String name) {
    return 'الرد على $name';
  }

  @override
  String get cancelReplyTooltip => 'إلغاء الرد';

  @override
  String get quotedMessageDeletedLabel => 'تم حذف هذه الرسالة';

  @override
  String get quotedMessageUnavailableLabel => 'الرسالة الأصلية غير متاحة';

  @override
  String get conversationSourceFromAd => 'جاء من إعلان على Meta';

  @override
  String get conversationSourceFromPost => 'جاء من منشور على Meta';

  @override
  String get conversationSourceUnknown => 'لم يُحدَّد المصدر';

  @override
  String conversationSourceOnPlatform(String platform) {
    return 'على $platform';
  }

  @override
  String get conversationSourceTitle => 'المصدر';

  @override
  String get conversationSourceMostRecent => 'الأحدث';

  @override
  String conversationSourceSeenOn(String date) {
    return 'ظهر في $date';
  }

  @override
  String get conversationSourceShortcut => 'مصدر المحادثة';

  @override
  String get conversationSourceJumpTo => 'الانتقال إلى مصدر المحادثة';

  @override
  String get conversationSourceOpenAd => 'فتح الإعلان الأصلي على Meta';

  @override
  String get conversationSourceOpenPost => 'فتح المنشور الأصلي على Meta';

  @override
  String get conversationSourceAdImage => 'صورة الإعلان';

  @override
  String get markAsReadAction => 'تعليم كمقروء';

  @override
  String get markAsReadFailed => 'تعذّر تعليم المحادثة كمقروءة. حاول مرة أخرى.';

  @override
  String get markAsHandledAction => 'تم الرد';

  @override
  String get markedAsHandled => 'تم تعليم الرسالة كمعالجة';

  @override
  String get markAsHandledStale =>
      'وصلت رسالة جديدة من العميل. تم تحديث المحادثة.';

  @override
  String get markAsHandledFailed =>
      'تعذّر تعليم المحادثة كمعالجة. حاول مرة أخرى.';

  @override
  String get swipeMarkAsReplied => 'تم الرد';

  @override
  String get mobileDevicesTitle => 'الأجهزة المحمولة';

  @override
  String mobileDevicesUsage(int used, int limit) {
    return '$used من $limit مُصرّح';
  }

  @override
  String get mobileDevicesNotEnforced => 'الحد غير مُطبَّق هنا بعد';

  @override
  String get mobileDevicesEmptyTitle => 'لا توجد أجهزة محمولة';

  @override
  String get mobileDevicesEmptyBody =>
      'يظهر الجهاز هنا عند أول تسجيل دخول من تطبيق Scenario.';

  @override
  String get mobileDevicesLoading => 'جارٍ تحميل الأجهزة المحمولة';

  @override
  String get mobileDevicesLoadFailed => 'تعذّر تحميل الأجهزة المحمولة.';

  @override
  String get mobileDevicesOwnHint =>
      'تسجيل خروج الجهاز يُنهي جلسة التطبيق فورًا، ولا يؤثّر على جلسات المتصفح.';

  @override
  String get mobileDeviceUnnamed => 'جهاز بدون اسم';

  @override
  String get mobileDeviceAuthorized => 'مُصرّح';

  @override
  String get mobileDeviceNotAuthorized => 'غير مُصرّح';

  @override
  String get mobileDeviceRevokedBadge => 'مُلغى';

  @override
  String get mobileDeviceThisDevice => 'هذا الجهاز';

  @override
  String mobileDeviceLastActive(String when) {
    return 'آخر نشاط $when';
  }

  @override
  String get mobileDeviceNeverActive => 'لا نشاط';

  @override
  String get mobileDeviceRevokeAction => 'تسجيل الخروج';

  @override
  String mobileDeviceRevokeTooltip(String name) {
    return 'تسجيل خروج $name';
  }

  @override
  String get mobileDeviceRevokeConfirmTitle => 'تسجيل خروج هذا الجهاز؟';

  @override
  String mobileDeviceRevokeConfirmBody(String name) {
    return 'سيتم تسجيل خروج $name من تطبيق Scenario وإيقاف إشعاراته. جلسات المتصفح غير متأثرة.';
  }

  @override
  String get mobileDeviceRevokeCurrentConfirmBody =>
      'هذا هو الجهاز الذي تستخدمه الآن. سيتم تسجيل خروجك من التطبيق فورًا.';

  @override
  String get mobileDeviceRevoked => 'تم تسجيل خروج الجهاز';

  @override
  String mobileDeviceSessionsEnded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إنهاء $count جلسة على الهاتف.',
      few: 'تم إنهاء $count جلسات على الهاتف.',
      two: 'تم إنهاء جلستين على الهاتف.',
      one: 'تم إنهاء جلسة واحدة على الهاتف.',
      zero: 'لم تكن هناك جلسة نشطة على الهاتف.',
    );
    return '$_temp0';
  }

  @override
  String get mobileDeviceRevokeFailed => 'تعذّر تسجيل خروج الجهاز.';

  @override
  String get photoMessageLabel => 'صورة';

  @override
  String get photosMessageLabel => 'صور';

  @override
  String get videoMessageLabel => 'فيديو';

  @override
  String get documentMessageLabel => 'مستند';

  @override
  String get attachmentMessageLabel => 'مرفق';

  @override
  String get attachmentsMessageLabel => 'مرفقات';

  @override
  String sentFromPlatformLabel(String provider) {
    return 'أُرسلت من $provider';
  }

  @override
  String get customerTitle => 'العميل';

  @override
  String get conversationSectionTitle => 'المحادثة';

  @override
  String get categoryFieldLabel => 'الفئة';

  @override
  String get assignedToFieldLabel => 'مُسندة إلى';

  @override
  String get teamFieldLabel => 'الفريق';

  @override
  String get channelFieldLabel => 'القناة';

  @override
  String get messagesFieldLabel => 'الرسائل';

  @override
  String get startedFieldLabel => 'بدأت';

  @override
  String get lastMessageFieldLabel => 'آخر رسالة';

  @override
  String get claimedByFieldLabel => 'استلمها';

  @override
  String get firstResponseFieldLabel => 'الرد الأول';

  @override
  String get resolvedFieldLabel => 'تم الحل في';

  @override
  String get lastAgentMessageFieldLabel => 'آخر رسالة من الموظف';

  @override
  String get customerSectionTitle => 'العميل';

  @override
  String get lifecycleFieldLabel => 'مرحلة دورة الحياة';

  @override
  String get intelligenceSectionTitle => 'الذكاء الاصطناعي';

  @override
  String get stageFieldLabel => 'المرحلة';

  @override
  String get leadScoreFieldLabel => 'نقاط العميل المحتمل';

  @override
  String get purchaseFieldLabel => 'الشراء';

  @override
  String get reviewFieldLabel => 'المراجعة';

  @override
  String get needsHumanReviewValue => 'بحاجة إلى مراجعة بشرية';

  @override
  String dashboardGreeting(String name) {
    return 'مرحبًا $name';
  }

  @override
  String get conversationsSectionTitle => 'المحادثات';

  @override
  String get openMetric => 'مفتوحة';

  @override
  String get waitingMetric => 'بانتظار';

  @override
  String get resolvedTodayMetric => 'تم حلها اليوم';

  @override
  String get customerIntelligenceSectionTitle => 'ذكاء العملاء';

  @override
  String get qualifiedLeadsMetric => 'عملاء محتملون مؤهّلون';

  @override
  String get hotLeadsMetric => 'عملاء محتملون واعدون';

  @override
  String get purchaseClaimsMetric => 'ادعاءات شراء';

  @override
  String get purchaseClaimsHint => 'قالوا إنهم طلبوا. غير مؤكَّد.';

  @override
  String get confirmedMetric => 'مؤكَّد';

  @override
  String get confirmedHint => 'تم التحقق منه من قِبل موظف.';

  @override
  String reviewNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة بحاجة لمراجعة',
      many: '$count محادثة بحاجة لمراجعة',
      few: '$count محادثات بحاجة لمراجعة',
      two: 'محادثتان بحاجة لمراجعة',
      one: 'محادثة واحدة بحاجة لمراجعة',
      zero: 'لا توجد محادثات بحاجة لمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get reviewNeededDescription =>
      'ادّعى أحد العملاء إتمام عملية شراء. لا تستطيع Scenario التحقق من المدفوعات — راجع سجلاتك وقم بالتأكيد.';

  @override
  String get checkInboxButton => 'تفقّد صندوق الوارد';

  @override
  String get myLast14DaysTitle => 'آخر 14 يومًا';

  @override
  String get teamWorkloadTitle => 'حجم عمل الفريق';

  @override
  String onlineAgentsSuffix(int count) {
    return '$count متصل';
  }

  @override
  String get nothingAssignedMessage => 'لا توجد مهام مُسندة حاليًا.';

  @override
  String get recentActivityTitle => 'النشاط الأخير';

  @override
  String get openInboxButton => 'فتح صندوق الوارد';

  @override
  String get noRecentActivityMessage => 'لا يوجد نشاط أخير بعد.';

  @override
  String get stageNewLead => 'عميل محتمل جديد';

  @override
  String get stageQualifiedLead => 'عميل محتمل مؤهل';

  @override
  String get stageHotLead => 'عميل محتمل واعد';

  @override
  String get stagePurchaseIntent => 'نية الشراء';

  @override
  String get stagePurchased => 'تم الشراء';

  @override
  String get stageLost => 'مفقود';

  @override
  String get stageDisqualified => 'غير مؤهل';

  @override
  String get profileDetailsSectionTitle => 'البيانات الشخصية';

  @override
  String get jobTitleFieldLabel => 'المسمى الوظيفي';

  @override
  String get saveProfileButton => 'حفظ الملف الشخصي';

  @override
  String get profileUpdatedSnackbar => 'تم تحديث الملف الشخصي';

  @override
  String get profileFirstNameRequiredError => 'الاسم الأول مطلوب.';

  @override
  String get autoAssignmentTitle => 'التوزيع التلقائي للمحادثات';

  @override
  String get autoAssignmentDescription =>
      'توجيه المحادثات الواردة تلقائيًا إلى الوكلاء المتاحين بناءً على عبء العمل وجدول العمل. يؤثر على المحادثات الجديدة فقط.';

  @override
  String get autoAssignmentStatusActive => 'نشط';

  @override
  String get autoAssignmentStatusInactive => 'معطّل';

  @override
  String get autoAssignmentToggleLabel => 'تفعيل التوزيع التلقائي';

  @override
  String get workloadWindowTitle => 'فترة حساب حمل التوزيع';

  @override
  String get workloadWindowHint =>
      'يتم توزيع المحادثات على الموظف الذي استقبل أقل عدد من المحادثات خلال الفترة المحددة، سواء كانت المحادثات جديدة أو محوّلة إليه، وبغض النظر عن حالة القراءة أو الرد.';

  @override
  String get workloadWindowNote =>
      'هذا ليس عدد المحادثات التي يحتفظ بها الموظف حاليًا. المحادثات التي استقبلها قبل الفترة لم تعد محسوبة عليه.';

  @override
  String get workloadWindowLastHour => 'آخر ساعة';

  @override
  String get workloadWindowLast24Hours => 'آخر 24 ساعة';

  @override
  String get workloadWindowLast7Days => 'آخر 7 أيام';

  @override
  String get workloadWindowLast30Days => 'آخر 30 يومًا';

  @override
  String get workloadWindowSaved => 'تم حفظ فترة حساب الحمل';

  @override
  String get workloadPreviewTitle => 'المستقبل خلال الفترة';

  @override
  String get workloadPreviewHint =>
      'أرقام مباشرة، محسوبة بنفس طريقة التوزيع. المحادثة التالية تذهب للأول في هذه القائمة.';

  @override
  String get workloadPreviewEmpty =>
      'لم يستقبل أي موظف محادثة خلال هذه الفترة بعد.';

  @override
  String workloadPreviewReceived(int n) {
    return 'استقبل $n';
  }

  @override
  String get workloadPreviewNotReceiving => 'لا يستقبل محادثات';

  @override
  String workloadPreviewHeld(int n) {
    return 'يحتفظ بـ $n';
  }

  @override
  String get workloadPreviewLoadFailed => 'تعذّر تحميل الأرقام المباشرة.';

  @override
  String get channelResponsibilityTitle => 'مسؤولية القناة';

  @override
  String get channelResponsibilityDescription =>
      'اختر من يتم عرض المحادثات الجديدة عليه من كل قناة. تكون لقاعدة خاصة بحساب واحد الأولوية على قاعدة لكل الحسابات، ولقواعد الموظف الخاصة الأولوية على قواعد فريقه.';

  @override
  String get channelResponsibilityAccessNote =>
      'هذا يحدد من يستقبل المحادثات الجديدة، وليس من يمكنه رؤيتها. يحتفظ الجميع بصلاحية الوصول التي يمنحها دورهم.';

  @override
  String get channelResponsibilityEditNote =>
      'تُحدَّد قواعد الفريق في نموذج كل فريق ضمن صفحة الفرق. وتُحدَّد القنوات التي يتعامل معها الموظف في نموذجه ضمن صفحة الموظفين.';

  @override
  String get channelResponsibilityEmpty => 'لا توجد قواعد مسؤولية بعد.';

  @override
  String channelResponsibilityAllAccounts(String provider) {
    return 'كل حسابات $provider';
  }

  @override
  String channelResponsibilityAccountRule(String provider, String account) {
    return 'حساب $provider · $account';
  }

  @override
  String channelResponsibilityTeamPrefix(String name) {
    return 'فريق $name';
  }

  @override
  String get channelResponsibilityRetired => 'متقاعد';

  @override
  String get channelResponsibilityEditInTeams => 'تعديل في الفرق';

  @override
  String get channelResponsibilityFallbackTitle => 'عندما لا يتوفر أي مسؤول';

  @override
  String get channelResponsibilityFallbackDescription =>
      'تنتقل المحادثة إلى بقية أعضاء المؤسسة، حتى لا يبقى أي عميل بلا مسؤول.';

  @override
  String get channelResponsibilityOfferToEveryone => 'عرضها على بقية الفريق';

  @override
  String get channelResponsibilityLeaveUnassigned => 'تركها بدون تعيين';

  @override
  String get channelResponsibilityFallbackSaved => 'تم تحديث سلوك الاحتياط';

  @override
  String get defaultChatCapacityTitle => 'سعة المحادثات الافتراضية';

  @override
  String get defaultChatCapacityDescription =>
      'الحد الأقصى للمحادثات المفتوحة المسندة للوكيل في وقت واحد.';

  @override
  String get maxOpenChatsFieldLabel => 'الحد الأقصى للمحادثات المفتوحة';

  @override
  String get maxOpenChatsInvalidError => 'أدخل رقمًا صحيحًا أكبر من 0.';

  @override
  String get saveCapacityAction => 'حفظ السعة';

  @override
  String get timezoneTitle => 'المنطقة الزمنية';

  @override
  String get timezoneDescription =>
      'المنطقة الزمنية للمؤسسة. تغييرها يعيد تفسير الجداول الحالية دون إعادة كتابتها.';

  @override
  String get timezoneFieldLabel => 'اختر المنطقة الزمنية';

  @override
  String get saveTimezoneAction => 'حفظ المنطقة الزمنية';

  @override
  String get assignmentPolicyUpdatedSnackbar => 'تم تحديث إعدادات التوجيه';

  @override
  String get routingPolicyLoadFailed => 'تعذر تحميل إعدادات التوجيه.';

  @override
  String get routingPermissionDenied =>
      'ليس لديك صلاحية لإدارة إعدادات التوجيه.';

  @override
  String openUnreadSummary(int open, int unread) {
    return '$open مفتوحة · $unread غير مقروءة';
  }

  @override
  String openSummary(int open) {
    return '$open مفتوحة';
  }

  @override
  String get analyticsInfoBanner =>
      'محسوبة مباشرة من قاعدة بيانات المحادثات. الاتجاهات التاريخية تتطلب تجميعًا للمقاييس.';

  @override
  String get volumeByChannelTitle => 'الحجم حسب القناة';

  @override
  String get noConversationsRecorded => 'لا توجد محادثات مسجَّلة بعد.';

  @override
  String get leadPipelineTitle => 'مسار العملاء المحتملين';

  @override
  String get qualifiedMetric => 'مؤهَّل';

  @override
  String get avgScoreMetric => 'متوسط النقاط';

  @override
  String get awaitingReviewMetric => 'بانتظار المراجعة';

  @override
  String get purchaseEvidenceTitle => 'أدلة الشراء';

  @override
  String get unverifiedClaimsLabel => 'ادعاءات عملاء غير مؤكَّدة';

  @override
  String get unverifiedClaimsNote =>
      'عملاء قالوا إنهم طلبوا أو دفعوا. لا تملك Scenario بيانات دفع ولا يمكنها التحقق من ذلك.';

  @override
  String get employeeConfirmedLabel => 'مؤكَّد من موظف';

  @override
  String employeeConfirmedNoteWithCount(int count) {
    return 'تحقّق أحد أعضاء الفريق من سجلاته الخاصة. $count اليوم.';
  }

  @override
  String get employeeConfirmedNote =>
      'تحقّق أحد أعضاء الفريق من سجلاته الخاصة وأكّد ذلك.';

  @override
  String get scopedToVisibleConversations =>
      'مقتصر على المحادثات التي يمكنك رؤيتها.';

  @override
  String get employeePerformanceTitle => 'أداء الموظفين';

  @override
  String get nobodyHandledMessage =>
      'لم يتعامل أحد مع أي محادثة خلال هذه الفترة.';

  @override
  String totalOpenSuffix(int total, int open) {
    return '$total إجمالي · $open مفتوحة';
  }

  @override
  String get emailFieldLabel => 'البريد الإلكتروني';

  @override
  String get phoneFieldLabel => 'الهاتف';

  @override
  String get locationFieldLabel => 'الموقع';

  @override
  String get firstSeenFieldLabel => 'أول ظهور';

  @override
  String get lastSeenFieldLabel => 'آخر ظهور';

  @override
  String get confirmedPurchasesFieldLabel => 'المشتريات المؤكدة';

  @override
  String get confirmedPurchasesSubtitle =>
      'تم التحقق منها بواسطة موظف، وليس عبر نظام دفع.';

  @override
  String get customerNotesFieldLabel => 'ملاحظات';

  @override
  String get recordedDetailsSectionTitle => 'التفاصيل المسجلة';

  @override
  String get conversationsCapsSectionTitle => 'المحادثات';

  @override
  String get noVisibleConversations => 'لا توجد محادثات يمكنك رؤيتها.';

  @override
  String get channelsCapsSectionTitle => 'القنوات';

  @override
  String get knownFactsCapsSectionTitle => 'الحقائق المعروفة';

  @override
  String get knownFactsSectionSubtitle =>
      'مستخرجة من المحادثات. مستوى الثقة موضح لكل حقيقة.';

  @override
  String get noKnownFactsMessage => 'لا يوجد شيء معروف بعد.';

  @override
  String get ordersCapsSectionTitle => 'الطلبات';

  @override
  String get noOrdersForCustomerMessage =>
      'لا توجد طلبات مسجلة لهذا العميل بعد.';

  @override
  String get searchCustomersHint =>
      'البحث بالاسم أو البريد الإلكتروني أو الهاتف أو المعرّف';

  @override
  String get noCustomersTitle => 'لا يوجد عملاء';

  @override
  String get noCustomersMessage => 'يظهر العملاء بمجرد إرسالهم أول رسالة إليك.';

  @override
  String chatCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'بدون محادثات',
    );
    return '$_temp0';
  }

  @override
  String get searchEmployeesHint => 'البحث بالاسم أو البريد الإلكتروني';

  @override
  String get onlineNowFilter => 'متصل الآن';

  @override
  String get employeeFilterAllRoles => 'كل الأدوار';

  @override
  String get employeeFilterAllTeams => 'كل الفرق';

  @override
  String get employeeFilterAllStatus => 'الكل';

  @override
  String get employeeFilterActive => 'نشط';

  @override
  String get employeeFilterInactive => 'غير نشط';

  @override
  String get employeeFilterReset => 'إعادة تعيين عوامل التصفية';

  @override
  String totalCountSuffix(int total) {
    return '$total إجمالي';
  }

  @override
  String get nobodyOnlineTitle => 'لا يوجد أحد متصل';

  @override
  String get turnOffFilterMessage => 'أوقف الفلتر لرؤية الجميع.';

  @override
  String get noEmployeesFoundTitle => 'لم يتم العثور على موظفين';

  @override
  String get tryDifferentSearchMessage => 'جرّب كلمة بحث مختلفة.';

  @override
  String get inactiveBadge => 'غير نشط';

  @override
  String get noTeamsTitle => 'لا توجد فرق بعد';

  @override
  String get noTeamsMessage =>
      'تجمع الفرق الموظفين معًا بحيث يمكن توجيه المحادثات ومتابعتها بشكل جماعي.';

  @override
  String memberCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: 'بدون أعضاء',
    );
    return '$_temp0';
  }

  @override
  String ledByLabel(String names) {
    return 'بقيادة $names';
  }

  @override
  String get suggestedFromChatTitle => 'مقترح من هذه المحادثة';

  @override
  String get suggestedFromChatDescription =>
      'تم استخراجه تلقائيًا من المحادثة. لن يُحفظ شيء هنا في ملف العميل حتى تقبله.';

  @override
  String get customerDetailsTitle => 'بيانات العميل';

  @override
  String get nothingRecordedMessage =>
      'لا يوجد شيء مسجَّل بعد. أي معلومة يشاركها العميل — عنوان، رقم هاتف — يمكن حفظها هنا.';

  @override
  String get ordersTitle => 'الطلبات';

  @override
  String get orderButton => 'طلب';

  @override
  String get noOrdersRecordedMessage =>
      'لا توجد طلبات مسجَّلة من هذه المحادثة.';

  @override
  String get contactSectionTitle => 'جهة الاتصال';

  @override
  String get contactEditButton => 'تعديل';

  @override
  String get customerDataTitle => 'بيانات العميل';

  @override
  String get customerDataDetailButton => 'تفصيل';

  @override
  String get customerDataEmpty => 'لم يتم تسجيل أي تفاصيل للعميل بعد.';

  @override
  String customerDataMoreCount(int count) {
    return '+$count أخرى';
  }

  @override
  String get employeeSourceBadge => 'موظف';

  @override
  String get autoSourceBadge => 'تلقائي';

  @override
  String get saveToCustomerTooltip => 'حفظ في ملف العميل';

  @override
  String get dismissSuggestionTooltip => 'تجاهل — لن يُقترح مجددًا';

  @override
  String confidenceLabel(int percent) {
    return 'ثقة $percent%';
  }

  @override
  String get tapToCorrectHint => 'اضغط للتصحيح';

  @override
  String confidenceWithCorrectHintLabel(int percent) {
    return 'ثقة $percent٪ · اضغط للتصحيح';
  }

  @override
  String get savedToCustomerMessage => 'تم الحفظ في ملف العميل';

  @override
  String get suggestionDismissedMessage => 'تم تجاهل الاقتراح';

  @override
  String get recordDetailDialogTitle => 'تسجيل بيانات عميل';

  @override
  String get recordDetailDescription =>
      'شيء شاركه العميل — عنوان، رقم هاتف، تفضيل معين.';

  @override
  String get detailFieldLabel => 'التفصيل';

  @override
  String get detailFieldHint => 'العنوان';

  @override
  String get valueFieldLabel => 'القيمة';

  @override
  String get valueFieldHint => '١٢ شارع النيل، الجيزة';

  @override
  String get removeLineTooltip => 'حذف البند';

  @override
  String get atLeastOneProductError => 'أدخل اسم منتج واحد على الأقل.';

  @override
  String get validPriceError => 'أدخل سعرًا صالحًا.';

  @override
  String get detailRequiredError => 'أدخل اسم البند وقيمته.';

  @override
  String get confirmAction => 'تأكيد';

  @override
  String get orderConfirmedMessage => 'تم تأكيد الطلب';

  @override
  String get cancelOrderTooltip => 'إلغاء هذا الطلب';

  @override
  String get orderCancelledMessage => 'تم إلغاء الطلب';

  @override
  String get cancelOrderConfirmTitle => 'هل تريد إلغاء هذا الطلب؟';

  @override
  String get cancelOrderConfirmBody =>
      'لن يُحتسب كعملية بيع. لا يمكن التراجع عن هذا من هنا.';

  @override
  String get keepOrderAction => 'الاحتفاظ بالطلب';

  @override
  String get notCountedAsSaleMessage =>
      'لا يُحتسب كعملية بيع حتى يقوم أحد بتأكيده.';

  @override
  String confirmedByMessage(String name) {
    return 'تم التأكيد بواسطة $name';
  }

  @override
  String get confirmedByUnknownEmployee => 'أحد الموظفين';

  @override
  String orderedAtLabel(String date) {
    return 'تم الطلب في $date';
  }

  @override
  String recordedByMessage(String name) {
    return 'تم التسجيل بواسطة $name';
  }

  @override
  String get recordOrderDialogTitle => 'تسجيل طلب';

  @override
  String get orderComposerDescription =>
      'ما طلبه العميل. لا تملك Scenario بيانات دفع، لذا هذا سجل للمحادثة وليس إيصالًا.';

  @override
  String get productFieldLabel => 'المنتج';

  @override
  String get qtyFieldLabel => 'الكمية';

  @override
  String get priceFieldLabel => 'السعر';

  @override
  String get addLineButton => 'إضافة سطر';

  @override
  String get totalLabel => 'الإجمالي';

  @override
  String get recordOrderButton => 'تسجيل الطلب';

  @override
  String get orderRecordedMessage =>
      'تم تسجيل الطلب. قم بتأكيده بعد مراجعة سجلاتك الخاصة.';

  @override
  String get customFieldsSectionTitle => 'الحقول المخصّصة';

  @override
  String get customFieldsEditTitle => 'تعديل الحقول المخصّصة';

  @override
  String get customFieldsEditTooltip => 'تعديل الحقول المخصّصة';

  @override
  String get customFieldsSaved => 'تم حفظ الحقول المخصّصة';

  @override
  String get customFieldYes => 'نعم';

  @override
  String get customFieldNo => 'لا';

  @override
  String get customFieldNotSet => 'غير محدد';

  @override
  String get customFieldRequired => 'هذا الحقل إلزامي.';

  @override
  String get customFieldPickDate => 'اختر تاريخًا';

  @override
  String get customFieldPickDateTime => 'اختر التاريخ والوقت';

  @override
  String get customFieldClear => 'مسح';

  @override
  String get customerFieldFilterButton => 'تصفية حسب الحقل';

  @override
  String get customerFieldFilterTitle => 'تصفية حسب الحقل';

  @override
  String get customerFieldFilterNoFields =>
      'لا توجد حقول مخصصة معدّة لهذه المؤسسة.';

  @override
  String get customerFieldFilterFieldLabel => 'الحقل';

  @override
  String get customerFieldFilterValueLabel => 'القيمة';

  @override
  String get customerFieldFilterFromLabel => 'من';

  @override
  String get customerFieldFilterToLabel => 'إلى';

  @override
  String get customerFieldFilterReset => 'إعادة تعيين';

  @override
  String get customerFieldFilterSelectFieldError => 'اختر حقلاً أولاً.';

  @override
  String get customerFieldFilterEnterValueError => 'أدخل قيمة للتصفية بها.';

  @override
  String get customerFieldFilterSelectValueError => 'اختر قيمة للتصفية بها.';

  @override
  String get customerFieldFilterInvalidRange =>
      'يجب أن يكون \"من\" قبل \"إلى\".';

  @override
  String get customerFieldFilterNoResults =>
      'لا يوجد عملاء مطابقون لهذا الحقل.';

  @override
  String get orderDeliverySectionTitle => 'بيانات التوصيل (اختيارية)';

  @override
  String get orderRecipientNameLabel => 'اسم المستلم';

  @override
  String get orderRecipientPhoneLabel => 'هاتف المستلم';

  @override
  String get orderAddressLabel => 'العنوان';

  @override
  String get orderGovernorateLabel => 'المحافظة';

  @override
  String get orderCityLabel => 'المدينة / المنطقة';

  @override
  String get orderDeliveryNotesLabel => 'ملاحظات التوصيل';

  @override
  String get orderSubtotalLabel => 'المجموع الفرعي';

  @override
  String get orderDiscountLabel => 'الخصم';

  @override
  String get orderShippingLabel => 'الشحن';

  @override
  String get orderFulfilmentLabel => 'التنفيذ';

  @override
  String orderFulfilmentValue(String status) {
    return 'التنفيذ: $status';
  }

  @override
  String get orderFulfilmentUpdatedMessage => 'تم تحديث حالة التنفيذ';

  @override
  String orderDeliveryDue(String date) {
    return 'التسليم المتوقع $date';
  }

  @override
  String orderFollowUpValue(String name) {
    return 'المتابعة: $name';
  }

  @override
  String orderCancellationReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get fulfilmentNew => 'جديد';

  @override
  String get fulfilmentProcessing => 'قيد التجهيز';

  @override
  String get fulfilmentPacking => 'قيد التغليف';

  @override
  String get fulfilmentShipped => 'تم الشحن';

  @override
  String get fulfilmentDelivered => 'تم التسليم';

  @override
  String get fulfilmentOnHold => 'معلّق';

  @override
  String get fulfilmentCancelled => 'ملغى';

  @override
  String get paymentMethodCashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get paymentMethodBankTransfer => 'تحويل بنكي';

  @override
  String get paymentMethodCard => 'بطاقة';

  @override
  String get paymentMethodWallet => 'محفظة إلكترونية';

  @override
  String get paymentMethodOther => 'أخرى';

  @override
  String get paymentStatusUnpaid => 'غير مدفوع';

  @override
  String get paymentStatusPartiallyPaid => 'مدفوع جزئيًا (حسب الإفادة)';

  @override
  String get paymentStatusPaid => 'مدفوع (حسب الإفادة)';

  @override
  String get paymentStatusRefunded => 'مُسترد (حسب الإفادة)';

  @override
  String get avgResponseLabel => 'متوسط زمن الرد';

  @override
  String repliesCountedHint(int count, String median) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رد',
      many: '$count ردًا',
      few: '$count ردود',
      two: 'ردّان',
      one: 'رد واحد',
      zero: 'بدون ردود',
    );
    return '$_temp0 · الوسيط $median';
  }

  @override
  String get noRepliesYetHint => 'لا توجد ردود بعد';

  @override
  String get noBaselineRecorded => 'لا يوجد خط أساس مسجَّل';

  @override
  String get customersLabel => 'العملاء';

  @override
  String messagesSentHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة',
      many: '$count رسالة',
      few: '$count رسائل',
      two: 'رسالتان',
      one: 'رسالة واحدة',
      zero: 'بدون رسائل',
    );
    return '$_temp0 مُرسَلة';
  }

  @override
  String get confirmedOrdersLabel => 'طلبات مؤكَّدة';

  @override
  String confirmedOrderValueHint(String amount, String currency) {
    return '$amount $currency';
  }

  @override
  String recordedNoneConfirmedHint(int count) {
    return '$count مسجَّل، لا شيء مؤكَّد';
  }

  @override
  String get byPlatformSectionTitle => 'حسب المنصة';

  @override
  String handledFootnote(int count) {
    return '$count تمت معالجتها';
  }

  @override
  String resolvedFootnote(int count) {
    return '$count تم حلها';
  }

  @override
  String firstReplyFootnote(String duration) {
    return 'أول رد $duration';
  }

  @override
  String get hoursSectionTitle => 'ساعات العمل';

  @override
  String get hoursNotRecorded => 'غير مسجَّلة لهذه الفترة.';

  @override
  String adherenceBadge(int percent) {
    return 'التزام $percent%';
  }

  @override
  String get onlineHoursLabel => 'متصل';

  @override
  String get scheduledHoursLabel => 'مجدولة';

  @override
  String get noShiftsSetMessage => 'لا توجد نوبات محددة';

  @override
  String msgCustomersHint(int messages, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عميل',
      many: '$count عميلًا',
      few: '$count عملاء',
      two: 'عميلان',
      one: 'عميل واحد',
      zero: 'بدون عملاء',
    );
    return '$messages رسالة · $_temp0';
  }

  @override
  String get misconfiguredTitle => 'لم يتم إعداد مضيف الـ API';

  @override
  String get misconfiguredMessage =>
      'قم بالبناء باستخدام --dart-define=SCENARIO_API_HOST=host:port';

  @override
  String get editAction => 'تعديل';

  @override
  String get deactivateAction => 'إلغاء التفعيل';

  @override
  String get editCustomerTitle => 'تعديل بيانات العميل';

  @override
  String get customerUpdatedSnackbar => 'تم تحديث بيانات العميل';

  @override
  String get displayNameFieldLabel => 'الاسم المعروض';

  @override
  String get cityFieldLabel => 'المدينة';

  @override
  String get countryFieldLabel => 'الدولة';

  @override
  String get tagsFieldLabel => 'الوسوم';

  @override
  String get addEmployeeTitle => 'إضافة موظف';

  @override
  String get editEmployeeTitle => 'تعديل بيانات الموظف';

  @override
  String get employeeAddedSnackbar => 'تمت إضافة الموظف';

  @override
  String get employeeUpdatedSnackbar => 'تم تحديث بيانات الموظف';

  @override
  String get employeeFormRequiredFieldsError =>
      'أدخل البريد الإلكتروني والاسم الأول والاسم الأخير.';

  @override
  String get employeeFormPasswordRequiredError =>
      'أدخل كلمة مرور للموظف الجديد.';

  @override
  String get firstNameFieldLabel => 'الاسم الأول';

  @override
  String get lastNameFieldLabel => 'الاسم الأخير';

  @override
  String get roleFieldLabel => 'الدور';

  @override
  String get employeeTitleFieldLabel => 'المسمى الوظيفي';

  @override
  String get avatarUrlFieldLabel => 'رابط الصورة الرمزية';

  @override
  String get newPasswordOptionalFieldLabel =>
      'كلمة مرور جديدة (اتركها فارغة للإبقاء على الحالية)';

  @override
  String get activeFieldLabel => 'نشط';

  @override
  String get teamsFieldLabel => 'الفرق';

  @override
  String get teamsLoadFailedMessage => 'تعذّر تحميل الفرق.';

  @override
  String get roleAdmin => 'مسؤول';

  @override
  String get roleSupervisor => 'مشرف';

  @override
  String get roleTeamLeader => 'قائد فريق';

  @override
  String get roleQa => 'ضبط الجودة';

  @override
  String get roleAgent => 'موظف دعم';

  @override
  String get deactivateEmployeeConfirmTitle => 'إلغاء تفعيل الموظف؟';

  @override
  String deactivateEmployeeConfirmBody(String name) {
    return 'لن يتمكن $name بعد الآن من تسجيل الدخول أو استلام محادثات جديدة. يتم الاحتفاظ بسجله ومحادثاته السابقة.';
  }

  @override
  String employeeDeactivatedSnackbar(String name) {
    return 'تم إلغاء تفعيل $name';
  }

  @override
  String get addTeamTitle => 'إضافة فريق';

  @override
  String get editTeamTitle => 'تعديل الفريق';

  @override
  String get teamAddedSnackbar => 'تمت إضافة الفريق';

  @override
  String get teamUpdatedSnackbar => 'تم تحديث الفريق';

  @override
  String get addTeamNameRequiredError => 'أدخل اسم الفريق.';

  @override
  String get teamNameFieldLabel => 'اسم الفريق';

  @override
  String get descriptionFieldLabel => 'الوصف';

  @override
  String get colorFieldLabel => 'اللون';

  @override
  String get leadersFieldLabel => 'القادة';

  @override
  String get membersFieldLabel => 'الأعضاء';

  @override
  String get employeesLoadFailedMessage => 'تعذّر تحميل الموظفين.';

  @override
  String get teamResponsibilitiesTitle => 'مسؤولية القنوات';

  @override
  String get teamResponsibilitiesDescription =>
      'حدد القنوات أو الحسابات التي يتولى هذا الفريق استقبال محادثاتها الجديدة.';

  @override
  String get teamResponsibilityNone => 'بدون مسؤولية';

  @override
  String get teamResponsibilitiesLoadFailedMessage =>
      'تعذّر تحميل مسؤوليات هذا الفريق، لذا لا يمكن تغييرها الآن. ستُحفظ تغييراتك الأخرى.';

  @override
  String get deactivateTeamConfirmTitle => 'إلغاء تفعيل الفريق؟';

  @override
  String deactivateTeamConfirmBody(String name) {
    return 'لن يكون فريق $name متاحًا بعد الآن لتوجيه المحادثات. يتم الاحتفاظ بالمحادثات الحالية وسجل الإسناد.';
  }

  @override
  String teamDeactivatedSnackbar(String name) {
    return 'تم إلغاء تفعيل $name';
  }

  @override
  String get rerunAnalysisTooltip => 'إعادة تشغيل التحليل';

  @override
  String get loadingIntelligenceLabel => 'جارٍ تحميل التحليل الذكي…';

  @override
  String get notAnalyzedYetTitle => 'لم يتم تحليلها بعد';

  @override
  String get notAnalyzedYetMessage =>
      'لا تحتوي هذه المحادثة على تحليل ذكي بعد. يظهر بمجرد تشغيل المحلل، تلقائيًا أو عند الطلب.';

  @override
  String get runAnalysisButton => 'تشغيل التحليل';

  @override
  String get reviewBannerDefaultReason =>
      'تحتاج هذه المحادثة إلى مراجعة بشرية.';

  @override
  String get intelligenceSummaryLabel => 'الملخص';

  @override
  String get suggestedNextStepLabel => 'الخطوة التالية المقترحة';

  @override
  String get interestedInLabel => 'مهتم بـ';

  @override
  String get buyingSignalsLabel => 'إشارات الشراء';

  @override
  String get objectionsLabel => 'الاعتراضات';

  @override
  String lastAnalyzedLabel(String when) {
    return 'آخر تحليل $when';
  }

  @override
  String get resetToAiButton => 'إعادة الضبط للذكاء الاصطناعي';

  @override
  String get setScoreByHandTooltip => 'تحديد الدرجة يدويًا';

  @override
  String get handedBackToAnalyzerMessage => 'أُعيدت إلى المحلل';

  @override
  String get leadScoreUpdatedMessage => 'تم تحديث درجة العميل المحتمل';

  @override
  String get setLeadScoreDialogTitle => 'تحديد درجة العميل المحتمل';

  @override
  String get leadScoreRangeFieldLabel => 'الدرجة (0–100)';

  @override
  String get leadScoreFieldHelper => 'هذا يتجاوز رقم المحلل.';

  @override
  String setByEmployeeLabel(String name) {
    return 'حُددت بواسطة $name';
  }

  @override
  String get aiGeneratedLabel => 'بواسطة الذكاء الاصطناعي';

  @override
  String analyzerOwnReadLabel(int score) {
    return 'قراءة المحلل الأصلية: $score';
  }

  @override
  String get unconfirmedPurchaseClaimLabel => 'ادعاء شراء غير مؤكد';

  @override
  String get confirmPurchaseDialogTitle => 'تأكيد عملية الشراء هذه؟';

  @override
  String get rejectPurchaseDialogTitle => 'رفض هذا الادعاء؟';

  @override
  String get noteOptionalLabel => 'ملاحظة (اختياري)';

  @override
  String get notYetButton => 'ليس بعد';

  @override
  String get purchaseConfirmedMessage => 'تم تأكيد الشراء';

  @override
  String get purchaseNotConfirmedMessage => 'تم التسجيل كغير مؤكد';

  @override
  String get purchaseHistoryTitle => 'سجل تأكيد المشتريات';

  @override
  String get purchaseHistoryLoadError => 'تعذّر تحميل السجل.';

  @override
  String get purchaseHistoryEmpty => 'لا توجد قرارات مسجلة بعد.';

  @override
  String get notConfirmedBadge => 'غير مؤكد';

  @override
  String get anEmployeeLabel => 'أحد الموظفين';

  @override
  String intelligenceDisclaimer(String version) {
    return 'مستخلصة من نص المحادثة بواسطة $version. تعامل معها كاقتراح — تحقّق قبل التصرّف.';
  }

  @override
  String get intelligenceTheAnalyzer => 'المحلّل';

  @override
  String showSignalsBehindScore(int count) {
    return 'إظهار الـ $count إشارات التي وراء هذه الدرجة';
  }

  @override
  String hideSignalsBehindScore(int count) {
    return 'إخفاء الـ $count إشارات التي وراء هذه الدرجة';
  }

  @override
  String scoreOverriddenDetail(
    int score,
    String name,
    String when,
    int autoScore,
  ) {
    return 'ضُبطت على $score بواسطة $name في $when. يعطيها المحلّل $autoScore.';
  }

  @override
  String get autoScoreAction => 'تلقائي';

  @override
  String get metaScoreAction => 'Meta';

  @override
  String returnToAutoScoreTooltip(int score) {
    return 'العودة إلى درجة المحلّل البالغة $score';
  }

  @override
  String get sendStageToMetaTooltip => 'إرسال تحويل المرحلة إلى Meta';

  @override
  String get purchaseStatusLabel => 'حالة الشراء';

  @override
  String get confidenceFieldLabel => 'درجة الثقة';

  @override
  String get sentimentFieldLabel => 'الانطباع';

  @override
  String get intentFieldLabel => 'النية';

  @override
  String get urgencyFieldLabel => 'درجة الإلحاح';

  @override
  String get noneValue => 'لا يوجد';

  @override
  String get noBuyingSignalsMessage => 'لم يتم رصد إشارات شراء بعد';

  @override
  String get recommendedNextActionTitle => 'الإجراء التالي المقترح';

  @override
  String get templatesTitle => 'قوالب الرسائل';

  @override
  String get templatesSubtitle =>
      'رسائل واتساب المعتمدة مسبقاً التي يمكنك إرسالها خارج نافذة الـ 24 ساعة.';

  @override
  String get wabaAccountLabel => 'حساب واتساب للأعمال';

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قالب على هذا الحساب',
      many: '$count قالباً على هذا الحساب',
      few: '$count قوالب على هذا الحساب',
      two: 'قالبان على هذا الحساب',
      one: 'قالب واحد على هذا الحساب',
      zero: 'لا توجد قوالب على هذا الحساب',
    );
    return '$_temp0';
  }

  @override
  String get refreshAction => 'تحديث';

  @override
  String get createTemplateAction => 'إنشاء قالب';

  @override
  String get templateNameLabel => 'الاسم';

  @override
  String get templateCategoryLabel => 'الفئة';

  @override
  String get templateLanguageLabel => 'اللغة';

  @override
  String get templateStatusLabel => 'الحالة';

  @override
  String get templateMetaIdLabel => 'معرّف Meta';

  @override
  String get noTemplatesFound => 'لم يتم العثور على قوالب';

  @override
  String get noTemplatesMessage =>
      'لم يتم إنشاء قوالب رسائل لحساب واتساب للأعمال هذا بعد.';

  @override
  String get noWabaAccounts => 'لا توجد حسابات واتساب متصلة';

  @override
  String get noWabaAccountsMessage =>
      'قم بربط حساب واتساب للأعمال في الإعدادات لإدارة قوالب الرسائل.';

  @override
  String get createTemplateTitle => 'إنشاء قالب رسالة';

  @override
  String get createTemplateSubtitle =>
      'إرسال قالب رسالة واتساب جديد لمراجعته من Meta.';

  @override
  String get templateNameHelper => 'أحرف صغيرة وأرقام وشرطات سفلية فقط';

  @override
  String get templateBodyLabel => 'نص الرسالة';

  @override
  String get templateBodyHint => 'أدخل نص القالب. يمكنك تضمين متغيرات.';

  @override
  String get submitForReviewAction => 'إرسال للمراجعة';

  @override
  String get templateSubmittedSnackbar => 'تم إرسال القالب للمراجعة';

  @override
  String get templateInvalidNameError =>
      'يجب أن يتكون اسم القالب من أحرف صغيرة وأرقام وشرطات سفلية فقط.';

  @override
  String get templateEmptyBodyError => 'لا يمكن أن يكون نص القالب فارغاً.';

  @override
  String templateRejectedReason(String reason) {
    return 'سبب الرفض: $reason';
  }

  @override
  String templateUnsupportedNotice(String components) {
    return 'مكونات غير مدعومة: $components';
  }

  @override
  String get sendTemplateAction => 'إرسال';

  @override
  String sendTemplateSheetTitle(String name) {
    return 'إرسال \"$name\"';
  }

  @override
  String sendTemplateSheetSubtitle(String account) {
    return 'من $account. سيتم فتح محادثة جديدة إن لم تكن موجودة بالفعل.';
  }

  @override
  String get sendTemplateRecipientLabel => 'المستلم';

  @override
  String get sendTemplateExistingCustomer => 'عميل حالي';

  @override
  String get sendTemplateNewPhone => 'رقم هاتف جديد';

  @override
  String get sendTemplateCustomerSearchHint =>
      'ابحث بالاسم أو الهاتف أو البريد الإلكتروني...';

  @override
  String get sendTemplateNoCustomersFound =>
      'لا يوجد عملاء مطابقون لهذا البحث.';

  @override
  String get sendTemplateNoPhoneOnFile => 'لا يوجد رقم هاتف مسجل';

  @override
  String get sendTemplatePhoneLabel => 'رقم الهاتف';

  @override
  String get sendTemplatePhoneHelper =>
      'أدخل رمز الدولة. الرقم الذي يبدأ بـ 0 يُرفض بدلاً من تخمينه — ويُنشأ العميل تلقائيًا إذا كان جديدًا.';

  @override
  String get sendTemplatePreviewLabel => 'معاينة';

  @override
  String sendTemplateSentSnackbar(String name) {
    return 'تم إرسال القالب إلى $name';
  }

  @override
  String get loadingTemplates => 'جارٍ تحميل القوالب…';

  @override
  String get noTemplatesAvailable => 'لا توجد قوالب متاحة';

  @override
  String groupedConversationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'لا توجد محادثات',
    );
    return '$_temp0';
  }

  @override
  String get selectConversationTitle => 'اختر المحادثة';

  @override
  String get selectConversationSubtitle => 'محادثات واتساب المتاحة لهذا العميل';

  @override
  String get switchConversationAction => 'تبديل المحادثة';

  @override
  String get openConversationAction => 'فتح';

  @override
  String get currentConversationBadge => 'الحالية';

  @override
  String get whatsappConversationsGroupTitle => 'محادثات واتساب';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا يوجد ما يستدعي انتباهك.';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsAllRead => 'تم تعليم جميع الإشعارات كمقروءة';

  @override
  String get notificationsOpenConversation => 'فتح المحادثة';

  @override
  String notificationsUnreadLabel(String count) {
    return 'الإشعارات، $count غير مقروء';
  }

  @override
  String notificationsOccurrences(String count) {
    return '×$count';
  }

  @override
  String notificationsFallbackAssignment(String name) {
    return 'تم توجيه المحادثة إلى $name باستخدام التوجيه الاحتياطي لعدم توفر موظف مستوفٍ للشروط. يرجى مراجعة التوجيه.';
  }

  @override
  String notificationsEmployeeReassignment(String count, String name) {
    return 'تمت إعادة توزيع $count محادثة بعد إلغاء تفعيل $name.';
  }

  @override
  String notificationsSomeCouldNotBePlaced(String count) {
    return 'وتعذّر إسناد $count منها فأصبحت بلا مسؤول.';
  }

  @override
  String get notificationsNoUsableEmployee =>
      'تعذّر إسناد محادثة — لا يوجد موظف خدمة متاح.';

  @override
  String get reasonOutsideWorkingHours => 'خارج ساعات العمل';

  @override
  String get reasonScheduleException => 'في إجازة';

  @override
  String get reasonNotOnline => 'غير متصل';

  @override
  String get reasonStaleHeartbeat => 'لا يمكن الوصول';

  @override
  String get reasonAtCapacity => 'بلغ الحد الأقصى';

  @override
  String get reasonNoSchedule => 'بلا جدول';

  @override
  String get whatsappWindowClosedTitle => 'انتهت نافذة خدمة عملاء WhatsApp.';

  @override
  String whatsappWindowClosedDetail(String name) {
    return 'مضى أكثر من 24 ساعة على آخر رسالة من $name، لذا سترفض Meta أي رسالة نصية حرة. أرسل قالبًا معتمدًا لمتابعة المحادثة.';
  }

  @override
  String get conversationClosedNotice =>
      'هذه المحادثة مغلقة. أعد فتحها قبل الرد.';

  @override
  String get useTemplateAction => 'إرسال قالب';

  @override
  String get templateSentSnackbar => 'تم إرسال القالب';

  @override
  String get reassignAfterTitle => 'إعادة توزيع المحادثة عند عدم الرد بعد';

  @override
  String get reassignAfterHint =>
      'إذا لم يرد الموظف خلال هذه المدة، سيحاول النظام إعادة توزيع المحادثة على موظف آخر متاح.';

  @override
  String get reassignAfterRestart => 'يبدأ الوقت من جديد عند كل إعادة توزيع.';

  @override
  String get reassignAfterRange => 'بين دقيقة واحدة و1440 دقيقة.';

  @override
  String get reassignAfterUnit => 'دقيقة';

  @override
  String get reassignSaved => 'تم حفظ مدة إعادة التوزيع';

  @override
  String get reassignInvalidRangeError =>
      'يجب أن تكون المدة بين 1 و1440 دقيقة.';

  @override
  String get stickyOwnershipTitle => 'إبقاء المحادثة مع نفس الموظف';

  @override
  String get stickyOwnershipHint =>
      'بمجرد أن يرد الموظف على العميل، تبقى المحادثة معه حتى إذا عاد العميل لاحقًا أو كان الموظف غير متصل أو مشغولًا. عند إيقاف هذا الخيار يمكن إعادة توزيع المحادثة إذا لم يرد الموظف خلال المهلة أعلاه.';

  @override
  String get stickyOwnershipOn => 'مُفعّل';

  @override
  String get stickyOwnershipOff => 'متوقف';

  @override
  String get stickyOwnershipSaved => 'تم حفظ إعداد ملكية المحادثة';

  @override
  String get maxHopsTitle => 'الحد الأقصى لإعادات التوزيع قبل الرد';

  @override
  String get maxHopsHint =>
      'حد وقائي. يُحتسب فقط لإعادات التوزيع التي تتم قبل أن يرد أي موظف على العميل، وعند رد أي موظف يبدأ العد من جديد. وعند بلوغ الحد تتوقف إعادة التوزيع وتبقى المحادثة مع الموظف الحالي.';

  @override
  String get maxHopsRange => 'بين 1 و20.';

  @override
  String get maxHopsSaved => 'Reassignment limit saved';

  @override
  String get maxHopsInvalidRangeError => 'Must be between 1 and 20.';

  @override
  String get saveAction => 'حفظ';

  @override
  String get automaticAllocationTitle => 'التوزيع التلقائي';

  @override
  String get automaticAllocationDescription =>
      'يُستخدم بواسطة محرك التوجيه لتحديد ما إذا كان هذا الشخص يمكنه استقبال محادثة جديدة الآن.';

  @override
  String get chatCapacityFieldTitle => 'سعة المحادثات';

  @override
  String get chatCapacityOrgDefaultPlaceholder => 'الافتراضي للمؤسسة';

  @override
  String get chatCapacityFieldDescription =>
      'عدد المحادثات المفتوحة التي يمكن لهذا الشخص الاحتفاظ بها في وقت واحد. اتركه فارغاً لاتباع الإعداد الافتراضي للمؤسسة، حتى يصل إليه أي تغيير لاحق في هذا الإعداد. الصفر يعني عدم استلام أي شيء.';

  @override
  String get chatCapacityInvalidRangeError => 'يجب أن تكون السعة بين 0 و200.';

  @override
  String get routingChannelScopeTitle => 'نطاق القنوات';

  @override
  String get routingChannelScopeDescription =>
      'حد صارم على القنوات التي يمكن إسناد أو توجيه محادثاتها لهذا الشخص. تضييق هذا النطاق لا يزيل المحادثات التي يملكها بالفعل.';

  @override
  String get routingChannelScopeAll => 'جميع القنوات';

  @override
  String get routingChannelScopeSelected => 'قنوات محددة';

  @override
  String get routingChannelScopeRequiredError => 'اختر قناة واحدة على الأقل.';

  @override
  String get workingHoursTitle => 'ساعات العمل';

  @override
  String workingHoursTimezoneHelper(String timezone) {
    return 'تُفسر ساعات العمل بتوقيت: $timezone';
  }

  @override
  String get dayNotWorking => 'لا يعمل';

  @override
  String get noWorkingHoursWarning =>
      'لم يتم تعيين ساعات عمل — لن يتلقى هذا الموظف محادثات مخصصة تلقائياً. هذا مقصود: غير محدد لا يعني متاحاً دائماً.';

  @override
  String get weekdayMonday => 'الإثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get editWorkingHoursTitle => 'تعديل ساعات العمل';

  @override
  String get addIntervalAction => 'إضافة فترة عمل';

  @override
  String get startTimeLabel => 'البدء';

  @override
  String get endTimeLabel => 'الانتهاء';

  @override
  String get invalidIntervalStartBeforeEnd =>
      'يجب أن يكون وقت البدء قبل وقت الانتهاء';

  @override
  String get overlappingIntervalsError => 'لا يمكن أن تتداخل فترات العمل';

  @override
  String get invalidTimeFormatError => 'يجب أن يكون الوقت بصيغة HH:MM';

  @override
  String get clearDayHoursAction => 'مسح ساعات اليوم';

  @override
  String get dateFilterToday => 'اليوم';

  @override
  String get dateFilterYesterday => 'أمس';

  @override
  String get dateFilterLast3Days => 'آخر 3 أيام';

  @override
  String get dateFilterLast7Days => 'آخر 7 أيام';

  @override
  String get dateFilterLast30Days => 'آخر 30 يوماً';

  @override
  String get dateFilterThisMonth => 'هذا الشهر';

  @override
  String get dateFilterLastMonth => 'الشهر الماضي';

  @override
  String get dateFilterCustomRange => 'نطاق مخصص';

  @override
  String get dateFilterFrom => 'من';

  @override
  String get dateFilterTo => 'إلى';

  @override
  String get dateFilterApply => 'تطبيق';

  @override
  String get dateFilterInvalidRange => 'نطاق تاريخ غير صالح';

  @override
  String get dateFilterRangeExceedsLimit =>
      'لا يمكن أن يتجاوز النطاق 366 يوماً';

  @override
  String get dateFilterPlaceholder => 'شهر/يوم/سنة';

  @override
  String get dateFilterTitle => 'نطاق التاريخ';

  @override
  String get connectWhatsAppSubtitle =>
      'ستكمل تسجيل الدخول على صفحة Meta الخاصة. لا حاجة لنسخ أو لصق أي شيء.';

  @override
  String get whatsappOptionExistingTitle =>
      'أستخدم هذا الرقم بالفعل في WhatsApp Business';

  @override
  String get whatsappOptionExistingDesc =>
      'استمر في استخدام تطبيق WhatsApp Business على هاتفك كما تفعل الآن تماماً. ستظهر الرسائل هنا أيضاً، وسيتم نقل سجل المحادثات.';

  @override
  String get whatsappOptionExistingButton => 'استخدام رقمي الحالي';

  @override
  String get whatsappOptionNewTitle => 'أريد إعداد رقم جديد';

  @override
  String get whatsappOptionNewDesc =>
      'أضف رقماً غير موجود على WhatsApp بعد، أو رقماً أنت مستعد لنقله. ستؤكده برمز من Meta.';

  @override
  String get whatsappOptionNewButton => 'إعداد رقم جديد';

  @override
  String get allAccountsFilter => 'كل الحسابات';

  @override
  String accountFilterFor(String provider) {
    return 'حساب $provider';
  }

  @override
  String get setAvailabilityTitle => 'تحديد الحالة';

  @override
  String availabilityChanged(String status) {
    return 'أنت الآن $status.';
  }

  @override
  String get availabilityFailed => 'تعذر تحديث الحالة';

  @override
  String get userAccountMenuTooltip => 'حساب المستخدم';

  @override
  String get resolveConversationTooltip => 'حل المحادثة';

  @override
  String get conversationResolvedTooltip => 'المحادثة محلولة';

  @override
  String get statusUpdateFailedMessage =>
      'تعذر تحديث الحالة. يرجى المحاولة مرة أخرى.';

  @override
  String get savedRepliesTitle => 'الردود المحفوظة';

  @override
  String get savedRepliesTooltip => 'إدراج رد محفوظ';

  @override
  String get savedRepliesSearchHint => 'ابحث في الردود المحفوظة';

  @override
  String get savedRepliesLoading => 'جارٍ تحميل الردود المحفوظة…';

  @override
  String get savedRepliesEmpty => 'لا توجد ردود محفوظة بعد.';

  @override
  String get savedRepliesNoMatch => 'لا يوجد رد محفوظ يطابق بحثك.';

  @override
  String get savedReplyScopePersonal => 'شخصي';

  @override
  String get savedReplyScopeTeam => 'الفريق';

  @override
  String get savedReplyScopeOrganization => 'الجميع';

  @override
  String get tiktokSharedPost => 'شارك منشورًا على TikTok';

  @override
  String get tiktokOpenOnTikTok => 'فتح على TikTok';

  @override
  String tiktokQuestionCard(String title) {
    return 'بطاقة سؤال: $title';
  }

  @override
  String get tiktokQuestionCardUntitled => 'بطاقة سؤال';

  @override
  String get tiktokUnsupportedContent =>
      'لا يمكن عرض رسالة TikTok هذه هنا. افتح المحادثة في TikTok لرؤيتها.';

  @override
  String get deliveryErrorChannelUnavailable =>
      'TikTok غير متاح لك بعد. لم تُرسَل الرسالة.';

  @override
  String get deliveryErrorTiktokTokenInvalid =>
      'لم يعد TikTok يقبل تفويض هذا الحساب. اطلب من المسؤول إعادة ربط TikTok.';

  @override
  String get deliveryErrorTiktokPermissionDenied =>
      'رفض TikTok هذا الإجراء لهذا الحساب. اطلب من المسؤول مراجعة ربط TikTok.';

  @override
  String get deliveryErrorTiktokInvalidRequest =>
      'تعذّر على TikTok قبول هذه الرسالة. لم تُرسَل.';

  @override
  String get deliveryErrorTiktokMessagingLimit =>
      'تم الوصول إلى حد الردود الذي يسمح به TikTok لهذه المحادثة. لم تُرسَل الرسالة.';

  @override
  String get deliveryErrorTiktokRateLimited =>
      'كان TikTok مشغولًا وتعذّر إرسال الرسالة بعد عدة محاولات. حاول مرة أخرى.';

  @override
  String get deliveryErrorTiktokNotEligible =>
      'لا يسمح TikTok برسائل الأعمال لهذا الحساب. لم تُرسَل الرسالة.';

  @override
  String get deliveryErrorTiktokUnavailable =>
      'واجه TikTok مشكلة مؤقتة. لم تُرسَل الرسالة؛ حاول مرة أخرى.';

  @override
  String get deliveryErrorTiktokMediaRejected =>
      'تعذّر على TikTok قبول هذا الملف.';

  @override
  String get deliveryErrorTiktokUnknownError =>
      'رفض TikTok هذه الرسالة. لم تُرسَل.';

  @override
  String get deliveryErrorTiktokNotReady =>
      'ربط TikTok هذا غير جاهز لإرسال الرسائل. اطلب من المسؤول مراجعته.';

  @override
  String get deliveryErrorTiktokNoCustomerMessage =>
      'يسمح TikTok للنشاط التجاري بمراسلة العميل فقط بعد أن يبدأ هو بالكتابة. لم تُرسَل الرسالة.';

  @override
  String get tiktokLimitReachedNotice =>
      'تم الوصول إلى حد الردود الذي يسمح به TikTok لهذه المحادثة.';

  @override
  String get tiktokLimitReachedDetail =>
      'يمكنك الإرسال مجددًا بمجرد أن يرد العميل.';

  @override
  String get tiktokNoCustomerMessageNotice =>
      'يسمح TikTok للنشاط التجاري بمراسلة العميل فقط بعد أن يبدأ هو بالكتابة.';

  @override
  String tiktokMessagesRemaining(int count) {
    return 'يسمح TikTok بـ $count رسائل إضافية حتى يرد العميل.';
  }

  @override
  String get tiktokRegionNotice =>
      'تتوفر رسائل الأعمال على TikTok لجميع حسابات الأعمال باستثناء الحسابات المسجلة في الولايات المتحدة والمنطقة الاقتصادية الأوروبية وسويسرا والمملكة المتحدة. لا يمكن ربط الحسابات الشخصية.';

  @override
  String get tiktokReadinessNotChecked =>
      'لم يتم التحقق. أعد ربط هذا الحساب للتأكد من أن TikTok يسمح له برسائل الأعمال.';

  @override
  String get tiktokReadinessUnknown =>
      'تم الربط، لكن TikTok لم يؤكد رسائل الأعمال بعد. أعد الربط لاحقًا للتحقق مجددًا.';

  @override
  String get tiktokReadinessMissingScopes =>
      'لم يمنح TikTok كل الصلاحيات التي تحتاجها رسائل الأعمال. أعد الربط ووافق عليها جميعًا.';

  @override
  String get tiktokReadinessNotEligible =>
      'لا يسمح TikTok برسائل الأعمال لهذا الحساب. قد لا تكون الحسابات المسجلة في الولايات المتحدة أو المنطقة الاقتصادية الأوروبية أو سويسرا أو المملكة المتحدة مؤهلة.';

  @override
  String get tiktokReadinessPermissionDenied =>
      'رفض TikTok رسائل الأعمال لهذا الحساب. تأكد من أنه حساب أعمال.';

  @override
  String get tiktokReadinessTokenInvalid =>
      'لم يعد TikTok يقبل هذا التفويض. أعد ربط TikTok.';

  @override
  String tiktokReadinessReference(String reference) {
    return 'مرجع TikTok: $reference';
  }

  @override
  String historyClaimedByReplying(String name) {
    return 'استلم $name المحادثة بعد الرد عليها';
  }

  @override
  String historyClaimedOwnerRestored(String name) {
    return 'أُعيدت المحادثة إلى $name الذي كان قد استلمها سابقًا';
  }

  @override
  String get updateAvailableTitle => 'يتوفر تحديث جديد';

  @override
  String get updateAvailableBody =>
      'يتوفر إصدار جديد من Scenario. حدّث الآن للحصول على أحدث التحسينات.';

  @override
  String get updateNowAction => 'تحديث الآن';

  @override
  String get updateLaterAction => 'لاحقًا';

  @override
  String get updateReadyTitle => 'التحديث جاهز للتثبيت';

  @override
  String get updateReadyBody =>
      'تم تنزيل الإصدار الجديد من Scenario. أعد تشغيل التطبيق لإكمال التثبيت.';

  @override
  String get updateRestartAction => 'إعادة التشغيل';

  @override
  String historyFallbackAssigned(String name) {
    return 'أُسندت إلى $name (احتياطيًا)';
  }

  @override
  String historyFallbackReasonsLabel(String reasons) {
    return 'السبب: $reasons';
  }

  @override
  String historyRerouted(String previousName, String name) {
    return 'أُعيد توجيهها من $previousName إلى $name';
  }

  @override
  String historyReleasedFrom(String previousName) {
    return 'أُفرجت من $previousName وعادت إلى قائمة الانتظار';
  }

  @override
  String get tabCustomerFields => 'حقول العملاء';

  @override
  String get customerFieldsPermissionDenied =>
      'ليست لديك صلاحية عرض حقول العملاء.';

  @override
  String get customerFieldsTabTitle => 'حقول العملاء';

  @override
  String get customerFieldsTabDescription =>
      'تُخزَّن هذه الحقول في سجل كل عميل ويمكن تعبئتها من الملف الشخصي للعميل. يمكن فقط للمسؤولين المخوَّلين إضافتها أو تعديلها أو إعادة ترتيبها أو تعطيلها.';

  @override
  String get addFieldAction => 'إضافة حقل';

  @override
  String get noCustomerFieldsTitle => 'لا توجد حقول مخصصة بعد';

  @override
  String get noCustomerFieldsMessage =>
      'أضف حقلاً لبدء جمعه في ملفات العملاء الشخصية.';

  @override
  String customerFieldKeyLabel(String key) {
    return 'المفتاح: $key';
  }

  @override
  String get customerFieldDisabledBadge => 'معطَّل';

  @override
  String get moveFieldUpAction => 'تحريك لأعلى';

  @override
  String get moveFieldDownAction => 'تحريك لأسفل';

  @override
  String get enableFieldAction => 'تفعيل';

  @override
  String get disableFieldAction => 'تعطيل';

  @override
  String get customerFieldEnabledSnackbar => 'تم تفعيل الحقل';

  @override
  String get customerFieldDisabledSnackbar => 'تم تعطيل الحقل';

  @override
  String get customerFieldReorderedSnackbar => 'تم تحديث ترتيب الحقول';

  @override
  String get addFieldTitle => 'إضافة حقل';

  @override
  String get editFieldTitle => 'تعديل الحقل';

  @override
  String get fieldLabelFieldLabel => 'التسمية';

  @override
  String get fieldLabelRequiredError => 'أدخل تسمية.';

  @override
  String get fieldKeyFieldLabel => 'المفتاح';

  @override
  String get fieldKeyHelperTextGenerated => 'يُنشأ تلقائيًا من التسمية.';

  @override
  String get fieldKeyHelperTextFixed =>
      'لا يمكن تغيير المفتاح بعد إنشاء الحقل.';

  @override
  String get fieldKeyInvalidError =>
      'استخدم فقط أحرفًا إنجليزية وأرقامًا وشرطات سفلية.';

  @override
  String get fieldTypeFieldLabel => 'النوع';

  @override
  String get fieldRequiredToggleLabel => 'إلزامي';

  @override
  String get fieldRequiredToggleHelper => 'لا يمكن حفظ حقل إلزامي فارغًا.';

  @override
  String get fieldHelpTextFieldLabel => 'نص مساعد';

  @override
  String get fieldHelpTextFieldHint => 'إرشاد اختياري يظهر أسفل الحقل';

  @override
  String get fieldPlaceholderFieldLabel => 'النص التوضيحي';

  @override
  String get fieldPlaceholderFieldHint => 'نص مثال اختياري يظهر داخل الحقل';

  @override
  String get fieldAddedSnackbar => 'تمت إضافة الحقل';

  @override
  String get fieldUpdatedSnackbar => 'تم تحديث الحقل';

  @override
  String get fieldTypeText => 'نص';

  @override
  String get fieldTypeLongText => 'نص طويل';

  @override
  String get fieldTypeNumber => 'رقم صحيح';

  @override
  String get fieldTypeDecimal => 'رقم عشري';

  @override
  String get fieldTypeDate => 'تاريخ';

  @override
  String get fieldTypeDatetime => 'تاريخ ووقت';

  @override
  String get fieldTypeBoolean => 'نعم / لا';

  @override
  String get fieldTypeSelect => 'اختيار واحد';

  @override
  String get fieldTypeMultiSelect => 'اختيار متعدد';

  @override
  String get fieldTypePhone => 'هاتف';

  @override
  String get fieldTypeEmail => 'بريد إلكتروني';

  @override
  String get tabSavedReplies => 'الردود المحفوظة';

  @override
  String get savedRepliesPermissionDenied =>
      'ليست لديك صلاحية عرض الردود المحفوظة.';

  @override
  String get savedRepliesTabDescription =>
      'نص قابل لإعادة الاستخدام تُدرجه في مربع الرد وتعدّله قبل الإرسال. هذه ليست قوالب واتساب ولا تحتاج إلى موافقة ميتا.';

  @override
  String get newSavedReplyAction => 'رد محفوظ جديد';

  @override
  String get noSavedRepliesTitle => 'لا توجد ردود محفوظة بعد.';

  @override
  String get noSavedRepliesMessage =>
      'أضف ردًا محفوظًا لإعادة استخدامه من مربع الرد.';

  @override
  String get savedReplyDisabledBadge => 'معطَّل';

  @override
  String savedReplyShortcutLabel(String shortcut) {
    return 'الاختصار: /$shortcut';
  }

  @override
  String savedReplyCategoryLabel(String category) {
    return 'الفئة: $category';
  }

  @override
  String get addSavedReplyTitle => 'رد محفوظ جديد';

  @override
  String get editSavedReplyTitle => 'تعديل الرد المحفوظ';

  @override
  String get savedReplyTitleFieldLabel => 'العنوان';

  @override
  String get savedReplyTitleRequiredError => 'أدخل عنوانًا.';

  @override
  String get savedReplyShortcutFieldLabel => 'الاختصار';

  @override
  String get savedReplyShortcutFieldHint => '/شكرا';

  @override
  String get savedReplyShortcutHelperText =>
      'اختياري. اكتب / متبوعة بالاختصار في مربع الرد لإدراجه.';

  @override
  String get savedReplyCategoryFieldLabel => 'الفئة';

  @override
  String get savedReplyScopeFieldLabel => 'من يمكنه استخدامه';

  @override
  String get savedReplyBodyFieldLabel => 'النص';

  @override
  String get savedReplyBodyRequiredError => 'أدخل نص الرد.';

  @override
  String savedReplyBodyHelperText(String customerToken, String agentToken) {
    return 'استخدم $customerToken أو $agentToken لملء الأسماء تلقائيًا عند إدراج الرد.';
  }

  @override
  String get savedReplyAddedSnackbar => 'تمت إضافة الرد المحفوظ';

  @override
  String get savedReplyUpdatedSnackbar => 'تم تحديث الرد المحفوظ';

  @override
  String get deleteSavedReplyAction => 'حذف';

  @override
  String get deleteSavedReplyConfirmTitle => 'حذف الرد المحفوظ؟';

  @override
  String deleteSavedReplyConfirmBody(String title) {
    return 'لن يعود \"$title\" متاحًا للإدراج. لا يمكن التراجع عن هذا من هنا.';
  }

  @override
  String get savedReplyDeletedSnackbar => 'تم حذف الرد المحفوظ';

  @override
  String get exportCsvAction => 'تصدير CSV';

  @override
  String get exportRateLimitedMessage =>
      'عمليات تصدير كثيرة خلال الدقيقة الماضية. يرجى الانتظار والمحاولة مرة أخرى.';

  @override
  String get exportFailedMessage =>
      'تعذّر إكمال التصدير. يرجى المحاولة مرة أخرى.';

  @override
  String get csvExportSuccessMessage => 'تم تصدير ملف CSV بنجاح';

  @override
  String get openFileAction => 'فتح';

  @override
  String get downloadAttachmentAction => 'تنزيل';

  @override
  String get downloadingAttachmentMessage => 'جارٍ التنزيل…';

  @override
  String attachmentDownloadSuccess(String path) {
    return 'تم الحفظ في $path';
  }

  @override
  String get attachmentDownloadError =>
      'تعذّر تنزيل المرفق. يرجى المحاولة مرة أخرى.';

  @override
  String get imageSavedToGallery => 'تم حفظ الصورة في المعرض';

  @override
  String get imageSaveFailed =>
      'تعذّر حفظ الصورة في المعرض. يرجى المحاولة مرة أخرى.';

  @override
  String get imageSaveUnsupported => 'هذا الملف ليس صورة يمكن حفظها في المعرض.';

  @override
  String get imageSavePermissionDenied =>
      'اسمح بالوصول إلى التخزين لحفظ الصور في المعرض.';

  @override
  String get imageDownloadFailed =>
      'تعذّر تنزيل الصورة. يرجى المحاولة مرة أخرى.';

  @override
  String get noAppToOpenFileError => 'لم يتم العثور على تطبيق لفتح هذا الملف.';

  @override
  String get shareCsvAction => 'مشاركة CSV';

  @override
  String get tabMoreSettings => 'المزيد';

  @override
  String get exportDataSectionTitle => 'تصدير البيانات';

  @override
  String get exportDataSectionDescription => 'تصدير بيانات تطبيقك كملفات CSV.';

  @override
  String get exportConversationsCsvAction => 'تصدير المحادثات كـ CSV';

  @override
  String get exportCustomersCsvAction => 'تصدير العملاء كـ CSV';

  @override
  String get exportConversationsSubtitle => 'تصدير جميع المحادثات كملف CSV.';

  @override
  String get exportCustomersSubtitle => 'تصدير جميع العملاء كملف CSV.';

  @override
  String get exportActionLabel => 'تصدير';

  @override
  String get saveContactAction => 'إضافة إلى جهات الاتصال';

  @override
  String get saveContactNoPhone => 'لا يوجد رقم هاتف لهذا العميل لحفظه.';

  @override
  String get saveContactSaved => 'تم حفظ جهة الاتصال.';

  @override
  String get saveContactUnavailable => 'تعذّر فتح جهات الاتصال على هذا الجهاز.';

  @override
  String get callAction => 'اتصال';

  @override
  String get callNoPhone => 'لا يوجد رقم هاتف لهذا العميل للاتصال به.';

  @override
  String get callInvalidPhone => 'لا يمكن الاتصال بهذا الرقم.';

  @override
  String get callUnavailable => 'تعذّر فتح تطبيق الهاتف على هذا الجهاز.';

  @override
  String get forwardMessageAction => 'إعادة توجيه';

  @override
  String get forwardSheetTitle => 'إعادة توجيه إلى';

  @override
  String get forwardChooseHint =>
      'اختر المحادثة التي ستُرسل إليها هذه الرسالة.';

  @override
  String get forwardSearchHint => 'ابحث في المحادثات أو العملاء';

  @override
  String get forwardNoResults => 'لم يُعثر على محادثات.';

  @override
  String get forwardMoreHint =>
      'تظهر النتائج الأولى فقط. استخدم البحث لتضييقها.';

  @override
  String forwardToNamed(String name) {
    return 'إعادة توجيه إلى $name';
  }

  @override
  String get forwardConfirmTitle => 'إعادة توجيه هذه الرسالة؟';

  @override
  String forwardConfirmBody(String name, String channel) {
    return 'ستُرسل إلى $name عبر $channel.';
  }

  @override
  String forwardAttachmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرفق',
      many: '$count مرفقًا',
      few: '$count مرفقات',
      two: 'مرفقان',
      one: 'مرفق واحد',
      zero: 'بدون مرفقات',
    );
    return '$_temp0';
  }

  @override
  String get forwardingInProgress => 'جارٍ إعادة التوجيه…';

  @override
  String forwardedToMessage(String name) {
    return 'تمت إعادة التوجيه إلى $name.';
  }

  @override
  String get forwardBlockedSystem => 'لا يمكن إعادة توجيه رسائل النظام.';

  @override
  String get forwardBlockedNotSent => 'لم تُرسل هذه الرسالة بعد.';

  @override
  String get forwardBlockedUnsupported =>
      'لا يمكن إعادة توجيه هذا النوع من الرسائل.';

  @override
  String get forwardBlockedNothing =>
      'لا يوجد في هذه الرسالة ما يمكن إعادة توجيهه.';

  @override
  String get forwardAttachmentUnavailable =>
      'أحد مرفقات هذه الرسالة غير متاح لإعادة التوجيه.';

  @override
  String get forwardFailedMessage =>
      'تعذّرت إعادة توجيه الرسالة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get forwardDestinationRefusedMessage =>
      'لا يمكن لهذه المحادثة استقبال الرسالة الآن.';

  @override
  String get forwardPermissionDeniedMessage =>
      'ليست لديك صلاحية الإرسال إلى هذه المحادثة.';

  @override
  String get forwardDestinationGoneMessage => 'هذه المحادثة لم تعد متاحة.';

  @override
  String get forwardTooManyMessage =>
      'تم إرسال رسائل كثيرة. انتظر قليلًا وحاول مرة أخرى.';

  @override
  String get forwardEligibilityHint =>
      'المحادثات المغلقة ومحادثات WhatsApp التي انتهت نافذة الـ 24 ساعة فيها مخفية. يُتحقق من إمكانية استقبال المحادثة لهذه الرسالة مرة أخرى قبل إرسالها.';

  @override
  String forwardHiddenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة مخفية: لا يمكنها استقبال رسائل الآن.',
      many: '$count محادثة مخفية: لا يمكنها استقبال رسائل الآن.',
      few: '$count محادثات مخفية: لا يمكنها استقبال رسائل الآن.',
      two: 'محادثتان مخفيتان: لا يمكنهما استقبال رسائل الآن.',
      one: 'محادثة واحدة مخفية: لا يمكنها استقبال رسائل الآن.',
      zero: 'لا توجد محادثات مخفية',
    );
    return '$_temp0';
  }

  @override
  String get forwardNoEligible => 'لا توجد محادثات متاح الإرسال إليها حاليًا.';

  @override
  String get forwardDestinationClosedMessage => 'هذه المحادثة مغلقة.';

  @override
  String get forwardWindowClosedMessage =>
      'انتهت نافذة الـ 24 ساعة في WhatsApp لهذا العميل. لا يمكن إرسال رسالة حرة قبل أن يراسلك من جديد.';

  @override
  String get forwardPlatformLimitMessage =>
      'هذه المحادثة لا تقبل المزيد من الرسائل الآن.';

  @override
  String get forwardNoMediaMessage => 'قناة هذه المحادثة لا تستقبل المرفقات.';

  @override
  String get savedRepliesAllCategories => 'الكل';

  @override
  String get savedRepliesUncategorized => 'بدون تصنيف';

  @override
  String get conversationResolvedSnackbar => 'تم حل المحادثة';

  @override
  String get resolveAction => 'تم الحل';

  @override
  String get undoAction => 'تراجع';

  @override
  String get conversationReopenedSnackbar => 'أُعيد فتح المحادثة';

  @override
  String get resolveUndoFailedMessage =>
      'تعذّر التراجع. المحادثة ما زالت محلولة.';

  @override
  String get appProductName => 'Scenario Omni Channel';

  @override
  String get loginTagline => 'أدِر جميع محادثاتك من مكان واحد.';

  @override
  String get showPasswordTooltip => 'إظهار كلمة المرور';

  @override
  String get hidePasswordTooltip => 'إخفاء كلمة المرور';

  @override
  String get appearanceModeLabel => 'فاتح أو داكن';

  @override
  String get colorThemeLabel => 'ألوان التطبيق';

  @override
  String get colorThemeOceanBlue => 'الأزرق المحيطي';

  @override
  String get colorThemeOceanBlueDescription => 'مظهر Scenario الأصلي.';

  @override
  String get colorThemeEmerald => 'الزمردي';

  @override
  String get colorThemeEmeraldDescription => 'لمسات خضراء هادئة.';

  @override
  String get colorThemeRoyalPurple => 'البنفسجي الملكي';

  @override
  String get colorThemeRoyalPurpleDescription => 'لمسات بنفسجية غنية.';

  @override
  String get colorThemeGraphiteOrange => 'الجرافيت والبرتقالي';

  @override
  String get colorThemeGraphiteOrangeDescription =>
      'رمادي محايد مع لمسات برتقالية.';

  @override
  String get pinConversationAction => 'تثبيت المحادثة';

  @override
  String get unpinConversationAction => 'إلغاء تثبيت المحادثة';

  @override
  String get pinnedIndicator => 'مثبّتة';

  @override
  String get conversationPinnedMessage => 'تم تثبيت المحادثة';

  @override
  String get conversationUnpinnedMessage => 'تم إلغاء تثبيت المحادثة';

  @override
  String get pinLimitReachedMessage =>
      'وصلت إلى الحد الأقصى لعدد المحادثات المثبّتة.';

  @override
  String get conversationUnavailableMessage => 'هذه المحادثة لم تعد متاحة.';

  @override
  String get pinPermissionDeniedMessage => 'ليست لديك صلاحية لتثبيت المحادثات.';

  @override
  String get pinRequestFailedMessage => 'تعذّر تحديث التثبيت. حاول مرة أخرى.';

  @override
  String get requestReviewAction => 'طلب مراجعة';

  @override
  String get changeReviewerAction => 'تغيير المراجِع';

  @override
  String get withdrawReviewAction => 'سحب طلب المراجعة';

  @override
  String get completeReviewAction => 'إنهاء المراجعة';

  @override
  String get reviewSectionTitle => 'المراجعة';

  @override
  String reviewWithReviewer(String name) {
    return 'المراجِع: $name';
  }

  @override
  String get reviewReviewerLabel => 'المراجِع';

  @override
  String get reviewRequestedByLabel => 'طلبها';

  @override
  String get reviewRequestedAtLabel => 'وقت الطلب';

  @override
  String get reviewStatusLabel => 'الحالة';

  @override
  String get reviewNoteLabel => 'الملاحظة';

  @override
  String get reviewStatusPending => 'قيد الانتظار';

  @override
  String get reviewExplanation =>
      'يطّلع زميل على هذه المحادثة. تبقى المحادثة مُسندة كما هي، ويمكنك متابعة الرد.';

  @override
  String get reviewChooseReviewerHint => 'اختر زميلًا يمكنه مراجعة المحادثات.';

  @override
  String get reviewNoteHint => 'ما الذي ينبغي أن يطّلع عليه المراجِع؟';

  @override
  String get reviewSubmitButton => 'إرسال الطلب';

  @override
  String get reviewReviewerRequired => 'اختر مراجِعًا.';

  @override
  String get reviewNoColleaguesFound => 'لم يُعثر على زملاء.';

  @override
  String get reviewNoEligibleReviewers =>
      'لا يوجد أحد يمكن طلب مراجعة هذه المحادثة منه حاليًا.';

  @override
  String get reviewCurrentReviewerLabel => 'المراجِع الحالي';

  @override
  String reviewRequestedMessage(String name) {
    return 'تم طلب المراجعة من $name';
  }

  @override
  String reviewerChangedMessage(String name) {
    return 'تم تغيير المراجِع إلى $name';
  }

  @override
  String get reviewWithdrawnMessage => 'تم سحب طلب المراجعة';

  @override
  String get reviewCompletedMessage => 'اكتملت المراجعة';

  @override
  String get withdrawReviewConfirmTitle => 'سحب طلب المراجعة؟';

  @override
  String get withdrawReviewConfirmMessage =>
      'لن يُطلب من المراجِع الاطلاع على هذه المحادثة بعد الآن.';

  @override
  String get reviewReviewerNotEligibleMessage =>
      'لا يمكن طلب مراجعة هذه المحادثة من هذا الشخص.';

  @override
  String get reviewPermissionDeniedMessage => 'ليست لديك صلاحية للقيام بذلك.';

  @override
  String get reviewNotPendingMessage =>
      'لا توجد مراجعة معلّقة على هذه المحادثة.';

  @override
  String get reviewRequestFailedMessage =>
      'تعذّر تحديث المراجعة. حاول مرة أخرى.';

  @override
  String get needsReviewFilter => 'تحتاج مراجعة';

  @override
  String reviewsWaitingForYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة بانتظار مراجعتك',
      many: '$count محادثة بانتظار مراجعتك',
      few: '$count محادثات بانتظار مراجعتك',
      two: 'محادثتان بانتظار مراجعتك',
      one: 'محادثة جديدة بانتظار مراجعتك',
      zero: 'لا توجد محادثات بانتظار مراجعتك',
    );
    return '$_temp0';
  }

  @override
  String get resolvedFilter => 'محلولة';

  @override
  String get noReviewsWaitingTitle => 'لا توجد مراجعات';

  @override
  String get noReviewsWaitingMessage =>
      'ستظهر هنا المحادثات التي يطلب منك زملاؤك مراجعتها.';

  @override
  String get startupOfflineTitle => 'مفيش اتصال بالإنترنت';

  @override
  String get startupOfflineMessage =>
      'اتأكد إن الواي فاي أو بيانات الهاتف شغالة، وبعدها حاول تاني.';

  @override
  String get startupUnreachableTitle => 'مش قادرين نوصل للسيرفر';

  @override
  String get startupUnreachableMessage =>
      'الجهاز متصل بشبكة، بس مش قادرين نوصل للسيرفر. ممكن الشبكة مفيهاش إنترنت، أو السيرفر مش متاح مؤقتًا.';

  @override
  String get startupServerErrorTitle => 'السيرفر مش بيرد دلوقتي';

  @override
  String get startupServerErrorMessage =>
      'المشكلة عندنا، مش في الاتصال عندك. حاول تاني بعد شوية.';

  @override
  String get startupRetryButton => 'إعادة المحاولة';

  @override
  String get startupRetryingButton => 'جاري المحاولة…';

  @override
  String get startupStillOffline =>
      'لسه مفيش اتصال. اتأكد من الواي فاي أو بيانات الهاتف.';

  @override
  String get startupStillUnreachable => 'لسه مش قادرين نوصل للسيرفر.';

  @override
  String get startupStillServerError => 'السيرفر لسه مش بيرد.';

  @override
  String get startupAutoRetryHint =>
      'هنحاول تاني تلقائيًا أول ما الاتصال يرجع.';

  @override
  String get startupSessionKeptHint => 'لسه مسجّل دخولك.';

  @override
  String get savedReplyCategoriesTitle => 'الفئات';

  @override
  String get savedReplyCategoriesHint =>
      'اسحب أو استخدم الأسهم لترتيب الفئات، والردود بتظهر بنفس الترتيب.';

  @override
  String get savedReplyCategoriesEmpty =>
      'لا توجد فئات بعد. أضف فئة من الأسفل.';

  @override
  String get savedReplyCategoriesLoadFailed => 'تعذّر تحميل الفئات.';

  @override
  String get savedReplyCategoryNameHint => 'اسم فئة جديدة';

  @override
  String get savedReplyCategoryNameLabel => 'اسم الفئة';

  @override
  String get savedReplyCategoryAddAction => 'إضافة';

  @override
  String get savedReplyCategoryNameRequired => 'اكتب اسم الفئة.';

  @override
  String get savedReplyCategoryDuplicate => 'توجد فئة بهذا الاسم بالفعل.';

  @override
  String get savedReplyCategoryAdded => 'تمت إضافة الفئة';

  @override
  String get savedReplyCategoryRenamed => 'تمت إعادة تسمية الفئة';

  @override
  String get savedReplyCategoryDeleted =>
      'تم حذف الفئة، وأصبحت ردودها بدون تصنيف.';

  @override
  String get savedReplyCategoryOrderFailed => 'تعذّر حفظ الترتيب الجديد.';

  @override
  String get savedReplyCategoryRequestFailed =>
      'تعذّر حفظ التغيير. حاول مرة أخرى.';

  @override
  String get savedReplyCategoryNoPermission =>
      'ليست لديك صلاحية لإدارة الفئات.';

  @override
  String get savedReplyCategoryRenameTitle => 'إعادة تسمية الفئة';

  @override
  String get savedReplyCategoryRenameAction => 'إعادة تسمية';

  @override
  String get savedReplyCategoryDeleteAction => 'حذف';

  @override
  String savedReplyCategoryDeleteTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String savedReplyCategoryDeleteWithReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الـ $count رد المحفوظين فيها هيتنقلوا لـ «بدون تصنيف».',
      few: 'الـ $count ردود المحفوظة فيها هيتنقلوا لـ «بدون تصنيف».',
      two: 'الردّين المحفوظين فيها هيتنقلوا لـ «بدون تصنيف».',
      one: 'الرد المحفوظ الوحيد فيها هيتنقل لـ «بدون تصنيف».',
    );
    return '$_temp0 الردود نفسها مش هتتحذف.';
  }

  @override
  String get savedReplyCategoryDeleteEmpty =>
      'لا توجد ردود محفوظة في هذه الفئة.';

  @override
  String savedReplyCategoryReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رد',
      few: '$count ردود',
      two: 'ردّان',
      one: 'رد واحد',
      zero: 'لا توجد ردود',
    );
    return '$_temp0';
  }

  @override
  String get savedReplyCategoryMoveUp => 'تحريك لأعلى';

  @override
  String get savedReplyCategoryMoveDown => 'تحريك لأسفل';

  @override
  String get savedReplyCategoryDragHint => 'اسحب لإعادة الترتيب';

  @override
  String get savedReplyNoCategoryOption => 'بدون فئة';

  @override
  String get savedReplySectionEmpty => 'لا توجد ردود محفوظة في هذه الفئة بعد.';

  @override
  String get savedReplyMediaNotSupportedOnChannel =>
      'تمت إضافة النص، لكن هذه القناة لا تقبل الملفات، لذلك لم يُرفق ملف الرد المحفوظ.';

  @override
  String get savedReplyFilePickFailed => 'تعذّر فتح هذا الملف. جرّب ملفًا آخر.';

  @override
  String get savedReplyAttachmentLabel => 'مرفق (اختياري)';

  @override
  String get savedReplyAttachImage => 'صورة';

  @override
  String get savedReplyAttachVideo => 'فيديو';

  @override
  String get savedReplyAttachAudio => 'صوت';

  @override
  String get savedReplyAttachFile => 'ملف';

  @override
  String get savedReplyRecordVoice => 'تسجيل';

  @override
  String get savedReplyAttachmentHint =>
      'ملف واحد لكل رد: صورة أو فيديو أو صوت أو مستند أو رسالة صوتية.';

  @override
  String get savedReplyAttachmentReplaceHint =>
      'اختيار ملف آخر سيستبدل هذا الملف.';

  @override
  String get savedReplyVoiceMessageLabel => 'رسالة صوتية';

  @override
  String get savedReplyFileUploadFailedReason =>
      'تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String savedReplyFileNotSaved(String reason) {
    return 'تم حفظ نص الرد، لكن لم يتم حفظ الملف. $reason اضغط حفظ لإعادة محاولة رفع الملف.';
  }

  @override
  String get savedReplyUploadCancelled =>
      'تم إلغاء الرفع. تم حفظ نص الرد؛ اضغط حفظ لرفع الملف مرة أخرى.';

  @override
  String get tabAiKnowledge => 'الذكاء الاصطناعي وقاعدة المعرفة';

  @override
  String get aiNotAvailableTitle => 'المعرفة بالذكاء الاصطناعي غير متاحة';

  @override
  String get aiNotAvailableMessage =>
      'مؤسستك ليست ضمن التجربة الخاصة بقاعدة المعرفة، أو لم تعد لديك صلاحية الوصول إليها.';

  @override
  String get aiKnowledgeBasesTitle => 'قواعد المعرفة';

  @override
  String get aiKnowledgeBasesHint =>
      'مجموعة مسماة مما يُسمح للذكاء الاصطناعي بالإجابة منها.';

  @override
  String get aiNewKnowledgeBase => 'قاعدة معرفة جديدة';

  @override
  String get aiEditKnowledgeBase => 'تعديل قاعدة المعرفة';

  @override
  String get aiKnowledgeBaseName => 'الاسم';

  @override
  String get aiKnowledgeBaseNamePlaceholder => 'سياسات المتجر';

  @override
  String get aiKnowledgeBaseDescription => 'الوصف';

  @override
  String get aiKnowledgeBaseDescriptionPlaceholder => 'ما تغطيه هذه المجموعة';

  @override
  String get aiKnowledgeBaseNameRequired => 'أدخل اسمًا.';

  @override
  String get aiCreateKnowledgeBase => 'إنشاء';

  @override
  String get aiNoKnowledgeBases =>
      'لا توجد قاعدة معرفة بعد. أنشِئ واحدة للبدء.';

  @override
  String aiKnowledgeBaseReadyCount(int ready, int total) {
    return '$ready من $total جاهز';
  }

  @override
  String get aiActivate => 'تشغيل';

  @override
  String get aiDeactivate => 'إيقاف';

  @override
  String get aiInactive => 'موقوفة';

  @override
  String get aiDeleteKnowledgeBase => 'حذف قاعدة المعرفة';

  @override
  String aiDeleteKnowledgeBaseConfirm(String name) {
    return 'حذف \"$name\" وكل ما فيها؟ لا يمكن التراجع.';
  }

  @override
  String get aiKnowledgeBaseDeleted => 'تم حذف قاعدة المعرفة.';

  @override
  String get aiKnowledgeBaseSaved => 'تم حفظ قاعدة المعرفة.';

  @override
  String get aiSourcesTitle => 'المعرفة';

  @override
  String get aiSourcesHint => 'ما يُسمح ببناء الإجابة عليه. ولا شيء غيره.';

  @override
  String get aiAddQa => 'إضافة سؤال وجواب';

  @override
  String get aiAddText => 'إضافة نص';

  @override
  String get aiEditQa => 'تعديل السؤال والجواب';

  @override
  String get aiEditText => 'تعديل النص';

  @override
  String get aiQuestion => 'السؤال';

  @override
  String get aiQuestionPlaceholder => 'ما هي مدة الاسترجاع؟';

  @override
  String get aiAnswer => 'الإجابة';

  @override
  String get aiAnswerPlaceholder =>
      'يمكن استرجاع المنتج خلال 14 يومًا مع الفاتورة.';

  @override
  String get aiAnswerHint =>
      'تُستخدم كلماتك كما كتبتها. الذكاء الاصطناعي لا يعيد صياغتها أبدًا.';

  @override
  String get aiSourceTitle => 'العنوان';

  @override
  String get aiSourceTitleOptional => 'العنوان (اختياري)';

  @override
  String get aiSourceTitlePlaceholder => 'سياسة التوصيل';

  @override
  String get aiContent => 'المحتوى';

  @override
  String get aiContentPlaceholder => 'التوصيل للقاهرة ياخد يوم ليومين…';

  @override
  String get aiQuestionRequired => 'أدخل السؤال.';

  @override
  String get aiAnswerRequired => 'أدخل الإجابة.';

  @override
  String get aiTitleRequired => 'أدخل عنوانًا.';

  @override
  String get aiContentRequired => 'أدخل المحتوى.';

  @override
  String get aiSourceSaved => 'تم الحفظ. ستُستخدم بعد انتهاء الفهرسة.';

  @override
  String get aiReindex => 'إعادة الفهرسة';

  @override
  String get aiReindexQueued => 'بدأت إعادة الفهرسة.';

  @override
  String get aiDeleteSource => 'حذف المعرفة';

  @override
  String aiDeleteSourceConfirm(String title) {
    return 'حذف \"$title\"؟ ستتوقف عن الاستخدام فورًا.';
  }

  @override
  String get aiSourceDeleted => 'تم حذف المعرفة.';

  @override
  String get aiNoSources => 'لا شيء بعد. أضف سؤالًا وجوابًا، أو نصًا.';

  @override
  String get aiTypeQa => 'سؤال وجواب';

  @override
  String get aiTypeText => 'نص';

  @override
  String aiChunkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جزء',
      many: '$count جزءًا',
      few: '$count أجزاء',
      two: 'جزآن',
      one: 'جزء واحد',
      zero: 'لا أجزاء',
    );
    return '$_temp0';
  }

  @override
  String aiIndexedAt(String date) {
    return 'فُهرست $date';
  }

  @override
  String get aiStatusPending => 'في الانتظار';

  @override
  String get aiStatusIndexing => 'جارٍ الفهرسة…';

  @override
  String get aiStatusReady => 'جاهز';

  @override
  String get aiStatusFailed => 'فشل';

  @override
  String get aiStatusFailedHint =>
      'هذه المعرفة غير مستخدمة. أعد الفهرسة للمحاولة مرة أخرى.';

  @override
  String get aiPlaygroundTitle => 'اختبر قاعدة المعرفة';

  @override
  String get aiPlaygroundHint =>
      'اسأل ما قد يسأله العميل. الإجابة تأتي من قاعدة المعرفة المحددة فقط.';

  @override
  String get aiAskPlaceholder => 'ما هي مدة الاسترجاع؟';

  @override
  String get aiAsk => 'اسأل';

  @override
  String get aiAsking => 'جارٍ السؤال…';

  @override
  String get aiQuestionEmpty => 'اكتب سؤالًا أولًا.';

  @override
  String aiQuestionTooLong(int max) {
    return 'اجعل السؤال أقل من $max حرف.';
  }

  @override
  String get aiNoKnowledgeBaseToAsk => 'أنشِئ قاعدة معرفة قبل اختبارها.';

  @override
  String get aiAnswerHeading => 'الإجابة';

  @override
  String get aiSourcesUsed => 'المصادر المستخدمة';

  @override
  String get aiNoCitations => 'لا مصادر';

  @override
  String get aiNotInKb => 'غير موجود في قاعدة المعرفة';

  @override
  String get aiNotInKbHint =>
      'قاعدة المعرفة لا تدعم إجابة عن هذا. وهذا هو الناتج الصحيح — أضف المعرفة إن كان العميل سيسأل عنه.';

  @override
  String get aiAnswerFailed => 'تعذر الحصول على إجابة';

  @override
  String get aiAnswerFailedHint =>
      'تعذر على مزود الذكاء الاصطناعي الإجابة هذه المرة. حاول مرة أخرى بعد قليل.';

  @override
  String aiUnknownAnswerStatus(String status) {
    return 'أعاد الخادم نتيجة لا يعرفها التطبيق ($status).';
  }

  @override
  String get aiConflictTitle => 'معلومات متعارضة في قاعدة المعرفة';

  @override
  String get aiConflictHint =>
      'مصدران أو أكثر يجيبان عن هذا بشكل مختلف. صحّح أحدهما.';

  @override
  String get aiConflictSources => 'المصادر المتعارضة';

  @override
  String aiRetrieved(int count) {
    return 'ما تم إيجاده ($count)';
  }

  @override
  String get aiRetrievedHint => 'كل مرشح تمت دراسته، ومدى مطابقته.';

  @override
  String aiScore(String score) {
    return 'التطابق $score';
  }

  @override
  String aiStats(int ms, int tokens, String model) {
    return '$ms مللي ثانية · $tokens رمز · $model';
  }

  @override
  String aiRetrievalStats(int ms) {
    return 'الاسترجاع $ms مللي ثانية';
  }

  @override
  String get aiErrorThrottled =>
      'طرحت 30 سؤالًا خلال الدقيقة الأخيرة، وهو الحد المسموح. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get aiErrorForbidden =>
      'ليست لديك صلاحية إدارة المعرفة بالذكاء الاصطناعي.';

  @override
  String get aiErrorNotFound =>
      'قاعدة المعرفة هذه لم تعد موجودة، أو الذكاء الاصطناعي غير مفعّل لمؤسستك.';

  @override
  String get aiConflictsTitle => 'تعارضات المعرفة';

  @override
  String get aiConflictsBlurb =>
      'هذه المصادر تجيب على نفس السؤال بشكل مختلف. الردود التلقائية متوقفة حتى يتم تصحيح أحد كل زوج أو إغلاقه.';

  @override
  String get aiAssistTitle => 'مساعد الوكيل بالذكاء الاصطناعي';

  @override
  String get aiAssistHint =>
      'يتيح للوكيل طلب مسودة رد. الوكيل هو من يقرر الإرسال دائمًا.';

  @override
  String get aiAssistUnsupported => 'غير متاح لهذه القناة بعد';

  @override
  String get aiAssistNoConnections => 'لا توجد قنوات متصلة.';

  @override
  String aiAssistModeLabel(String channel) {
    return 'وضع الذكاء الاصطناعي لـ $channel';
  }

  @override
  String get aiModeOff => 'معطل';

  @override
  String get aiModeSuggest => 'اقتراح';

  @override
  String get aiModeAuto => 'تلقائي';

  @override
  String get aiModeAutoWarning =>
      'سيستلم العملاء ردودًا كتبها الذكاء الاصطناعي. اقرأ فحوص الجاهزية قبل التشغيل.';

  @override
  String get aiModeSaved => 'تم تحديث وضع الذكاء الاصطناعي.';

  @override
  String get aiBlockedBy => 'متوقف بسبب';

  @override
  String get aiAutoBlockedBy => 'الردود التلقائية متوقفة بسبب';

  @override
  String get aiWorthKnowing => 'معلومات مهمة';

  @override
  String aiWhatIsIndexed(int ready, int chunks) {
    return '$ready مصدر مفهرس، $chunks مقطع قابل للبحث';
  }

  @override
  String get aiReasonNoKnowledgeBase => 'لم يتم إنشاء قاعدة معرفة';

  @override
  String get aiReasonNoReadyChunks => 'لم تتم فهرسة أي محتوى بعد';

  @override
  String get aiReasonIndexingIncomplete => 'بعض المصادر قيد الفهرسة';

  @override
  String get aiReasonIndexingFailed => 'بعض المصادر فشلت فهرستها';

  @override
  String get aiReasonNoProvider => 'لا يوجد مزود ذكاء اصطناعي مُعد';

  @override
  String get aiReasonNoHandoffRoute => 'لا يوجد موظف متاح لاستلام محادثة محولة';

  @override
  String get aiReasonUnsupportedChannel =>
      'هذه القناة غير متاحة للذكاء الاصطناعي في هذا الإصدار';

  @override
  String get aiReasonConnectionInactive => 'هذه القناة غير متصلة أو مؤرشفة';

  @override
  String get aiReasonConnectionUnhealthy =>
      'أبلغت المنصة عن مشكلة في هذه القناة';

  @override
  String get aiReasonKbConflicts =>
      'مصدران نشطان يجيبان على نفس السؤال بشكل مختلف';

  @override
  String get aiReasonOrganizationNotEnabled =>
      'الذكاء الاصطناعي غير مُفعّل لهذه المؤسسة';

  @override
  String get aiReasonOrganizationAiDisabled =>
      'الذكاء الاصطناعي مغلق لهذه المؤسسة';

  @override
  String get aiReasonOrganizationAutoDisabled =>
      'الردود التلقائية مغلقة لهذه المؤسسة';

  @override
  String get aiUsageTitle => 'الاستخدام';

  @override
  String get aiUsageRequests => 'الأسئلة';

  @override
  String get aiUsageAnswered => 'أُجيبت';

  @override
  String get aiUsageNotInKb => 'غير موجودة';

  @override
  String get aiUsageTokens => 'الرموز';

  @override
  String get searchMatchYouPrefix => 'أنت: ';

  @override
  String get aiActivityTitle => 'نشاط الذكاء الاصطناعي';

  @override
  String get aiPolicyTitle => 'سياسة الذكاء الاصطناعي';

  @override
  String get aiPolicySubtitle =>
      'مفاتيح المؤسسة والحدود اليومية ومرحلة الإطلاق';

  @override
  String aiWindowHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $count ساعة',
      many: 'آخر $count ساعة',
      few: 'آخر $count ساعات',
      two: 'آخر ساعتين',
      one: 'آخر ساعة',
      zero: 'آخر $count ساعة',
    );
    return '$_temp0';
  }

  @override
  String get aiActivityQuiet => 'لا يوجد نشاط للذكاء الاصطناعي في هذه الفترة.';

  @override
  String get aiSectionVolume => 'الحجم والنتيجة';

  @override
  String get aiSectionRates => 'النسب';

  @override
  String get aiSectionReasons => 'أسباب الامتناع أو التحويل لموظف';

  @override
  String get aiSectionSuggestions => 'الاقتراحات';

  @override
  String get aiSectionPerformance => 'التكلفة والأداء';

  @override
  String get aiSectionOperations => 'أحداث تشغيلية';

  @override
  String get aiSectionConnections => 'القنوات حسب الوضع';

  @override
  String get aiMetricOpportunities => 'الرسائل التي تم النظر فيها';

  @override
  String get aiMetricSent => 'تم الرد تلقائيًا';

  @override
  String get aiMetricHandedOff => 'تم تحويلها لموظف';

  @override
  String get aiMetricRefused => 'تم الامتناع';

  @override
  String get aiMetricDuplicates => 'النسخ المكررة المستبعدة';

  @override
  String get aiMetricCoalesced => 'رسائل تم الرد عليها مجتمعة';

  @override
  String get aiMetricHandoffRate => 'نسبة التحويل';

  @override
  String get aiMetricSendRate => 'نسبة الرد التلقائي';

  @override
  String get aiMetricVerbatimRate => 'أُرسلت بدون تعديل';

  @override
  String aiMetricVerbatimHint(int unchanged, int total) {
    return '$unchanged من $total مسودة';
  }

  @override
  String get aiMetricSuggestions => 'الاقتراحات';

  @override
  String get aiMetricSuggestionsUsed => 'مستخدمة';

  @override
  String get aiMetricSuggestionsDiscarded => 'متجاهَلة';

  @override
  String get aiMetricSuggestionsRegenerated => 'أُعيد إنشاؤها';

  @override
  String get aiMetricSentUnchanged => 'أُرسلت كما هي';

  @override
  String get aiMetricSentEdited => 'أُرسلت بعد التعديل';

  @override
  String get aiMetricTokens => 'الرموز المستخدمة';

  @override
  String get aiMetricRequests => 'طلبات المزود';

  @override
  String get aiMetricAverageDuration => 'متوسط زمن الرد';

  @override
  String get aiMetricAverageRetrieval => 'متوسط زمن الاسترجاع';

  @override
  String get aiMetricSlowestDuration => 'أبطأ رد';

  @override
  String get aiMetricHumanTakeovers => 'تولي الموظفين';

  @override
  String get aiMetricDeliveryFailures => 'فشل التوصيل';

  @override
  String get aiMetricConversationsPaused => 'محادثات متوقفة';

  @override
  String get aiDeclineNotInKb => 'غير موجود في قاعدة المعرفة';

  @override
  String get aiDeclineConflicts => 'مصادر متعارضة';

  @override
  String get aiDeclineRestrictedTopics => 'موضوع مقيّد';

  @override
  String get aiDeclineGroundingTooLow => 'الدليل ضعيف';

  @override
  String get aiDeclineUngroundedNumbers => 'رقم غير مدعوم';

  @override
  String get aiDeclineCustomerRequestedHuman => 'العميل طلب موظفًا';

  @override
  String get aiDeclineOutsideServiceWindow => 'انتهت مدة الرد المسموحة';

  @override
  String get aiDeclineAttachmentRequired => 'ملف يحتاج مراجعة';

  @override
  String get aiDeclineMaxAutoTurns => 'تم الوصول لحد الردود التلقائية';

  @override
  String get aiDeclineBudgetExhausted => 'تم الوصول لحد الاستخدام';

  @override
  String get aiDeclineProviderUnavailable => 'مزود الذكاء الاصطناعي غير متاح';

  @override
  String get aiDeclineSendFailed => 'فشل الإرسال';

  @override
  String get aiNoDeclines => 'لم يتم الامتناع أو التحويل في هذه الفترة.';

  @override
  String get aiUsageInputTokens => 'رموز الإدخال';

  @override
  String get aiUsageOutputTokens => 'رموز الإخراج';

  @override
  String get aiUsageErrors => 'الأخطاء';

  @override
  String get aiUsageByModel => 'الطلبات حسب النموذج';

  @override
  String get aiUsageNoModels => 'لم يُستخدم أي نموذج في هذه الفترة.';

  @override
  String get aiPolicyOrganizationTitle => 'المؤسسة';

  @override
  String get aiPolicyAiEnabled => 'الذكاء الاصطناعي مُفعّل';

  @override
  String get aiPolicyAiEnabledHint =>
      'إيقافه يوقف كل ميزات الذكاء الاصطناعي لهذه المؤسسة فورًا.';

  @override
  String get aiPolicyAutoSendEnabled => 'الردود التلقائية مُفعّلة';

  @override
  String get aiPolicyAutoSendEnabledHint =>
      'إيقافه يوقف الردود التلقائية ويترك اقتراحات الذكاء الاصطناعي تعمل — وهو المفتاح المناسب وقت المشاكل.';

  @override
  String get aiPolicyDailyRequestLimit => 'حد الطلبات اليومي';

  @override
  String get aiPolicyDailyTokenLimit => 'حد الرموز اليومي';

  @override
  String aiPolicyLimitHint(int max) {
    return 'من 0 إلى $max. القيمة 0 توقف الميزة.';
  }

  @override
  String aiPolicyLimitInvalid(int max) {
    return 'أدخل عددًا صحيحًا من 0 إلى $max.';
  }

  @override
  String get aiPolicyRollout => 'مرحلة الإطلاق';

  @override
  String get aiPolicyRolloutHint =>
      'توضح مدى متابعة هذه المؤسسة. لا تمنح أي صلاحية — لا بد من تشغيل كل قناة على حدة.';

  @override
  String get aiRolloutInternal => 'داخلي';

  @override
  String get aiRolloutPilot => 'تجريبي';

  @override
  String get aiRolloutLimited => 'محدود';

  @override
  String get aiRolloutGeneral => 'عام';

  @override
  String get aiPolicySaved => 'تم حفظ سياسة الذكاء الاصطناعي.';

  @override
  String get aiUnsavedTitle => 'تجاهل التغييرات؟';

  @override
  String get aiUnsavedBody => 'لم يتم حفظ تغييراتك.';

  @override
  String get aiUnsavedDiscard => 'تجاهل';

  @override
  String get aiUnsavedKeepEditing => 'متابعة التعديل';

  @override
  String get aiChannelDailyCap => 'أقصى عدد ردود تلقائية في اليوم';

  @override
  String aiChannelDailyCapHint(int min, int max) {
    return 'حد أعلى لهذه القناة للتحكم في التكلفة والحوادث. من $min إلى $max.';
  }

  @override
  String aiChannelNumberInvalid(int min, int max) {
    return 'أدخل عددًا صحيحًا من $min إلى $max.';
  }

  @override
  String get aiChannelResume => 'عند استئناف الذكاء الاصطناعي';

  @override
  String get aiResumeAsk => 'اسأل عن الرد على آخر رسالة لم يُرد عليها';

  @override
  String get aiResumeWait => 'انتظر رسالة العميل التالية';

  @override
  String get aiChannelGrounding => 'مقدار الدليل المطلوب للرد التلقائي';

  @override
  String get aiGroundingStrict => 'صارم';

  @override
  String get aiGroundingStrictHint =>
      'يرد فقط عند التطابق الواضح: تحويلات أكثر للموظفين وأخطاء أقل.';

  @override
  String get aiGroundingBalanced => 'متوازن';

  @override
  String get aiGroundingBalancedHint =>
      'الإعداد الموصى به، وهو ما يعمل عليه البرنامج التجريبي.';

  @override
  String get aiGroundingFlexible => 'مرن';

  @override
  String get aiGroundingFlexibleHint =>
      'يقبل تطابقات أضعف، ما دام يذكر مصدرًا من قاعدة المعرفة.';

  @override
  String get aiGroundingRecommended => 'موصى به';

  @override
  String aiGroundingFloor(String floor) {
    return 'الحد الحالي: $floor. لا يُرسل أي رد بدون مصدر يدعمه.';
  }

  @override
  String get aiChannelTopics => 'مواضيع يجب أن يتولاها موظف';

  @override
  String get aiChannelLockedTopicsHint =>
      'هذه مفعّلة دائمًا ولا يمكن إيقافها. يمكنك إضافة مواضيعك أدناه.';

  @override
  String get aiChannelAddTopic => 'إضافة موضوع';

  @override
  String get aiChannelTopicPlaceholder => 'مثال: الضمان';

  @override
  String aiChannelRemoveTopic(String topic) {
    return 'إزالة $topic';
  }

  @override
  String aiChannelTopicTooLong(int max) {
    return 'اجعل الموضوع أقل من $max حرف.';
  }

  @override
  String get aiChannelTopicDuplicate => 'هذا الموضوع موجود بالفعل.';

  @override
  String aiChannelTooManyTopics(int max) {
    return 'حتى $max موضوعًا.';
  }

  @override
  String get aiChannelHandoffRules => 'ما يحوّل المحادثة إلى موظف';

  @override
  String get aiHandoffAlwaysOn => 'مفعّل دائمًا';

  @override
  String get aiChannelSaved => 'تم حفظ إعدادات القناة.';

  @override
  String get aiGroundingShowFloor => 'إظهار حد التطابق';

  @override
  String get aiTabOverview => 'نظرة عامة';

  @override
  String get aiTabKnowledge => 'قاعدة المعرفة';

  @override
  String get aiTabAgent => 'الوكيل والردود التلقائية';

  @override
  String get aiTabPlayground => 'اختبار الذكاء الاصطناعي';

  @override
  String get aiTabActivity => 'النشاط والاستخدام';

  @override
  String get aiOverviewHint =>
      'ما المطلوب من الذكاء الاصطناعي، وما يستند إليه في الإجابة، وما فعله فعلًا. وكل رقم هنا يفتح الصفحة التي تغيره.';

  @override
  String get aiKnowledgeTabHint =>
      'ما يُسمح للذكاء الاصطناعي بالإجابة منه. ولا يُستخدم شيء خارجه.';

  @override
  String get aiAgentTabHint =>
      'أي القنوات يمكنها كتابة مسودة، وأيها يمكنها الإرسال دون متابعة، وما تفعله عندما لا توجد إجابة.';

  @override
  String get aiPlaygroundTabHint =>
      'اسأل كما يسأل العميل وانظر ماذا سيقول الذكاء الاصطناعي بالضبط، ولماذا.';

  @override
  String get aiActivityTabHint =>
      'ما فعله الذكاء الاصطناعي، ولماذا اعتذر، وكم تكلفة ذلك. أعداد ونسب فقط — لا يُحفظ هنا نص أي رسالة.';

  @override
  String get aiStatusHeading => 'الحالة';

  @override
  String get aiStatusOn => 'مُفعّل';

  @override
  String get aiStatusOff => 'متوقف';

  @override
  String get aiStatusOffHint =>
      'لا تتم صياغة أي مسودة ولا إرسال أي رسالة طالما كان متوقفًا.';

  @override
  String get aiDefaultPolicy => 'الرد التلقائي الافتراضي';

  @override
  String get aiDefaultPolicyHint => 'ما تفعله القناة ما لم تحدد غير ذلك.';

  @override
  String get aiChannelsHeading => 'القنوات';

  @override
  String get aiChannelsAuto => 'ترد تلقائيًا';

  @override
  String get aiChannelsSuggest => 'تكتب مسودة للموظف';

  @override
  String get aiChannelsOff => 'متوقفة';

  @override
  String get aiKnowledgeHeading => 'المعرفة';

  @override
  String aiKnowledgeReady(int ready, int total) {
    return '$ready من $total مصدر جاهز';
  }

  @override
  String aiKnowledgeChunks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقتبس مفهرس',
      many: '$count مقتبسًا مفهرسًا',
      few: '$count مقتبسات مفهرسة',
      two: 'مقتبسان مفهرسان',
      one: 'مقتبس مفهرس واحد',
      zero: 'لا مقتبسات مفهرسة',
    );
    return '$_temp0';
  }

  @override
  String aiKnowledgeBasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قاعدة معرفة',
      many: '$count قاعدة معرفة',
      few: '$count قواعد معرفة',
      two: 'قاعدتا معرفة',
      one: 'قاعدة معرفة واحدة',
      zero: 'لا قواعد معرفة',
    );
    return '$_temp0';
  }

  @override
  String get aiKnowledgeNone => 'لم يُضف شيء بعد';

  @override
  String get aiBehaviourHeading => 'آخر 24 ساعة';

  @override
  String get aiSentAutomatically => 'أُرسلت تلقائيًا';

  @override
  String get aiKbAnswered => 'أُجيبت من المعرفة';

  @override
  String get aiFallbacks => 'ردود انتظار';

  @override
  String aiFallbackRateHint(String rate) {
    return '$rate مما أُرسل لم يجب عن شيء.';
  }

  @override
  String get aiQuiet => 'لا شيء بعد';

  @override
  String get aiWarningsHeading => 'يستحق انتباهك';

  @override
  String get aiNothingToReport => 'لا شيء يستدعي انتباهك.';

  @override
  String get aiWarnAiOff =>
      'الذكاء الاصطناعي متوقف لهذه المنشأة، لذا لا يعمل شيء مما بالأسفل.';

  @override
  String get aiWarnNoBase =>
      'لا توجد قاعدة معرفة، لذا تُحال كل الأسئلة إلى موظف.';

  @override
  String get aiWarnNothingIndexed =>
      'لم تكتمل فهرسة أي مصدر، لذا لا يوجد ما يُجاب منه.';

  @override
  String aiWarnFailedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فشلت فهرسة $count مصدر ولا تُستخدم في شيء.',
      many: 'فشلت فهرسة $count مصدرًا ولا تُستخدم في شيء.',
      few: 'فشلت فهرسة $count مصادر ولا تُستخدم في شيء.',
      two: 'فشلت فهرسة مصدرين ولا يُستخدمان في شيء.',
      one: 'فشلت فهرسة مصدر واحد ولا يُستخدم في شيء.',
      zero: 'لا مصادر فشلت فهرستها.',
    );
    return '$_temp0';
  }

  @override
  String aiWarnConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زوج من المصادر تجيب عن السؤال نفسه بشكل مختلف.',
      many: '$count زوجًا من المصادر تجيب عن السؤال نفسه بشكل مختلف.',
      few: '$count أزواج من المصادر تجيب عن السؤال نفسه بشكل مختلف.',
      two: 'زوجان من المصادر يجيبان عن السؤال نفسه بشكل مختلف.',
      one: 'زوج واحد من المصادر يجيب عن السؤال نفسه بشكل مختلف.',
      zero: 'لا تعارضات.',
    );
    return '$_temp0';
  }

  @override
  String get aiWarnAllOff =>
      'لا توجد قناة مُفعّل عليها الذكاء الاصطناعي، لذا ستبقى هذه الأرقام عند الصفر.';

  @override
  String get aiWarnPolicyOff =>
      'الردود التلقائية متوقفة افتراضيًا، لذا لا ترسل أي قناة دون متابعة.';

  @override
  String aiWarnHighFallbacks(String rate) {
    return '$rate من الردود التلقائية لم تجب عن شيء، وهذا نقص في المعرفة وليس في الإعدادات.';
  }

  @override
  String aiWarnChannel(String channel, String reason) {
    return '$channel: $reason';
  }

  @override
  String get aiGoToKnowledge => 'فتح قاعدة المعرفة';

  @override
  String get aiGoToAgent => 'فتح الوكيل';

  @override
  String get aiGoToActivity => 'فتح النشاط';

  @override
  String get aiOrganizationSettings => 'إعدادات المؤسسة';

  @override
  String get aiAutoRepliesHeading => 'الردود التلقائية للذكاء الاصطناعي';

  @override
  String get aiAutoRepliesDefaultHint =>
      'الإعداد الافتراضي لكل القنوات. يمكن لقناة أو محادثة واحدة تجاوزه.';

  @override
  String get aiReplyPolicyOff => 'إيقاف';

  @override
  String get aiReplyPolicyKnowledgeOnly => 'من قاعدة المعرفة فقط';

  @override
  String get aiReplyPolicyAlwaysReply => 'الرد دائمًا';

  @override
  String get aiReplyPolicyOffHint =>
      'لن يرد الذكاء الاصطناعي تلقائيًا. يظل بإمكان الموظفين استخدام اقتراحات الذكاء الاصطناعي إذا كانت متاحة.';

  @override
  String get aiReplyPolicyKnowledgeOnlyHint =>
      'الرد تلقائيًا فقط عندما تكون الإجابة مدعومة بوضوح من قاعدة المعرفة.';

  @override
  String get aiReplyPolicyAlwaysReplyHint =>
      'يرد عندما يكون الرد التلقائي مسموحًا. وإذا لم تتوفر الإجابة في قاعدة المعرفة، يرسل ردًا احتياطيًا آمنًا ويسلّم المحادثة للفريق.';

  @override
  String get aiFallbackInstructionsLabel =>
      'عندما لا تستطيع قاعدة المعرفة الإجابة';

  @override
  String get aiFallbackInstructionsPlaceholder =>
      'اعتذر باختصار وقل للعميل إن الفريق هيراجع طلبه.';

  @override
  String get aiFallbackInstructionsHint =>
      'للأسلوب وصيغة المتابعة فقط. لن يذكر الذكاء الاصطناعي أي معلومة عن العمل هنا — لا سياسة ولا سعر ولا مدة ولا مبلغ — مهما طلبت هذه التعليمات.';

  @override
  String get aiFallbackHandsOffHint =>
      'الرد الاحتياطي يسلّم المحادثة لموظف دائمًا، حتى تحدث المتابعة التي وعد بها فعلًا.';

  @override
  String get aiConnectionPolicyLabel => 'الردود التلقائية';

  @override
  String get aiReplyPolicyUseDefault => 'استخدام الافتراضي';

  @override
  String aiReplyPolicyInheritedValue(String value) {
    return 'يستخدم الإعداد الافتراضي للمؤسسة: $value.';
  }

  @override
  String get aiReplyPolicyOverridden => 'مخصص لهذه القناة.';

  @override
  String aiReplyPolicyInactive(String mode) {
    return 'الردود التلقائية غير نشطة لأن هذه القناة في وضع $mode.';
  }

  @override
  String get aiCardReplies => 'بماذا ترد';

  @override
  String get aiCardAdvanced => 'الحدود والأمان';

  @override
  String get aiCardAdvancedHint =>
      'مقدار الأدلة اللازمة للإجابة، والموضوعات المحظورة، وما يحول المحادثة إلى موظف.';

  @override
  String aiCardEffective(String value) {
    return 'المطبّق: $value';
  }

  @override
  String get aiReadyForAuto => 'جاهز للردود التلقائية';

  @override
  String get aiReadyForSuggest => 'جاهز للاقتراحات';

  @override
  String get aiNotReady => 'غير جاهز';

  @override
  String get aiHandoffTurnOn => 'تشغيل';

  @override
  String get aiHandoffTurnOff => 'إيقاف';

  @override
  String get aiGroundingNever =>
      'لا يوجد إعداد يسمح للذكاء الاصطناعي بذكر معلومة عن العمل دون مصدر من قاعدة المعرفة.';

  @override
  String get aiPlaygroundBase => 'قاعدة المعرفة';

  @override
  String get aiSectionReplies => 'بماذا رد';

  @override
  String get aiConversationalReplies => 'تحيات ومجاملات';

  @override
  String get aiConversationalRepliesHint => 'بدون قاعدة معرفة وبدون استهلاك.';

  @override
  String aiUsageWindow(int count) {
    return 'هذه المؤسسة، آخر $count يومًا.';
  }

  @override
  String aiUsageDays(int count) {
    return '$count يومًا';
  }

  @override
  String aiUsageSince(String date) {
    return 'منذ $date';
  }

  @override
  String get aiHistoryTitle => 'سجل التغييرات';

  @override
  String get aiHistoryEmpty => 'لم يتم تغيير أي إعدادات للذكاء الاصطناعي بعد.';

  @override
  String aiHistoryChangedBy(String who) {
    return 'بواسطة $who';
  }

  @override
  String get aiHistoryChangedBySystem => 'بواسطة أمر تشغيلي';

  @override
  String aiHistorySource(String source) {
    return 'المصدر: $source';
  }

  @override
  String aiHistoryConversation(int id) {
    return 'محادثة رقم $id';
  }

  @override
  String get aiConvoHandled => 'رد الذكاء الاصطناعي';

  @override
  String get aiConvoPausedHere => 'الذكاء الاصطناعي متوقف في هذه المحادثة';

  @override
  String get aiConvoPaused => 'الذكاء الاصطناعي متوقف';

  @override
  String aiConvoPausedBecause(String reason) {
    return 'الذكاء الاصطناعي متوقف — $reason';
  }

  @override
  String get aiConvoResume => 'استئناف الذكاء الاصطناعي';

  @override
  String get aiConvoResumeAndAnswer => 'استئناف والرد على آخر رسالة';

  @override
  String get aiConvoResumed =>
      'يمكن للذكاء الاصطناعي الرد على هذه المحادثة مرة أخرى';

  @override
  String get aiConvoAnswering =>
      'يمكن للذكاء الاصطناعي الرد مرة أخرى، وهو يرد على آخر رسالة.';

  @override
  String get aiConvoPolicyLine => 'الرد التلقائي';

  @override
  String aiConvoInheritedFrom(String source) {
    return 'موروث من $source';
  }

  @override
  String get aiConvoOverride => 'مخصص لهذه المحادثة';

  @override
  String get aiConvoSourceOrganization => 'الإعداد الافتراضي للمؤسسة';

  @override
  String get aiConvoChangePolicy => 'تغيير الردود التلقائية لهذه المحادثة';

  @override
  String aiConvoUseDefaultWithValue(String value) {
    return 'استخدام الافتراضي ($value)';
  }

  @override
  String get aiConvoPolicySaved => 'تم تحديث الردود التلقائية لهذه المحادثة.';

  @override
  String get aiConvoUnavailable => 'الذكاء الاصطناعي غير متاح لهذه المحادثة.';

  @override
  String get aiAnswerLatestHumanAnswered =>
      'رد أحد الموظفين بالفعل على آخر رسالة، لذلك لن يرد الذكاء الاصطناعي عليها. الاستئناف يسمح له بالرد على الرسالة التالية.';

  @override
  String get aiAnswerLatestAiAnswered =>
      'رد الذكاء الاصطناعي بالفعل على آخر رسالة.';

  @override
  String get aiAnswerLatestAlreadySent => 'تم إرسال رد بالفعل على آخر رسالة.';

  @override
  String get aiAnswerLatestNoQuestion => 'لا توجد رسالة من العميل تنتظر ردًا.';

  @override
  String get aiAnswerLatestStillRunning =>
      'الذكاء الاصطناعي ما زال يقرر بشأن هذه الرسالة.';

  @override
  String get aiAnswerLatestNotAuto =>
      'هذه القناة مضبوطة على الاقتراحات فقط، لذلك لا يمكن للذكاء الاصطناعي الرد بنفسه هنا.';

  @override
  String get aiAnswerLatestPolicyRefused =>
      'غير مسموح للذكاء الاصطناعي بالرد على هذه الرسالة الآن — السبب أعلاه يوضح ذلك.';

  @override
  String get aiHandoffNotInKb => 'قاعدة المعرفة لم تستطع الإجابة';

  @override
  String get aiHandoffConflictingKnowledge => 'مصدران متعارضان';

  @override
  String get aiHandoffAttachment => 'يحتاج أحد للنظر في ملف';

  @override
  String get aiHandoffCustomerRequestedHuman => 'العميل طلب موظفًا';

  @override
  String get aiHandoffRestrictedTopic => 'الموضوع يحتاج موظفًا';

  @override
  String get aiHandoffUngroundedNumber => 'كان الرد سيحتوي رقمًا غير مدعوم';

  @override
  String get aiHandoffMaxAutoTurns => 'تم الوصول لحد الردود التلقائية (مُلغى)';

  @override
  String get aiHandoffHumanTakeover => 'تولى زميل المحادثة';

  @override
  String get aiHandoffOutsideServiceWindow => 'انتهت مدة الرد المسموحة';

  @override
  String get aiHandoffBudgetExhausted => 'تم الوصول لحد الاستخدام';

  @override
  String get aiHandoffProviderFailure => 'تعذر الوصول لمزود الذكاء الاصطناعي';

  @override
  String get aiHandoffKbNotReady => 'قاعدة المعرفة غير جاهزة';

  @override
  String get aiHandoffRepeatedFailure => 'عدة محاولات لم تنتج إجابة';

  @override
  String get distributionMethodTitle => 'طريقة توزيع المحادثات';

  @override
  String get distributionMethodHint =>
      'كيف يتم اختيار المحادثة التالية من بين الموظفين المسموح لهم باستقبالها. لا يؤثر هذا على الأهلية أو صلاحيات القنوات أو قواعد المسؤولية، بل يحدد الترتيب بينهم فقط.';

  @override
  String get distributionRecentWorkload => 'حسب عبء العمل الأخير';

  @override
  String get distributionRecentWorkloadHint =>
      'يوزع المحادثات الجديدة بناءً على عدد المحادثات التي استقبلها كل موظف خلال الفترة المحددة.';

  @override
  String get distributionRoundRobin => 'بالدور';

  @override
  String get distributionRoundRobinHint =>
      'يوزع المحادثات الجديدة بالتتابع بين الموظفين المؤهلين، دون الاعتماد على فترة زمنية، فمرور الوقت لا يعيد الترتيب.';

  @override
  String get distributionSaved => 'تم حفظ طريقة التوزيع';

  @override
  String get rotationTitle => 'ترتيب الدور';

  @override
  String get rotationHint =>
      'من صاحب الدور التالي، الأقدم أولاً. الفترة المحددة أعلاه لا تُستخدم في هذه الطريقة.';

  @override
  String rotationAccount(String name) {
    return 'الدور لحساب $name';
  }

  @override
  String get rotationNever => 'لم يأتِ دوره بعد';

  @override
  String get rotationNext => 'الدور التالي';

  @override
  String rotationBehind(int count) {
    return 'يسبقه $count';
  }

  @override
  String rotationReceivedInfo(int count) {
    return 'استقبل $count (لا تُستخدم في الترتيب)';
  }

  @override
  String get rotationEmpty => 'لا يوجد من يستطيع استقبال المحادثات الآن.';

  @override
  String get dashboardRotationTitle => 'ترتيب الأدوار';

  @override
  String get dashboardRotationInactive =>
      'التوزيع بالدور غير مفعّل: تُوزّع المحادثات الجديدة حسب عبء العمل الأخير، لذا هذا الترتيب لا يحدد من يستقبلها.';

  @override
  String get dashboardOpenRouting => 'فتح إعدادات التوجيه';

  @override
  String get dashboardRotationViewAll => 'عرض الترتيب بالكامل';

  @override
  String get intelligenceLeadScoreTitle => 'تقييم العميل المحتمل';

  @override
  String get possiblePurchaseTitle => 'رُصدت عملية شراء محتملة';

  @override
  String purchaseClaimSaysOrdered(String name) {
    return '$name يقول إنه أرسل طلبًا. لا يملك Scenario أي وصول إلى سجلات الدفع، لذا هذا غير مؤكَّد.';
  }

  @override
  String purchaseClaimSaysPaid(String name) {
    return '$name يقول إنه دفع. لا يملك Scenario أي وصول إلى سجلات الدفع، لذا هذا غير مؤكَّد.';
  }

  @override
  String get theCustomerLabel => 'العميل';

  @override
  String get markSoldTooltip => 'تم البيع';

  @override
  String get confirmPurchaseForbiddenMessage =>
      'ليست لديك صلاحية تأكيد عمليات الشراء.';

  @override
  String get confirmPurchaseAction => 'تأكيد الشراء';

  @override
  String get purchaseNotePlaceholder =>
      'ملاحظة اختيارية (مثلًا كيف تحققت منها)';

  @override
  String get confirmingRecordsHint =>
      'التأكيد يسجّل اسمك ووقت التأكيد. لا يقوم بأي تحصيل ولا يتحقق من أي دفعة.';

  @override
  String get needsConfirmRightsMessage =>
      'يجب أن يراجع هذا الادّعاء موظف يملك صلاحية التأكيد.';

  @override
  String purchaseConfirmedBy(String name) {
    return 'أكّدها $name.';
  }

  @override
  String purchaseConfirmedByOn(String name, String when) {
    return 'أكّدها $name في $when.';
  }

  @override
  String get stageLead => 'عميل محتمل';

  @override
  String get stageUncertain => 'غير محدد';

  @override
  String get purchaseStatusIntentDetected => 'نية شراء';

  @override
  String get purchaseStatusSaysOrdered => 'يقول إنه طلب';

  @override
  String get purchaseStatusSaysPaid => 'يقول إنه دفع';

  @override
  String get purchaseStatusAgentConfirmed => 'مؤكدة بواسطة موظف';

  @override
  String get purchaseStatusCancelled => 'ملغاة';

  @override
  String get purchaseStatusRefundMentioned => 'طلب استرداد';

  @override
  String get sentimentPositive => 'إيجابي';

  @override
  String get sentimentNeutral => 'محايد';

  @override
  String get sentimentNegative => 'سلبي';

  @override
  String get sentimentMixed => 'متباين';

  @override
  String get levelLow => 'منخفض';

  @override
  String get levelMedium => 'متوسط';

  @override
  String get levelHigh => 'مرتفع';

  @override
  String get needsReplyFilter => 'يحتاج رد';

  @override
  String needsReplyCountSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة تحتاج ردًا',
      many: '$count محادثة تحتاج ردًا',
      few: '$count محادثات تحتاج ردًا',
      two: 'محادثتان تحتاجان ردًا',
      one: 'محادثة واحدة تحتاج ردًا',
      zero: 'لا توجد محادثات تحتاج ردًا',
    );
    return '$_temp0';
  }

  @override
  String tabCountSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'لا توجد محادثات',
    );
    return '$_temp0';
  }

  @override
  String get needsReplySortLabel => 'ترتيب المحادثات';

  @override
  String get inboxSortLongestWaiting => 'الأطول انتظارًا';

  @override
  String get inboxSortNewest => 'الأحدث';

  @override
  String get inboxDateAllTime => 'كل الفترات';

  @override
  String get inboxDateLast30Days => 'آخر 30 يوم';

  @override
  String get inboxDateCustom => 'فترة مخصصة';

  @override
  String get inboxDateInvalidRange =>
      'تاريخ البداية يجب ألا يكون بعد تاريخ النهاية.';

  @override
  String waitingFor(String duration) {
    return 'في الانتظار $duration';
  }

  @override
  String get needsReplyEmptyTitle => 'لا يوجد عملاء بانتظار الرد';

  @override
  String get needsReplyEmptyMessage => 'تلقّى كل عميل كتب رسالةً ردًّا.';

  @override
  String get conversationNoLongerAvailable => 'لم تعد هذه المحادثة متاحة لك.';

  @override
  String get teamWorkloadEmployee => 'الموظف';

  @override
  String get teamWorkloadReceived => 'محادثات مستلمة';

  @override
  String get teamWorkloadEmptyTitle => 'لا توجد محادثات مُسندة';

  @override
  String get teamWorkloadEmptyHint =>
      'ستظهر هنا المحادثات المسندة إلى الوكلاء.';

  @override
  String get notificationChannelMessagesName => 'رسائل العملاء';

  @override
  String get notificationChannelMessagesDescription =>
      'الرسائل الجديدة من العملاء في محادثاتك';

  @override
  String get notificationChannelUpdatesName => 'تحديثات المحادثات';

  @override
  String get notificationChannelUpdatesDescription =>
      'الإسناد وطلبات المراجعة ونشاطات المحادثات الأخرى';

  @override
  String notificationNewMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة جديدة',
      many: '$count رسالة جديدة',
      few: '$count رسائل جديدة',
      two: 'رسالتان جديدتان',
      one: 'رسالة جديدة واحدة',
      zero: 'لا رسائل جديدة',
    );
    return '$_temp0';
  }

  @override
  String notificationFromConversations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $count محادثة',
      many: 'من $count محادثة',
      few: 'من $count محادثات',
      two: 'من محادثتين',
      one: 'من محادثة واحدة',
      zero: 'من دون محادثات',
    );
    return '$_temp0';
  }

  @override
  String notificationLatestFrom(String name) {
    return 'الأحدث: $name';
  }

  @override
  String get notificationNewMessageTitle => 'رسالة جديدة';

  @override
  String get notificationUnknownCustomer => 'عميل';

  @override
  String get notificationSelfName => 'أنت';

  @override
  String get notificationPreviewsLabel => 'معاينة الرسائل في الإشعارات';

  @override
  String get notificationPreviewsHint =>
      'عند الإيقاف، تُظهر الإشعارات فقط أن رسالة جديدة وصلت — دون اسم العميل أو نص الرسالة.';

  @override
  String get teamWorkloadReceivedTooltip =>
      'المحادثات التي أُسندت إلى هذا الموظف خلال الفترة المحددة، من سجل الإسناد. إعادة الإسناد لاحقًا لا تغيّرها أبدًا.';

  @override
  String get teamWorkloadReplied => 'تم الرد';

  @override
  String get teamWorkloadRepliedTooltip =>
      'من المحادثات التي أُسندت إلى هذا الموظف في الفترة المحددة، كم محادثة ردّ عليها بنفسه. لا يُحتسب الرد الآلي ولا رد زميل آخر ولا رسالة أُرسلت من تطبيق واتساب نفسه.';

  @override
  String get teamWorkloadSaleCompleted => 'تم البيع';

  @override
  String get teamWorkloadSaleCompletedTooltip =>
      'من المحادثات التي أُسندت إلى هذا الموظف في الفترة المحددة، كم محادثة انتهت ببيعة مؤكدة. تُحتسب لمن كان يتولى المحادثة وقت تسجيل البيعة، لا لمن ضغط الزر.';

  @override
  String teamWorkloadRowSemantics(
    String name,
    String received,
    String replied,
    String sales,
  ) {
    return '$name: المستلمة $received، تم الرد $replied، تمت البيعة $sales';
  }

  @override
  String galleryCounter(String current, String all) {
    return '$current من $all';
  }

  @override
  String galleryCounterMore(String current, String all) {
    return '$current من $all+';
  }

  @override
  String galleryCounterSemantics(String current, String all) {
    return 'الصورة $current من $all';
  }

  @override
  String galleryCounterMoreSemantics(String current, String all) {
    return 'الصورة $current من $all على الأقل';
  }

  @override
  String get galleryPreviousImage => 'الصورة السابقة';

  @override
  String get galleryNextImage => 'الصورة التالية';

  @override
  String get galleryLoadingEarlier => 'جارٍ تحميل الصور الأقدم…';

  @override
  String get galleryEarlierFailed => 'تعذّر تحميل الصور الأقدم.';

  @override
  String get galleryImageFailed => 'تعذّر تحميل هذه الصورة.';

  @override
  String get galleryRotateImage => 'تدوير الصورة';

  @override
  String get galleryImageTitle => 'صورة مرفقة';

  @override
  String get galleryFromCustomer => 'من العميل';

  @override
  String get galleryFromTeam => 'من الفريق';

  @override
  String galleryFromSender(String name) {
    return 'من $name';
  }

  @override
  String get attachContactAction => 'جهة اتصال';

  @override
  String get contactShareTitle => 'مشاركة جهة اتصال';

  @override
  String get contactSendAction => 'إرسال';

  @override
  String get contactChangeAction => 'تغيير';

  @override
  String get contactNoPhone => 'لا يوجد رقم هاتف لمشاركته في جهة الاتصال هذه.';

  @override
  String get contactPickerUnavailable => 'تعذّر فتح جهات الاتصال.';

  @override
  String get contactMessageLabel => 'جهة اتصال';

  @override
  String get contactCopyNumberAction => 'نسخ الرقم';

  @override
  String get contactNumberCopied => 'تم نسخ الرقم';

  @override
  String get phoneTypeMobile => 'جوال';

  @override
  String get phoneTypeHome => 'المنزل';

  @override
  String get phoneTypeWork => 'العمل';

  @override
  String get phoneTypeMain => 'رئيسي';

  @override
  String get dateFilterLastHour => 'آخر ساعة';

  @override
  String get dateFilterLast24Hours => 'آخر 24 ساعة';

  @override
  String get dashboardPeriodUpdating => 'جارٍ التحديث للفترة المحددة';

  @override
  String get dashboardPeriodFailed =>
      'تعذّر تحميل هذه الفترة. الأرقام أدناه من الاختيار السابق.';

  @override
  String teamWorkloadPeriod(String period) {
    return 'الفترة: $period';
  }

  @override
  String get transferTeamAction => 'تحويل إلى فريق';

  @override
  String get transferTeamTitle => 'تحويل المحادثة إلى فريق آخر';

  @override
  String get transferTeamBody =>
      'تنتقل مسؤولية المحادثة إلى الفريق المستلم: يُعفى المسند إليه الحالي، وتُسند المحادثة داخل الفريق تلقائيًا.';

  @override
  String get transferTeamField => 'الفريق';

  @override
  String get transferTeamPlaceholder => 'اختر فريقًا';

  @override
  String transferTeamUnstaffed(String name) {
    return '$name · بلا أعضاء';
  }

  @override
  String get transferTeamNote => 'ملاحظة (اختياري)';

  @override
  String get transferTeamNoteHint => 'ما يحتاج الفريق المستلم معرفته';

  @override
  String get transferTeamSubmit => 'تحويل';

  @override
  String transferTeamDone(String team) {
    return 'تم التحويل إلى $team';
  }

  @override
  String get transferTeamNoTeams => 'لا يوجد فريق نشط آخر للتحويل إليه.';

  @override
  String get transferTeamLoadFailed => 'تعذّر تحميل الفرق.';

  @override
  String transferTeamCurrent(String team) {
    return 'الفريق الحالي: $team';
  }

  @override
  String get transferTeamNoCurrent => 'بلا فريق بعد';

  @override
  String conversationTeamSemantics(String team) {
    return 'الفريق: $team';
  }

  @override
  String get historyTeamTransferred => 'حُوّلت إلى فريق آخر';

  @override
  String get teamLeadersLabel => 'القادة';

  @override
  String get deactivateTeamAction => 'إلغاء تفعيل الفريق';

  @override
  String get reactivateTeamAction => 'إعادة تفعيل الفريق';

  @override
  String teamReactivatedSnackbar(String name) {
    return 'تمت إعادة تفعيل $name';
  }

  @override
  String teamMoreMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'و$count عضو آخر',
      many: 'و$count عضوًا آخر',
      few: 'و$count أعضاء آخرين',
      two: 'وعضوان آخران',
      one: 'وعضو آخر',
    );
    return '$_temp0';
  }

  @override
  String get teamFormRoutingNote =>
      'تنظّم الفرق الموظفين وتحدد ما يمكن لقائد الفريق الاطلاع عليه. تحدد مسؤولية القنوات أي المحادثات الجديدة تُعرض على الفريق أولًا، ولا تغيّر أبدًا من يستطيع رؤية المحادثة.';

  @override
  String get teamFormInfoSection => 'بيانات الفريق';

  @override
  String get teamFormNamePlaceholder => 'خدمة العملاء بالعربية';

  @override
  String get teamFormDescriptionPlaceholder => 'ما الذي يتولاه هذا الفريق';

  @override
  String get teamFormLanguageHelper => 'رمز اللغة، مثل ar أو en';

  @override
  String get teamFormColorPickerTitle => 'لون الفريق';

  @override
  String get teamFormColorHexLabel => 'رمز اللون';

  @override
  String get teamFormColorInvalid =>
      'أدخل اللون بعلامة # تليها ستة أرقام سداسية عشرية.';

  @override
  String teamFormColorSwatch(String hex) {
    return 'اللون $hex';
  }

  @override
  String get teamFormColorApply => 'استخدام اللون';

  @override
  String teamFormMembersSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص محدد',
      many: '$count شخصًا محددًا',
      few: '$count أشخاص محددين',
      two: 'شخصان محددان',
      one: 'شخص واحد محدد',
      zero: 'لم يُحدَّد أحد',
    );
    return '$_temp0';
  }

  @override
  String teamFormLeadersSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قائد',
      many: '$count قائدًا',
      few: '$count قادة',
      two: 'قائدان',
      one: 'قائد واحد',
    );
    return '$_temp0';
  }

  @override
  String get teamFormMembersHint =>
      'حدد الأشخاص في هذا الفريق. واضغط «قائد» لتعيين أحدهم قائدًا للفريق.';

  @override
  String get teamFormLeaderToggle => 'قائد';

  @override
  String teamFormMakeLeader(String name) {
    return 'تعيين $name قائدًا';
  }

  @override
  String teamFormRemoveLeader(String name) {
    return 'إلغاء تعيين $name قائدًا';
  }

  @override
  String get teamFormSearchPeople => 'ابحث في الموظفين';

  @override
  String teamFormNoPersonMatch(String query) {
    return 'لا يوجد موظف يطابق ”$query“.';
  }

  @override
  String get teamFormNoEmployees => 'لا يوجد موظفون نشطون بعد.';

  @override
  String get teamFormCreateAction => 'إنشاء فريق';

  @override
  String get teamFormSaveChangesAction => 'حفظ التغييرات';

  @override
  String get teamFormFixFields => 'يرجى تصحيح الحقول المحددة.';

  @override
  String get teamResponsibilityNotVisibility =>
      'يحدد هذا فقط من تُعرض عليه المحادثات الجديدة أولًا، ولا يغيّر من يستطيع رؤية المحادثات.';

  @override
  String teamResponsibilityAllOf(String accounts) {
    return 'كل $accounts';
  }

  @override
  String teamResponsibilitySelectedOf(String accounts) {
    return '$accounts محددة';
  }

  @override
  String teamResponsibilitySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حسابات محددة',
      one: 'حساب واحد محدد',
    );
    return '$_temp0';
  }

  @override
  String get teamAccountsWhatsapp => 'أرقام WhatsApp';

  @override
  String get teamAccountsFacebook => 'صفحات Facebook';

  @override
  String get teamAccountsInstagram => 'حسابات Instagram';

  @override
  String get teamAccountsTiktok => 'حسابات TikTok';

  @override
  String get teamResponsibilityIncludesFuture =>
      'تشمل الحسابات التي تُربط لاحقًا.';

  @override
  String get teamResponsibilityModeLabel => 'الوضع';

  @override
  String get teamResponsibilityFlexible => 'مرن';

  @override
  String get teamResponsibilityStrict => 'صارم';

  @override
  String get teamResponsibilityFlexibleHint =>
      'تُعرض المحادثة أولًا على الأشخاص المذكورين هنا. وإذا لم يستطع أحدهم استلامها تحدّد إعدادات التوزيع من غيرهم يمكنه ذلك.';

  @override
  String get teamResponsibilityStrictHint =>
      'لا تخرج محادثات هذا الحساب عن الأشخاص المذكورين هنا. وإذا لم يستطع أحدهم استلام محادثة تبقى بدون إسناد.';

  @override
  String teamResponsibilityNoAccounts(String accounts) {
    return 'لا توجد $accounts مربوطة بعد.';
  }

  @override
  String get teamResponsibilitySearchAccounts => 'ابحث في الحسابات';

  @override
  String teamResponsibilityNoAccountMatch(String query) {
    return 'لا يوجد حساب يطابق ”$query“.';
  }

  @override
  String get teamResponsibilityNotConnected => 'غير مربوط';

  @override
  String teamResponsibilityChooseAccount(String provider) {
    return 'اختر حسابًا واحدًا على الأقل لـ $provider، أو اختر خيارًا آخر.';
  }

  @override
  String teamResponsibilityRedundantRules(String providers) {
    return 'لدى هذا الفريق أيضًا قواعد لحسابات $providers فردية يغطيها خيار «كل الحسابات» بالفعل. عند حفظ أي تغيير على مسؤولياته ستُزال.';
  }

  @override
  String get teamResponsibilityAccountsLoadFailed =>
      'تعذّر تحميل الحسابات المربوطة.';

  @override
  String get aiSuggestAction => 'اقتراح بالذكاء الاصطناعي';

  @override
  String get aiSuggestGenerating => 'جاري إنشاء الاقتراح…';

  @override
  String get aiSuggestFailed => 'تعذر إنشاء اقتراح';

  @override
  String get aiSuggestRegenerate => 'إعادة الاقتراح';

  @override
  String get aiSuggestNotSentHint => 'لا يُرسل شيء حتى تضغط إرسال.';

  @override
  String get aiSuggestStale => 'المحادثة تغيرت — أعد الاقتراح';

  @override
  String get aiSuggestReady => 'الاقتراح جاهز.';

  @override
  String get aiSuggestUse => 'استخدام الرد';

  @override
  String get aiSuggestUnavailable =>
      'اقتراحات الذكاء الاصطناعي غير متاحة لهذه المحادثة.';

  @override
  String get aiSuggestEmpty =>
      'لم يُرجع الذكاء الاصطناعي ردًا صالحًا للاستخدام. لم يتغير نصك.';

  @override
  String get aiSuggestNotInKb =>
      'لم يتم العثور على إجابة موثوقة في قاعدة المعرفة';

  @override
  String get aiSuggestNotInKbHint =>
      'لا شيء هنا يجيب عن هذا. اكتب الرد بنفسك، أو أضف المعرفة ليجيب في المرة القادمة.';

  @override
  String get aiSuggestAttachmentNeeded =>
      'الاقتراح غير متاح — هذه الرسالة تحتاج مراجعة مرفق';

  @override
  String get aiSuggestNoCustomerMessage => 'لا يوجد ما يُرد عليه بعد';

  @override
  String get aiSuggestNoKnowledgeBase => 'لم يتم إعداد قاعدة معرفة بعد';

  @override
  String get aiSuggestConflict => 'معلومات متعارضة في قاعدة المعرفة';

  @override
  String get aiSuggestConflictHint =>
      'توجد مصدران أو أكثر تجيب عن هذا بشكل مختلف. لا يُقترح شيء حتى تُصحّح أحدهما.';

  @override
  String aiSuggestConflictSources(String sources) {
    return 'المصادر المتعارضة: $sources';
  }

  @override
  String get aiSuggestReplaceTitle => 'استبدال ما كتبته؟';

  @override
  String get aiSuggestReplaceBody =>
      'مربع الكتابة به نص بالفعل. استبدله بالاقتراح، أو أضف الاقتراح أسفله.';

  @override
  String get aiSuggestKeepMine => 'الاحتفاظ بنصي';

  @override
  String get aiSuggestAddBelow => 'إضافة أسفله';

  @override
  String get aiSuggestReplace => 'استبدال';

  @override
  String get aiSuggestDiscard => 'تجاهل';

  @override
  String get aiSuggestHeading => 'اقتراح الذكاء الاصطناعي';

  @override
  String conversationHeaderPhoneSemantics(String phone) {
    return 'الهاتف $phone';
  }

  @override
  String conversationHeaderChannelSemantics(String channel) {
    return 'القناة: $channel';
  }

  @override
  String conversationHeaderAccountSemantics(String account) {
    return 'الحساب: $account';
  }

  @override
  String get teamAssignTitle => 'الإسناد';

  @override
  String get teamAssignBody =>
      'المحادثة تنتمي إلى فريق، والموظف هو من يعمل عليها داخل ذلك الفريق.';

  @override
  String get teamAssignTeamLabel => 'الفريق';

  @override
  String get teamAssignTeamPlaceholder => 'اختر فريقًا';

  @override
  String teamAssignSystemTeamOption(String team) {
    return '$team — كل الموظفين';
  }

  @override
  String get teamAssignNoTeams => 'لا توجد فرق نشطة بعد.';

  @override
  String get teamAssignLoadFailed => 'تعذّر تحميل الفرق.';

  @override
  String get teamAssignTeamChangeNote =>
      'تغيير الفريق يُحرّر الموظف الحالي ومطالبته بالمحادثة.';

  @override
  String get teamAssignWho => 'الموظف';

  @override
  String get teamAssignEmployeePlaceholder => 'اختر موظفًا';

  @override
  String teamAssignEmptyTeam(String team) {
    return 'لا يوجد في $team من يمكن إسناد العمل إليه بعد.';
  }

  @override
  String get teamAssignModeEmployee => 'إسناد إلى موظف محدد';

  @override
  String get teamAssignModeAuto =>
      'إسناد تلقائي — اترك التوجيه يختار من داخل هذا الفريق';

  @override
  String get teamAssignModeUnassigned => 'اتركها دون إسناد';

  @override
  String get teamAssignUnassignedHint =>
      'يبقى الفريق مالكًا للمحادثة. إلغاء إسناد الموظف لا يزيلها من الفريق.';

  @override
  String get teamAssignNote => 'ملاحظة (اختياري)';

  @override
  String get teamAssignSubmit => 'حفظ الإسناد';

  @override
  String get teamAssignFailed => 'تعذّر تغيير الإسناد.';

  @override
  String get teamAssignChooseTeam => 'اختر فريقًا أولًا.';

  @override
  String get teamAssignChooseEmployee =>
      'اختر موظفًا، أو اختر الإسناد التلقائي.';

  @override
  String get teamAssignChange => 'تغيير الإسناد';

  @override
  String teamAssignResultAssigned(String team, String name) {
    return 'تم حفظ الإسناد — $team، $name';
  }

  @override
  String teamAssignResultUnassigned(String team) {
    return 'تم حفظ الإسناد — $team، دون إسناد';
  }

  @override
  String get unassignEmployeeAction => 'إلغاء إسناد الموظف';

  @override
  String unassignEmployeeStays(String team) {
    return 'تبقى مع $team';
  }

  @override
  String unassignEmployeeDone(String team) {
    return 'أُلغي الإسناد — تبقى المحادثة مع $team';
  }

  @override
  String teamUnassignedBadge(String team) {
    return '$team · دون إسناد';
  }

  @override
  String get conversationHeaderUnassigned => 'دون إسناد';

  @override
  String get conversationHeaderNoTeam => 'بلا فريق';

  @override
  String transferTeamDoneAssigned(String team, String name) {
    return 'حُوّلت إلى $team — أُسندت إلى $name';
  }

  @override
  String transferTeamDoneUnassigned(String team) {
    return 'حُوّلت إلى $team — بانتظار موظف من الفريق';
  }

  @override
  String get systemTeamBadge => 'النظام';

  @override
  String get systemTeamMembers => 'كل الموظفين المؤهلين';

  @override
  String get systemTeamNote =>
      'مُدار تلقائيًا. ينتمي إليه كل موظف مؤهل، ويملك الحسابات التي لا يوجد فريق مسؤول عنها صريحًا.';

  @override
  String get teamImpactTitle => 'سيؤدي هذا إلى إعادة توزيع محادثات';

  @override
  String teamImpactAffected(int count, String team) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة نشطة في $team مُسندة إلى من تُزيلهم.',
      many: '$count محادثة نشطة في $team مُسندة إلى من تُزيلهم.',
      few: '$count محادثات نشطة في $team مُسندة إلى من تُزيلهم.',
      two: 'محادثتان نشطتان في $team مُسندتان إلى من تُزيلهم.',
      one: 'محادثة نشطة واحدة في $team مُسندة إلى من تُزيلهم.',
    );
    return '$_temp0';
  }

  @override
  String teamImpactRedistribute(int count) {
    return 'يمكن إعادة توزيع $count منها الآن.';
  }

  @override
  String teamImpactStranded(int count, String team) {
    return 'ستبقى $count منها دون إسناد في $team لعدم وجود بديل مؤهل.';
  }

  @override
  String teamImpactUnstaffed(String team, int count) {
    return 'سيترك هذا التغيير $team بلا أي موظف يمكن إسناد العمل إليه. ستبقى محادثاته النشطة ($count) مع الفريق دون إسناد.';
  }

  @override
  String teamImpactStays(String team) {
    return 'تبقى المحادثات مع $team، ولا تنتقل مع الموظف إلى فريق آخر أبدًا.';
  }

  @override
  String get teamImpactConfirm => 'احفظ وأعد التوزيع';

  @override
  String get markersSectionTitle => 'العلامات';

  @override
  String get markersSectionHint =>
      'توصف المحادثة لسير عمل الفريق، ولا تغير حالة المحادثة.';

  @override
  String get markersEveryone => 'الجميع';

  @override
  String get markersAdd => 'إضافة علامة';

  @override
  String get markersPickerTitle => 'إضافة علامة';

  @override
  String get markersPickerEmpty => 'لا توجد علامات متاحة لك بعد.';

  @override
  String get markersApplied => 'تم وضع العلامة.';

  @override
  String get markersRemoved => 'تمت إزالة العلامة.';

  @override
  String markersRemoveOne(String label) {
    return 'إزالة $label';
  }

  @override
  String get markersArchived => 'علامة مؤرشفة';

  @override
  String get markersFailed => 'تعذّر تحديث العلامة.';

  @override
  String get markersForbidden => 'ليست لديك صلاحية تغيير العلامات.';

  @override
  String get markersLoadFailed => 'تعذّر تحميل العلامات.';

  @override
  String markerChipSemantics(String label) {
    return 'علامة: $label';
  }

  @override
  String primaryMarkerApplied(String label) {
    return '$label — موضوعة';
  }

  @override
  String primaryMarkerNotApplied(String label) {
    return '$label — غير موضوعة';
  }

  @override
  String markerHistoryApplied(String label) {
    return 'تم وضع العلامة «$label»';
  }

  @override
  String markerHistoryRemoved(String label) {
    return 'تمت إزالة العلامة «$label»';
  }

  @override
  String get confirmSaleActionHint =>
      'يسجّل شراء العميل. لا يغيّر حالة المحادثة.';

  @override
  String get entryTeamsTitle => 'توجيه الرسائل الواردة';

  @override
  String get entryTeamsBody =>
      'إلى أين تُرسل الرسالة الواردة على كل حساب. يمكن أن يغذّي الحساب أكثر من فريق، وتبقى كل محادثة لفريق واحد.';

  @override
  String get entryTeamsNewOnly =>
      'هذا يغيّر مكان دخول المحادثات الجديدة. المحادثات الموجودة تبقى مع فريقها.';

  @override
  String get entryTeamsLive => 'نشط';

  @override
  String get entryTeamsNotLive => 'غير نشط';

  @override
  String get entryTeamsNotConfigured => 'غير مُعدّ';

  @override
  String entryTeamsNotConfiguredHint(String team) {
    return 'لا توجد قاعدة توجّه هذا الحساب. تذهب محادثاته إلى $team حتى تختار فريقًا.';
  }

  @override
  String entryTeamsNotConfiguredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حساب غير مُعدّ',
      many: '$count حسابًا غير مُعدّ',
      few: '$count حسابات غير مُعدّة',
      two: 'حسابان غير مُعدّين',
      one: 'حساب واحد غير مُعدّ',
    );
    return '$_temp0';
  }

  @override
  String get entryTeamsInherited => 'من قاعدة القناة';

  @override
  String get entryTeamsExplicit => 'محدد هنا';

  @override
  String get entryTeamsInheritHint =>
      'يتبع قاعدة القناة، أو فريق النظام إن لم تغطّه أي قاعدة.';

  @override
  String get entryTeamsSaved => 'تم تحديث فريق الاستقبال';

  @override
  String get entryTeamsSaveFailed => 'تعذّر تغيير فريق الاستقبال.';

  @override
  String get entryTeamsNoConnections => 'لا توجد حسابات مربوطة بعد.';

  @override
  String get entryTeamsLoadFailed => 'تعذّر تحميل توجيه الرسائل الواردة.';

  @override
  String get entryTeamsRoutableNone =>
      'لا يوجد في هذا الفريق من يمكن إسناد العمل إليه';

  @override
  String get entryTeamsSystemTeamNote => 'فريق النظام — كل الموظفين المؤهلين';

  @override
  String get entryTeamsNotAvailable => 'توجيه الرسائل الواردة غير متاح لحسابك.';

  @override
  String get entryTeamsForbidden =>
      'ليست لديك صلاحية تغيير توجيه الرسائل الواردة.';

  @override
  String get teamIncomingLabel => 'الوارد';

  @override
  String teamIncomingAccountSemantics(String channel, String account) {
    return 'حساب $channel: $account';
  }

  @override
  String teamIncomingMoreSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حساب آخر',
      many: '$count حسابًا آخر',
      few: '$count حسابات أخرى',
      two: 'حسابان آخران',
      one: 'حساب آخر',
    );
    return '$_temp0';
  }

  @override
  String get entryTeamsReceivingTeams => 'الفرق المستقبِلة';

  @override
  String entryTeamsTeamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فريق',
      many: '$count فريقًا',
      few: '$count فرق',
      two: 'فريقان',
      one: 'فريق واحد',
    );
    return '$_temp0';
  }

  @override
  String entryTeamsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيستقبل $count فريق المحادثات الجديدة',
      many: 'سيستقبل $count فريقًا المحادثات الجديدة',
      few: 'ستستقبل $count فرق المحادثات الجديدة',
      two: 'سيستقبل فريقان المحادثات الجديدة',
      one: 'سيستقبل فريق واحد المحادثات الجديدة',
    );
    return '$_temp0';
  }

  @override
  String get entryTeamsInheritedCaption =>
      'اختارتها قاعدة القناة. اختر فرقًا هنا لتحديد فرق هذا الحساب.';

  @override
  String entryTeamsInheritedChip(String team) {
    return '$team — من قاعدة القناة';
  }

  @override
  String entryTeamsSelectedChip(String team) {
    return '$team — يستقبل المحادثات الجديدة';
  }

  @override
  String get customStatesSection => 'حالات مخصصة';

  @override
  String get customStateCreateAction => 'إنشاء حالة مخصصة';

  @override
  String get customStateCreateTitle => 'حالة محادثة جديدة';

  @override
  String get customStateCreateBody =>
      'الكلمة التي يستخدمها فريقك لهذا النوع من المحادثات.';

  @override
  String get customStateName => 'الاسم';

  @override
  String get customStateNameRequired => 'اكتب اسمًا للحالة.';

  @override
  String get customStateBaseStatus => 'تعمل كـ';

  @override
  String get customStateBaseStatusHint =>
      'الحالة الأساسية التي تمثلها هذه الحالة. هي ما يحدد سلوك النظام — أوقات الاستجابة وعدادات صندوق الوارد والتوزيع — ولا يمكن تغييرها لاحقًا.';

  @override
  String get customStateColor => 'اللون';

  @override
  String customStateColorOption(String color) {
    return 'اللون $color';
  }

  @override
  String get customStatePreview => 'معاينة';

  @override
  String get customStatePreviewPlaceholder => 'حالتك';

  @override
  String get customStateCreate => 'إنشاء وتطبيق';

  @override
  String get customStateCreating => 'جارٍ الإنشاء…';

  @override
  String get customStateCreateFailed => 'تعذّر إنشاء الحالة.';

  @override
  String get customStateManage => 'إدارة';

  @override
  String get customStateManageTitle => 'حالات المحادثات';

  @override
  String get customStateManageBody =>
      'كلماتك الخاصة لوصف موضع المحادثة. كل حالة تقع فوق حالة أساسية، وهي ما يستمر باقي النظام في قراءته.';

  @override
  String get customStatesEmpty => 'لا توجد حالات مخصصة بعد.';

  @override
  String get customStateEditTitle => 'تعديل الحالة';

  @override
  String get customStateEditAction => 'تعديل';

  @override
  String get customStateSaved => 'تم الحفظ.';

  @override
  String get customStateUpdateFailed => 'تعذّر حفظ هذا التغيير.';

  @override
  String get customStateArchive => 'أرشفة';

  @override
  String customStateArchiveTitle(String label) {
    return 'أرشفة «$label»؟';
  }

  @override
  String get customStateArchiveExplained =>
      'الأرشفة تُبقي الحالة على المحادثات الموجودة فيها بالفعل، وتمنع اختيارها لمحادثات جديدة.';

  @override
  String get customStateArchived => 'تمت أرشفة الحالة.';

  @override
  String customStateInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'غير مستخدمة',
    );
    return '$_temp0';
  }

  @override
  String get customStatesLoadFailed => 'تعذّر تحميل الحالات المخصصة.';

  @override
  String get customStateForbidden => 'ليست لديك صلاحية إدارة حالات المحادثات.';

  @override
  String get customersSearchHint => 'ابحث عن عميل بالاسم أو رقم الهاتف';

  @override
  String get customersSearchClear => 'مسح البحث';

  @override
  String get lifecycleUnknown => 'غير معروف';

  @override
  String get lifecycleNewCustomer => 'عميل جديد';

  @override
  String get lifecycleProspect => 'عميل محتمل';

  @override
  String get lifecycleExistingCustomer => 'عميل حالي';

  @override
  String get lifecycleRepeatBuyer => 'مشترٍ متكرر';

  @override
  String get customerQuickCopy => 'نسخ الرقم';

  @override
  String get customerQuickEdit => 'تعديل';

  @override
  String get customerSectionBasic => 'المعلومات الأساسية';

  @override
  String get customerSectionChannels => 'القنوات';

  @override
  String get customerSectionInsights => 'رؤى العميل';

  @override
  String get customerSectionPurchases => 'المشتريات والطلبات';

  @override
  String get customerSectionConversations => 'المحادثات';

  @override
  String get customerNoContactDetails => 'لا توجد بيانات تواصل بعد.';

  @override
  String get moreTabTeamMarkers => 'علامات الفرق';

  @override
  String get statesLifecycleNote =>
      'تغير هذه حالة المحادثة الفعلية — مفتوحة أم في الانتظار أم منتهية.';

  @override
  String get statesSystemSection => 'الحالات الأساسية';

  @override
  String get statesCustomSection => 'حالاتك';

  @override
  String get statesAddState => 'إضافة حالة';

  @override
  String get statesShowArchived => 'عرض المؤرشفة';

  @override
  String get statesHideArchived => 'إخفاء المؤرشفة';

  @override
  String get statesHide => 'إخفاء';

  @override
  String get statesShow => 'إظهار';

  @override
  String get statesHidden => 'مخفية';

  @override
  String get statesRename => 'إعادة تسمية';

  @override
  String statesRenameTitle(String name) {
    return 'إعادة تسمية «$name»';
  }

  @override
  String statesDefaultName(String name) {
    return 'الافتراضي: $name';
  }

  @override
  String get statesRestoreDefaultName => 'استعادة الاسم الافتراضي';

  @override
  String get statesSystemExplained =>
      'إخفاء الحالة الأساسية يزيلها من قوائم اختيار الحالة فقط، وتبقى عاملة في كل ما عدا ذلك: المحادثات الموجودة فيها تحتفظ بها، والأتمتة تستخدمها، والتقارير تحسبها. يجب أن تبقى طريقة واحدة لإنهاء المحادثة وأخرى لإعادة فتحها ظاهرتين.';

  @override
  String get statesRenameExplained =>
      'إعادة تسمية الحالة الأساسية تغيّر الكلمة التي يقرأها فريقك فقط. تبقى المحادثة على الحالة الأساسية نفسها، فلا تتأثر أوقات الاستجابة ولا التوزيع ولا التصفية ولا التقارير، وتبقى لكل مؤسسة أخرى أسماؤها.';

  @override
  String get statesRestore => 'استعادة';

  @override
  String get statesArchived => 'مؤرشفة';

  @override
  String get statesEmpty =>
      'لا توجد حالات مخصصة بعد. أنشئ واحدة من قائمة حالة المحادثة أو من هنا.';

  @override
  String get statesCreate => 'إنشاء';

  @override
  String get statesResolveSection => 'من يمكنه الإنهاء';

  @override
  String get statesResolveBody =>
      'افتراضيًا يمكن لكل من يغير الحالة أن ينهي المحادثة. اختر فرقًا لتقييد ذلك بالمحادثات التي تملكها هذه الفرق — والمعيار دائمًا الفريق المالك لا فريق من يعمل عليها.';

  @override
  String get statesResolveNoRestriction => 'بلا قيد';

  @override
  String get statesResolveNoRestrictionBody =>
      'يمكن لكل الفرق إنهاء المحادثات وفق أذونات الأدوار المعتادة.';

  @override
  String get statesResolveRestrictedBody =>
      'لا يمكن إنهاء أو إغلاق إلا المحادثات التي تملكها الفرق المحددة. إعادة الفتح غير مقيدة أبدًا، والمحادثات بلا فريق مالك غير متأثرة.';

  @override
  String get statesResolveGlobalTeam => 'العام';

  @override
  String get statesResolveArchivedTeam => 'مؤرشف';

  @override
  String get statesResolveClear => 'إلغاء القيد';

  @override
  String get markersShowArchived => 'عرض المؤرشفة';

  @override
  String get markersHideArchived => 'إخفاء المؤرشفة';

  @override
  String get markersArchivedNote =>
      'العلامات المؤرشفة تبقى على المحادثات التي تحملها وتبقى في السجل. لا تُعرض للمحادثات الجديدة، والاسم يعود متاحًا للاستخدام.';

  @override
  String get markersEmpty => 'لا توجد علامات بعد.';

  @override
  String get markersEmptyHint => 'أضف واحدة لتتمكن الفرق من تصنيف المحادثات.';

  @override
  String get markersPrimaryBadge => 'الزر الرئيسي';

  @override
  String markersInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get markersInUseNone => 'لم تُستخدم بعد';

  @override
  String get markersCreateTitle => 'علامة جديدة';

  @override
  String get markersCreateBody => 'كلمة يستخدمها أحد فرقك لتصنيف المحادثات.';

  @override
  String get markersEditTitle => 'تعديل العلامة';

  @override
  String get markersNamePlaceholder => 'تم البيع';

  @override
  String get markersNameRequired => 'اكتب اسم العلامة.';

  @override
  String get markersScopeLabel => 'من يستخدمها';

  @override
  String get markersScopeTeam => 'فريق واحد';

  @override
  String get markersTeamRequired => 'اختر فريقًا.';

  @override
  String get markersTeamPlaceholder => 'اختر فريقًا';

  @override
  String get markersPrimaryLabel => 'اعرضها كزر المحادثة الرئيسي لهذا الفريق';

  @override
  String get markersPrimaryLabelGlobal => 'استخدمها كزر المحادثة الافتراضي';

  @override
  String get markersPrimaryHint =>
      'واحدة لكل فريق. اختيار أخرى يستبدل الزر الرئيسي الحالي لهذا الفريق.';

  @override
  String get markersCreated => 'تمت إضافة العلامة.';

  @override
  String get markersUpdated => 'تم حفظ العلامة.';

  @override
  String get markersArchivedToast => 'تمت أرشفة العلامة.';

  @override
  String get markersRestoredToast => 'تمت استعادة العلامة.';

  @override
  String get markersNoTeamsForScope => 'لا توجد فرق نشطة بعد.';

  @override
  String get teamWorkflowTitle => 'سير عمل الفريق';

  @override
  String get teamWorkflowSubtitle =>
      'مبني على ملكية الفريق المسجلة، لا على من يملك المحادثة اليوم. كل رقم يعد المحادثات التي أُسندت للفريق في هذه المدة.';

  @override
  String get teamWorkflowCoverageComplete =>
      'كل محادثة في هذه المدة لها فريق مسجل.';

  @override
  String teamWorkflowCoveragePartial(int count, int total, String label) {
    return '$count من $total محادثة في هذه المدة بلا فريق مسجل، وتُعرض باسم $label بدلاً من إسنادها لأحد.';
  }

  @override
  String teamWorkflowHistoryFrom(String date) {
    return 'تاريخ الفرق يبدأ $date.';
  }

  @override
  String get teamWorkflowNoHistory =>
      'لم تُسجل أي ملكية فريق بعد، فلا شيء لعرضه.';

  @override
  String get teamWorkflowEmpty => 'لا نشاط للفرق في هذه المدة.';

  @override
  String get teamWorkflowTeamsTitle => 'أداء الفرق';

  @override
  String get teamWorkflowReceived => 'استلم';

  @override
  String get teamWorkflowReplied => 'رد';

  @override
  String get teamWorkflowResolved => 'أنهى';

  @override
  String get teamWorkflowMarked => 'وُسم';

  @override
  String get teamWorkflowTransferredAway => 'حُوّل';

  @override
  String get teamWorkflowCustomers => 'عملاء';

  @override
  String get teamWorkflowChannels => 'القناة إلى الفريق';

  @override
  String get teamWorkflowChannelsHint =>
      'من أين دخلت محادثات كل قناة إلى سير العمل.';

  @override
  String get teamWorkflowMarkers => 'الوسوم المستخدمة';

  @override
  String get teamWorkflowMarkersHint =>
      'مجمعة حسب الاسم المسجل وقت الاستخدام، فلا تغير إعادة التسمية الماضي.';

  @override
  String teamWorkflowMarkerApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'طُبّق $count مرة',
      many: 'طُبّق $count مرة',
      few: 'طُبّق $count مرات',
      two: 'طُبّق مرتين',
      one: 'طُبّق مرة واحدة',
      zero: 'لم يُطبّق',
    );
    return '$_temp0';
  }

  @override
  String get teamWorkflowTransitions => 'التحويل بين الفرق';

  @override
  String teamWorkflowTransitionSemantics(String from, String to, int count) {
    return 'من $from إلى $to: $count';
  }

  @override
  String get teamWorkflowResolution => 'الإنهاء';

  @override
  String get teamWorkflowUndone => 'أُلغي';

  @override
  String get teamWorkflowReopened => 'أُعيد فتحه';

  @override
  String get teamWorkflowResolutionHint =>
      'يُعدّ الإلغاء وإعادة الفتح كل على حدة: الأول يعني أن الإنهاء كان خطأ، والثاني أن العميل عاد.';

  @override
  String get teamWorkflowNothingRecorded => 'لا شيء مسجل في هذه المدة.';

  @override
  String get loginDeviceLimitReachedError =>
      'لا يمكن تسجيل الدخول لأن الحساب وصل للحد الأقصى للأجهزة المسموح بها. يرجى التواصل مع مسؤول الحساب لإضافة جهاز جديد أو إلغاء صلاحية أحد الأجهزة الحالية.';

  @override
  String get receivedBreakdownTitle => 'تفاصيل المستلمة';

  @override
  String receivedBreakdownFor(String name, String n) {
    return 'تفاصيل المستلمة لـ $name: $n';
  }

  @override
  String get receivedBreakdownStill => 'لا تزال مع الموظف';

  @override
  String get receivedBreakdownElsewhere => 'تم إسنادها لموظف آخر';

  @override
  String get receivedBreakdownUnassigned => 'غير مسندة حاليًا';

  @override
  String get receivedBreakdownTotal => 'المستلمة في هذه الفترة';

  @override
  String get receivedBreakdownHint =>
      '«المستلمة» تعدّ عمليات الإسناد خلال الفترة المحددة، لذا قد لا تكون بعضها في صندوق وارد هذا الموظف الآن.';

  @override
  String get repliedBreakdownTitle => 'تفاصيل المستلمة والرد';

  @override
  String repliedBreakdownFor(String name, String n) {
    return 'تفاصيل المستلمة والرد لـ $name: $n تم الرد عليها';
  }

  @override
  String repliedBreakdownOutOf(String n) {
    return 'من أصل $n محادثة مستلمة:';
  }

  @override
  String get repliedBreakdownPersonally => 'رد عليها الموظف فعليًا';

  @override
  String get repliedBreakdownOfUnreplied =>
      'من المحادثات التي لم يرد عليها الموظف:';

  @override
  String get repliedBreakdownNeedsTheirReply => 'تحتاج رده الآن';

  @override
  String get repliedBreakdownElsewhere => 'أعيد إسنادها لموظف آخر';

  @override
  String get repliedBreakdownUnassigned => 'أصبحت غير مسندة';

  @override
  String get repliedBreakdownExpired => 'انتهت نافذة الرد';

  @override
  String get repliedBreakdownHandled => 'تم التعامل معها بدون رده';

  @override
  String get repliedBreakdownHandledAcknowledged => 'لا تحتاج إلى رد';

  @override
  String get repliedBreakdownHandledReplied => 'تم إرسال رد بالفعل';

  @override
  String get repliedBreakdownHandledClosed => 'مغلقة، أو لا ينتظر فيها أحد';

  @override
  String get repliedBreakdownLiveNow => 'تحتاج ردًا الآن ضمن المجموعة كلها';

  @override
  String get repliedBreakdownLiveHint =>
      'رقم لحظي، لذا قد يتضمن محادثات رد عليها الموظف من قبل ثم عاد العميل وأرسل رسالة جديدة.';
}
