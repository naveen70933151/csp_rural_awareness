/// URL Launcher Service
/// Handles opening external URLs, phone calls, emails, and app stores
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherService {
  static final UrlLauncherService _instance = UrlLauncherService._internal();
  static UrlLauncherService get instance => _instance;
  UrlLauncherService._internal();

  /// Government Portal URLs
  static const Map<String, String> portalUrls = {
    'meebhoomi': 'https://meebhoomi.ap.gov.in',
    'pmkisan': 'https://pmkisan.gov.in',
    'pm_kisan': 'https://pmkisan.gov.in',
    'pmfby': 'https://pmfby.gov.in',
    'dharani': 'https://dharani.telangana.gov.in',
    'bhubharathi': 'https://bhubharathi.ap.gov.in',
    'agristack': 'https://agristack.gov.in',
    'ap_aims': 'https://aims.ap.gov.in',
    'pmkusum': 'https://pmkusum.mnre.gov.in',
    'nfsm': 'https://nfsm.gov.in',
    'midh': 'https://midh.gov.in',
    'agmarknet': 'https://agmarknet.gov.in',
    'apagrisnet': 'https://apagrisnet.gov.in',
    'enam': 'https://enam.gov.in',
    'soil_health': 'https://soilhealth.dac.gov.in',
    'mkisan': 'https://mkisan.gov.in',
    'kisan_suvidha': 'https://kisansuvidha.gov.in',
    'dbt_agriculture': 'https://dbtagriculture.bihar.gov.in',
    'registration_ap': 'https://registration.ap.gov.in',
    'meeseva': 'https://meeseva.gov.in',
    'gswan': 'https://gswan.gov.in',
    'csc': 'https://csc.gov.in',
  };

  /// Helpline numbers
  static const Map<String, String> helplineNumbers = {
    'kisan_call_center': '1800-180-1551',
    'pm_kisan_helpline': '155261',
    'pmfby_helpline': '1800-180-1551',
    'meebhoomi_helpline': '1800-425-4440',
    'agriculture_ap': '0863-2340999',
    'grama_sachivalayam': '1902',
    'cyber_crime': '1930',
    'women_helpline': '181',
    'child_helpline': '1098',
    'police': '100',
    'ambulance': '108',
  };

  /// Open URL in browser
  Future<bool> openUrl(String url) async {
    try {
      final String normalizedUrl = _normalizeUrl(url);
      final Uri uri = Uri.parse(normalizedUrl);

      // Prefer direct launch in release builds; canLaunchUrl may return false on some devices.
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        return true;
      }

      // Fallback to in-app browser when no external handler is available.
      return await launchUrl(
        uri,
        mode: LaunchMode.inAppBrowserView,
      );
    } catch (e) {
      debugPrint('Error opening URL: $e');
      return false;
    }
  }

  /// Open portal by ID
  Future<bool> openPortal(String portalId) async {
    final url = portalUrls[portalId.toLowerCase()];
    if (url != null) {
      return await openUrl(url);
    }
    return false;
  }

  /// Open URL in WebView (in-app browser)
  Future<bool> openUrlInApp(String url) async {
    try {
      final Uri uri = Uri.parse(_normalizeUrl(url));
      return await launchUrl(
        uri,
        mode: LaunchMode.inAppWebView,
        webViewConfiguration: const WebViewConfiguration(
          enableJavaScript: true,
          enableDomStorage: true,
        ),
      );
    } catch (e) {
      debugPrint('Error opening URL in app: $e');
      return false;
    }
  }

  /// Make phone call
  Future<bool> makeCall(String phoneNumber) async {
    try {
      final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Error making call: $e');
      return false;
    }
  }

  /// Call helpline by ID
  Future<bool> callHelpline(String helplineId) async {
    final number = helplineNumbers[helplineId.toLowerCase()];
    if (number != null) {
      return await makeCall(number);
    }
    return false;
  }

  /// Send email
  Future<bool> sendEmail({
    required String to,
    String? subject,
    String? body,
  }) async {
    try {
      final Uri uri = Uri(
        scheme: 'mailto',
        path: to,
        queryParameters: {
          if (subject != null) 'subject': subject,
          if (body != null) 'body': body,
        },
      );
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Error sending email: $e');
      return false;
    }
  }

  /// Send SMS
  Future<bool> sendSms(String phoneNumber, {String? message}) async {
    try {
      final Uri uri = Uri(
        scheme: 'sms',
        path: phoneNumber,
        queryParameters: message != null ? {'body': message} : null,
      );
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Error sending SMS: $e');
      return false;
    }
  }

  String _normalizeUrl(String url) {
    final String trimmed = url.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  /// Open maps with location
  Future<bool> openMaps({
    double? latitude,
    double? longitude,
    String? query,
  }) async {
    try {
      String url;
      if (latitude != null && longitude != null) {
        url =
            'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
      } else if (query != null) {
        url =
            'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
      } else {
        return false;
      }
      return await openUrl(url);
    } catch (e) {
      debugPrint('Error opening maps: $e');
      return false;
    }
  }

  /// Open WhatsApp
  Future<bool> openWhatsApp({String? phoneNumber, String? message}) async {
    try {
      String url;
      if (phoneNumber != null) {
        url =
            'https://wa.me/$phoneNumber${message != null ? '?text=${Uri.encodeComponent(message)}' : ''}';
      } else {
        url = 'https://wa.me/?text=${Uri.encodeComponent(message ?? '')}';
      }
      return await openUrl(url);
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
      return false;
    }
  }

  /// Share content
  Future<bool> shareContent(String text) async {
    try {
      // For web/desktop, use mailto or clipboard
      // For mobile, this would use share_plus package
      return await sendEmail(
        to: '',
        subject: 'Shared from Rural Portal Guide',
        body: text,
      );
    } catch (e) {
      debugPrint('Error sharing: $e');
      return false;
    }
  }

  /// Show portal not available dialog
  static void showPortalUnavailable(BuildContext context,
      {bool isEnglish = true}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title:
            Text(isEnglish ? 'Portal Unavailable' : 'పోర్టల్ అందుబాటులో లేదు'),
        content: Text(
          isEnglish
              ? 'Unable to open the portal. Please check your internet connection and try again.'
              : 'పోర్టల్‌ను తెరవడం సాధ్యం కాలేదు. దయచేసి మీ ఇంటర్నెట్ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isEnglish ? 'OK' : 'సరే'),
          ),
        ],
      ),
    );
  }
}
