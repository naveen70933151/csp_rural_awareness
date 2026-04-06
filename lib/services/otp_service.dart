/// OTP Service for Admin Security Code
/// Generates and verifies OTP codes sent to admin email
import 'dart:math';
import 'package:flutter/foundation.dart';

class OTPService {
  static final OTPService instance = OTPService._internal();
  factory OTPService() => instance;
  OTPService._internal();

  // Store OTPs with expiry (email -> {otp, expiry})
  final Map<String, _OTPEntry> _otpStore = {};

  // OTP validity duration (5 minutes)
  static const int otpValidityMinutes = 5;

  /// Generate a 6-digit OTP for the given email
  /// In production, this would send an actual email via SMTP/API
  String generateOTP(String email) {
    final random = Random.secure();
    final otp = (100000 + random.nextInt(900000)).toString();

    _otpStore[email.toLowerCase()] = _OTPEntry(
      otp: otp,
      expiry: DateTime.now().add(const Duration(minutes: otpValidityMinutes)),
      attempts: 0,
    );

    // In production: send email via API
    // For now: simulate email sending
    _simulateSendEmail(email, otp);

    return otp;
  }

  /// Verify OTP for the given email
  Map<String, dynamic> verifyOTP(String email, String inputOTP) {
    final entry = _otpStore[email.toLowerCase()];

    if (entry == null) {
      return {
        'success': false,
        'message':
            'No OTP was generated for this email. Please request a new one.',
        'messageTelugu':
            'ఈ ఇమెయిల్ కోసం OTP జనరేట్ చేయబడలేదు. కొత్తది అభ్యర్థించండి.',
      };
    }

    // Check max attempts (3)
    if (entry.attempts >= 3) {
      _otpStore.remove(email.toLowerCase());
      return {
        'success': false,
        'message': 'Too many failed attempts. Please request a new OTP.',
        'messageTelugu': 'చాలా తప్పు ప్రయత్నాలు. కొత్త OTP అభ్యర్థించండి.',
      };
    }

    // Check expiry
    if (DateTime.now().isAfter(entry.expiry)) {
      _otpStore.remove(email.toLowerCase());
      return {
        'success': false,
        'message': 'OTP has expired. Please request a new one.',
        'messageTelugu': 'OTP గడువు ముగిసింది. కొత్తది అభ్యర్థించండి.',
      };
    }

    // Verify OTP
    if (entry.otp == inputOTP.trim()) {
      _otpStore.remove(email.toLowerCase());
      return {
        'success': true,
        'message': 'OTP verified successfully!',
        'messageTelugu': 'OTP విజయవంతంగా ధృవీకరించబడింది!',
      };
    }

    // Wrong OTP - increment attempts
    entry.attempts++;
    return {
      'success': false,
      'message': 'Invalid OTP. ${3 - entry.attempts} attempts remaining.',
      'messageTelugu':
          'చెల్లని OTP. ${3 - entry.attempts} ప్రయత్నాలు మిగిలి ఉన్నాయి.',
    };
  }

  /// Check if OTP was already sent (for cooldown)
  bool canResendOTP(String email) {
    final entry = _otpStore[email.toLowerCase()];
    if (entry == null) return true;

    // Allow resend after 60 seconds
    final timeSinceGenerated = DateTime.now().difference(
      entry.expiry.subtract(const Duration(minutes: otpValidityMinutes)),
    );
    return timeSinceGenerated.inSeconds >= 60;
  }

  /// Get remaining cooldown seconds
  int getResendCooldown(String email) {
    final entry = _otpStore[email.toLowerCase()];
    if (entry == null) return 0;

    final generatedAt = entry.expiry.subtract(
      const Duration(minutes: otpValidityMinutes),
    );
    final elapsed = DateTime.now().difference(generatedAt).inSeconds;
    return (60 - elapsed).clamp(0, 60);
  }

  /// Simulate sending email (for development)
  void _simulateSendEmail(String email, String otp) {
    debugPrint('╔══════════════════════════════════════╗');
    debugPrint('║  ADMIN OTP EMAIL (Simulated)         ║');
    debugPrint('╠══════════════════════════════════════╣');
    debugPrint('║  To: $email');
    debugPrint('║  Subject: Admin Security Code');
    debugPrint('║  OTP: $otp');
    debugPrint('║  Valid for: $otpValidityMinutes minutes');
    debugPrint('╚══════════════════════════════════════╝');
  }

  /// For admin accounts: pre-registered admin emails
  /// In production, these would come from a backend
  static const List<String> registeredAdminEmails = [
    'admin@csp.gov.in',
  ];

  /// Check if email is a registered admin
  bool isRegisteredAdmin(String email) {
    return registeredAdminEmails.contains(email.toLowerCase());
  }

  /// Register a new admin email (after successful admin registration)
  void registerAdminEmail(String email) {
    // In production, this would update backend
    debugPrint('OTPService: Registered new admin email: $email');
  }
}

class _OTPEntry {
  final String otp;
  final DateTime expiry;
  int attempts;

  _OTPEntry({
    required this.otp,
    required this.expiry,
    this.attempts = 0,
  });
}
