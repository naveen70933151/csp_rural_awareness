/// User roles for role-based access control
enum UserRole {
  farmer, // Farmer / Citizen - Primary user
  csc, // Volunteer / CSC / Field Worker
  admin, // Admin - System Management
  guest, // Guest - Browse without login
}

/// Extension to add helper methods to UserRole
extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.farmer:
        return 'Farmer / Citizen';
      case UserRole.csc:
        return 'CSC / Volunteer';
      case UserRole.admin:
        return 'Administrator';
      case UserRole.guest:
        return 'Guest';
    }
  }

  String get displayNameTelugu {
    switch (this) {
      case UserRole.farmer:
        return 'రైతు / పౌరుడు';
      case UserRole.csc:
        return 'CSC / వలంటీర్';
      case UserRole.admin:
        return 'అడ్మినిస్ట్రేటర్';
      case UserRole.guest:
        return 'అతిథి';
    }
  }

  String get description {
    switch (this) {
      case UserRole.farmer:
        return 'Access portals, services, chatbot & eligibility checks';
      case UserRole.csc:
        return 'Help farmers navigate portals & manage service requests';
      case UserRole.admin:
        return 'Full system management & user administration';
      case UserRole.guest:
        return 'Browse portals & information without an account';
    }
  }

  String get descriptionTelugu {
    switch (this) {
      case UserRole.farmer:
        return 'పోర్టల్‌లు, సేవలు, చాట్‌బాట్ & అర్హత తనిఖీలు';
      case UserRole.csc:
        return 'రైతులకు పోర్టల్ నావిగేషన్ & సేవా అభ్యర్థనలు';
      case UserRole.admin:
        return 'పూర్తి సిస్టమ్ నిర్వహణ & వినియోగదారు పరిపాలన';
      case UserRole.guest:
        return 'ఖాతా లేకుండా పోర్టల్‌లు & సమాచారం బ్రౌజ్ చేయండి';
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'farmer':
        return UserRole.farmer;
      case 'csc':
        return UserRole.csc;
      case 'admin':
        return UserRole.admin;
      case 'guest':
        return UserRole.guest;
      default:
        return UserRole.farmer;
    }
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String passwordHash;
  final String? village;
  final String? district;
  final String? state;
  final String preferredLanguage;
  final bool isVerified;
  final DateTime registrationDate;
  final DateTime lastLoginDate;
  final UserRole role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.passwordHash,
    this.village,
    this.district,
    this.state,
    required this.preferredLanguage,
    this.isVerified = false,
    required this.registrationDate,
    required this.lastLoginDate,
    this.role = UserRole.farmer,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'passwordHash': passwordHash,
      'village': village,
      'district': district,
      'state': state,
      'preferredLanguage': preferredLanguage,
      'isVerified': isVerified ? 1 : 0,
      'registrationDate': registrationDate.toIso8601String(),
      'lastLoginDate': lastLoginDate.toIso8601String(),
      'role': role.name,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      passwordHash: json['passwordHash'],
      village: json['village'],
      district: json['district'],
      state: json['state'],
      preferredLanguage: json['preferredLanguage'] ?? 'en',
      isVerified: (json['isVerified'] ?? 0) == 1,
      registrationDate: DateTime.parse(json['registrationDate']),
      lastLoginDate: DateTime.parse(json['lastLoginDate']),
      role: UserRoleExtension.fromString(json['role'] ?? 'farmer'),
    );
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? passwordHash,
    String? village,
    String? district,
    String? state,
    String? preferredLanguage,
    bool? isVerified,
    DateTime? registrationDate,
    DateTime? lastLoginDate,
    UserRole? role,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isVerified: isVerified ?? this.isVerified,
      registrationDate: registrationDate ?? this.registrationDate,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      role: role ?? this.role,
    );
  }
}

class UserProfile {
  final String id;
  final String name;
  final String phoneNumber;
  final String village;
  final String district;
  final String state;
  final String preferredLanguage;
  final List<String> interests;
  final DateTime createdAt;
  final DateTime lastActive;

  UserProfile({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.village,
    required this.district,
    required this.state,
    required this.preferredLanguage,
    required this.interests,
    required this.createdAt,
    required this.lastActive,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'village': village,
      'district': district,
      'state': state,
      'preferredLanguage': preferredLanguage,
      'interests': interests,
      'createdAt': createdAt.toIso8601String(),
      'lastActive': lastActive.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      village: json['village'],
      district: json['district'],
      state: json['state'],
      preferredLanguage: json['preferredLanguage'],
      interests: List<String>.from(json['interests']),
      createdAt: DateTime.parse(json['createdAt']),
      lastActive: DateTime.parse(json['lastActive']),
    );
  }
}

class UserInteraction {
  final String id;
  final String userId;
  final String portalId;
  final String serviceId;
  final String interactionType; // 'view', 'search', 'bookmark', 'complete'
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  UserInteraction({
    required this.id,
    required this.userId,
    required this.portalId,
    required this.serviceId,
    required this.interactionType,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'portalId': portalId,
      'serviceId': serviceId,
      'interactionType': interactionType,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }

  factory UserInteraction.fromJson(Map<String, dynamic> json) {
    return UserInteraction(
      id: json['id'],
      userId: json['userId'],
      portalId: json['portalId'],
      serviceId: json['serviceId'],
      interactionType: json['interactionType'],
      timestamp: DateTime.parse(json['timestamp']),
      metadata: json['metadata'],
    );
  }
}

class MLRecommendation {
  final String id;
  final String userId;
  final String portalId;
  final String serviceId;
  final double confidence;
  final String reason;
  final String reasonInTelugu;
  final DateTime generatedAt;
  final bool isShown;

  MLRecommendation({
    required this.id,
    required this.userId,
    required this.portalId,
    required this.serviceId,
    required this.confidence,
    required this.reason,
    required this.reasonInTelugu,
    required this.generatedAt,
    this.isShown = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'portalId': portalId,
      'serviceId': serviceId,
      'confidence': confidence,
      'reason': reason,
      'reasonInTelugu': reasonInTelugu,
      'generatedAt': generatedAt.toIso8601String(),
      'isShown': isShown,
    };
  }

  factory MLRecommendation.fromJson(Map<String, dynamic> json) {
    return MLRecommendation(
      id: json['id'],
      userId: json['userId'],
      portalId: json['portalId'],
      serviceId: json['serviceId'],
      confidence: json['confidence'],
      reason: json['reason'],
      reasonInTelugu: json['reasonInTelugu'],
      generatedAt: DateTime.parse(json['generatedAt']),
      isShown: json['isShown'] ?? false,
    );
  }
}
