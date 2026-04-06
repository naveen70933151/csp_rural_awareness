import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks user activities like portal views, searches, eligibility checks, etc.
/// Stores data in SharedPreferences for offline persistence.
class ActivityTrackerService extends ChangeNotifier {
  static final ActivityTrackerService _instance =
      ActivityTrackerService._internal();
  static ActivityTrackerService get instance => _instance;
  ActivityTrackerService._internal();

  static const String _activityKey = 'user_activities';
  static const String _statsKey = 'user_activity_stats';
  static const String _notificationsKey = 'user_notifications';
  static const String _notifEnabledKey = 'notifications_enabled';
  static const int _maxActivities = 50;
  static const int _maxNotifications = 20;

  List<UserActivity> _activities = [];
  Map<String, int> _stats = {
    'services_viewed': 0,
    'bookmarks': 0,
    'searches': 0,
    'eligibility_checks': 0,
    'portal_visits': 0,
  };
  List<AppNotification> _notifications = [];
  bool _notificationsEnabled = true;
  bool _isInitialized = false;

  List<UserActivity> get activities => List.unmodifiable(_activities);
  Map<String, int> get stats => Map.unmodifiable(_stats);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isInitialized => _isInitialized;

  /// Initialize and load saved data
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load activities
      final activitiesJson = prefs.getString(_activityKey);
      if (activitiesJson != null) {
        final List<dynamic> decoded = jsonDecode(activitiesJson);
        _activities = decoded.map((e) => UserActivity.fromJson(e)).toList();
      }

      // Load stats
      final statsJson = prefs.getString(_statsKey);
      if (statsJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(statsJson);
        _stats = decoded.map((key, value) => MapEntry(key, value as int));
      }

      // Load notifications
      final notifJson = prefs.getString(_notificationsKey);
      if (notifJson != null) {
        final List<dynamic> decoded = jsonDecode(notifJson);
        _notifications =
            decoded.map((e) => AppNotification.fromJson(e)).toList();
      }

      // Load notification preference
      _notificationsEnabled = prefs.getBool(_notifEnabledKey) ?? true;

      // Add default notifications if empty
      if (_notifications.isEmpty) {
        _addDefaultNotifications();
      }

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing activity tracker: $e');
      _isInitialized = true;
    }
  }

  void _addDefaultNotifications() {
    _notifications = [
      AppNotification(
        id: 'notif_welcome',
        title: 'Welcome to Rural Portal Guide!',
        titleTelugu: 'గ్రామీణ పోర్టల్ గైడ్‌కు స్వాగతం!',
        titleHindi: 'ग्रामीण पोर्टल गाइड में आपका स्वागत है!',
        body: 'Explore government portals and services for your benefit.',
        bodyTelugu:
            'మీ ప్రయోజనం కోసం ప్రభుత్వ పోర్టల్‌లు మరియు సేవలను అన్వేషించండి.',
        bodyHindi: 'अपने लाभ के लिए सरकारी पोर्टल और सेवाओं की खोज करें।',
        type: NotificationType.info,
        timestamp: DateTime.now(),
      ),
      AppNotification(
        id: 'notif_pmkisan',
        title: 'PM Kisan: Check Your Status',
        titleTelugu: 'PM కిసాన్: మీ స్థితి తనిఖీ చేయండి',
        titleHindi: 'PM किसान: अपनी स्थिति जांचें',
        body:
            'PM Kisan installment may have been credited. Check your status now!',
        bodyTelugu:
            'PM కిసాన్ వాయిదా జమ అయి ఉండవచ్చు. ఇప్పుడు మీ స్థితిని తనిఖీ చేయండి!',
        bodyHindi: 'PM किसान की किस्त जमा हो सकती है। अभी अपनी स्थिति जांचें!',
        type: NotificationType.scheme,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'notif_seasonal',
        title: 'Seasonal Advisory: Rabi Crop Season',
        titleTelugu: 'సీజన్ సలహా: రబీ పంట సీజన్',
        titleHindi: 'मौसमी सलाह: रबी फसल का मौसम',
        body:
            'Rabi crop season is starting. Check PMFBY for crop insurance options.',
        bodyTelugu:
            'రబీ పంట సీజన్ ప్రారంభమవుతోంది. పంట బీమా ఎంపికల కోసం PMFBY తనిఖీ చేయండి.',
        bodyHindi:
            'रबी फसल का मौसम शुरू हो रहा है। फसल बीमा विकल्पों के लिए PMFBY जांचें।',
        type: NotificationType.seasonal,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 'notif_meebhoomi',
        title: 'Meebhoomi: Verify Your Land Records',
        titleTelugu: 'మీభూమి: మీ భూమి రికార్డులను ధృవీకరించండి',
        titleHindi: 'मीभूमि: अपने भूमि रिकॉर्ड सत्यापित करें',
        body:
            'Ensure your land records are up to date on the Meebhoomi portal.',
        bodyTelugu:
            'మీభూమి పోర్టల్‌లో మీ భూమి రికార్డులు తాజాగా ఉన్నాయని నిర్ధారించుకోండి.',
        bodyHindi:
            'सुनिश्चित करें कि मीभूमि पोर्टल पर आपके भूमि रिकॉर्ड अद्यतन हैं।',
        type: NotificationType.portal,
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  /// Log a portal view activity
  Future<void> logPortalView(String portalName,
      {String? portalNameTelugu}) async {
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.portalView,
      title: 'Viewed $portalName Portal',
      titleTelugu: '${portalNameTelugu ?? portalName} పోర్టల్ చూసారు',
      titleHindi: '$portalName पोर्टल देखा',
      icon: Icons.landscape.codePoint,
      color: 0xFF2196F3,
      timestamp: DateTime.now(),
    ));
    _stats['portal_visits'] = (_stats['portal_visits'] ?? 0) + 1;
    _stats['services_viewed'] = (_stats['services_viewed'] ?? 0) + 1;
    await _saveAll();
  }

  /// Log a service view activity
  Future<void> logServiceView(String serviceName,
      {String? serviceNameTelugu}) async {
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.serviceView,
      title: 'Viewed $serviceName',
      titleTelugu: '${serviceNameTelugu ?? serviceName} చూసారు',
      titleHindi: '$serviceName देखा',
      icon: Icons.build.codePoint,
      color: 0xFF4CAF50,
      timestamp: DateTime.now(),
    ));
    _stats['services_viewed'] = (_stats['services_viewed'] ?? 0) + 1;
    await _saveAll();
  }

  /// Log a search activity
  Future<void> logSearch(String query) async {
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.search,
      title: 'Searched "$query"',
      titleTelugu: '"$query" వెతికారు',
      titleHindi: '"$query" खोजा',
      icon: Icons.search.codePoint,
      color: 0xFF9C27B0,
      timestamp: DateTime.now(),
    ));
    _stats['searches'] = (_stats['searches'] ?? 0) + 1;
    await _saveAll();
  }

  /// Log an eligibility check
  Future<void> logEligibilityCheck(String schemeName) async {
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.eligibilityCheck,
      title: 'Checked $schemeName Eligibility',
      titleTelugu: '$schemeName అర్హత తనిఖీ చేసారు',
      titleHindi: '$schemeName पात्रता जांची',
      icon: Icons.fact_check.codePoint,
      color: 0xFFFF9800,
      timestamp: DateTime.now(),
    ));
    _stats['eligibility_checks'] = (_stats['eligibility_checks'] ?? 0) + 1;
    await _saveAll();
  }

  /// Log a survey number lookup
  Future<void> logSurveyLookup(String surveyNumber) async {
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.surveyLookup,
      title: 'Looked up Survey #$surveyNumber',
      titleTelugu: 'సర్వే #$surveyNumber చూసారు',
      titleHindi: 'सर्वे #$surveyNumber देखा',
      icon: Icons.map.codePoint,
      color: 0xFF607D8B,
      timestamp: DateTime.now(),
    ));
    await _saveAll();
  }

  /// Log a chatbot interaction
  Future<void> logChatbotQuery(String query) async {
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.chatbotQuery,
      title:
          'Asked chatbot: "${query.length > 30 ? '${query.substring(0, 30)}...' : query}"',
      titleTelugu: 'చాట్‌బాట్‌ను అడిగారు',
      titleHindi: 'चैटबॉट से पूछा',
      icon: Icons.chat.codePoint,
      color: 0xFF00BCD4,
      timestamp: DateTime.now(),
    ));
    await _saveAll();
  }

  /// Add a bookmark
  Future<void> logBookmark(String itemName) async {
    _stats['bookmarks'] = (_stats['bookmarks'] ?? 0) + 1;
    await _addActivity(UserActivity(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      type: ActivityType.bookmark,
      title: 'Bookmarked $itemName',
      titleTelugu: '$itemName బుక్‌మార్క్ చేసారు',
      titleHindi: '$itemName बुकमार्क किया',
      icon: Icons.bookmark.codePoint,
      color: 0xFFF44336,
      timestamp: DateTime.now(),
    ));
    await _saveAll();
  }

  /// Toggle notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifEnabledKey, enabled);
    notifyListeners();
  }

  /// Mark notification as read
  Future<void> markNotificationRead(String notifId) async {
    final index = _notifications.indexWhere((n) => n.id == notifId);
    if (index >= 0) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveNotifications();
      notifyListeners();
    }
  }

  /// Mark all notifications as read
  Future<void> markAllNotificationsRead() async {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _saveNotifications();
    notifyListeners();
  }

  /// Get time ago string for display
  String getTimeAgo(DateTime dateTime, String langCode) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) {
      return _timeText('Just now', 'ఇప్పుడే', 'अभी', langCode);
    } else if (diff.inMinutes < 60) {
      return _timeText(
          '${diff.inMinutes}m ago',
          '${diff.inMinutes} నిమి క్రితం',
          '${diff.inMinutes} मि पहले',
          langCode);
    } else if (diff.inHours < 24) {
      return _timeText('${diff.inHours}h ago', '${diff.inHours} గంటల క్రితం',
          '${diff.inHours} घंटे पहले', langCode);
    } else if (diff.inDays < 7) {
      return _timeText('${diff.inDays}d ago', '${diff.inDays} రోజుల క్రితం',
          '${diff.inDays} दिन पहले', langCode);
    } else {
      final weeks = (diff.inDays / 7).floor();
      return _timeText('${weeks}w ago', '$weeks వారాల క్రితం',
          '$weeks सप्ताह पहले', langCode);
    }
  }

  String _timeText(String en, String te, String hi, String langCode) {
    switch (langCode) {
      case 'te':
        return te;
      case 'hi':
        return hi;
      default:
        return en;
    }
  }

  Future<void> _addActivity(UserActivity activity) async {
    _activities.insert(0, activity);
    if (_activities.length > _maxActivities) {
      _activities = _activities.sublist(0, _maxActivities);
    }
    notifyListeners();
  }

  Future<void> _saveAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activityKey,
          jsonEncode(_activities.map((e) => e.toJson()).toList()));
      await prefs.setString(_statsKey, jsonEncode(_stats));
    } catch (e) {
      debugPrint('Error saving activities: $e');
    }
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_notificationsKey,
          jsonEncode(_notifications.map((e) => e.toJson()).toList()));
    } catch (e) {
      debugPrint('Error saving notifications: $e');
    }
  }
}

/// Types of user activities
enum ActivityType {
  portalView,
  serviceView,
  search,
  eligibilityCheck,
  surveyLookup,
  chatbotQuery,
  bookmark,
}

/// Types of notifications
enum NotificationType {
  info,
  scheme,
  seasonal,
  portal,
  alert,
}

/// Model for a user activity
class UserActivity {
  final String id;
  final ActivityType type;
  final String title;
  final String titleTelugu;
  final String titleHindi;
  final int icon;
  final int color;
  final DateTime timestamp;

  UserActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.titleTelugu,
    required this.titleHindi,
    required this.icon,
    required this.color,
    required this.timestamp,
  });

  String getLocalizedTitle(String langCode) {
    switch (langCode) {
      case 'te':
        return titleTelugu;
      case 'hi':
        return titleHindi;
      default:
        return title;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'title': title,
        'titleTelugu': titleTelugu,
        'titleHindi': titleHindi,
        'icon': icon,
        'color': color,
        'timestamp': timestamp.toIso8601String(),
      };

  factory UserActivity.fromJson(Map<String, dynamic> json) => UserActivity(
        id: json['id'],
        type: ActivityType.values[json['type']],
        title: json['title'],
        titleTelugu: json['titleTelugu'] ?? json['title'],
        titleHindi: json['titleHindi'] ?? json['title'],
        icon: json['icon'],
        color: json['color'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}

/// Model for an app notification
class AppNotification {
  final String id;
  final String title;
  final String titleTelugu;
  final String titleHindi;
  final String body;
  final String bodyTelugu;
  final String bodyHindi;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.titleTelugu,
    required this.titleHindi,
    required this.body,
    required this.bodyTelugu,
    required this.bodyHindi,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  String getLocalizedTitle(String langCode) {
    switch (langCode) {
      case 'te':
        return titleTelugu;
      case 'hi':
        return titleHindi;
      default:
        return title;
    }
  }

  String getLocalizedBody(String langCode) {
    switch (langCode) {
      case 'te':
        return bodyTelugu;
      case 'hi':
        return bodyHindi;
      default:
        return body;
    }
  }

  IconData get typeIcon {
    switch (type) {
      case NotificationType.info:
        return Icons.info;
      case NotificationType.scheme:
        return Icons.account_balance;
      case NotificationType.seasonal:
        return Icons.eco;
      case NotificationType.portal:
        return Icons.web;
      case NotificationType.alert:
        return Icons.warning;
    }
  }

  Color get typeColor {
    switch (type) {
      case NotificationType.info:
        return const Color(0xFF2196F3);
      case NotificationType.scheme:
        return const Color(0xFF4CAF50);
      case NotificationType.seasonal:
        return const Color(0xFFFF9800);
      case NotificationType.portal:
        return const Color(0xFF9C27B0);
      case NotificationType.alert:
        return const Color(0xFFF44336);
    }
  }

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        titleTelugu: titleTelugu,
        titleHindi: titleHindi,
        body: body,
        bodyTelugu: bodyTelugu,
        bodyHindi: bodyHindi,
        type: type,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleTelugu': titleTelugu,
        'titleHindi': titleHindi,
        'body': body,
        'bodyTelugu': bodyTelugu,
        'bodyHindi': bodyHindi,
        'type': type.index,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'],
        title: json['title'],
        titleTelugu: json['titleTelugu'] ?? json['title'],
        titleHindi: json['titleHindi'] ?? json['title'],
        body: json['body'],
        bodyTelugu: json['bodyTelugu'] ?? json['body'],
        bodyHindi: json['bodyHindi'] ?? json['body'],
        type: NotificationType.values[json['type']],
        timestamp: DateTime.parse(json['timestamp']),
        isRead: json['isRead'] ?? false,
      );
}
