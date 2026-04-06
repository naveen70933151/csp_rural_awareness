/// Scheme Eligibility Checker Service
/// Helps users check their eligibility for various government schemes

import 'package:flutter/foundation.dart';
import '../models/chatbot_models.dart';

class EligibilityCheckerService extends ChangeNotifier {
  static final EligibilityCheckerService instance =
      EligibilityCheckerService._internal();
  factory EligibilityCheckerService() => instance;
  EligibilityCheckerService._internal();

  List<EligibilityQuestion> _currentQuestions = [];
  Map<String, dynamic> _userAnswers = {};
  int _currentQuestionIndex = 0;
  String? _currentSchemeId;
  EligibilityResult? _result;

  List<EligibilityQuestion> get currentQuestions => _currentQuestions;
  Map<String, dynamic> get userAnswers => _userAnswers;
  int get currentQuestionIndex => _currentQuestionIndex;
  String? get currentSchemeId => _currentSchemeId;
  EligibilityResult? get result => _result;

  /// Start eligibility check for a scheme
  void startEligibilityCheck(String schemeId) {
    _currentSchemeId = schemeId;
    _userAnswers.clear();
    _currentQuestionIndex = 0;
    _result = null;
    _currentQuestions = _getQuestionsForScheme(schemeId);
    notifyListeners();
  }

  /// Answer a question
  void answerQuestion(String questionId, dynamic answer) {
    _userAnswers[questionId] = answer;
    notifyListeners();
  }

  /// Move to next question
  bool nextQuestion() {
    if (_currentQuestionIndex < _currentQuestions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Move to previous question
  bool previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Calculate eligibility result
  EligibilityResult calculateEligibility() {
    if (_currentSchemeId == null) {
      _result = EligibilityResult(
        schemeId: '',
        schemeName: '',
        isEligible: false,
        eligibilityPercentage: 0,
        criteriaResults: [],
        recommendations: [],
      );
      return _result!;
    }

    final scheme = _getSchemeById(_currentSchemeId!);
    if (scheme == null) {
      _result = EligibilityResult(
        schemeId: _currentSchemeId!,
        schemeName: 'Unknown Scheme',
        isEligible: false,
        eligibilityPercentage: 0,
        criteriaResults: [],
        recommendations: ['Please try again with a valid scheme.'],
      );
      return _result!;
    }

    final criteriaResults = <CriteriaResult>[];
    int passedCriteria = 0;
    int totalMandatoryCriteria = 0;
    bool passedAllMandatory = true;

    for (final question in _currentQuestions) {
      final userAnswer = _userAnswers[question.id];
      final isPassed = _checkCriteria(question, userAnswer);

      criteriaResults.add(CriteriaResult(
        criteriaId: question.id,
        criteriaName: question.question,
        criteriaNameTelugu: question.questionTelugu,
        isPassed: isPassed,
        userAnswer: userAnswer?.toString() ?? 'Not answered',
        requiredValue: question.requiredValue?.toString() ?? 'N/A',
      ));

      if (question.isMandatory) {
        totalMandatoryCriteria++;
        if (isPassed) {
          passedCriteria++;
        } else {
          passedAllMandatory = false;
        }
      } else if (isPassed) {
        passedCriteria++;
      }
    }

    final eligibilityPercentage = _currentQuestions.isNotEmpty
        ? (passedCriteria / _currentQuestions.length * 100).round()
        : 0;

    final isEligible = passedAllMandatory && eligibilityPercentage >= 70;

    final recommendations = _generateRecommendations(
      scheme,
      criteriaResults,
      isEligible,
    );

    _result = EligibilityResult(
      schemeId: _currentSchemeId!,
      schemeName: scheme.name,
      schemeNameTelugu: scheme.nameTelugu,
      isEligible: isEligible,
      eligibilityPercentage: eligibilityPercentage,
      criteriaResults: criteriaResults,
      recommendations: recommendations,
      nextSteps: isEligible ? _getNextSteps(scheme) : null,
    );

    notifyListeners();
    return _result!;
  }

  /// Check if a criteria is met
  bool _checkCriteria(EligibilityQuestion question, dynamic answer) {
    if (answer == null) return false;

    switch (question.comparisonOperator) {
      case 'equals':
        return answer == question.requiredValue;
      case 'not_equals':
        return answer != question.requiredValue;
      case 'less_than':
        return (answer as num) < (question.requiredValue as num);
      case 'greater_than':
        return (answer as num) > (question.requiredValue as num);
      case 'less_than_or_equal':
        return (answer as num) <= (question.requiredValue as num);
      case 'greater_than_or_equal':
        return (answer as num) >= (question.requiredValue as num);
      case 'in_list':
        return (question.requiredValue as List).contains(answer);
      case 'not_in_list':
        return !(question.requiredValue as List).contains(answer);
      case 'true':
        return answer == true || answer == 'yes' || answer == 'Yes';
      case 'false':
        return answer == false || answer == 'no' || answer == 'No';
      default:
        return false;
    }
  }

  /// Generate recommendations based on results
  List<String> _generateRecommendations(
    SchemeInfo scheme,
    List<CriteriaResult> results,
    bool isEligible,
  ) {
    final recommendations = <String>[];

    if (isEligible) {
      recommendations.add(
          '✅ You appear to be eligible for ${scheme.name}. You can proceed with the application.');
      recommendations
          .add('📋 Please gather all required documents before applying.');
    } else {
      recommendations.add(
          '❌ Based on your responses, you may not be eligible for ${scheme.name}.');

      // Add specific recommendations for failed criteria
      for (final result in results) {
        if (!result.isPassed) {
          recommendations
              .add('• ${result.criteriaName}: Does not meet requirement');
        }
      }

      recommendations.add(
          '💡 Consider checking other schemes that may suit your profile.');
    }

    return recommendations;
  }

  /// Get next steps for eligible applicants
  List<String> _getNextSteps(SchemeInfo scheme) {
    switch (scheme.id) {
      case 'pmkisan':
        return [
          '1. Gather Aadhaar Card, Bank Details, and Land Documents',
          '2. Visit pmkisan.gov.in',
          '3. Click on "New Farmer Registration"',
          '4. Fill in all details and submit',
          '5. Note down your registration number',
        ];
      case 'pmfby':
        return [
          '1. Gather Land Documents and Aadhaar',
          '2. Visit your bank or CSC center',
          '3. Fill the crop insurance form',
          '4. Pay the premium amount',
          '5. Keep the receipt safe',
        ];
      default:
        return [
          '1. Visit the official portal',
          '2. Check document requirements',
          '3. Fill the application form',
          '4. Submit required documents',
          '5. Track your application status',
        ];
    }
  }

  /// Get questions for a specific scheme
  List<EligibilityQuestion> _getQuestionsForScheme(String schemeId) {
    switch (schemeId) {
      case 'pmkisan':
        return _getPMKisanQuestions();
      case 'pmfby':
        return _getPMFBYQuestions();
      default:
        return _getGenericFarmerQuestions();
    }
  }

  /// PM Kisan eligibility questions
  List<EligibilityQuestion> _getPMKisanQuestions() {
    return [
      EligibilityQuestion(
        id: 'q_land_owner',
        question: 'Do you own agricultural land?',
        questionTelugu: 'మీకు వ్యవసాయ భూమి ఉందా?',
        answerType: 'boolean',
        comparisonOperator: 'true',
        requiredValue: true,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_land_size',
        question: 'How much land do you own (in hectares)?',
        questionTelugu: 'మీకు ఎంత భూమి ఉంది (హెక్టార్లలో)?',
        answerType: 'number',
        comparisonOperator: 'greater_than',
        requiredValue: 0,
        isMandatory: true,
        hint: 'Enter land area in hectares',
        hintTelugu: 'హెక్టార్లలో భూమి విస్తీర్ణం నమోదు చేయండి',
      ),
      EligibilityQuestion(
        id: 'q_govt_employee',
        question: 'Are you or any family member a government employee?',
        questionTelugu: 'మీరు లేదా ఏదైనా కుటుంబ సభ్యుడు ప్రభుత్వ ఉద్యోగా?',
        answerType: 'boolean',
        comparisonOperator: 'false',
        requiredValue: false,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
        explanation:
            'Government employees are not eligible for PM Kisan scheme.',
        explanationTelugu:
            'ప్రభుత్వ ఉద్యోగులు పిఎం కిసాన్ పథకానికి అర్హులు కాదు.',
      ),
      EligibilityQuestion(
        id: 'q_income_tax',
        question: 'Do you pay income tax?',
        questionTelugu: 'మీరు ఆదాయపు పన్ను చెల్లిస్తారా?',
        answerType: 'boolean',
        comparisonOperator: 'false',
        requiredValue: false,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
        explanation: 'Income tax payers are not eligible for PM Kisan.',
        explanationTelugu:
            'ఆదాయపు పన్ను చెల్లింపుదారులు పిఎం కిసాన్‌కు అర్హులు కాదు.',
      ),
      EligibilityQuestion(
        id: 'q_professional',
        question: 'Are you a professional (doctor, lawyer, CA, engineer etc.)?',
        questionTelugu:
            'మీరు వృత్తి నిపుణులా (డాక్టర్, లాయర్, CA, ఇంజనీర్ మొదలైనవి)?',
        answerType: 'boolean',
        comparisonOperator: 'false',
        requiredValue: false,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_pension',
        question: 'Do you receive a pension of ₹10,000 or more per month?',
        questionTelugu:
            'మీరు నెలకు ₹10,000 లేదా అంతకంటే ఎక్కువ పెన్షన్ పొందుతున్నారా?',
        answerType: 'boolean',
        comparisonOperator: 'false',
        requiredValue: false,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_aadhaar',
        question: 'Do you have an Aadhaar card linked with mobile number?',
        questionTelugu: 'మీకు మొబైల్ నంబర్‌తో లింక్ చేసిన ఆధార్ కార్డ్ ఉందా?',
        answerType: 'boolean',
        comparisonOperator: 'true',
        requiredValue: true,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_bank_account',
        question: 'Do you have a bank account in your name?',
        questionTelugu: 'మీ పేరులో బ్యాంక్ ఖాతా ఉందా?',
        answerType: 'boolean',
        comparisonOperator: 'true',
        requiredValue: true,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
    ];
  }

  /// PMFBY eligibility questions
  List<EligibilityQuestion> _getPMFBYQuestions() {
    return [
      EligibilityQuestion(
        id: 'q_farmer',
        question: 'Are you a farmer growing crops?',
        questionTelugu: 'మీరు పంటలు పండించే రైతా?',
        answerType: 'boolean',
        comparisonOperator: 'true',
        requiredValue: true,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_farmer_type',
        question: 'What type of farmer are you?',
        questionTelugu: 'మీరు ఏ రకమైన రైతు?',
        answerType: 'choice',
        comparisonOperator: 'in_list',
        requiredValue: ['Land Owner', 'Tenant', 'Sharecropper'],
        isMandatory: true,
        options: ['Land Owner', 'Tenant', 'Sharecropper', 'Other'],
        optionsTelugu: ['భూమి యజమాని', 'కౌలుదారు', 'కౌలు రైతు', 'ఇతర'],
      ),
      EligibilityQuestion(
        id: 'q_crop_type',
        question: 'What type of crops do you grow?',
        questionTelugu: 'మీరు ఏ రకమైన పంటలు పండిస్తారు?',
        answerType: 'choice',
        comparisonOperator: 'in_list',
        requiredValue: [
          'Food Crops',
          'Commercial Crops',
          'Horticulture',
          'All'
        ],
        isMandatory: true,
        options: ['Food Crops', 'Commercial Crops', 'Horticulture', 'All'],
        optionsTelugu: [
          'ఆహార పంటలు',
          'వాణిజ్య పంటలు',
          'ఉద్యానవన పంటలు',
          'అన్నీ'
        ],
      ),
      EligibilityQuestion(
        id: 'q_aadhaar_pmfby',
        question: 'Do you have an Aadhaar card?',
        questionTelugu: 'మీకు ఆధార్ కార్డ్ ఉందా?',
        answerType: 'boolean',
        comparisonOperator: 'true',
        requiredValue: true,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_bank_loan',
        question: 'Do you have a crop loan from bank?',
        questionTelugu: 'మీకు బ్యాంక్ నుండి పంట రుణం ఉందా?',
        answerType: 'boolean',
        comparisonOperator: 'in_list',
        requiredValue: [true, false], // Both are eligible
        isMandatory: false,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
        explanation: 'Both loanee and non-loanee farmers can enroll for PMFBY.',
        explanationTelugu:
            'రుణ మరియు రుణేతర రైతులు ఇద్దరూ PMFBY కోసం నమోదు చేసుకోవచ్చు.',
      ),
    ];
  }

  /// Generic farmer questions
  List<EligibilityQuestion> _getGenericFarmerQuestions() {
    return [
      EligibilityQuestion(
        id: 'q_farmer_generic',
        question: 'Are you involved in farming activities?',
        questionTelugu: 'మీరు వ్యవసాయ కార్యకలాపాల్లో పాల్గొంటున్నారా?',
        answerType: 'boolean',
        comparisonOperator: 'true',
        requiredValue: true,
        isMandatory: true,
        options: ['Yes', 'No'],
        optionsTelugu: ['అవును', 'కాదు'],
      ),
      EligibilityQuestion(
        id: 'q_state',
        question: 'Which state do you reside in?',
        questionTelugu: 'మీరు ఏ రాష్ట్రంలో నివసిస్తున్నారు?',
        answerType: 'choice',
        comparisonOperator: 'in_list',
        requiredValue: ['Andhra Pradesh', 'Telangana'],
        isMandatory: true,
        options: ['Andhra Pradesh', 'Telangana', 'Other'],
        optionsTelugu: ['ఆంధ్రప్రదేశ్', 'తెలంగాణ', 'ఇతర'],
      ),
    ];
  }

  /// Get scheme info by ID
  SchemeInfo? _getSchemeById(String schemeId) {
    final schemes = {
      'pmkisan': SchemeInfo(
        id: 'pmkisan',
        name: 'PM Kisan Samman Nidhi',
        nameTelugu: 'పిఎం కిసాన్ సమ్మాన్ నిధి',
        description: 'Financial assistance of ₹6000/year to farmers',
        descriptionTelugu: 'రైతులకు సంవత్సరానికి ₹6000 ఆర్థిక సహాయం',
      ),
      'pmfby': SchemeInfo(
        id: 'pmfby',
        name: 'PMFBY - Crop Insurance',
        nameTelugu: 'PMFBY - పంట బీమా',
        description: 'Crop insurance against natural calamities',
        descriptionTelugu: 'ప్రకృతి విపత్తులకు వ్యతిరేకంగా పంట బీమా',
      ),
    };
    return schemes[schemeId];
  }

  /// Reset the checker
  void reset() {
    _currentQuestions.clear();
    _userAnswers.clear();
    _currentQuestionIndex = 0;
    _currentSchemeId = null;
    _result = null;
    notifyListeners();
  }

  /// Get available schemes for eligibility check
  List<SchemeInfo> getAvailableSchemes() {
    return [
      SchemeInfo(
        id: 'pmkisan',
        name: 'PM Kisan Samman Nidhi',
        nameTelugu: 'పిఎం కిసాన్ సమ్మాన్ నిధి',
        description: 'Financial assistance of ₹6000/year to farmers',
        descriptionTelugu: 'రైతులకు సంవత్సరానికి ₹6000 ఆర్థిక సహాయం',
        iconName: 'agriculture',
      ),
      SchemeInfo(
        id: 'pmfby',
        name: 'PMFBY - Crop Insurance',
        nameTelugu: 'PMFBY - పంట బీమా',
        description: 'Crop insurance against natural calamities',
        descriptionTelugu: 'ప్రకృతి విపత్తులకు వ్యతిరేకంగా పంట బీమా',
        iconName: 'security',
      ),
    ];
  }
}

/// Eligibility Question Model
class EligibilityQuestion {
  final String id;
  final String question;
  final String questionTelugu;
  final String answerType; // 'boolean', 'number', 'choice', 'text'
  final String comparisonOperator;
  final dynamic requiredValue;
  final bool isMandatory;
  final List<String>? options;
  final List<String>? optionsTelugu;
  final String? hint;
  final String? hintTelugu;
  final String? explanation;
  final String? explanationTelugu;

  EligibilityQuestion({
    required this.id,
    required this.question,
    this.questionTelugu = '',
    required this.answerType,
    required this.comparisonOperator,
    required this.requiredValue,
    this.isMandatory = true,
    this.options,
    this.optionsTelugu,
    this.hint,
    this.hintTelugu,
    this.explanation,
    this.explanationTelugu,
  });
}

/// Scheme Info Model
class SchemeInfo {
  final String id;
  final String name;
  final String nameTelugu;
  final String description;
  final String descriptionTelugu;
  final String? iconName;

  SchemeInfo({
    required this.id,
    required this.name,
    this.nameTelugu = '',
    required this.description,
    this.descriptionTelugu = '',
    this.iconName,
  });
}

/// Eligibility Result Model
class EligibilityResult {
  final String schemeId;
  final String schemeName;
  final String schemeNameTelugu;
  final bool isEligible;
  final int eligibilityPercentage;
  final List<CriteriaResult> criteriaResults;
  final List<String> recommendations;
  final List<String>? nextSteps;

  EligibilityResult({
    required this.schemeId,
    required this.schemeName,
    this.schemeNameTelugu = '',
    required this.isEligible,
    required this.eligibilityPercentage,
    required this.criteriaResults,
    required this.recommendations,
    this.nextSteps,
  });
}

/// Criteria Result Model
class CriteriaResult {
  final String criteriaId;
  final String criteriaName;
  final String criteriaNameTelugu;
  final bool isPassed;
  final String userAnswer;
  final String requiredValue;

  CriteriaResult({
    required this.criteriaId,
    required this.criteriaName,
    this.criteriaNameTelugu = '',
    required this.isPassed,
    required this.userAnswer,
    required this.requiredValue,
  });
}
