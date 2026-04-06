class Portal {
  final String id;
  final String name;
  final String nameInTelugu;
  final String description;
  final String descriptionInTelugu;
  final String officialUrl;
  final List<Service> services;
  final String iconPath;
  final String category;
  final bool isActive;
  final String? officialLogoUrl;

  Portal({
    required this.id,
    required this.name,
    required this.nameInTelugu,
    required this.description,
    required this.descriptionInTelugu,
    required this.officialUrl,
    required this.services,
    required this.iconPath,
    required this.category,
    this.isActive = true,
    this.officialLogoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameInTelugu': nameInTelugu,
      'description': description,
      'descriptionInTelugu': descriptionInTelugu,
      'officialUrl': officialUrl,
      'services': services.map((s) => s.toJson()).toList(),
      'iconPath': iconPath,
      'category': category,
      'isActive': isActive,
      'officialLogoUrl': officialLogoUrl,
    };
  }

  factory Portal.fromJson(Map<String, dynamic> json) {
    return Portal(
      id: json['id'],
      name: json['name'],
      nameInTelugu: json['nameInTelugu'],
      description: json['description'],
      descriptionInTelugu: json['descriptionInTelugu'],
      officialUrl: json['officialUrl'],
      services:
          (json['services'] as List).map((s) => Service.fromJson(s)).toList(),
      iconPath: json['iconPath'],
      category: json['category'],
      isActive: json['isActive'] ?? true,
      officialLogoUrl: json['officialLogoUrl'],
    );
  }
}

class Service {
  final String id;
  final String name;
  final String nameInTelugu;
  final String description;
  final String descriptionInTelugu;
  final List<String> requiredDocuments;
  final List<String> requiredDocumentsInTelugu;
  final List<ProcessStep> process;
  final String difficulty;
  final int estimatedTime; // in minutes
  final bool isOnlineOnly;

  Service({
    required this.id,
    required this.name,
    required this.nameInTelugu,
    required this.description,
    required this.descriptionInTelugu,
    required this.requiredDocuments,
    required this.requiredDocumentsInTelugu,
    required this.process,
    required this.difficulty,
    required this.estimatedTime,
    this.isOnlineOnly = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameInTelugu': nameInTelugu,
      'description': description,
      'descriptionInTelugu': descriptionInTelugu,
      'requiredDocuments': requiredDocuments,
      'requiredDocumentsInTelugu': requiredDocumentsInTelugu,
      'process': process.map((p) => p.toJson()).toList(),
      'difficulty': difficulty,
      'estimatedTime': estimatedTime,
      'isOnlineOnly': isOnlineOnly,
    };
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      nameInTelugu: json['nameInTelugu'],
      description: json['description'],
      descriptionInTelugu: json['descriptionInTelugu'],
      requiredDocuments: List<String>.from(json['requiredDocuments']),
      requiredDocumentsInTelugu:
          List<String>.from(json['requiredDocumentsInTelugu']),
      process: (json['process'] as List)
          .map((p) => ProcessStep.fromJson(p))
          .toList(),
      difficulty: json['difficulty'],
      estimatedTime: json['estimatedTime'],
      isOnlineOnly: json['isOnlineOnly'] ?? true,
    );
  }
}

class ProcessStep {
  final int stepNumber;
  final String title;
  final String titleInTelugu;
  final String description;
  final String descriptionInTelugu;
  final String? imageUrl;
  final List<String> tips;
  final List<String> tipsInTelugu;

  ProcessStep({
    required this.stepNumber,
    required this.title,
    required this.titleInTelugu,
    required this.description,
    required this.descriptionInTelugu,
    this.imageUrl,
    required this.tips,
    required this.tipsInTelugu,
  });

  Map<String, dynamic> toJson() {
    return {
      'stepNumber': stepNumber,
      'title': title,
      'titleInTelugu': titleInTelugu,
      'description': description,
      'descriptionInTelugu': descriptionInTelugu,
      'imageUrl': imageUrl,
      'tips': tips,
      'tipsInTelugu': tipsInTelugu,
    };
  }

  factory ProcessStep.fromJson(Map<String, dynamic> json) {
    return ProcessStep(
      stepNumber: json['stepNumber'],
      title: json['title'],
      titleInTelugu: json['titleInTelugu'],
      description: json['description'],
      descriptionInTelugu: json['descriptionInTelugu'],
      imageUrl: json['imageUrl'],
      tips: List<String>.from(json['tips']),
      tipsInTelugu: List<String>.from(json['tipsInTelugu']),
    );
  }
}
