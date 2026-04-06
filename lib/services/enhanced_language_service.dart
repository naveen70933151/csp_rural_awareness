import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';

class LanguageService extends ChangeNotifier {
  Locale _currentLocale = const Locale('en', 'US');
  bool _isInitialized = false;

  Locale get currentLocale => _currentLocale;
  String get currentLanguageCode => _currentLocale.languageCode;
  bool get isInitialized => _isInitialized;

  // Supported languages for Indian users (All 22 scheduled languages + English)
  static const Map<String, Map<String, String>> supportedLanguages = {
    'en': {
      'name': 'English',
      'nativeName': 'English',
      'code': 'en',
      'country': 'US',
    },
    'hi': {
      'name': 'Hindi',
      'nativeName': 'हिन्दी',
      'code': 'hi',
      'country': 'IN',
    },
    'te': {
      'name': 'Telugu',
      'nativeName': 'తెలుగు',
      'code': 'te',
      'country': 'IN',
    },
    'ta': {
      'name': 'Tamil',
      'nativeName': 'தமிழ்',
      'code': 'ta',
      'country': 'IN',
    },
    'kn': {
      'name': 'Kannada',
      'nativeName': 'ಕನ್ನಡ',
      'code': 'kn',
      'country': 'IN',
    },
    'ml': {
      'name': 'Malayalam',
      'nativeName': 'മലയാളം',
      'code': 'ml',
      'country': 'IN',
    },
    'bn': {
      'name': 'Bengali',
      'nativeName': 'বাংলা',
      'code': 'bn',
      'country': 'IN',
    },
    'gu': {
      'name': 'Gujarati',
      'nativeName': 'ગુજરાતી',
      'code': 'gu',
      'country': 'IN',
    },
    'mr': {
      'name': 'Marathi',
      'nativeName': 'मराठी',
      'code': 'mr',
      'country': 'IN',
    },
    'pa': {
      'name': 'Punjabi',
      'nativeName': 'ਪੰਜਾਬੀ',
      'code': 'pa',
      'country': 'IN',
    },
    'or': {
      'name': 'Odia',
      'nativeName': 'ଓଡ଼ିଆ',
      'code': 'or',
      'country': 'IN',
    },
    'as': {
      'name': 'Assamese',
      'nativeName': 'অসমীয়া',
      'code': 'as',
      'country': 'IN',
    },
    'ur': {
      'name': 'Urdu',
      'nativeName': 'اردو',
      'code': 'ur',
      'country': 'IN',
    },
    'sd': {
      'name': 'Sindhi',
      'nativeName': 'سنڌي',
      'code': 'sd',
      'country': 'IN',
    },
    'ks': {
      'name': 'Kashmiri',
      'nativeName': 'کٲشُر',
      'code': 'ks',
      'country': 'IN',
    },
    'ne': {
      'name': 'Nepali',
      'nativeName': 'नेपाली',
      'code': 'ne',
      'country': 'IN',
    },
    'sa': {
      'name': 'Sanskrit',
      'nativeName': 'संस्कृतम्',
      'code': 'sa',
      'country': 'IN',
    },
    'kok': {
      'name': 'Konkani',
      'nativeName': 'कोंकणी',
      'code': 'kok',
      'country': 'IN',
    },
    'mai': {
      'name': 'Maithili',
      'nativeName': 'मैथिली',
      'code': 'mai',
      'country': 'IN',
    },
    'doi': {
      'name': 'Dogri',
      'nativeName': 'डोगरी',
      'code': 'doi',
      'country': 'IN',
    },
    'mni': {
      'name': 'Manipuri',
      'nativeName': 'মৈতৈলোন্',
      'code': 'mni',
      'country': 'IN',
    },
    'sat': {
      'name': 'Santali',
      'nativeName': 'ᱥᱟᱱᱛᱟᱲᱤ',
      'code': 'sat',
      'country': 'IN',
    },
    'bo': {
      'name': 'Bodo',
      'nativeName': 'बड़ो',
      'code': 'bo',
      'country': 'IN',
    },
  };

  // Translation mappings for all supported languages
  static const Map<String, Map<String, String>> translations = {
    // Common texts
    'home': {
      'en': 'Home',
      'hi': 'होम',
      'te': 'హోమ్',
      'ta': 'முகப்பு',
      'kn': 'ಮುಖಪುಟ',
      'ml': 'ഹോം',
      'bn': 'হোম',
      'gu': 'હોમ',
      'mr': 'होम',
      'pa': 'ਘਰ',
      'or': 'ହୋମ',
      'as': 'হোম',
      'ur': 'ہوم',
      'sd': 'گھر',
      'ks': 'گَر',
      'ne': 'गृह',
      'sa': 'गृहम्',
    },
    'search': {
      'en': 'Search',
      'hi': 'खोजें',
      'te': 'వెతుకు',
      'ta': 'தேடல்',
      'kn': 'ಹುಡುಕಿ',
      'ml': 'തിരയുക',
      'bn': 'অনুসন্ধান',
      'gu': 'શોધો',
      'mr': 'शोधा',
      'pa': 'ਖੋਜੋ',
      'or': 'ଖୋଜ',
      'as': 'সন্ধান',
      'ur': 'تلاش',
      'ne': 'खोज्नुहोस्',
    },
    'profile': {
      'en': 'Profile',
      'hi': 'प्रोफ़ाइल',
      'te': 'ప్రొఫైల్',
      'ta': 'சுயவிவரம்',
      'kn': 'ಪ್ರೊಫೈಲ್',
      'ml': 'പ്രൊഫൈൽ',
      'bn': 'প্রোফাইল',
      'gu': 'પ્રોફાઇલ',
      'mr': 'प्रोफाइल',
      'pa': 'ਪ੍ਰੋਫਾਈਲ',
      'or': 'ପ୍ରୋଫାଇଲ',
      'as': 'প্ৰফাইল',
      'ur': 'پروفائل',
      'ne': 'प्रोफाइल',
    },
    'login': {
      'en': 'Login',
      'hi': 'लॉगिन',
      'te': 'లాగిన్',
      'ta': 'உள்நுழைவு',
      'kn': 'ಲಾಗಿನ್',
      'ml': 'ലോഗിൻ',
      'bn': 'লগইন',
      'gu': 'લૉગિન',
      'mr': 'लॉगिन',
      'pa': 'ਲਾਗਇਨ',
      'or': 'ଲଗଇନ',
      'ur': 'لاگ ان',
      'ne': 'लगइन',
    },
    'password': {
      'en': 'Password',
      'hi': 'पासवर्ड',
      'te': 'పాస్‌వర్డ్',
      'ta': 'கடவுச்சொல்',
      'kn': 'ಪಾಸ್‌ವರ್ಡ್',
      'ml': 'പാസ്‌വേഡ്',
      'bn': 'পাসওয়ার্ড',
      'gu': 'પાસવર્ડ',
      'mr': 'पासवर्ड',
      'pa': 'ਪਾਸਵਰਡ',
      'or': 'ପାସୱାର୍ଡ',
      'ur': 'پاس ورڈ',
      'ne': 'पासवर्ड',
    },
    'signup': {
      'en': 'Sign Up',
      'hi': 'साइन अप',
      'te': 'సైన్ అప్',
      'ta': 'பதிவு செய்க',
      'kn': 'ಸೈನ್ ಅಪ್',
      'ml': 'സൈൻ അപ്പ്',
      'bn': 'সাইন আপ',
      'gu': 'સાઇન અપ',
      'mr': 'साइन अप',
      'pa': 'ਸਾਈਨ ਅਪ',
      'or': 'ସାଇନ ଅପ',
      'ur': 'سائن اپ',
      'ne': 'साइन अप',
    },
    'email': {
      'en': 'Email',
      'hi': 'ईमेल',
      'te': 'ఇమెయిల్',
      'ta': 'மின்னஞ்சல்',
      'kn': 'ಇಮೇಲ್',
      'ml': 'ഇമെയിൽ',
      'bn': 'ইমেইল',
      'gu': 'ઇમેઇલ',
      'mr': 'ईमेल',
      'pa': 'ਈਮੇਲ',
      'or': 'ଇମେଲ',
      'ur': 'ای میل',
      'ne': 'इमेल',
    },
    'government_portals': {
      'en': 'Government Portals',
      'hi': 'सरकारी पोर्टल',
      'te': 'ప్రభుత్వ పోర్టల్స్',
      'ta': 'அரசு போர்ட்டல்கள்',
      'kn': 'ಸರ್ಕಾರಿ ಪೋರ್ಟಲ್‌ಗಳು',
      'ml': 'സർക്കാർ പോർട്ടലുകൾ',
      'bn': 'সরকারি পোর্টাল',
      'gu': 'સરકારી પોર્ટલ',
      'mr': 'सरकारी पोर्टल',
      'pa': 'ਸਰਕਾਰੀ ਪੋਰਟਲ',
      'or': 'ସରକାରୀ ପୋର୍ଟାଲ',
      'ur': 'سرکاری پورٹل',
      'ne': 'सरकारी पोर्टल',
    },
    'welcome_message': {
      'en': 'Learn about government portals and services',
      'hi': 'सरकारी पोर्टल और सेवाओं के बारे में जानें',
      'te': 'ప్రభుత్వ పోర్టల్స్ మరియు సేవల గురించి తెలుసుకోండి',
      'ta': 'அரசு போர்ட்டல்கள் மற்றும் சேவைகள் பற்றி அறியுங்கள்',
      'kn': 'ಸರ್ಕಾರಿ ಪೋರ್ಟಲ್‌ಗಳು ಮತ್ತು ಸೇವೆಗಳ ಬಗ್ಗೆ ತಿಳಿಯಿರಿ',
      'ml': 'സർക്കാർ പോർട്ടലുകളെയും സേവനങ്ങളെയും കുറിച്ച് അറിയുക',
      'bn': 'সরকারি পোর্টাল এবং সেবা সম্পর্কে জানুন',
      'gu': 'સરકારી પોર્ટલ અને સેવાઓ વિશે જાણો',
      'mr': 'सरकारी पोर्टल आणि सेवांबद्दल जाणून घ्या',
      'pa': 'ਸਰਕਾਰੀ ਪੋਰਟਲ ਅਤੇ ਸੇਵਾਵਾਂ ਬਾਰੇ ਜਾਣੋ',
      'or': 'ସରକାରୀ ପୋର୍ଟାଲ ଏବଂ ସେବା ବିଷୟରେ ଜାଣନ୍ତୁ',
      'ur': 'سرکاری پورٹل اور خدمات کے بارے میں جانیں',
      'ne': 'सरकारी पोर्टल र सेवाहरूको बारेमा जान्नुहोस्',
    },
    'language': {
      'en': 'Language',
      'hi': 'भाषा',
      'te': 'భాష',
      'ta': 'மொழி',
      'kn': 'ಭಾಷೆ',
      'ml': 'ഭാഷ',
      'bn': 'ভাষা',
      'gu': 'ભાષા',
      'mr': 'भाषा',
      'pa': 'ਭਾਸ਼ਾ',
      'or': 'ଭାଷା',
      'ur': 'زبان',
      'ne': 'भाषा',
    },
    'logout': {
      'en': 'Logout',
      'hi': 'लॉग आउट',
      'te': 'లాగ్ అవుట్',
      'ta': 'வெளியேறு',
      'kn': 'ಲಾಗ್ ಔಟ್',
      'ml': 'ലോഗ് ഔട്ട്',
      'bn': 'লগ আউট',
      'gu': 'લૉગ આઉટ',
      'mr': 'लॉग आउट',
      'pa': 'ਲਾਗ ਆਊਟ',
      'or': 'ଲଗ ଆଉଟ',
      'ur': 'لاگ آؤٹ',
      'ne': 'लग आउट',
    },
    'notifications': {
      'en': 'Notifications',
      'hi': 'सूचनाएँ',
      'te': 'నోటిఫికేషన్లు',
      'ta': 'அறிவிப்புகள்',
      'kn': 'ಅಧಿಸೂಚನೆಗಳು',
      'ml': 'അറിയിപ്പുകൾ',
      'bn': 'বিজ্ঞপ্তি',
      'gu': 'સૂચનાઓ',
      'mr': 'सूचना',
      'pa': 'ਸੂਚਨਾਵਾਂ',
      'or': 'ବିଜ୍ଞପ୍ତି',
      'ur': 'اطلاعات',
      'ne': 'सूचनाहरू',
    },
    'settings': {
      'en': 'Settings',
      'hi': 'सेटिंग्स',
      'te': 'సెట్టింగ్‌లు',
      'ta': 'அமைப்புகள்',
      'kn': 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
      'ml': 'ക്രമീകരണങ്ങൾ',
      'bn': 'সেটিংস',
      'gu': 'સેટિંગ્સ',
      'mr': 'सेटिंग्ज',
      'pa': 'ਸੈਟਿੰਗਜ਼',
      'or': 'ସେଟିଂ',
      'ur': 'ترتیبات',
      'ne': 'सेटिङ्',
    },
    'about': {
      'en': 'About',
      'hi': 'जानकारी',
      'te': 'గురించి',
      'ta': 'பற்றி',
      'kn': 'ಬಗ್ಗೆ',
      'ml': 'കുറിച്ച്',
      'bn': 'সম্পর্কে',
      'gu': 'વિશે',
      'mr': 'बद्दल',
      'pa': 'ਬਾਰੇ',
      'or': 'ବିଷୟରେ',
      'ur': 'بارے میں',
      'ne': 'बारेमा',
    },
    'help': {
      'en': 'Help & Support',
      'hi': 'सहायता और समर्थन',
      'te': 'సహాయం మరియు మద్దతు',
      'ta': 'உதவி & ஆதரவு',
      'kn': 'ಸಹಾಯ ಮತ್ತು ಬೆಂಬಲ',
      'ml': 'സഹായവും പിന്തുണയും',
      'bn': 'সাহায্য ও সমর্থন',
      'gu': 'મદદ અને સમર્થન',
      'mr': 'मदत आणि समर्थन',
      'pa': 'ਮਦਦ ਅਤੇ ਸਹਾਇਤਾ',
      'or': 'ସାହାଯ୍ୟ ଏବଂ ସମର୍ଥନ',
      'ur': 'مدد اور سپورٹ',
      'ne': 'मद्दत र सहयोग',
    },
    'feedback': {
      'en': 'Feedback',
      'hi': 'प्रतिक्रिया',
      'te': 'అభిప్రాయం',
      'ta': 'கருத்து',
      'kn': 'ಪ್ರತಿಕ್ರಿಯೆ',
      'ml': 'ഫീഡ്ബാക്ക്',
      'bn': 'মতামত',
      'gu': 'પ્રતિસાદ',
      'mr': 'अभिप्राय',
      'pa': 'ਫੀਡਬੈਕ',
      'or': 'ମତାମତ',
      'ur': 'رائے',
      'ne': 'प्रतिक्रिया',
    },
    'services': {
      'en': 'Services',
      'hi': 'सेवाएँ',
      'te': 'సేవలు',
      'ta': 'சேவைகள்',
      'kn': 'ಸೇವೆಗಳು',
      'ml': 'സേവനങ്ങൾ',
      'bn': 'সেবা',
      'gu': 'સેવાઓ',
      'mr': 'सेवा',
      'pa': 'ਸੇਵਾਵਾਂ',
      'or': 'ସେବା',
      'ur': 'خدمات',
      'ne': 'सेवाहरू',
    },
    'bookmarks': {
      'en': 'Bookmarks',
      'hi': 'बुकमार्क',
      'te': 'బుక్‌మార్క్‌లు',
      'ta': 'புத்தகக்குறிகள்',
      'kn': 'ಬುಕ್‌ಮಾರ್ಕ್‌ಗಳು',
      'ml': 'ബുക്ക്‌മാർക്കുകൾ',
      'bn': 'বুকমার্ক',
      'gu': 'બુકમાર્ક',
      'mr': 'बुकमार्क',
      'pa': 'ਬੁੱਕਮਾਰਕ',
      'or': 'ବୁକମାର୍କ',
      'ur': 'بک مارکس',
      'ne': 'बुकमार्क',
    },
    'recent_activity': {
      'en': 'Recent Activity',
      'hi': 'हाल की गतिविधि',
      'te': 'ఇటీవలి కార్యాచరణ',
      'ta': 'சமீபத்திய செயல்பாடு',
      'kn': 'ಇತ್ತೀಚಿನ ಚಟುವಟಿಕೆ',
      'ml': 'സമീപകാല പ്രവർത്തനം',
      'bn': 'সাম্প্রতিক কার্যকলাপ',
      'gu': 'તાજેતરની પ્રવૃત્તિ',
      'mr': 'अलीकडील क्रियाकलाप',
      'pa': 'ਹਾਲੀਆ ਗਤੀਵਿਧੀ',
      'or': 'ସାମ୍ପ୍ରତିକ କାର୍ଯ୍ୟକଳାପ',
      'ur': 'حالیہ سرگرمی',
      'ne': 'हालको गतिविधि',
    },
  };

  // Get list of supported languages
  static List<Map<String, String>> getSupportedLanguages() {
    return supportedLanguages.values.toList();
  }

  // Get current language info
  Map<String, String> getCurrentLanguageInfo() {
    return supportedLanguages[currentLanguageCode] ?? supportedLanguages['en']!;
  }

  // Initialize language service
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString(AppConstants.keyLanguage) ?? 'en';

      final languageInfo = supportedLanguages[savedLanguage];
      if (languageInfo != null) {
        _currentLocale = Locale(savedLanguage, languageInfo['country']!);
      }

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing language service: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Change language
  Future<void> changeLanguage(String languageCode) async {
    try {
      if (!supportedLanguages.containsKey(languageCode)) {
        languageCode = 'en'; // fallback to English
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyLanguage, languageCode);

      final languageInfo = supportedLanguages[languageCode]!;
      _currentLocale = Locale(languageCode, languageInfo['country']!);
      notifyListeners();
    } catch (e) {
      print('Error changing language: $e');
    }
  }

  // Get translated text
  String getText(String key, {String? fallback}) {
    final translationMap = translations[key];
    if (translationMap != null) {
      return translationMap[currentLanguageCode] ??
          translationMap['en'] ??
          fallback ??
          key;
    }
    return fallback ?? key;
  }

  // Get text with direct translations (for backward compatibility)
  String getTextDirect(
      {required String english, String? telugu, String? hindi, String? tamil}) {
    switch (currentLanguageCode) {
      case 'te':
        return telugu ?? english;
      case 'hi':
        return hindi ?? english;
      case 'ta':
        return tamil ?? english;
      default:
        return english;
    }
  }

  // Get common text (for backward compatibility)
  String getCommonText(String key) {
    return getText(key);
  }

  // Portal specific translations
  String getPortalName(String portalId) {
    switch (portalId) {
      case AppConstants.portalMeebhoomi:
        return getText('meebhoomi', fallback: 'Meebhoomi');
      case AppConstants.portalPMKisan:
        return getText('pm_kisan', fallback: 'PM Kisan');
      case AppConstants.portalPMFBY:
        return getText('pmfby', fallback: 'PMFBY');
      default:
        return portalId;
    }
  }

  // Helper method for direct text with multi-language support
  // Supports all 23 Indian languages with English fallback
  String getTextDual({
    required String english,
    required String telugu,
    String? hindi,
    String? tamil,
    String? kannada,
    String? malayalam,
    String? bengali,
    String? gujarati,
    String? marathi,
    String? punjabi,
    String? odia,
    String? urdu,
    String? assamese,
  }) {
    switch (currentLanguageCode) {
      case 'te':
        return telugu;
      case 'hi':
        return hindi ?? english;
      case 'ta':
        return tamil ?? english;
      case 'kn':
        return kannada ?? english;
      case 'ml':
        return malayalam ?? english;
      case 'bn':
        return bengali ?? english;
      case 'gu':
        return gujarati ?? english;
      case 'mr':
        return marathi ?? english;
      case 'pa':
        return punjabi ?? english;
      case 'or':
        return odia ?? english;
      case 'ur':
        return urdu ?? english;
      case 'as':
        return assamese ?? english;
      default:
        return english;
    }
  }

  // Map-based translation method for fully localized strings
  // Pass a Map<String, String> with language codes as keys
  String tr(Map<String, String> translations) {
    return translations[currentLanguageCode] ??
        translations['en'] ??
        translations.values.first;
  }

  // Difficulty text helper - supports all languages
  String getDifficultyText(String difficulty) {
    final Map<String, Map<String, String>> difficultyMap = {
      'Easy': {
        'en': 'Easy',
        'te': 'సులభం',
        'hi': 'आसान',
        'ta': 'எளிது',
        'kn': 'ಸುಲಭ',
        'ml': 'എളുപ്പം',
        'bn': 'সহজ',
        'gu': 'સરળ',
        'mr': 'सोपे',
        'pa': 'ਆਸਾਨ',
      },
      'Medium': {
        'en': 'Medium',
        'te': 'మధ్యమం',
        'hi': 'मध्यम',
        'ta': 'நடுத்தரம்',
        'kn': 'ಮಧ್ಯಮ',
        'ml': 'ഇടത്തരം',
        'bn': 'মাঝারি',
        'gu': 'મધ્યમ',
        'mr': 'मध्यम',
        'pa': 'ਮੱਧਮ',
      },
      'Hard': {
        'en': 'Hard',
        'te': 'కష్టం',
        'hi': 'कठिन',
        'ta': 'கடினம்',
        'kn': 'ಕಠಿಣ',
        'ml': 'കഠിനം',
        'bn': 'কঠিন',
        'gu': 'અઘરું',
        'mr': 'कठीण',
        'pa': 'ਔਖਾ',
      },
    };

    final map = difficultyMap[difficulty];
    if (map != null) {
      return map[currentLanguageCode] ?? map['en'] ?? difficulty;
    }
    return difficulty;
  }

  // Time estimate text helper - supports all languages
  String getTimeEstimateText(int minutes) {
    final Map<String, String> suffixes = {
      'en': 'm',
      'te': 'నిమి',
      'hi': 'मि',
      'ta': 'நி',
      'kn': 'ನಿ',
      'ml': 'മി',
      'bn': 'মি',
      'gu': 'મિ',
      'mr': 'मि',
      'pa': 'ਮਿ',
    };
    final suffix = suffixes[currentLanguageCode] ?? 'm';
    return '$minutes$suffix';
  }

  List<String> get supportedLanguageCodes => supportedLanguages.keys.toList();

  String getLanguageName(String languageCode) {
    return supportedLanguages[languageCode]?['name'] ?? 'Unknown';
  }

  String getNativeLanguageName(String languageCode) {
    return supportedLanguages[languageCode]?['nativeName'] ?? 'Unknown';
  }

  bool get isEnglish => _currentLocale.languageCode == 'en';
  bool get isTelugu => _currentLocale.languageCode == 'te';

  void toggleLanguage() {
    _currentLocale = _currentLocale.languageCode == 'en'
        ? const Locale('te', 'IN')
        : const Locale('en', 'US');
    notifyListeners();
  }
}
