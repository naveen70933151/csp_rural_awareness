/// Chatbot Models for Government Awareness System
/// This file contains all models related to the AI + Rule-based chatbot

import 'dart:convert';
import 'user_model.dart';

/// User intent categories for chatbot understanding
enum ChatIntent {
  greeting,
  portalInfo,
  schemeEligibility,
  documentRequirements,
  processSteps,
  landRecords,
  landTypes,
  surveyNumber,
  cropAdvisory,
  seasonalInfo,
  helpline,
  complaint,
  // Non-agriculture intents
  houseTax,
  waterTax,
  propertyRegistration,
  cdmaServices,
  certificates,
  electricityBill,
  meeSeva,
  apaims,
  unknown,
}

/// Chat message model
class ChatMessage {
  final String id;
  final String content;
  final String contentTelugu;
  final bool isBot;
  final DateTime timestamp;
  final ChatIntent? intent;
  final List<ChatAction>? actions;
  final List<ChatSuggestion>? suggestions;
  final bool hasDisclaimer;
  final String? disclaimerText;

  ChatMessage({
    required this.id,
    required this.content,
    this.contentTelugu = '',
    required this.isBot,
    required this.timestamp,
    this.intent,
    this.actions,
    this.suggestions,
    this.hasDisclaimer = false,
    this.disclaimerText,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'contentTelugu': contentTelugu,
        'isBot': isBot,
        'timestamp': timestamp.toIso8601String(),
        'intent': intent?.name,
        'actions': actions?.map((a) => a.toJson()).toList(),
        'suggestions': suggestions?.map((s) => s.toJson()).toList(),
        'hasDisclaimer': hasDisclaimer,
        'disclaimerText': disclaimerText,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'],
        content: json['content'],
        contentTelugu: json['contentTelugu'] ?? '',
        isBot: json['isBot'],
        timestamp: DateTime.parse(json['timestamp']),
        intent: json['intent'] != null
            ? ChatIntent.values.firstWhere(
                (e) => e.name == json['intent'],
                orElse: () => ChatIntent.unknown,
              )
            : null,
        actions: json['actions'] != null
            ? (json['actions'] as List)
                .map((a) => ChatAction.fromJson(a))
                .toList()
            : null,
        suggestions: json['suggestions'] != null
            ? (json['suggestions'] as List)
                .map((s) => ChatSuggestion.fromJson(s))
                .toList()
            : null,
        hasDisclaimer: json['hasDisclaimer'] ?? false,
        disclaimerText: json['disclaimerText'],
      );
}

/// Action buttons in chat
class ChatAction {
  final String id;
  final String label;
  final String labelTelugu;
  final String actionType; // 'navigate', 'link', 'call', 'expand'
  final String actionValue;
  final String? icon;

  ChatAction({
    required this.id,
    required this.label,
    this.labelTelugu = '',
    required this.actionType,
    required this.actionValue,
    this.icon,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'labelTelugu': labelTelugu,
        'actionType': actionType,
        'actionValue': actionValue,
        'icon': icon,
      };

  factory ChatAction.fromJson(Map<String, dynamic> json) => ChatAction(
        id: json['id'],
        label: json['label'],
        labelTelugu: json['labelTelugu'] ?? '',
        actionType: json['actionType'],
        actionValue: json['actionValue'],
        icon: json['icon'],
      );
}

/// Quick reply suggestions
class ChatSuggestion {
  final String id;
  final String text;
  final String textTelugu;
  final ChatIntent? targetIntent;

  ChatSuggestion({
    required this.id,
    required this.text,
    this.textTelugu = '',
    this.targetIntent,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'textTelugu': textTelugu,
        'targetIntent': targetIntent?.name,
      };

  factory ChatSuggestion.fromJson(Map<String, dynamic> json) => ChatSuggestion(
        id: json['id'],
        text: json['text'],
        textTelugu: json['textTelugu'] ?? '',
        targetIntent: json['targetIntent'] != null
            ? ChatIntent.values.firstWhere(
                (e) => e.name == json['targetIntent'],
                orElse: () => ChatIntent.unknown,
              )
            : null,
      );
}

/// FAQ item model
class FAQItem {
  final String id;
  final String question;
  final String questionTelugu;
  final String answer;
  final String answerTelugu;
  final String category;
  final List<String> keywords;
  final List<String> keywordsTelugu;
  final String? relatedPortalId;
  final bool isPopular;
  final List<String> relatedLinks;
  final List<String> tags;

  FAQItem({
    required this.id,
    required this.question,
    required this.questionTelugu,
    required this.answer,
    required this.answerTelugu,
    required this.category,
    this.keywords = const [],
    this.keywordsTelugu = const [],
    this.relatedPortalId,
    this.isPopular = false,
    this.relatedLinks = const [],
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'questionTelugu': questionTelugu,
        'answer': answer,
        'answerTelugu': answerTelugu,
        'category': category,
        'keywords': keywords,
        'keywordsTelugu': keywordsTelugu,
        'relatedPortalId': relatedPortalId,
        'isPopular': isPopular,
        'relatedLinks': relatedLinks,
        'tags': tags,
      };

  factory FAQItem.fromJson(Map<String, dynamic> json) => FAQItem(
        id: json['id'],
        question: json['question'],
        questionTelugu: json['questionTelugu'] ?? '',
        answer: json['answer'],
        answerTelugu: json['answerTelugu'] ?? '',
        category: json['category'],
        keywords: List<String>.from(json['keywords'] ?? []),
        keywordsTelugu: List<String>.from(json['keywordsTelugu'] ?? []),
        relatedPortalId: json['relatedPortalId'],
        isPopular: json['isPopular'] ?? false,
        relatedLinks: List<String>.from(json['relatedLinks'] ?? []),
        tags: List<String>.from(json['tags'] ?? []),
      );
}

/// Scheme model for eligibility checking
class GovernmentScheme {
  final String id;
  final String name;
  final String nameTelugu;
  final String description;
  final String descriptionTelugu;
  final String portalId;
  final List<EligibilityCriteria> eligibilityCriteria;
  final List<String> benefits;
  final List<String> benefitsTelugu;
  final List<String> requiredDocuments;
  final List<String> requiredDocumentsTelugu;
  final String applicationProcess;
  final String applicationProcessTelugu;
  final String? deadline;
  final bool isActive;
  final String helplineNumber;
  final String category; // 'agriculture', 'land', 'insurance', 'subsidy'

  GovernmentScheme({
    required this.id,
    required this.name,
    required this.nameTelugu,
    required this.description,
    required this.descriptionTelugu,
    required this.portalId,
    required this.eligibilityCriteria,
    required this.benefits,
    required this.benefitsTelugu,
    required this.requiredDocuments,
    required this.requiredDocumentsTelugu,
    required this.applicationProcess,
    required this.applicationProcessTelugu,
    this.deadline,
    this.isActive = true,
    required this.helplineNumber,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameTelugu': nameTelugu,
        'description': description,
        'descriptionTelugu': descriptionTelugu,
        'portalId': portalId,
        'eligibilityCriteria':
            eligibilityCriteria.map((e) => e.toJson()).toList(),
        'benefits': benefits,
        'benefitsTelugu': benefitsTelugu,
        'requiredDocuments': requiredDocuments,
        'requiredDocumentsTelugu': requiredDocumentsTelugu,
        'applicationProcess': applicationProcess,
        'applicationProcessTelugu': applicationProcessTelugu,
        'deadline': deadline,
        'isActive': isActive,
        'helplineNumber': helplineNumber,
        'category': category,
      };

  factory GovernmentScheme.fromJson(Map<String, dynamic> json) =>
      GovernmentScheme(
        id: json['id'],
        name: json['name'],
        nameTelugu: json['nameTelugu'] ?? '',
        description: json['description'],
        descriptionTelugu: json['descriptionTelugu'] ?? '',
        portalId: json['portalId'],
        eligibilityCriteria: (json['eligibilityCriteria'] as List?)
                ?.map((e) => EligibilityCriteria.fromJson(e))
                .toList() ??
            [],
        benefits: List<String>.from(json['benefits'] ?? []),
        benefitsTelugu: List<String>.from(json['benefitsTelugu'] ?? []),
        requiredDocuments: List<String>.from(json['requiredDocuments'] ?? []),
        requiredDocumentsTelugu:
            List<String>.from(json['requiredDocumentsTelugu'] ?? []),
        applicationProcess: json['applicationProcess'] ?? '',
        applicationProcessTelugu: json['applicationProcessTelugu'] ?? '',
        deadline: json['deadline'],
        isActive: json['isActive'] ?? true,
        helplineNumber: json['helplineNumber'] ?? '',
        category: json['category'] ?? 'agriculture',
      );
}

/// Eligibility criteria for schemes
class EligibilityCriteria {
  final String id;
  final String
      criteriaType; // 'land_size', 'farmer_type', 'income', 'age', etc.
  final String question;
  final String questionTelugu;
  final String
      comparisonOperator; // 'equals', 'less_than', 'greater_than', 'in_list'
  final dynamic requiredValue;
  final bool isMandatory;

  EligibilityCriteria({
    required this.id,
    required this.criteriaType,
    required this.question,
    this.questionTelugu = '',
    required this.comparisonOperator,
    required this.requiredValue,
    this.isMandatory = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'criteriaType': criteriaType,
        'question': question,
        'questionTelugu': questionTelugu,
        'comparisonOperator': comparisonOperator,
        'requiredValue': requiredValue,
        'isMandatory': isMandatory,
      };

  factory EligibilityCriteria.fromJson(Map<String, dynamic> json) =>
      EligibilityCriteria(
        id: json['id'],
        criteriaType: json['criteriaType'],
        question: json['question'],
        questionTelugu: json['questionTelugu'] ?? '',
        comparisonOperator: json['comparisonOperator'],
        requiredValue: json['requiredValue'],
        isMandatory: json['isMandatory'] ?? true,
      );

  /// Check if user's answer meets the criteria
  bool checkEligibility(dynamic userAnswer) {
    switch (comparisonOperator) {
      case 'equals':
        return userAnswer == requiredValue;
      case 'less_than':
        return (userAnswer as num) < (requiredValue as num);
      case 'greater_than':
        return (userAnswer as num) > (requiredValue as num);
      case 'less_than_or_equal':
        return (userAnswer as num) <= (requiredValue as num);
      case 'greater_than_or_equal':
        return (userAnswer as num) >= (requiredValue as num);
      case 'in_list':
        return (requiredValue as List).contains(userAnswer);
      case 'not_in_list':
        return !(requiredValue as List).contains(userAnswer);
      case 'true':
        return userAnswer == true;
      case 'false':
        return userAnswer == false;
      default:
        return false;
    }
  }
}

/// Seasonal alert model
class SeasonalAlert {
  final String id;
  final String title;
  final String titleTelugu;
  final String description;
  final String descriptionTelugu;
  final String
      alertType; // 'sowing', 'harvest', 'insurance', 'scheme', 'weather'
  final String season; // 'kharif', 'rabi', 'zaid', 'all'
  final DateTime startDate;
  final DateTime endDate;
  final String? relatedSchemeId;
  final String? relatedPortalId;
  final String priority; // 'high', 'medium', 'low'
  final bool isActive;
  final String? actionUrl;

  SeasonalAlert({
    required this.id,
    required this.title,
    required this.titleTelugu,
    required this.description,
    required this.descriptionTelugu,
    required this.alertType,
    this.season = 'all',
    required this.startDate,
    required this.endDate,
    this.relatedSchemeId,
    this.relatedPortalId,
    required this.priority,
    this.isActive = true,
    this.actionUrl,
  });

  // Alias getters for widget compatibility
  String get message => description;
  String get messageTelugu => descriptionTelugu;
  DateTime get validFrom => startDate;
  DateTime get validTo => endDate;
  String? get relatedScheme => relatedSchemeId;

  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleTelugu': titleTelugu,
        'description': description,
        'descriptionTelugu': descriptionTelugu,
        'alertType': alertType,
        'season': season,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'relatedSchemeId': relatedSchemeId,
        'relatedPortalId': relatedPortalId,
        'priority': priority,
        'isActive': isActive,
        'actionUrl': actionUrl,
      };

  factory SeasonalAlert.fromJson(Map<String, dynamic> json) => SeasonalAlert(
        id: json['id'],
        title: json['title'],
        titleTelugu: json['titleTelugu'] ?? '',
        description: json['description'],
        descriptionTelugu: json['descriptionTelugu'] ?? '',
        alertType: json['alertType'],
        season: json['season'] ?? 'all',
        startDate: DateTime.parse(json['startDate']),
        endDate: DateTime.parse(json['endDate']),
        relatedSchemeId: json['relatedSchemeId'],
        relatedPortalId: json['relatedPortalId'],
        priority: json['priority'],
        isActive: json['isActive'] ?? true,
        actionUrl: json['actionUrl'],
      );
}

/// Crop advisory model
class CropAdvisory {
  final String id;
  final String cropName;
  final String cropNameTelugu;
  final String season; // 'kharif', 'rabi', 'zaid'
  final String landType; // 'dry', 'wet', 'irrigated'
  final String waterRequirement; // 'high', 'medium', 'low'
  final String sowingPeriod;
  final String sowingPeriodTelugu;
  final String harvestPeriod;
  final String harvestPeriodTelugu;
  final List<String> suitableDistricts;
  final List<String> relatedSchemes;
  final String description;
  final String descriptionTelugu;

  CropAdvisory({
    required this.id,
    required this.cropName,
    required this.cropNameTelugu,
    required this.season,
    required this.landType,
    required this.waterRequirement,
    required this.sowingPeriod,
    required this.sowingPeriodTelugu,
    required this.harvestPeriod,
    required this.harvestPeriodTelugu,
    required this.suitableDistricts,
    required this.relatedSchemes,
    required this.description,
    required this.descriptionTelugu,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'cropName': cropName,
        'cropNameTelugu': cropNameTelugu,
        'season': season,
        'landType': landType,
        'waterRequirement': waterRequirement,
        'sowingPeriod': sowingPeriod,
        'sowingPeriodTelugu': sowingPeriodTelugu,
        'harvestPeriod': harvestPeriod,
        'harvestPeriodTelugu': harvestPeriodTelugu,
        'suitableDistricts': suitableDistricts,
        'relatedSchemes': relatedSchemes,
        'description': description,
        'descriptionTelugu': descriptionTelugu,
      };

  factory CropAdvisory.fromJson(Map<String, dynamic> json) => CropAdvisory(
        id: json['id'],
        cropName: json['cropName'],
        cropNameTelugu: json['cropNameTelugu'] ?? '',
        season: json['season'],
        landType: json['landType'],
        waterRequirement: json['waterRequirement'],
        sowingPeriod: json['sowingPeriod'],
        sowingPeriodTelugu: json['sowingPeriodTelugu'] ?? '',
        harvestPeriod: json['harvestPeriod'],
        harvestPeriodTelugu: json['harvestPeriodTelugu'] ?? '',
        suitableDistricts: List<String>.from(json['suitableDistricts'] ?? []),
        relatedSchemes: List<String>.from(json['relatedSchemes'] ?? []),
        description: json['description'],
        descriptionTelugu: json['descriptionTelugu'] ?? '',
      );
}

/// Survey/Location based land info model
class LandLocationInfo {
  final String district;
  final String mandal;
  final String village;
  final String surveyNumber;
  final String? subdivision;

  LandLocationInfo({
    required this.district,
    required this.mandal,
    required this.village,
    required this.surveyNumber,
    this.subdivision,
  });

  Map<String, dynamic> toJson() => {
        'district': district,
        'mandal': mandal,
        'village': village,
        'surveyNumber': surveyNumber,
        'subdivision': subdivision,
      };

  factory LandLocationInfo.fromJson(Map<String, dynamic> json) =>
      LandLocationInfo(
        district: json['district'],
        mandal: json['mandal'],
        village: json['village'],
        surveyNumber: json['surveyNumber'],
        subdivision: json['subdivision'],
      );
}

/// District and Mandal data for AP
class APLocationData {
  static const List<String> districts = [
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
    'Annamayya',
    'Bapatla',
    'Eluru',
    'Kakinada',
    'Konaseema',
    'Nandyal',
    'NTR',
    'Palnadu',
    'Parvathipuram Manyam',
    'Sri Potti Sriramulu Nellore',
    'Sri Sathya Sai',
    'Tirupati',
    'Alluri Sitharama Raju',
  ];

  static const List<String> districtsTelugu = [
    'అనంతపురం',
    'చిత్తూరు',
    'తూర్పు గోదావరి',
    'గుంటూరు',
    'కృష్ణా',
    'కర్నూలు',
    'నెల్లూరు',
    'ప్రకాశం',
    'శ్రీకాకుళం',
    'విశాఖపట్నం',
    'విజయనగరం',
    'పశ్చిమ గోదావరి',
    'వైఎస్‌ఆర్ కడప',
    'అన్నమయ్య',
    'బాపట్ల',
    'ఏలూరు',
    'కాకినాడ',
    'కోనసీమ',
    'నంద్యాల',
    'ఎన్టీఆర్',
    'పల్నాడు',
    'పార్వతీపురం మన్యం',
    'శ్రీ పొట్టి శ్రీరాములు నెల్లూరు',
    'శ్రీ సత్యసాయి',
    'తిరుపతి',
    'అల్లూరి సీతారామరాజు',
  ];

  // Sample mandals - in production, this would be loaded from database
  static const Map<String, List<String>> mandalsByDistrict = {
    'Guntur': [
      'Guntur',
      'Tenali',
      'Mangalagiri',
      'Ponnur',
      'Bapatla',
      'Amaravathi',
      'Sattenapalli',
      'Narasaraopet',
      'Macherla',
      'Piduguralla',
    ],
    'Krishna': [
      'Vijayawada',
      'Machilipatnam',
      'Gudivada',
      'Nuzvid',
      'Jaggaiahpet',
      'Nandigama',
      'Tiruvuru',
      'Mylavaram',
      'Gannavaram',
      'Ibrahimpatnam',
    ],
    'East Godavari': [
      'Kakinada',
      'Rajahmundry',
      'Amalapuram',
      'Peddapuram',
      'Rampachodavaram',
      'Tuni',
      'Mandapeta',
      'Ravulapalem',
      'Kothapeta',
      'Mummidivaram',
    ],
    // Add more districts as needed
  };
}

/// Chat session for maintaining conversation context
class ChatSession {
  final String id;
  final String? userId;
  final List<ChatMessage> messages;
  final DateTime startedAt;
  final DateTime lastActivityAt;
  final Map<String, dynamic> context;

  ChatSession({
    required this.id,
    this.userId,
    required this.messages,
    required this.startedAt,
    required this.lastActivityAt,
    this.context = const {},
  });

  ChatSession copyWith({
    String? id,
    String? userId,
    List<ChatMessage>? messages,
    DateTime? startedAt,
    DateTime? lastActivityAt,
    Map<String, dynamic>? context,
  }) {
    return ChatSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      messages: messages ?? this.messages,
      startedAt: startedAt ?? this.startedAt,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      context: context ?? this.context,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'messages': messages.map((m) => m.toJson()).toList(),
        'startedAt': startedAt.toIso8601String(),
        'lastActivityAt': lastActivityAt.toIso8601String(),
        'context': context,
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
        id: json['id'],
        userId: json['userId'],
        messages: (json['messages'] as List)
            .map((m) => ChatMessage.fromJson(m))
            .toList(),
        startedAt: DateTime.parse(json['startedAt']),
        lastActivityAt: DateTime.parse(json['lastActivityAt']),
        context: Map<String, dynamic>.from(json['context'] ?? {}),
      );
}
