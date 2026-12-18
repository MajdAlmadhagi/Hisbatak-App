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
    Locale('en')
  ];

  /// Application brand name
  ///
  /// In en, this message translates to:
  /// **'Hisbatak'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Smart Wallet & Offline Expense Management'**
  String get appTagline;

  /// No description provided for @appSubTagline.
  ///
  /// In en, this message translates to:
  /// **'Total Privacy • Instant Sync on Demand'**
  String get appSubTagline;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get appVersion;

  /// No description provided for @encryptedLocal.
  ///
  /// In en, this message translates to:
  /// **'Your data is 100% encrypted & stored locally 🔒'**
  String get encryptedLocal;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get offlineReady;

  /// No description provided for @offlineActive.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode Active'**
  String get offlineActive;

  /// No description provided for @syncedLocally.
  ///
  /// In en, this message translates to:
  /// **'Synced locally successfully (☁️✓)'**
  String get syncedLocally;

  /// No description provided for @safeRecord.
  ///
  /// In en, this message translates to:
  /// **'100% Safe Record'**
  String get safeRecord;

  /// No description provided for @offlineWorks.
  ///
  /// In en, this message translates to:
  /// **'Works Offline ☁️✓'**
  String get offlineWorks;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get onboardingStart;

  /// No description provided for @onboardingSafeOffline.
  ///
  /// In en, this message translates to:
  /// **'100% Safe & Local • Offline'**
  String get onboardingSafeOffline;

  /// No description provided for @onboardingAppTour.
  ///
  /// In en, this message translates to:
  /// **'App Tour'**
  String get onboardingAppTour;

  /// No description provided for @onboardingAppTourSub.
  ///
  /// In en, this message translates to:
  /// **'Discover Hisbatak features and expense splitting'**
  String get onboardingAppTourSub;

  /// No description provided for @onboardingSlide1Tag.
  ///
  /// In en, this message translates to:
  /// **'Smart Budget Control'**
  String get onboardingSlide1Tag;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Manage Personal Expenses & Budget'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Record your daily expenses accurately and monitor your budget with instant smart reports and charts to help you save effortlessly.'**
  String get onboardingSlide1Subtitle;

  /// No description provided for @onboardingSlide1Feature1.
  ///
  /// In en, this message translates to:
  /// **'Flexible & comprehensive expense categories'**
  String get onboardingSlide1Feature1;

  /// No description provided for @onboardingSlide1Feature2.
  ///
  /// In en, this message translates to:
  /// **'Live tracking of monthly spending limit'**
  String get onboardingSlide1Feature2;

  /// No description provided for @onboardingSlide1Feature3.
  ///
  /// In en, this message translates to:
  /// **'Charts illustrating your spending patterns'**
  String get onboardingSlide1Feature3;

  /// No description provided for @onboardingSlide2Tag.
  ///
  /// In en, this message translates to:
  /// **'Group Bill Splitting'**
  String get onboardingSlide2Tag;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Split Bills & Trips Fairly'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically calculate everyone\'s share for housing, trips, or events, and eliminate awkwardness and complex financial follow-ups with one tap.'**
  String get onboardingSlide2Subtitle;

  /// No description provided for @onboardingSlide2Feature1.
  ///
  /// In en, this message translates to:
  /// **'Instant calculation: owed to you vs. you owe'**
  String get onboardingSlide2Feature1;

  /// No description provided for @onboardingSlide2Feature2.
  ///
  /// In en, this message translates to:
  /// **'Equal, percentage, or custom splitting'**
  String get onboardingSlide2Feature2;

  /// No description provided for @onboardingSlide2Feature3.
  ///
  /// In en, this message translates to:
  /// **'Easy debt settlement and account clearing'**
  String get onboardingSlide2Feature3;

  /// No description provided for @onboardingSlide3Tag.
  ///
  /// In en, this message translates to:
  /// **'Full Privacy & Encryption'**
  String get onboardingSlide3Tag;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Works Offline • Your Data is Completely Safe'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your financial data belongs solely to you! No account or internet connection required, with secure local encryption and Fingerprint / Face ID lock.'**
  String get onboardingSlide3Subtitle;

  /// No description provided for @onboardingSlide3Feature1.
  ///
  /// In en, this message translates to:
  /// **'Fully offline without external servers'**
  String get onboardingSlide3Feature1;

  /// No description provided for @onboardingSlide3Feature2.
  ///
  /// In en, this message translates to:
  /// **'Data encrypted and stored on your device'**
  String get onboardingSlide3Feature2;

  /// No description provided for @onboardingSlide3Feature3.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint and Face ID protection'**
  String get onboardingSlide3Feature3;

  /// No description provided for @onboardingSlide4Tag.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync & Backup'**
  String get onboardingSlide4Tag;

  /// No description provided for @onboardingSlide4Title.
  ///
  /// In en, this message translates to:
  /// **'Instant Cloud Sync & Online Sharing'**
  String get onboardingSlide4Title;

  /// No description provided for @onboardingSlide4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoy the best of both worlds! Record expenses freely offline, and whenever internet is available, sync group bills and back up your data securely.'**
  String get onboardingSlide4Subtitle;

  /// No description provided for @onboardingSlide4Feature1.
  ///
  /// In en, this message translates to:
  /// **'Smart automatic sync when back online'**
  String get onboardingSlide4Feature1;

  /// No description provided for @onboardingSlide4Feature2.
  ///
  /// In en, this message translates to:
  /// **'Encrypted cloud backup to protect your records'**
  String get onboardingSlide4Feature2;

  /// No description provided for @onboardingSlide4Feature3.
  ///
  /// In en, this message translates to:
  /// **'Instant updates for group balances and accounts'**
  String get onboardingSlide4Feature3;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back 👋'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to track your budget and group expenses'**
  String get loginSubtitle;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Account ✨'**
  String get createAccountTitle;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join Hisbatak and manage your expenses smartly and easily'**
  String get createAccountSubtitle;

  /// No description provided for @connectionMode.
  ///
  /// In en, this message translates to:
  /// **'Connection & Working Mode'**
  String get connectionMode;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @offlineModeShort.
  ///
  /// In en, this message translates to:
  /// **'Offline • Local'**
  String get offlineModeShort;

  /// No description provided for @offlineModeDesc.
  ///
  /// In en, this message translates to:
  /// **'100% Local • Encrypted on device • No internet'**
  String get offlineModeDesc;

  /// No description provided for @onlineMode.
  ///
  /// In en, this message translates to:
  /// **'Cloud Mode (Online)'**
  String get onlineMode;

  /// No description provided for @onlineModeShort.
  ///
  /// In en, this message translates to:
  /// **'Online • Cloud'**
  String get onlineModeShort;

  /// No description provided for @onlineModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Instant sync • Cloud backup • Group sharing'**
  String get onlineModeDesc;

  /// No description provided for @loginWithOffline.
  ///
  /// In en, this message translates to:
  /// **'Continue Offline (Local Account)'**
  String get loginWithOffline;

  /// No description provided for @quickOfflineAccess.
  ///
  /// In en, this message translates to:
  /// **'Instant Local Account Access ⚡'**
  String get quickOfflineAccess;

  /// No description provided for @loginOnline.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sign In'**
  String get loginOnline;

  /// No description provided for @signupOnline.
  ///
  /// In en, this message translates to:
  /// **'Create Account & Continue'**
  String get signupOnline;

  /// No description provided for @createLocalVault.
  ///
  /// In en, this message translates to:
  /// **'Create Local Offline Vault'**
  String get createLocalVault;

  /// No description provided for @emailOrPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or Phone Number'**
  String get emailOrPhoneLabel;

  /// No description provided for @emailOrPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'example@mail.com or 770000000'**
  String get emailOrPhoneHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get confirmPasswordHint;

  /// No description provided for @localUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Local Account Name (Optional)'**
  String get localUsernameLabel;

  /// No description provided for @localUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Personal Wallet'**
  String get localUsernameHint;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me on this device'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get createNewAccount;

  /// No description provided for @loginNow.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginNow;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or quick continue with'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Use and Encrypted Privacy Policy'**
  String get termsAgreement;

  /// No description provided for @offlineTrustBadge.
  ///
  /// In en, this message translates to:
  /// **'Your data belongs only to you! No servers, no tracking, no external access.'**
  String get offlineTrustBadge;

  /// No description provided for @onlineSyncBadge.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted sync with Hisbatak cloud servers.'**
  String get onlineSyncBadge;

  /// No description provided for @continueOfflineAlternative.
  ///
  /// In en, this message translates to:
  /// **'Or continue directly in local offline mode'**
  String get continueOfflineAlternative;

  /// No description provided for @stepOne.
  ///
  /// In en, this message translates to:
  /// **'First step to control your expenses'**
  String get stepOne;

  /// No description provided for @setupWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Workspace'**
  String get setupWorkspaceTitle;

  /// No description provided for @setupWorkspaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start organizing your expenses and splitting bills with friends in complete privacy without needing an internet connection.'**
  String get setupWorkspaceSubtitle;

  /// No description provided for @localAvatar.
  ///
  /// In en, this message translates to:
  /// **'Local Avatar'**
  String get localAvatar;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @defaultUserName.
  ///
  /// In en, this message translates to:
  /// **'Hisbatak User'**
  String get defaultUserName;

  /// No description provided for @defaultUserEmail.
  ///
  /// In en, this message translates to:
  /// **'tariq.mansour@offline.local'**
  String get defaultUserEmail;

  /// No description provided for @defaultCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Expense Currency'**
  String get defaultCurrencyLabel;

  /// No description provided for @currencyYER.
  ///
  /// In en, this message translates to:
  /// **'Yemeni Rial (YER)'**
  String get currencyYER;

  /// No description provided for @currencySAR.
  ///
  /// In en, this message translates to:
  /// **'Saudi Riyal (SAR)'**
  String get currencySAR;

  /// No description provided for @currencyAED.
  ///
  /// In en, this message translates to:
  /// **'UAE Dirham (AED)'**
  String get currencyAED;

  /// No description provided for @currencyKWD.
  ///
  /// In en, this message translates to:
  /// **'Kuwaiti Dinar (KWD)'**
  String get currencyKWD;

  /// No description provided for @currencyUSD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar (USD)'**
  String get currencyUSD;

  /// No description provided for @biometricProtection.
  ///
  /// In en, this message translates to:
  /// **'Biometric / Face ID Protection'**
  String get biometricProtection;

  /// No description provided for @biometricSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lock app when leaving'**
  String get biometricSubtitle;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get startNow;

  /// No description provided for @noAccountNeeded.
  ///
  /// In en, this message translates to:
  /// **'🔒 No account required, your data is yours and saved only on your device'**
  String get noAccountNeeded;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get navGroups;

  /// No description provided for @navMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get navMembers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get navAddExpense;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get goodMorning;

  /// No description provided for @homeAndBudget.
  ///
  /// In en, this message translates to:
  /// **'Home & Budget'**
  String get homeAndBudget;

  /// No description provided for @totalAvailableBudget.
  ///
  /// In en, this message translates to:
  /// **'Total Available Budget'**
  String get totalAvailableBudget;

  /// No description provided for @thisMonthTrending.
  ///
  /// In en, this message translates to:
  /// **'+2,400 SAR this month'**
  String get thisMonthTrending;

  /// No description provided for @spentLabel.
  ///
  /// In en, this message translates to:
  /// **'Spent:'**
  String get spentLabel;

  /// No description provided for @maxLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Limit:'**
  String get maxLimitLabel;

  /// No description provided for @remainingPercentMonth.
  ///
  /// In en, this message translates to:
  /// **'74.2% remaining for month'**
  String get remainingPercentMonth;

  /// No description provided for @liveUpdate.
  ///
  /// In en, this message translates to:
  /// **'Live Update'**
  String get liveUpdate;

  /// No description provided for @monthlyExpenseDistribution.
  ///
  /// In en, this message translates to:
  /// **'Monthly Expense Distribution'**
  String get monthlyExpenseDistribution;

  /// No description provided for @june2024.
  ///
  /// In en, this message translates to:
  /// **'June 2024'**
  String get june2024;

  /// No description provided for @walletAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Hisbatak Smart Insights'**
  String get walletAiTitle;

  /// No description provided for @walletAiDescription.
  ///
  /// In en, this message translates to:
  /// **'You saved 15% compared to the same period last month! Keep it up to reach your 3,000 SAR savings goal.'**
  String get walletAiDescription;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @budgetUnderControl.
  ///
  /// In en, this message translates to:
  /// **'Your budget is always under control!'**
  String get budgetUnderControl;

  /// No description provided for @budgetControlSub.
  ///
  /// In en, this message translates to:
  /// **'Local transaction log runs smoothly without internet.'**
  String get budgetControlSub;

  /// No description provided for @groupsAndSplits.
  ///
  /// In en, this message translates to:
  /// **'Groups & Splits'**
  String get groupsAndSplits;

  /// No description provided for @groupsSharedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Groups & Shared Expenses\nAccurate tracking for group balances & accounts'**
  String get groupsSharedExpenses;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @totalBalanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Total Balance Summary'**
  String get totalBalanceSummary;

  /// No description provided for @updatedLive.
  ///
  /// In en, this message translates to:
  /// **'Updated Live'**
  String get updatedLive;

  /// No description provided for @owesYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to You'**
  String get owesYou;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You Owe'**
  String get youOwe;

  /// No description provided for @fromPersons.
  ///
  /// In en, this message translates to:
  /// **'From 2 people'**
  String get fromPersons;

  /// No description provided for @toPersons.
  ///
  /// In en, this message translates to:
  /// **'To 1 person'**
  String get toPersons;

  /// No description provided for @netPosition.
  ///
  /// In en, this message translates to:
  /// **'Net Financial Position:'**
  String get netPosition;

  /// No description provided for @netPositive.
  ///
  /// In en, this message translates to:
  /// **'+270 SAR (Positive)'**
  String get netPositive;

  /// No description provided for @activeGroups.
  ///
  /// In en, this message translates to:
  /// **'Active Groups'**
  String get activeGroups;

  /// No description provided for @threeActiveGroups.
  ///
  /// In en, this message translates to:
  /// **'3 Active Groups'**
  String get threeActiveGroups;

  /// No description provided for @groupWork.
  ///
  /// In en, this message translates to:
  /// **'Work Colleagues'**
  String get groupWork;

  /// No description provided for @groupYouthHome.
  ///
  /// In en, this message translates to:
  /// **'Shared Apartment'**
  String get groupYouthHome;

  /// No description provided for @groupAbhaTrip.
  ///
  /// In en, this message translates to:
  /// **'Abha Trip'**
  String get groupAbhaTrip;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get newGroup;

  /// No description provided for @groupMembersAndSettlements.
  ///
  /// In en, this message translates to:
  /// **'Group Members & Settlements'**
  String get groupMembersAndSettlements;

  /// No description provided for @settleAccount.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get settleAccount;

  /// No description provided for @youOweHer.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOweHer;

  /// No description provided for @heOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get heOwesYou;

  /// No description provided for @balancedAccount.
  ///
  /// In en, this message translates to:
  /// **'Settled (0 SAR)'**
  String get balancedAccount;

  /// No description provided for @addSharedBill.
  ///
  /// In en, this message translates to:
  /// **'Create Group Shared Bill'**
  String get addSharedBill;

  /// No description provided for @automaticSyncNote.
  ///
  /// In en, this message translates to:
  /// **'Transactions are saved and synced automatically with wallet'**
  String get automaticSyncNote;

  /// No description provided for @createNewGroup.
  ///
  /// In en, this message translates to:
  /// **'Create New Group'**
  String get createNewGroup;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hodeidah Trip, Apartment Expenses'**
  String get groupNameHint;

  /// No description provided for @groupType.
  ///
  /// In en, this message translates to:
  /// **'Group Type'**
  String get groupType;

  /// No description provided for @groupTypeWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get groupTypeWork;

  /// No description provided for @groupTypeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get groupTypeHome;

  /// No description provided for @groupTypeTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get groupTypeTrip;

  /// No description provided for @groupTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get groupTypeOther;

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'Group Members'**
  String get groupMembers;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get addMember;

  /// No description provided for @addMemberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter member name then tap Add'**
  String get addMemberHint;

  /// No description provided for @createGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Save & Create Group'**
  String get createGroupAction;

  /// No description provided for @noMembersInGroup.
  ///
  /// In en, this message translates to:
  /// **'No members in this group yet'**
  String get noMembersInGroup;

  /// No description provided for @noMembersInGroupDesc.
  ///
  /// In en, this message translates to:
  /// **'Add members to start recording and splitting shared expenses easily'**
  String get noMembersInGroupDesc;

  /// No description provided for @addFirstMember.
  ///
  /// In en, this message translates to:
  /// **'Add First Group Member'**
  String get addFirstMember;

  /// No description provided for @addMemberToGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Member to Group'**
  String get addMemberToGroupTitle;

  /// No description provided for @memberNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Member Name'**
  String get memberNameLabel;

  /// No description provided for @memberNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Majd Al-Madhhaji'**
  String get memberNameHint;

  /// No description provided for @memberAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Member added successfully!'**
  String get memberAddedSuccess;

  /// No description provided for @groupCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Group created successfully!'**
  String get groupCreatedSuccess;

  /// No description provided for @membersNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersNavTitle;

  /// No description provided for @membersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Members'**
  String get membersScreenTitle;

  /// No description provided for @membersScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete directory of all group members and shared balances'**
  String get membersScreenSubtitle;

  /// No description provided for @allMembersTab.
  ///
  /// In en, this message translates to:
  /// **'All Members'**
  String get allMembersTab;

  /// No description provided for @searchMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Search any member by name...'**
  String get searchMembersHint;

  /// No description provided for @totalMembersStat.
  ///
  /// In en, this message translates to:
  /// **'Total Members'**
  String get totalMembersStat;

  /// No description provided for @uniqueMembersStat.
  ///
  /// In en, this message translates to:
  /// **'Registered Member'**
  String get uniqueMembersStat;

  /// No description provided for @groupsCoveredStat.
  ///
  /// In en, this message translates to:
  /// **'Active Groups'**
  String get groupsCoveredStat;

  /// No description provided for @netReceivablesStat.
  ///
  /// In en, this message translates to:
  /// **'Net Receivables'**
  String get netReceivablesStat;

  /// No description provided for @filterAllMembers.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAllMembers;

  /// No description provided for @filterOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes You'**
  String get filterOwesYou;

  /// No description provided for @filterYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You Owe'**
  String get filterYouOwe;

  /// No description provided for @filterBalanced.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get filterBalanced;

  /// No description provided for @addToAnotherGroup.
  ///
  /// In en, this message translates to:
  /// **'Add to Another Group'**
  String get addToAnotherGroup;

  /// No description provided for @addToAnotherGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Member to Group'**
  String get addToAnotherGroupTitle;

  /// No description provided for @currentJoinedGroups.
  ///
  /// In en, this message translates to:
  /// **'Current Groups:'**
  String get currentJoinedGroups;

  /// No description provided for @selectGroupToJoin.
  ///
  /// In en, this message translates to:
  /// **'Select a new group to add them to:'**
  String get selectGroupToJoin;

  /// No description provided for @confirmAddToGroup.
  ///
  /// In en, this message translates to:
  /// **'Confirm Add to Group'**
  String get confirmAddToGroup;

  /// No description provided for @memberAlreadyInAll.
  ///
  /// In en, this message translates to:
  /// **'Member is already in all groups ✓'**
  String get memberAlreadyInAll;

  /// No description provided for @memberAddedToGroupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Member added to group successfully!'**
  String get memberAddedToGroupSuccess;

  /// No description provided for @addNewMemberQuick.
  ///
  /// In en, this message translates to:
  /// **'New Member'**
  String get addNewMemberQuick;

  /// No description provided for @addNewMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Member to Group'**
  String get addNewMemberTitle;

  /// No description provided for @selectGroupForNewMember.
  ///
  /// In en, this message translates to:
  /// **'Select the group they will join:'**
  String get selectGroupForNewMember;

  /// No description provided for @noMembersFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No Members Found'**
  String get noMembersFoundTitle;

  /// No description provided for @noMembersFoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Try searching another name or add a new member to any group.'**
  String get noMembersFoundDesc;

  /// No description provided for @noGroupsAvailableForMember.
  ///
  /// In en, this message translates to:
  /// **'No other groups available to add this member to.'**
  String get noGroupsAvailableForMember;

  /// No description provided for @addNewTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add New Transaction'**
  String get addNewTransaction;

  /// No description provided for @sharedBill.
  ///
  /// In en, this message translates to:
  /// **'Shared Bill'**
  String get sharedBill;

  /// No description provided for @personalExpense.
  ///
  /// In en, this message translates to:
  /// **'Personal Expense'**
  String get personalExpense;

  /// No description provided for @requiredSplitAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to Split'**
  String get requiredSplitAmount;

  /// No description provided for @splitMethod.
  ///
  /// In en, this message translates to:
  /// **'Split Method'**
  String get splitMethod;

  /// No description provided for @splitEqually.
  ///
  /// In en, this message translates to:
  /// **'Equally'**
  String get splitEqually;

  /// No description provided for @splitByPercentage.
  ///
  /// In en, this message translates to:
  /// **'By %'**
  String get splitByPercentage;

  /// No description provided for @splitCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get splitCustom;

  /// No description provided for @saveOffline.
  ///
  /// In en, this message translates to:
  /// **'Save Locally Offline'**
  String get saveOffline;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @readyForSyncFooter.
  ///
  /// In en, this message translates to:
  /// **'● Ready to sync as soon as internet is back'**
  String get readyForSyncFooter;

  /// No description provided for @settingsAndPreferences.
  ///
  /// In en, this message translates to:
  /// **'Settings & Preferences'**
  String get settingsAndPreferences;

  /// No description provided for @generalSettings.
  ///
  /// In en, this message translates to:
  /// **'General Settings'**
  String get generalSettings;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Log Out'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out? Your data and financial records remain safely stored on your device.'**
  String get logoutConfirmMessage;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @darkModeSub.
  ///
  /// In en, this message translates to:
  /// **'Customize interface for dark environments'**
  String get darkModeSub;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @appLanguageSub.
  ///
  /// In en, this message translates to:
  /// **'Language for UI text and reports'**
  String get appLanguageSub;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية (Arabic)'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English (الإنجليزية)'**
  String get languageEnglish;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select App Language'**
  String get selectLanguageTitle;

  /// No description provided for @languageChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'App language updated'**
  String get languageChangedMessage;

  /// No description provided for @mainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Primary Currency'**
  String get mainCurrency;

  /// No description provided for @mainCurrencySub.
  ///
  /// In en, this message translates to:
  /// **'Used for all transactions and splits'**
  String get mainCurrencySub;

  /// No description provided for @budgetAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget Limit Alerts'**
  String get budgetAlerts;

  /// No description provided for @budgetAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Sound and vibration alerts when exceeding 80%'**
  String get budgetAlertsSub;

  /// No description provided for @fingerprint.
  ///
  /// In en, this message translates to:
  /// **'App Lock (PIN / Biometric)'**
  String get fingerprint;

  /// No description provided for @fingerprintSub.
  ///
  /// In en, this message translates to:
  /// **'Protect quick access locally with PIN or biometrics'**
  String get fingerprintSub;

  /// No description provided for @dataPrivacyManagement.
  ///
  /// In en, this message translates to:
  /// **'Data & Privacy Management'**
  String get dataPrivacyManagement;

  /// No description provided for @exportAllPdf.
  ///
  /// In en, this message translates to:
  /// **'Export Account Statement (CSV)'**
  String get exportAllPdf;

  /// No description provided for @exportAllPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Full statement of expenses, bills, and groups'**
  String get exportAllPdfSub;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Local Backup'**
  String get createBackup;

  /// No description provided for @lastBackupToday.
  ///
  /// In en, this message translates to:
  /// **'Last backup: Today 02:15 PM'**
  String get lastBackupToday;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Previous Backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Local file (.json / .sqlite)'**
  String get restoreBackupSub;

  /// No description provided for @wipeData.
  ///
  /// In en, this message translates to:
  /// **'Permanently Wipe Local Data'**
  String get wipeData;

  /// No description provided for @wipeDataSub.
  ///
  /// In en, this message translates to:
  /// **'Delete all records and groups from device storage'**
  String get wipeDataSub;

  /// No description provided for @totalPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'\"Hisbatak\" uses an Offline-First architecture; your data is saved locally inside your device\'s secure storage and is never uploaded to the cloud unless you link your account and enable sync.'**
  String get totalPrivacyNote;

  /// No description provided for @catRestaurantsName.
  ///
  /// In en, this message translates to:
  /// **'Restaurants & Cafes'**
  String get catRestaurantsName;

  /// No description provided for @catGroceriesName.
  ///
  /// In en, this message translates to:
  /// **'Groceries & Supplies'**
  String get catGroceriesName;

  /// No description provided for @catBillsName.
  ///
  /// In en, this message translates to:
  /// **'Bills & Housing'**
  String get catBillsName;

  /// No description provided for @catEntertainmentName.
  ///
  /// In en, this message translates to:
  /// **'Entertainment & Shopping'**
  String get catEntertainmentName;

  /// No description provided for @catTransportName.
  ///
  /// In en, this message translates to:
  /// **'Transport & Commute'**
  String get catTransportName;

  /// No description provided for @allTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Transactions Log'**
  String get allTransactionsTitle;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get transactionDetails;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @confirmDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete this transaction? Your balance and budget will be adjusted automatically.'**
  String get confirmDeleteMsg;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @transactionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated successfully ✓'**
  String get transactionUpdated;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted successfully ✓'**
  String get transactionDeleted;

  /// No description provided for @noTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions found'**
  String get noTransactionsFound;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @netBalance.
  ///
  /// In en, this message translates to:
  /// **'Net Balance'**
  String get netBalance;

  /// No description provided for @searchTransactionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search transaction, category, or amount...'**
  String get searchTransactionPlaceholder;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get transactionDate;

  /// No description provided for @transactionCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transactionCategory;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodLabel;

  /// No description provided for @transactionGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get transactionGroup;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get transactionType;

  /// No description provided for @transactionTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Title or Description'**
  String get transactionTitleLabel;

  /// No description provided for @transactionAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get transactionAmountLabel;

  /// No description provided for @aboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutAppTitle;

  /// No description provided for @aboutAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Wallet & Offline Expense Management'**
  String get aboutAppSubtitle;

  /// No description provided for @appFullVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0 (Offline-First)'**
  String get appFullVersion;

  /// No description provided for @appReleaseDate.
  ///
  /// In en, this message translates to:
  /// **'October 2026'**
  String get appReleaseDate;

  /// No description provided for @offlineFirstBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Local & Private'**
  String get offlineFirstBadge;

  /// No description provided for @zeroCloudBadge.
  ///
  /// In en, this message translates to:
  /// **'Zero Cloud Servers'**
  String get zeroCloudBadge;

  /// No description provided for @secureStorageBadge.
  ///
  /// In en, this message translates to:
  /// **'Secure Local Encryption'**
  String get secureStorageBadge;

  /// No description provided for @ourMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Hisbatak Vision'**
  String get ourMissionTitle;

  /// No description provided for @ourMissionDescription.
  ///
  /// In en, this message translates to:
  /// **'\"Hisbatak\" is designed to be your smart and completely secure financial companion. We believe your financial data is a personal right that should never leave your device. The app combines powerful personal budget tracking with seamless group bill splitting with friends and family—fast, offline-first, and ready for live sync whenever you choose.'**
  String get ourMissionDescription;

  /// No description provided for @keyFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Key App Features'**
  String get keyFeaturesTitle;

  /// No description provided for @feature1Title.
  ///
  /// In en, this message translates to:
  /// **'Smart Budget Management'**
  String get feature1Title;

  /// No description provided for @feature1Desc.
  ///
  /// In en, this message translates to:
  /// **'Accurate tracking of expenses and income by category with instant visual limit indicators.'**
  String get feature1Desc;

  /// No description provided for @feature2Title.
  ///
  /// In en, this message translates to:
  /// **'Group & Bill Splitting'**
  String get feature2Title;

  /// No description provided for @feature2Desc.
  ///
  /// In en, this message translates to:
  /// **'Calculate shared expenses equally or by percentage with easy group debt settlement.'**
  String get feature2Desc;

  /// No description provided for @feature3Title.
  ///
  /// In en, this message translates to:
  /// **'100% Privacy & Security'**
  String get feature3Title;

  /// No description provided for @feature3Desc.
  ///
  /// In en, this message translates to:
  /// **'Advanced Offline-First architecture; all records and encryption keys stay on your phone.'**
  String get feature3Desc;

  /// No description provided for @feature4Title.
  ///
  /// In en, this message translates to:
  /// **'Analytics & PDF Reports'**
  String get feature4Title;

  /// No description provided for @feature4Desc.
  ///
  /// In en, this message translates to:
  /// **'Interactive expense distribution charts with one-tap comprehensive financial report exports.'**
  String get feature4Desc;

  /// No description provided for @feature5Title.
  ///
  /// In en, this message translates to:
  /// **'Local Backup & Restore'**
  String get feature5Title;

  /// No description provided for @feature5Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete freedom to export and restore your backups locally without intermediaries.'**
  String get feature5Desc;

  /// No description provided for @feature6Title.
  ///
  /// In en, this message translates to:
  /// **'Modern Arabic & English UI'**
  String get feature6Title;

  /// No description provided for @feature6Desc.
  ///
  /// In en, this message translates to:
  /// **'Clean modern interface supporting full RTL/LTR, Dark Mode, and Light Mode seamlessly.'**
  String get feature6Desc;

  /// No description provided for @techStackTitle.
  ///
  /// In en, this message translates to:
  /// **'Tech Stack & Architecture'**
  String get techStackTitle;

  /// No description provided for @privacyPledgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security Pledge'**
  String get privacyPledgeTitle;

  /// No description provided for @privacyPledgeSub.
  ///
  /// In en, this message translates to:
  /// **'View zero-tracking data guarantees'**
  String get privacyPledgeSub;

  /// No description provided for @rateAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get rateAppTitle;

  /// No description provided for @rateAppSub.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback to help us improve'**
  String get rateAppSub;

  /// No description provided for @shareAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareAppTitle;

  /// No description provided for @shareAppSub.
  ///
  /// In en, this message translates to:
  /// **'Tell your friends and family about Hisbatak'**
  String get shareAppSub;

  /// No description provided for @checkUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkUpdatesTitle;

  /// No description provided for @checkUpdatesSub.
  ///
  /// In en, this message translates to:
  /// **'You are using the latest stable version'**
  String get checkUpdatesSub;

  /// No description provided for @termsAndLicensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Licenses'**
  String get termsAndLicensesTitle;

  /// No description provided for @termsAndLicensesSub.
  ///
  /// In en, this message translates to:
  /// **'Open-source software licenses'**
  String get termsAndLicensesSub;

  /// No description provided for @supportAndFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Support & Feedback'**
  String get supportAndFeedbackTitle;

  /// No description provided for @supportAndFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Contact the development team'**
  String get supportAndFeedbackSub;

  /// No description provided for @copyrightNotice.
  ///
  /// In en, this message translates to:
  /// **'All rights reserved to MsmDev'**
  String get copyrightNotice;

  /// No description provided for @madeWithLove.
  ///
  /// In en, this message translates to:
  /// **'Made with passion 💚 to support financial independence & digital privacy'**
  String get madeWithLove;

  /// No description provided for @syncSuccessPushedPulled.
  ///
  /// In en, this message translates to:
  /// **'Synced: pushed {pushed} and pulled {pulled} ✓'**
  String syncSuccessPushedPulled(int pushed, int pulled);

  /// No description provided for @syncSavedLocallyPending.
  ///
  /// In en, this message translates to:
  /// **'Saved locally ({count} pending for sync) ✓'**
  String syncSavedLocallyPending(int count);

  /// No description provided for @syncAllLocalUpToDate.
  ///
  /// In en, this message translates to:
  /// **'All local data is up to date ✓'**
  String get syncAllLocalUpToDate;

  /// No description provided for @budgetAlertsEnabledMsg.
  ///
  /// In en, this message translates to:
  /// **'Budget alerts enabled 🔔'**
  String get budgetAlertsEnabledMsg;

  /// No description provided for @budgetAlertsDisabledMsg.
  ///
  /// In en, this message translates to:
  /// **'Budget alerts disabled 🔕'**
  String get budgetAlertsDisabledMsg;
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
      'that was used.');
}
