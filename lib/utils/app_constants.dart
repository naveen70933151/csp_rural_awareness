class AppConstants {
  // App Information
  static const String appName = 'Rural Portal Awareness';
  static const String appNameTelugu = 'గ్రామీణ పోర్టల్ అవగాహన';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'rural_portal_app.db';
  static const int databaseVersion = 5;

  // Shared Preferences Keys
  static const String keyLanguage = 'language';
  static const String keyFirstLaunch = 'first_launch';
  static const String keyUserProfile = 'user_profile';
  static const String keyOfflineData = 'offline_data';

  // Languages
  static const String languageEnglish = 'en';
  static const String languageTelugu = 'te';

  // Portal IDs
  static const String portalMeebhoomi = 'meebhoomi';
  static const String portalPMKisan = 'pmkisan';
  static const String portalPMFBY = 'pmfby';
  static const String portalAPAIMS = 'apaims';

  // Service Categories
  static const String categoryLandRecords = 'land_records';
  static const String categoryAgriculture = 'agriculture';
  static const String categoryInsurance = 'insurance';
  static const String categorySubsidy = 'subsidy';
  static const String categoryAPAIMS = 'apaims';

  // Difficulty Levels
  static const String difficultyEasy = 'easy';
  static const String difficultyMedium = 'medium';
  static const String difficultyHard = 'hard';

  // Interaction Types
  static const String interactionView = 'view';
  static const String interactionSearch = 'search';
  static const String interactionBookmark = 'bookmark';
  static const String interactionComplete = 'complete';
  static const String interactionShare = 'share';

  // ML Model Configuration
  static const String mlModelFileName = 'recommendation_model.tflite';
  static const int mlInputSize = 10;
  static const double mlConfidenceThreshold = 0.7;

  // API Configuration
  static const String baseApiUrl = 'https://api.ruralportalapp.com';
  static const int apiTimeoutSeconds = 30;

  // Animation Durations
  static const Duration animationDurationShort = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 400);
  static const Duration animationDurationLong = Duration(milliseconds: 600);

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;
  static const double cardElevation = 4.0;

  // Text Sizes
  static const double titleLarge = 24.0;
  static const double titleMedium = 20.0;
  static const double titleSmall = 16.0;
  static const double bodyLarge = 16.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;

  // Icon Sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconExtraLarge = 48.0;

  // Responsive Breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  static const double desktopBreakpoint = 1200.0;

  // Max Content Widths
  static const double maxContentWidth = 1200.0;
  static const double maxFormWidth = 500.0;
  static const double maxCardListWidth = 800.0;
  static const double maxChatbotSheetWidth = 500.0;

  // Portal URLs
  static const String meebhoomiUrl = 'https://webland.ap.gov.in';
  static const String pmKisanUrl = 'https://pmkisan.gov.in';
  static const String pmfbyUrl = 'https://pmfby.gov.in';

  // Support Information
  static const String helplineNumber = '1800-XXX-XXXX';
  static const String supportEmail = 'support@ruralportalapp.com';
  static const String feedbackUrl = 'https://forms.gle/feedback';

  // Error Messages
  static const String errorNetworkUnavailable =
      'No internet connection available';
  static const String errorDataNotFound = 'Data not found';
  static const String errorGeneric = 'Something went wrong. Please try again.';

  // Success Messages
  static const String successDataSaved = 'Data saved successfully';
  static const String successBookmarkAdded = 'Added to bookmarks';
  static const String successBookmarkRemoved = 'Removed from bookmarks';

  // Districts in Andhra Pradesh
  static const List<String> andhraDistricts = [
    'Anantapur',
    'Chittoor',
    'East Godavari',
    'Guntur',
    'Krishna',
    'Kurnool',
    'Nellore',
    'Prakasam',
    'Srikakulam',
    'Visakhapatnam',
    'Vizianagaram',
    'West Godavari',
    'YSR Kadapa',
  ];

  // Common Telugu Translations
  static const Map<String, String> commonTranslations = {
    'home': 'హోమ్',
    'back': 'వెనుకకు',
    'next': 'తదుపరి',
    'submit': 'సమర్పించు',
    'search': 'వెతుకు',
    'help': 'సహాయం',
    'settings': 'సెట్టింగులు',
    'profile': 'ప్రొఫైల్',
    'bookmarks': 'బుక్‌మార్క్‌లు',
    'about': 'గురించి',
    'contact': 'సంప్రదింపు',
    'feedback': 'అభిప్రాయం',
    'share': 'పంచుకోండి',
    'download': 'డౌన్‌లోడ్',
    'upload': 'అప్‌లోడ్',
    'save': 'సేవ్',
    'cancel': 'రద్దు',
    'delete': 'తొలగించు',
    'edit': 'సవరించు',
    'view': 'చూడండి',
    'loading': 'లోడ్ అవుతోంది...',
    'error': 'లోపం',
    'success': 'విజయవంతం',
    'warning': 'హెచ్చరిక',
  };
}
