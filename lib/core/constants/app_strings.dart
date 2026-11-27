/// [AppStrings] holds all Arabic UI strings, headings, subtitles, and labels.
///
/// SOLID Principle: Single Responsibility Principle (SRP)
/// Centralizes all user-facing text strings for localization and consistency.
class AppStrings {
  // App Branding
  static const String appName = 'حِسبَتك';
  static const String appTagline = 'المحفظة الذكية وإدارة المصاريف بدون إنترنت';
  static const String appSubTagline = 'خصوصية تامة • مزامنة فورية عند الطلب';
  static const String appVersion = 'الإصدار 1.0.0';
  static const String encryptedLocal = 'بياناتك مشفرة ومحفوظة محلياً 100% 🔒';
  static const String offlineReady = 'مستعد بدون اتصال';
  static const String offlineActive = 'وضع عدم الاتصال نشط';
  static const String syncedLocally = 'تمت المزامنة محلياً بنجاح (☁️✓)';
  static const String safeRecord = 'سجل آمن 100%';
  static const String offlineWorks = 'يعمل دون اتصال ☁️✓';

  // Onboarding Screen
  static const String onboardingSkip = 'تخطي';
  static const String onboardingNext = 'التالي';
  static const String onboardingStart = 'ابدأ الآن';
  static const String onboardingSafeOffline = 'آمن ومحلي 100% • بدون إنترنت';
  static const String onboardingAppTour = 'جولة تعريفية بالتطبيق';
  static const String onboardingAppTourSub =
      'تعرف على ميزات حِسبَتك وتقسيم المصاريف';

  // Slide 1: Budget & Personal Expenses
  static const String onboardingSlide1Tag = 'تحكم ذكي بميزانيتك';
  static const String onboardingSlide1Title =
      'إدارة المصاريف والميزانية الشخصية';
  static const String onboardingSlide1Subtitle =
      'سجّل نفقاتك اليومية بدقة وراقب ميزانيتك عبر تقارير ورسوم بيانية ذكية فورية تساعدك على الادخار بكل سهولة.';
  static const String onboardingSlide1Feature1 = 'تصنيفات نفقات مرنة وشاملة';
  static const String onboardingSlide1Feature2 = 'متابعة حية للحد الشهري';
  static const String onboardingSlide1Feature3 = 'رسوم بيانية توضح نمط صرفك';

  // Slide 2: Groups & Bill Splitting
  static const String onboardingSlide2Tag = 'تقسيم فواتير المجموعات';
  static const String onboardingSlide2Title = 'قسّم الفواتير والرحلات بإنصاف';
  static const String onboardingSlide2Subtitle =
      'احسب نصيب كل شخص تلقائياً في السكن، الرحلات، أو المناسبات، وتخلّص من الحرج والمطالبات المالية المعقدة بنقرة واحدة.';
  static const String onboardingSlide2Feature1 =
      'حساب فوري: لك وعليك في ذمة الآخرين';
  static const String onboardingSlide2Feature2 = 'تقسيم عادل، نسبي أو مخصص';
  static const String onboardingSlide2Feature3 =
      'تسوية الديون وتصفية الحسابات بسهولة';

  // Slide 3: 100% Offline & Private
  static const String onboardingSlide3Tag = 'خصوصية وتشفير كامل';
  static const String onboardingSlide3Title =
      'يعمل بدون إنترنت • بياناتك في أمان تام';
  static const String onboardingSlide3Subtitle =
      'بياناتك المالية ملكك أنت وحدك! لا حاجة لإنشاء حساب أو اتصال بالإنترنت، مع تشفير محلي آمن وقفل بالبصمة وFace ID.';
  static const String onboardingSlide3Feature1 =
      'أوفلاين بالكامل بدون خوادم خارجية';
  static const String onboardingSlide3Feature2 =
      'بياناتك مشفرة ومحفوظة على جهازك';
  static const String onboardingSlide3Feature3 =
      'حماية بالبصمة والتعرف على الوجه';

  // Slide 4: Online Features & Cloud Sync
  static const String onboardingSlide4Tag = 'مزامنة ونسخ سحابي';
  static const String onboardingSlide4Title =
      'مزامنة سحابية فورية ومشاركة أونلاين';
  static const String onboardingSlide4Subtitle =
      'استمتع بأفضل ما في العالمين! سجّل نفقاتك بحرية أوفلاين، وفور توفر الإنترنت يمكنك مزامنة فواتير المجموعات ونسخ بياناتك سحابياً بأمان تام.';
  static const String onboardingSlide4Feature1 =
      'مزامنة ذكية وتلقائية عند عودة الاتصال';
  static const String onboardingSlide4Feature2 =
      'نسخ احتياطي سحابي مشفر لحماية سجلاتك';
  static const String onboardingSlide4Feature3 =
      'تحديث فوري لأرصدة وحسابات المجموعات';

  // Auth & Connection Modes
  static const String welcomeBack = 'مرحباً بك مجدداً 👋';
  static const String loginSubtitle =
      'سجّل دخولك لمتابعة ميزانيتك ومصاريف مجموعاتك';
  static const String createAccountTitle = 'إنشاء حساب جديد ✨';
  static const String createAccountSubtitle =
      'انضم إلى حِسبَتك وتحكّم بمصاريفك بذكاء وسهولة';
  static const String connectionMode = 'طريقة العمل والاتصال';
  static const String offlineMode = 'وضع عدم الاتصال (أوفلاين)';
  static const String offlineModeShort = 'أوفلاين • محلي';
  static const String offlineModeDesc =
      'محلي 100% • مشفر على هاتفك • بدون إنترنت';
  static const String onlineMode = 'وضع السحابة (أونلاين)';
  static const String onlineModeShort = 'أونلاين • سحابي';
  static const String onlineModeDesc =
      'مزامنة فورية • نسخ سحابي • مشاركة المجموعات';
  static const String loginWithOffline = 'المتابعة دون اتصال (حساب محلي)';
  static const String quickOfflineAccess = 'دخول فوري بحساب محلي ⚡';
  static const String loginOnline = 'تسجيل الدخول السحابي';
  static const String signupOnline = 'إنشاء حساب ومتابعة';
  static const String createLocalVault = 'إنشاء خزينة محلية أوفلاين';
  static const String emailOrPhoneLabel = 'البريد الإلكتروني أو رقم الهاتف';
  static const String emailOrPhoneHint = 'example@mail.com أو 770000000';
  static const String passwordLabel = 'كلمة المرور';
  static const String passwordHint = '••••••••';
  static const String confirmPasswordLabel = 'تأكيد كلمة المرور';
  static const String confirmPasswordHint = '••••••••';
  static const String localUsernameLabel = 'اسم الحساب المحلي (اختياري)';
  static const String localUsernameHint = 'مثال: محفظتي الشخصية';
  static const String rememberMe = 'تذكرني على هذا الجهاز';
  static const String forgotPassword = 'نسيت كلمة المرور؟';
  static const String dontHaveAccount = 'ليس لديك حساب؟';
  static const String alreadyHaveAccount = 'لديك حساب بالفعل؟';
  static const String createNewAccount = 'إنشاء حساب جديد';
  static const String loginNow = 'تسجيل الدخول';
  static const String orContinueWith = 'أو المتابعة السريعة عبر';
  static const String continueWithGoogle = 'المتابعة عبر Google';
  static const String continueWithApple = 'المتابعة عبر Apple';
  static const String termsAgreement =
      'أوافق على شروط الاستخدام وسياسة الخصوصية المشفرة';
  static const String offlineTrustBadge =
      'بياناتك ملكك أنت وحدك! لا خوادم، لا تتبع، ولا وصول خارجي.';
  static const String onlineSyncBadge =
      'مزامنة مشفرة من طرف لطرف مع خوادم حِسبَتك السحابية.';
  static const String continueOfflineAlternative =
      'أو المتابعة مباشرة في الوضع المحلي أوفلاين';

  // Profile Setup Screen
  static const String stepOne = 'الخطوة الأولى للتحكم بمصاريفك';
  static const String setupWorkspaceTitle = 'إعداد مساحة عملك';
  static const String setupWorkspaceSubtitle =
      'ابدأ بتنظيم مصاريفك وتقسيم الفواتير مع أصدقائك بخصوصية تامة ودون الحاجة لاتصال بالإنترنت.';
  static const String localAvatar = 'الصورة الرمزية المحلية';
  static const String fullNameLabel = 'الاسم الكريم';
  static const String phoneNumberLabel = 'رقم الهاتف';
  static const String defaultUserName = 'مستخدم حسبتك';
  static const String defaultUserEmail = 'tariq.mansour@offline.local';
  static const String defaultCurrencyLabel = 'العملة الافتراضية لمصروفاتك';
  static const String currencyYER = 'ريال يمني (YER)';
  static const String currencySAR = 'ريال سعودي (SAR)';
  static const String currencyAED = 'درهم إماراتي (AED)';
  static const String currencyKWD = 'دينار كويتي (KWD)';
  static const String currencyUSD = 'دولار أمريكي (USD)';
  static const String biometricProtection = 'حماية بالبصمة / Face ID';
  static const String biometricSubtitle = 'قفل التطبيق عند مغادرته';
  static const String startNow = 'إبدأ الآن';
  static const String noAccountNeeded =
      '🔒 لا يلزم إنشاء حساب، بياناتك ملكك وتُحفظ على جهازك فقط';

  // Home Screen
  static const String goodMorning = 'صباح الخير،';
  static const String homeAndBudget = 'الرئيسية والميزانية';
  static const String totalAvailableBudget = 'إجمالي الميزانية المتاحة';
  static const String thisMonthTrending = '+2,400 ر.س هذا الشهر';
  static const String spentLabel = 'المصروف:';
  static const String maxLimitLabel = 'الحد الأقصى:';
  static const String remainingPercentMonth = 'متبقي 74.2% للشهر';
  static const String liveUpdate = 'تحديث فوري';
  static const String monthlyExpenseDistribution = 'توزيع النفقات الشهرية';
  static const String june2024 = 'يونيو 2024';
  static const String walletAiTitle = 'ذكاء حسبتك';
  static const String walletAiDescription =
      'وفرت 15% مقارنة بنفس الفترة الشهر الماضي! استمر على هذا المعدل لتصل لهدف ادخار 3,000 ر.س.';
  static const String recentTransactions = 'آخر الحركات المالية';
  static const String noTransactions = 'لا توجد حركات مالية';
  static const String viewAll = 'عرض الكل';
  static const String budgetUnderControl = 'ميزانيتك تحت السيطرة دائماً!';
  static const String budgetControlSub =
      'سجل العمليات المحلية يتقدم بسلاسة بدون الحاجة للإنترنت.';

  // Groups Screen
  static const String groupsAndSplits = 'المجموعات والتقسيم';
  static const String groupsSharedExpenses =
      'المجموعات والمصاريف المشتركة\nمتابعة دقيقة للذمم والحسابات الجماعية';
  static const String exportPdf = 'تصدير PDF';
  static const String totalBalanceSummary = 'ملخص الرصيد الإجمالي';
  static const String updatedLive = 'مُحدّث فورياً';
  static const String owesYou = 'لك في ذمة الآخرين';
  static const String youOwe = 'عليك للآخرين';
  static const String fromPersons = 'من شخصين';
  static const String toPersons = 'لشخص واحد';
  static const String netPosition = 'صافي الموقف المالي:';
  static const String netPositive = '+270 ر.س (موجب)';
  static const String activeGroups = 'المجموعات النشطة';
  static const String threeActiveGroups = '3 مجموعات نشطة';
  static const String groupWork = 'زملاء العمل';
  static const String groupYouthHome = 'سكن الشباب';
  static const String groupAbhaTrip = 'رحلة أبها';
  static const String newGroup = 'مجموعة جديدة';
  static const String groupMembersAndSettlements = 'أعضاء المجموعة والتسويات';
  static const String settleAccount = 'تسوية الحساب';
  static const String youOweHer = 'أنتَ مَدين بمبلغ';
  static const String heOwesYou = 'يَدين لك بمبلغ';
  static const String balancedAccount = 'الحساب متوازن (0 ر.س)';
  static const String addSharedBill = 'إنشاء فاتورة مشتركة للمجموعة';
  static const String automaticSyncNote =
      'يتم حفظ العمليات ومزامنتها تلقائياً مع المحفظة';
  static const String createNewGroup = 'إنشاء مجموعة جديدة';
  static const String groupName = 'اسم المجموعة';
  static const String groupNameHint = 'مثال: رحلة إسطنبول، مصاريف الشقة';
  static const String groupType = 'نوع المجموعة';
  static const String groupTypeWork = 'العمل';
  static const String groupTypeHome = 'السكن';
  static const String groupTypeTrip = 'رحلة';
  static const String groupTypeOther = 'أخرى';
  static const String groupMembers = 'أعضاء المجموعة';
  static const String addMember = 'إضافة العضو';
  static const String addMemberHint = 'أدخل اسم العضو ثم اضغط إضافة';
  static const String createGroupAction = 'حفظ وإنشاء المجموعة';
  static const String noMembersInGroup = 'لا يوجد أعضاء في هذه المجموعة بعد';
  static const String noMembersInGroupDesc =
      'أضف أعضاء لبدء تسجيل المصاريف المشتركة وتقسيمها بسهولة';
  static const String addFirstMember = 'إضافة أول عضو للمجموعة';
  static const String addMemberToGroupTitle = 'إضافة عضو للمجموعة';
  static const String memberNameLabel = 'اسم العضو';
  static const String memberNameHint = 'مثال: محمد الغامدي';
  static const String memberAddedSuccess = 'تمت إضافة العضو بنجاح!';
  static const String groupCreatedSuccess = 'تم إنشاء المجموعة بنجاح!';

  // Members Screen
  static const String membersNavTitle = 'الأعضاء';
  static const String membersScreenTitle = 'أعضاء المجموعات';
  static const String membersScreenSubtitle =
      'دليل شامل لجميع أعضاء المجموعات وحساباتهم المشتركة';
  static const String allMembersTab = 'كافة الأعضاء';
  static const String searchMembersHint = 'بحث بالاسم عن أي عضو...';
  static const String totalMembersStat = 'إجمالي الأعضاء';
  static const String uniqueMembersStat = 'عضو مسجل';
  static const String groupsCoveredStat = 'المجموعات النشطة';
  static const String netReceivablesStat = 'صافي المستحقات';
  static const String filterAllMembers = 'الكل';
  static const String filterOwesYou = 'يَدين لك';
  static const String filterYouOwe = 'عليك له';
  static const String filterBalanced = 'متوازن';
  static const String addToAnotherGroup = 'إضافة لمجموعة أخرى';
  static const String addToAnotherGroupTitle = 'إضافة العضو لمجموعة';
  static const String currentJoinedGroups = 'المجموعات الحالية:';
  static const String selectGroupToJoin = 'اختر مجموعة جديدة لإضافته إليها:';
  static const String confirmAddToGroup = 'تأكيد الإضافة للمجموعة';
  static const String memberAlreadyInAll = 'العضو موجود في كافة المجموعات ✓';
  static const String memberAddedToGroupSuccess =
      'تمت إضافة العضو للمجموعة بنجاح!';
  static const String addNewMemberQuick = 'عضو جديد';
  static const String addNewMemberTitle = 'إضافة عضو جديد لمجموعة';
  static const String selectGroupForNewMember =
      'اختر المجموعة التي سينضم إليها:';
  static const String noMembersFoundTitle = 'لم يتم العثور على أعضاء';
  static const String noMembersFoundDesc =
      'جرب البحث باسم آخر أو أضف عضواً جديداً لأي مجموعة.';
  static const String noGroupsAvailableForMember =
      'لا توجد مجموعات أخرى لإضافة العضو إليها.';

  // Add & Split Expense Screen
  static const String addNewTransaction = 'إضافة عملية جديدة';
  static const String sharedBill = 'فاتورة مشتركة';
  static const String personalExpense = 'مصروف شخصي';
  static const String requiredSplitAmount = 'المبلغ المطلوب تقسيمه';
  static const String splitMethod = 'طريقة التوزيع';
  static const String splitEqually = 'بالتساوي';
  static const String splitByPercentage = 'بالنسبة %';
  static const String splitCustom = 'مخصص';
  static const String saveOffline = 'حفظ محلياً دون اتصال 💾';
  static const String save = 'حفظ';
  static const String readyForSyncFooter =
      '● جاهز للمزامنة فور عودة الاتصال بشبكة الإنترنت';

  // Settings Screen
  static const String settingsAndPreferences = 'الإعدادات والتفضيلات';
  static const String generalSettings = 'الإعدادات العامة';
  static const String aboutApp = 'حول التطبيق';
  static const String others = "أخرى";
  static const String logout = "تسجيل الخروج";
  static const String logoutConfirmTitle = "تأكيد تسجيل الخروج";
  static const String logoutConfirmMessage =
      "هل أنت متأكد من رغبتك في تسجيل الخروج؟ بياناتك وسجلاتك المالية محفوظة بأمان على جهازك.";
  static const String darkMode = 'الوضع الليلي';
  static const String darkModeSub = 'تخصيص الواجهة للأوقات المظلمة';
  static const String appLanguage = 'لغة التطبيق';
  static const String appLanguageSub = 'لغة النصوص والتقارير الرقمية';
  static const String languageArabic = 'العربية (Arabic)';
  static const String mainCurrency = 'العملة الرئيسية';
  static const String mainCurrencySub = 'تعتمد لجميع العمليات والتقسيمات';
  static const String budgetAlerts = 'تنبيهات تجاوز الميزانية';
  static const String budgetAlertsSub = 'إشعارات صوتية واهتزازية فور تخطي 80%';
  static const String fingerprint = 'قفل التطبيق بالرمز السري / البصمة';
  static const String fingerprintSub = 'حماية الوصول السريع محلياً بالرمز السري';
  static const String dataPrivacyManagement = 'إدارة البيانات والخصوصية';
  static const String exportAllPdf = 'تصدير كشف الحساب (CSV)';
  static const String exportAllPdfSub =
      'كشف شامل للمصروفات، الفواتير، والمجموعات';
  static const String createBackup = 'إنشاء نسخة احتياطية محلية';
  static const String lastBackupToday = 'آخر نسخة: اليوم 02:15 م';
  static const String restoreBackup = 'استعادة نسخة سابقة';
  static const String restoreBackupSub = 'ملف محلي (.json / .sqlite)';
  static const String wipeData = 'مسح البيانات المحلية نهائياً';
  static const String wipeDataSub =
      'حذف كامل السجلات والمجموعات من ذاكرة الجهاز';
  static const String totalPrivacyNote =
      'تطبيق "حِسبَتك" يعمل بهندسة Offline-First؛ بياناتك تُحفظ محلياً داخل مساحة أمان جهازك، ولا تُرفع للسحابة إلا عند ربط حسابك وتفعيل المزامنة.';

  // Categories
  static const String catRestaurantsName = 'مطاعم ومقاهي';
  static const String catGroceriesName = 'بقالة وتموين';
  static const String catBillsName = 'فواتير ومسكن';
  static const String catEntertainmentName = 'ترفيه وتسوق';
  static const String catTransportName = 'نقل ومواصلات';

  // Transaction Management & All Transactions Screen
  static const String allTransactionsTitle = 'سجل جميع العمليات';
  static const String transactionDetails = 'تفاصيل الحركة المالية';
  static const String editTransaction = 'تعديل العملية';
  static const String deleteTransaction = 'حذف العملية';
  static const String confirmDelete = 'تأكيد الحذف';
  static const String confirmDeleteMsg =
      'هل أنت متأكد من رغبتك في حذف هذه الحركة المالية نهائياً؟ سيتم تعديل رصيدك وميزانيتك تلقائياً.';
  static const String cancel = 'إلغاء';
  static const String delete = 'حذف';
  static const String saveChanges = 'حفظ التعديلات';
  static const String transactionUpdated = 'تم تعديل العملية بنجاح ✓';
  static const String transactionDeleted = 'تم حذف العملية بنجاح ✓';
  static const String noTransactionsFound = 'لا توجد حركات مالية مطابقة';
  static const String all = 'الكل';
  static const String expenses = 'مصروفات';
  static const String income = 'دخل';
  static const String totalIncome = 'إجمالي الدخل';
  static const String totalExpenses = 'إجمالي المصروفات';
  static const String netBalance = 'صافي العمليات';
  static const String searchTransactionPlaceholder =
      'بحث عن حركة، تصنيف، أو مبلغ...';
  static const String transactionDate = 'التاريخ والوقت';
  static const String transactionCategory = 'التصنيف';
  static const String paymentMethodLabel = 'طريقة الدفع';
  static const String transactionGroup = 'الجروب';
  static const String transactionType = 'نوع العملية';
  static const String transactionTitleLabel = 'عنوان أو وصف العملية';
  static const String transactionAmountLabel = 'المبلغ';

  // About App Screen
  static const String aboutAppTitle = 'حول التطبيق';
  static const String aboutAppSubtitle =
      'المحفظة الذكية وإدارة المصاريف بدون إنترنت';
  static const String appFullVersion = 'الإصدار 1.0.0 (Offline-First)';
  static const String appReleaseDate = 'أكتوبر 2026';
  static const String offlineFirstBadge = '100% محلي وخاص';
  static const String zeroCloudBadge = 'بدون خوادم سحابية';
  static const String secureStorageBadge = 'تشفير محلي آمن';

  static const String ourMissionTitle = 'رؤية حِسبَتك';
  static const String ourMissionDescription =
      'تطبيق "حِسبَتك" ليكون رفيقك المالي الذكي والآمن تماماً. نؤمن بأن بياناتك المالية حق شخصي لا ينبغي أن يغادر جهازك أبداً. يجمع التطبيق بين قوة تتبع الميزانيات الشخصية وسلاسة تقسيم الفواتير المشتركة مع الأصدقاء والعائلة لإدارة المصاريف، بسرعة فائقة,بدون الحاجة لأي اتصال بالإنترنت او بوجود الأنترنت للتفاعل الحي.';

  static const String keyFeaturesTitle = 'أبرز مميزات التطبيق';
  static const String feature1Title = 'إدارة الميزانية الذكية';
  static const String feature1Desc =
      'تتبع دقيق للمصروفات والدخل حسب التصنيفات مع مؤشرات بيانية فورية للحدود المالية.';

  static const String feature2Title = 'تقسيم الفواتير والمجموعات';
  static const String feature2Desc =
      'حساب الذمم والمصاريف المشتركة بالتساوي أو بالنسبة مع تسوية سهلة لديون المجموعة.';

  static const String feature3Title = 'أمان وخصوصية تامة 100%';
  static const String feature3Desc =
      'هندسة Offline-First متقدمة؛ كافة السجلات ومفاتيح التشفير تُحفظ على هاتفك فقط.';

  static const String feature4Title = 'تحليلات وتقارير PDF';
  static const String feature4Desc =
      'رسوم بيانية تفاعلية لتوزيع المصاريف مع إمكانية تصدير تقارير مالية شاملة بنقرة واحدة.';

  static const String feature5Title = 'نسخ احتياطي واستعادة محلية';
  static const String feature5Desc =
      'حرية مطلقة في تصدير واسترجاع نسخك الاحتياطية محلياً دون وسيط.';

  static const String feature6Title = 'تصميم عربي عصري وفاخر';
  static const String feature6Desc =
      'واجهة مستخدم عصرية بخط Tajawal تدعم الوضعين الداكن والفاتح بسلاسة تامة.';

  static const String techStackTitle = 'التقنيات وبنية النظام';
  static const String privacyPledgeTitle = 'ميثاق الخصوصية والأمان';
  static const String privacyPledgeSub = 'اطّلع على ضمانات عدم تتبع البيانات';
  static const String rateAppTitle = 'تقييم تجربة التطبيق';
  static const String rateAppSub = 'شاركنا رأيك لنواصل تحسين التطبيق';
  static const String shareAppTitle = 'مشاركة التطبيق';
  static const String shareAppSub = 'أخبر أصدقاءك وعائلتك عن حِسبَتك';
  static const String checkUpdatesTitle = 'التحقق من التحديثات';
  static const String checkUpdatesSub = 'أنت تستخدم أحدث إصدار مستقر';
  static const String termsAndLicensesTitle = 'الشروط والتراخيص';
  static const String termsAndLicensesSub = 'تراخيص البرمجيات المفتوحة المصدر';
  static const String supportAndFeedbackTitle = 'الدعم الفني والملاحظات';
  static const String supportAndFeedbackSub = 'تواصل مع فريق التطوير';
  static const String copyrightNotice = 'جميع الحقوق محفوظة لMsmDev ';
  static const String madeWithLove =
      'صُنع بكل شغف 💚 لدعم الاستقلال المالي والخصوصية الرقمية';
}
