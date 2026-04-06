/// Eligibility Checker Screen
/// Interactive questionnaire to check scheme eligibility
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/eligibility_checker_service.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class EligibilityCheckerScreen extends StatefulWidget {
  final String? preSelectedSchemeId;

  const EligibilityCheckerScreen({super.key, this.preSelectedSchemeId});

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final EligibilityCheckerService _service = EligibilityCheckerService.instance;
  bool _isStarted = false;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    if (widget.preSelectedSchemeId != null) {
      _startChecker(widget.preSelectedSchemeId!);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _startChecker(String schemeId) {
    _service.startEligibilityCheck(schemeId);
    setState(() {
      _isStarted = true;
    });
  }

  void _nextQuestion() {
    final currentQuestion =
        _service.currentQuestions[_service.currentQuestionIndex];
    final answer = _service.userAnswers[currentQuestion.id];

    if (answer == null && currentQuestion.isMandatory) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Provider.of<LanguageService>(context, listen: false)
                        .currentLanguageCode ==
                    'en'
                ? 'Please answer this question'
                : 'దయచేసి ఈ ప్రశ్నకు సమాధానం ఇవ్వండి',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_service.currentQuestionIndex < _service.currentQuestions.length - 1) {
      _service.nextQuestion();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Calculate result
      _service.calculateEligibility();
      setState(() {});
    }
  }

  void _previousQuestion() {
    if (_service.currentQuestionIndex > 0) {
      _service.previousQuestion();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _resetChecker() {
    _service.reset();
    _pageController.jumpToPage(0);
    setState(() {
      _isStarted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final isEnglish = languageService.currentLanguageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEnglish ? 'Eligibility Checker' : 'అర్హత పరిశీలకుడు',
        ),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          if (_isStarted)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _resetChecker,
              tooltip: isEnglish ? 'Start Over' : 'మళ్ళీ ప్రారంభించండి',
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: ListenableBuilder(
            listenable: _service,
            builder: (context, _) {
              if (!_isStarted) {
                return _buildSchemeSelection(isEnglish);
              }

              if (_service.result != null) {
                return _buildResult(isEnglish);
              }

              return _buildQuestionnaireUI(isEnglish);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSchemeSelection(bool isEnglish) {
    final schemes = _service.getAvailableSchemes();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.fact_check,
                  color: Colors.white,
                  size: 40,
                ),
                const SizedBox(height: 12),
                Text(
                  isEnglish
                      ? 'Check Your Eligibility'
                      : 'మీ అర్హత తనిఖీ చేయండి',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isEnglish
                      ? 'Answer a few simple questions to find out if you are eligible for government schemes.'
                      : 'ప్రభుత్వ పథకాలకు మీరు అర్హులా అని తెలుసుకోవడానికి కొన్ని సరళమైన ప్రశ్నలకు సమాధానం ఇవ్వండి.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isEnglish
                        ? 'This is for awareness only. Final eligibility is determined by official authorities.'
                        : 'ఇది కేవలం అవగాహన కోసం. తుది అర్హత అధికారిక అధికారులు నిర్ణయిస్తారు.',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Scheme Selection
          Text(
            isEnglish ? 'Select a Scheme' : 'పథకాన్ని ఎంచుకోండి',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          ...schemes.map((scheme) => _buildSchemeCard(scheme, isEnglish)),
        ],
      ),
    );
  }

  Widget _buildSchemeCard(SchemeInfo scheme, bool isEnglish) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _startChecker(scheme.id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getSchemeIcon(scheme.iconName),
                  color: AppColors.primaryGreen,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish
                          ? scheme.name
                          : (scheme.nameTelugu.isNotEmpty
                              ? scheme.nameTelugu
                              : scheme.name),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEnglish
                          ? scheme.description
                          : (scheme.descriptionTelugu.isNotEmpty
                              ? scheme.descriptionTelugu
                              : scheme.description),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.primaryGreen,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionnaireUI(bool isEnglish) {
    final questions = _service.currentQuestions;
    final currentIndex = _service.currentQuestionIndex;
    final progress = (currentIndex + 1) / questions.length;

    return Column(
      children: [
        // Progress Bar
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEnglish
                        ? 'Question ${currentIndex + 1} of ${questions.length}'
                        : 'ప్రశ్న ${currentIndex + 1} / ${questions.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
              ),
            ],
          ),
        ),

        // Questions PageView
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              return _buildQuestionCard(questions[index], isEnglish);
            },
          ),
        ),

        // Navigation Buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              if (currentIndex > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _previousQuestion,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(isEnglish ? 'Previous' : 'మునుపటి'),
                  ),
                ),
              if (currentIndex > 0) const SizedBox(width: 16),
              Expanded(
                flex: currentIndex > 0 ? 1 : 2,
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    currentIndex == questions.length - 1
                        ? (isEnglish
                            ? 'Check Eligibility'
                            : 'అర్హత తనిఖీ చేయండి')
                        : (isEnglish ? 'Next' : 'తదుపరి'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(EligibilityQuestion question, bool isEnglish) {
    final questionText = isEnglish
        ? question.question
        : (question.questionTelugu.isNotEmpty
            ? question.questionTelugu
            : question.question);
    final currentAnswer = _service.userAnswers[question.id];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question.isMandatory)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isEnglish ? 'Required' : 'తప్పనిసరి',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  questionText,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (question.explanation != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    isEnglish
                        ? question.explanation!
                        : (question.explanationTelugu ?? question.explanation!),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Answer Options
          if (question.answerType == 'boolean' ||
              question.answerType == 'choice')
            _buildOptionsGrid(question, currentAnswer, isEnglish)
          else if (question.answerType == 'number')
            _buildNumberInput(question, currentAnswer, isEnglish)
          else
            _buildTextInput(question, currentAnswer, isEnglish),
        ],
      ),
    );
  }

  Widget _buildOptionsGrid(
      EligibilityQuestion question, dynamic currentAnswer, bool isEnglish) {
    final options = question.options ?? [];
    final optionsTelugu = question.optionsTelugu ?? [];

    return Column(
      children: options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final optionTelugu =
            index < optionsTelugu.length ? optionsTelugu[index] : option;

        final isSelected = (question.answerType == 'boolean')
            ? (option == 'Yes' && currentAnswer == true) ||
                (option == 'No' && currentAnswer == false)
            : currentAnswer == option;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              dynamic answerValue;
              if (question.answerType == 'boolean') {
                answerValue = option == 'Yes';
              } else {
                answerValue = option;
              }
              _service.answerQuestion(question.id, answerValue);
              setState(() {});
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGreen.withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryGreen
                      : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.primaryGreen
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryGreen
                            : Colors.grey.shade400,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      isEnglish ? option : optionTelugu,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color:
                            isSelected ? AppColors.primaryGreen : Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNumberInput(
      EligibilityQuestion question, dynamic currentAnswer, bool isEnglish) {
    return TextField(
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: isEnglish
            ? question.hint ?? 'Enter a number'
            : (question.hintTelugu ?? 'సంఖ్యను నమోదు చేయండి'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
      ),
      onChanged: (value) {
        final numValue = double.tryParse(value);
        if (numValue != null) {
          _service.answerQuestion(question.id, numValue);
        }
      },
    );
  }

  Widget _buildTextInput(
      EligibilityQuestion question, dynamic currentAnswer, bool isEnglish) {
    return TextField(
      decoration: InputDecoration(
        labelText: isEnglish
            ? question.hint ?? 'Enter your answer'
            : (question.hintTelugu ?? 'మీ సమాధానం నమోదు చేయండి'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
      ),
      onChanged: (value) {
        _service.answerQuestion(question.id, value);
      },
    );
  }

  Widget _buildResult(bool isEnglish) {
    final result = _service.result!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Result Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: result.isEligible
                  ? LinearGradient(
                      colors: [
                        Colors.green.shade400,
                        Colors.green.shade600,
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        Colors.orange.shade400,
                        Colors.orange.shade600,
                      ],
                    ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  result.isEligible
                      ? Icons.check_circle
                      : Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 60,
                ),
                const SizedBox(height: 16),
                Text(
                  result.isEligible
                      ? (isEnglish
                          ? 'You May Be Eligible!'
                          : 'మీరు అర్హులు కావచ్చు!')
                      : (isEnglish
                          ? 'May Not Be Eligible'
                          : 'అర్హులు కాకపోవచ్చు'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isEnglish
                      ? result.schemeName
                      : (result.schemeNameTelugu.isNotEmpty
                          ? result.schemeNameTelugu
                          : result.schemeName),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${result.eligibilityPercentage}% ${isEnglish ? 'Match' : 'సరిపోలిక'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Criteria Results
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish ? 'Criteria Analysis' : 'ప్రమాణాల విశ్లేషణ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),
                ...result.criteriaResults
                    .map((cr) => _buildCriteriaResultRow(cr, isEnglish)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recommendations
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: result.isEligible
                  ? Colors.green.withOpacity(0.05)
                  : Colors.orange.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: result.isEligible
                    ? Colors.green.withOpacity(0.3)
                    : Colors.orange.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb,
                      color: result.isEligible ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEnglish ? 'Recommendations' : 'సిఫార్సులు',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: result.isEligible ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...result.recommendations.map((rec) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        rec,
                        style: const TextStyle(fontSize: 14),
                      ),
                    )),
              ],
            ),
          ),

          // Next Steps (if eligible)
          if (result.isEligible && result.nextSteps != null) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.directions, color: AppColors.primaryGreen),
                      const SizedBox(width: 8),
                      Text(
                        isEnglish ? 'Next Steps' : 'తదుపరి దశలు',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...result.nextSteps!.map((step) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontSize: 14)),
                            Expanded(
                              child: Text(step,
                                  style: const TextStyle(fontSize: 14)),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEnglish
                        ? 'This is for informational purposes only. Please verify with official sources.'
                        : 'ఇది సమాచార ప్రయోజనాల కోసం మాత్రమే. అధికారిక మూలాలతో ధృవీకరించండి.',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetChecker,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    side: const BorderSide(color: AppColors.primaryGreen),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child:
                      Text(isEnglish ? 'Check Another' : 'మరొకటి తనిఖీ చేయండి'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(isEnglish ? 'Done' : 'పూర్తయింది'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCriteriaResultRow(CriteriaResult cr, bool isEnglish) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cr.isPassed ? Colors.green : Colors.red,
            ),
            child: Icon(
              cr.isPassed ? Icons.check : Icons.close,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish
                      ? cr.criteriaName
                      : (cr.criteriaNameTelugu.isNotEmpty
                          ? cr.criteriaNameTelugu
                          : cr.criteriaName),
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  '${isEnglish ? 'Your answer' : 'మీ సమాధానం'}: ${cr.userAnswer}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getSchemeIcon(String? iconName) {
    switch (iconName) {
      case 'agriculture':
        return Icons.agriculture;
      case 'security':
        return Icons.security;
      default:
        return Icons.assignment;
    }
  }
}
