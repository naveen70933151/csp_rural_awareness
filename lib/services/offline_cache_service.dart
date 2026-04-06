/// Offline Caching Service for Government Portal Awareness App
/// Enables the app to work in low/no internet environments

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/portal_model.dart';
import '../models/chatbot_models.dart';

class OfflineCacheService extends ChangeNotifier {
  static final OfflineCacheService instance = OfflineCacheService._internal();
  factory OfflineCacheService() => instance;
  OfflineCacheService._internal();

  bool _isInitialized = false;
  bool _isOfflineMode = false;
  DateTime? _lastSyncTime;
  Map<String, dynamic> _cachedData = {};

  bool get isInitialized => _isInitialized;
  bool get isOfflineMode => _isOfflineMode;
  DateTime? get lastSyncTime => _lastSyncTime;

  // Cache keys
  static const String _keyPortals = 'cached_portals';
  static const String _keyFAQs = 'cached_faqs';
  static const String _keySchemes = 'cached_schemes';
  static const String _keyAlerts = 'cached_alerts';
  static const String _keyCropAdvisories = 'cached_crop_advisories';
  static const String _keyLastSync = 'last_sync_time';
  static const String _keyOfflineGuides = 'cached_offline_guides';

  /// Initialize cache service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Load last sync time
      final lastSyncStr = prefs.getString(_keyLastSync);
      if (lastSyncStr != null) {
        _lastSyncTime = DateTime.parse(lastSyncStr);
      }

      // Load cached data
      await _loadCachedData();

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error initializing - $e');
      _isInitialized = true;
    }
  }

  /// Load all cached data
  Future<void> _loadCachedData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load portals
    final portalsJson = prefs.getString(_keyPortals);
    if (portalsJson != null) {
      _cachedData['portals'] = jsonDecode(portalsJson);
    }

    // Load FAQs
    final faqsJson = prefs.getString(_keyFAQs);
    if (faqsJson != null) {
      _cachedData['faqs'] = jsonDecode(faqsJson);
    }

    // Load schemes
    final schemesJson = prefs.getString(_keySchemes);
    if (schemesJson != null) {
      _cachedData['schemes'] = jsonDecode(schemesJson);
    }

    // Load alerts
    final alertsJson = prefs.getString(_keyAlerts);
    if (alertsJson != null) {
      _cachedData['alerts'] = jsonDecode(alertsJson);
    }

    // Load offline guides
    final guidesJson = prefs.getString(_keyOfflineGuides);
    if (guidesJson != null) {
      _cachedData['guides'] = jsonDecode(guidesJson);
    }
  }

  /// Cache portal data
  Future<void> cachePortals(List<Portal> portals) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final portalsJson = jsonEncode(portals.map((p) => p.toJson()).toList());
      await prefs.setString(_keyPortals, portalsJson);
      _cachedData['portals'] = portals.map((p) => p.toJson()).toList();
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error caching portals - $e');
    }
  }

  /// Cache FAQ data
  Future<void> cacheFAQs(List<FAQItem> faqs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final faqsJson = jsonEncode(faqs.map((f) => f.toJson()).toList());
      await prefs.setString(_keyFAQs, faqsJson);
      _cachedData['faqs'] = faqs.map((f) => f.toJson()).toList();
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error caching FAQs - $e');
    }
  }

  /// Cache schemes data
  Future<void> cacheSchemes(List<GovernmentScheme> schemes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final schemesJson = jsonEncode(schemes.map((s) => s.toJson()).toList());
      await prefs.setString(_keySchemes, schemesJson);
      _cachedData['schemes'] = schemes.map((s) => s.toJson()).toList();
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error caching schemes - $e');
    }
  }

  /// Cache seasonal alerts
  Future<void> cacheAlerts(List<SeasonalAlert> alerts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alertsJson = jsonEncode(alerts.map((a) => a.toJson()).toList());
      await prefs.setString(_keyAlerts, alertsJson);
      _cachedData['alerts'] = alerts.map((a) => a.toJson()).toList();
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error caching alerts - $e');
    }
  }

  /// Cache offline guides
  Future<void> cacheOfflineGuides(List<OfflineGuide> guides) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final guidesJson = jsonEncode(guides.map((g) => g.toJson()).toList());
      await prefs.setString(_keyOfflineGuides, guidesJson);
      _cachedData['guides'] = guides.map((g) => g.toJson()).toList();
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error caching guides - $e');
    }
  }

  /// Get cached portals
  List<Portal> getCachedPortals() {
    final portalsJson = _cachedData['portals'];
    if (portalsJson != null && portalsJson is List) {
      return portalsJson.map((p) => Portal.fromJson(p)).toList();
    }
    return [];
  }

  /// Get cached FAQs
  List<FAQItem> getCachedFAQs() {
    final faqsJson = _cachedData['faqs'];
    if (faqsJson != null && faqsJson is List) {
      return faqsJson.map((f) => FAQItem.fromJson(f)).toList();
    }
    return [];
  }

  /// Get cached schemes
  List<GovernmentScheme> getCachedSchemes() {
    final schemesJson = _cachedData['schemes'];
    if (schemesJson != null && schemesJson is List) {
      return schemesJson.map((s) => GovernmentScheme.fromJson(s)).toList();
    }
    return [];
  }

  /// Get cached alerts
  List<SeasonalAlert> getCachedAlerts() {
    final alertsJson = _cachedData['alerts'];
    if (alertsJson != null && alertsJson is List) {
      return alertsJson.map((a) => SeasonalAlert.fromJson(a)).toList();
    }
    return [];
  }

  /// Get cached offline guides
  List<OfflineGuide> getCachedOfflineGuides() {
    final guidesJson = _cachedData['guides'];
    if (guidesJson != null && guidesJson is List) {
      return guidesJson.map((g) => OfflineGuide.fromJson(g)).toList();
    }
    return _getDefaultOfflineGuides();
  }

  /// Update sync time
  Future<void> updateSyncTime() async {
    try {
      _lastSyncTime = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLastSync, _lastSyncTime!.toIso8601String());
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error updating sync time - $e');
    }
  }

  /// Set offline mode
  void setOfflineMode(bool isOffline) {
    _isOfflineMode = isOffline;
    notifyListeners();
  }

  /// Check if data needs refresh (older than 24 hours)
  bool needsRefresh() {
    if (_lastSyncTime == null) return true;
    final difference = DateTime.now().difference(_lastSyncTime!);
    return difference.inHours >= 24;
  }

  /// Clear all cached data
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyPortals);
      await prefs.remove(_keyFAQs);
      await prefs.remove(_keySchemes);
      await prefs.remove(_keyAlerts);
      await prefs.remove(_keyOfflineGuides);
      await prefs.remove(_keyLastSync);
      _cachedData.clear();
      _lastSyncTime = null;
      notifyListeners();
    } catch (e) {
      print('OfflineCacheService: Error clearing cache - $e');
    }
  }

  /// Get default offline guides
  List<OfflineGuide> _getDefaultOfflineGuides() {
    return [
      OfflineGuide(
        id: 'guide_meebhoomi',
        title: 'How to Use Meebhoomi Portal',
        titleTelugu: 'మీభూమి పోర్టల్ ఎలా ఉపయోగించాలి',
        portalId: 'meebhoomi',
        category: 'land_records',
        steps: [
          GuideStep(
            stepNumber: 1,
            title: 'Open the Meebhoomi Website',
            titleTelugu: 'మీభూమి వెబ్‌సైట్ తెరవండి',
            description:
                'Open your browser and go to webland.ap.gov.in. This is the official AP land records portal.',
            descriptionTelugu:
                'మీ బ్రౌజర్ తెరిచి webland.ap.gov.in కు వెళ్ళండి. ఇది అధికారిక AP భూమి రికార్డుల పోర్టల్.',
            imageAsset: 'assets/images/guides/meebhoomi_step1.png',
          ),
          GuideStep(
            stepNumber: 2,
            title: 'Select Your Service',
            titleTelugu: 'మీ సేవను ఎంచుకోండి',
            description:
                'Click on the service you need - Li Adangal, ROR-1B, Pattadar Passbook, etc.',
            descriptionTelugu:
                'మీకు కావాల్సిన సేవపై క్లిక్ చేయండి - లీ అదంగాల్, ఆర్‌ఓఆర్-1బి, పట్టాదార్ పాస్‌బుక్ మొదలైనవి.',
            imageAsset: 'assets/images/guides/meebhoomi_step2.png',
          ),
          GuideStep(
            stepNumber: 3,
            title: 'Enter Location Details',
            titleTelugu: 'స్థాన వివరాలను నమోదు చేయండి',
            description:
                'Select your District, then Mandal, then Village from the dropdown menus.',
            descriptionTelugu:
                'డ్రాప్‌డౌన్ మెనూల నుండి మీ జిల్లా, తరువాత మండలం, తరువాత గ్రామం ఎంచుకోండి.',
            imageAsset: 'assets/images/guides/meebhoomi_step3.png',
          ),
          GuideStep(
            stepNumber: 4,
            title: 'Enter Survey Number',
            titleTelugu: 'సర్వే నంబర్ నమోదు చేయండి',
            description:
                'Enter your land survey number. If you don\'t know it, you can search by Pattadar name.',
            descriptionTelugu:
                'మీ భూమి సర్వే నంబర్ నమోదు చేయండి. మీకు తెలియకపోతే, పట్టాదార్ పేరుతో శోధించవచ్చు.',
            imageAsset: 'assets/images/guides/meebhoomi_step4.png',
          ),
          GuideStep(
            stepNumber: 5,
            title: 'View and Download',
            titleTelugu: 'చూడండి మరియు డౌన్‌లోడ్ చేయండి',
            description:
                'Your land record will be displayed. You can download it as PDF for your records.',
            descriptionTelugu:
                'మీ భూమి రికార్డు ప్రదర్శించబడుతుంది. మీరు దానిని PDF గా డౌన్‌లోడ్ చేయవచ్చు.',
            imageAsset: 'assets/images/guides/meebhoomi_step5.png',
          ),
        ],
        tips: [
          'Use Chrome or Firefox browser for best experience',
          'Keep your survey number handy before starting',
          'Take a screenshot of your records for backup',
        ],
        tipsTelugu: [
          'ఉత్తమ అనుభవం కోసం Chrome లేదా Firefox బ్రౌజర్ ఉపయోగించండి',
          'ప్రారంభించే ముందు మీ సర్వే నంబర్ వద్ద ఉంచండి',
          'బ్యాకప్ కోసం మీ రికార్డుల స్క్రీన్‌షాట్ తీసుకోండి',
        ],
        commonProblems: [
          CommonProblem(
            problem: 'Website not loading',
            problemTelugu: 'వెబ్‌సైట్ లోడ్ కావడం లేదు',
            solution:
                'Try during off-peak hours (early morning or late evening). Clear browser cache and try again.',
            solutionTelugu:
                'ఆఫ్-పీక్ సమయాల్లో ప్రయత్నించండి (ఉదయం లేదా సాయంత్రం). బ్రౌజర్ కాష్ క్లియర్ చేసి మళ్ళీ ప్రయత్నించండి.',
          ),
          CommonProblem(
            problem: 'Survey number not found',
            problemTelugu: 'సర్వే నంబర్ కనుగొనబడలేదు',
            solution:
                'Check if you selected correct village. Try searching by Pattadar name instead.',
            solutionTelugu:
                'మీరు సరైన గ్రామం ఎంచుకున్నారో తనిఖీ చేయండి. బదులుగా పట్టాదార్ పేరుతో శోధించడానికి ప్రయత్నించండి.',
          ),
        ],
      ),
      OfflineGuide(
        id: 'guide_pmkisan',
        title: 'PM Kisan Registration Guide',
        titleTelugu: 'పిఎం కిసాన్ రిజిస్ట్రేషన్ గైడ్',
        portalId: 'pmkisan',
        category: 'schemes',
        steps: [
          GuideStep(
            stepNumber: 1,
            title: 'Visit PM Kisan Portal',
            titleTelugu: 'పిఎం కిసాన్ పోర్టల్ సందర్శించండి',
            description: 'Go to pmkisan.gov.in official website.',
            descriptionTelugu: 'pmkisan.gov.in అధికారిక వెబ్‌సైట్‌కి వెళ్ళండి.',
            imageAsset: 'assets/images/guides/pmkisan_step1.png',
          ),
          GuideStep(
            stepNumber: 2,
            title: 'Click New Farmer Registration',
            titleTelugu: 'కొత్త రైతు రిజిస్ట్రేషన్ పై క్లిక్ చేయండి',
            description:
                'On the home page, click "New Farmer Registration" button.',
            descriptionTelugu:
                'హోమ్ పేజీలో, "New Farmer Registration" బటన్ పై క్లిక్ చేయండి.',
            imageAsset: 'assets/images/guides/pmkisan_step2.png',
          ),
          GuideStep(
            stepNumber: 3,
            title: 'Enter Aadhaar Number',
            titleTelugu: 'ఆధార్ నంబర్ నమోదు చేయండి',
            description:
                'Enter your 12-digit Aadhaar number and select your state.',
            descriptionTelugu:
                'మీ 12-అంకెల ఆధార్ నంబర్ నమోదు చేసి మీ రాష్ట్రాన్ని ఎంచుకోండి.',
            imageAsset: 'assets/images/guides/pmkisan_step3.png',
          ),
          GuideStep(
            stepNumber: 4,
            title: 'Fill Personal Details',
            titleTelugu: 'వ్యక్తిగత వివరాలు నింపండి',
            description:
                'Fill your name, address, mobile number, gender, and category.',
            descriptionTelugu:
                'మీ పేరు, చిరునామా, మొబైల్ నంబర్, లింగం మరియు వర్గం నింపండి.',
            imageAsset: 'assets/images/guides/pmkisan_step4.png',
          ),
          GuideStep(
            stepNumber: 5,
            title: 'Add Bank Details',
            titleTelugu: 'బ్యాంక్ వివరాలు జోడించండి',
            description:
                'Enter your bank account number, IFSC code, and confirm account number.',
            descriptionTelugu:
                'మీ బ్యాంక్ ఖాతా నంబర్, IFSC కోడ్ నమోదు చేసి, ఖాతా నంబర్ నిర్ధారించండి.',
            imageAsset: 'assets/images/guides/pmkisan_step5.png',
          ),
          GuideStep(
            stepNumber: 6,
            title: 'Add Land Details',
            titleTelugu: 'భూమి వివరాలు జోడించండి',
            description:
                'Enter your land details including survey number and land area.',
            descriptionTelugu:
                'సర్వే నంబర్ మరియు భూమి విస్తీర్ణంతో సహా మీ భూమి వివరాలను నమోదు చేయండి.',
            imageAsset: 'assets/images/guides/pmkisan_step6.png',
          ),
          GuideStep(
            stepNumber: 7,
            title: 'Submit Application',
            titleTelugu: 'దరఖాస్తు సమర్పించండి',
            description:
                'Review all details and submit. Save the reference number.',
            descriptionTelugu:
                'అన్ని వివరాలు సమీక్షించి సమర్పించండి. రిఫరెన్స్ నంబర్ సేవ్ చేయండి.',
            imageAsset: 'assets/images/guides/pmkisan_step7.png',
          ),
        ],
        tips: [
          'Aadhaar must be linked with mobile number for OTP',
          'Bank account should be in applicant\'s name',
          'Land records should match with revenue records',
        ],
        tipsTelugu: [
          'OTP కోసం ఆధార్ మొబైల్ నంబర్‌తో లింక్ అయి ఉండాలి',
          'బ్యాంక్ ఖాతా దరఖాస్తుదారు పేరులో ఉండాలి',
          'భూమి రికార్డులు రెవెన్యూ రికార్డులతో సరిపోవాలి',
        ],
        commonProblems: [
          CommonProblem(
            problem: 'Aadhaar OTP not received',
            problemTelugu: 'ఆధార్ OTP అందలేదు',
            solution:
                'Ensure your mobile is linked with Aadhaar. Visit nearest Aadhaar center to update.',
            solutionTelugu:
                'మీ మొబైల్ ఆధార్‌తో లింక్ అయిందని నిర్ధారించండి. అప్‌డేట్ చేయడానికి సమీపంలోని ఆధార్ కేంద్రాన్ని సందర్శించండి.',
          ),
          CommonProblem(
            problem: 'Application rejected',
            problemTelugu: 'దరఖాస్తు తిరస్కరించబడింది',
            solution:
                'Check rejection reason on portal. Correct the details and reapply.',
            solutionTelugu:
                'పోర్టల్‌లో తిరస్కరణ కారణం తనిఖీ చేయండి. వివరాలు సరిచేసి మళ్ళీ దరఖాస్తు చేయండి.',
          ),
        ],
      ),
    ];
  }
}

/// Offline Guide Model
class OfflineGuide {
  final String id;
  final String title;
  final String titleTelugu;
  final String portalId;
  final String category;
  final List<GuideStep> steps;
  final List<String> tips;
  final List<String> tipsTelugu;
  final List<CommonProblem> commonProblems;

  OfflineGuide({
    required this.id,
    required this.title,
    required this.titleTelugu,
    required this.portalId,
    required this.category,
    required this.steps,
    required this.tips,
    required this.tipsTelugu,
    this.commonProblems = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleTelugu': titleTelugu,
        'portalId': portalId,
        'category': category,
        'steps': steps.map((s) => s.toJson()).toList(),
        'tips': tips,
        'tipsTelugu': tipsTelugu,
        'commonProblems': commonProblems.map((p) => p.toJson()).toList(),
      };

  factory OfflineGuide.fromJson(Map<String, dynamic> json) => OfflineGuide(
        id: json['id'],
        title: json['title'],
        titleTelugu: json['titleTelugu'] ?? '',
        portalId: json['portalId'],
        category: json['category'],
        steps:
            (json['steps'] as List).map((s) => GuideStep.fromJson(s)).toList(),
        tips: List<String>.from(json['tips'] ?? []),
        tipsTelugu: List<String>.from(json['tipsTelugu'] ?? []),
        commonProblems: (json['commonProblems'] as List?)
                ?.map((p) => CommonProblem.fromJson(p))
                .toList() ??
            [],
      );
}

/// Guide Step Model
class GuideStep {
  final int stepNumber;
  final String title;
  final String titleTelugu;
  final String description;
  final String descriptionTelugu;
  final String? imageAsset;

  GuideStep({
    required this.stepNumber,
    required this.title,
    required this.titleTelugu,
    required this.description,
    required this.descriptionTelugu,
    this.imageAsset,
  });

  Map<String, dynamic> toJson() => {
        'stepNumber': stepNumber,
        'title': title,
        'titleTelugu': titleTelugu,
        'description': description,
        'descriptionTelugu': descriptionTelugu,
        'imageAsset': imageAsset,
      };

  factory GuideStep.fromJson(Map<String, dynamic> json) => GuideStep(
        stepNumber: json['stepNumber'],
        title: json['title'],
        titleTelugu: json['titleTelugu'] ?? '',
        description: json['description'],
        descriptionTelugu: json['descriptionTelugu'] ?? '',
        imageAsset: json['imageAsset'],
      );
}

/// Common Problem Model
class CommonProblem {
  final String problem;
  final String problemTelugu;
  final String solution;
  final String solutionTelugu;

  CommonProblem({
    required this.problem,
    required this.problemTelugu,
    required this.solution,
    required this.solutionTelugu,
  });

  Map<String, dynamic> toJson() => {
        'problem': problem,
        'problemTelugu': problemTelugu,
        'solution': solution,
        'solutionTelugu': solutionTelugu,
      };

  factory CommonProblem.fromJson(Map<String, dynamic> json) => CommonProblem(
        problem: json['problem'],
        problemTelugu: json['problemTelugu'] ?? '',
        solution: json['solution'],
        solutionTelugu: json['solutionTelugu'] ?? '',
      );
}
