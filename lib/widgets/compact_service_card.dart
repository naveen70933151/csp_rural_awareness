import 'package:flutter/material.dart';
import '../models/portal_model.dart';
import '../services/enhanced_language_service.dart';
import '../services/activity_tracker_service.dart';
import '../utils/app_colors.dart';
import 'service_guide_widget.dart';

class CompactServiceCard extends StatefulWidget {
  final Service service;
  final String portalId;
  final LanguageService languageService;

  const CompactServiceCard({
    super.key,
    required this.service,
    required this.portalId,
    required this.languageService,
  });

  @override
  State<CompactServiceCard> createState() => _CompactServiceCardState();
}

class _CompactServiceCardState extends State<CompactServiceCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
              if (_isExpanded) {
                // Track service view
                ActivityTrackerService.instance.logServiceView(
                  widget.service.name,
                  serviceNameTelugu: widget.service.nameInTelugu,
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.getDifficultyColor(
                              widget.service.difficulty)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.build,
                      color: AppColors.getDifficultyColor(
                          widget.service.difficulty),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.languageService.getTextDual(
                            english: widget.service.name,
                            telugu: widget.service.nameInTelugu,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.languageService.getTextDual(
                            english: widget.service.description,
                            telugu: widget.service.descriptionInTelugu,
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.getDifficultyColor(
                              widget.service.difficulty),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.languageService
                              .getDifficultyText(widget.service.difficulty),
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule,
                              size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 2),
                          Text(
                            widget.languageService.getTimeEstimateText(
                                widget.service.estimatedTime),
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // What this service provides section
                  _buildServiceInfoSection(),
                  const SizedBox(height: 12),
                  // Full service guide
                  ServiceGuideWidget(
                    service: widget.service,
                    portalId: widget.portalId,
                    languageService: widget.languageService,
                  ),
                ],
              ),
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceInfoSection() {
    final ls = widget.languageService;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // What this provides
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Text(
                ls.getTextDual(
                  english: 'What This Service Provides',
                  telugu: 'ఈ సేవ ఏమి అందిస్తుంది',
                  hindi: 'यह सेवा क्या प्रदान करती है',
                  tamil: 'இந்த சேவை என்ன வழங்குகிறது',
                  kannada: 'ಈ ಸೇವೆ ಏನು ಒದಗಿಸುತ್ತದೆ',
                  bengali: 'এই সেবা কী প্রদান করে',
                ),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._getServiceBenefits().map((benefit) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle,
                        size: 14, color: Colors.green.shade600),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        benefit,
                        style: const TextStyle(fontSize: 12, height: 1.3),
                      ),
                    ),
                  ],
                ),
              )),
          const Divider(height: 16),
          // How to use
          Row(
            children: [
              Icon(Icons.play_circle_outline,
                  size: 18, color: Colors.orange.shade700),
              const SizedBox(width: 8),
              Text(
                ls.getTextDual(
                  english: 'How to Use',
                  telugu: 'ఎలా ఉపయోగించాలి',
                  hindi: 'कैसे उपयोग करें',
                  tamil: 'எப்படி பயன்படுத்துவது',
                  kannada: 'ಹೇಗೆ ಬಳಸುವುದು',
                  bengali: 'কিভাবে ব্যবহার করবেন',
                ),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._getQuickSteps().asMap().entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 12, height: 1.3),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          // Required documents count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.description, size: 14, color: Colors.amber.shade800),
                const SizedBox(width: 6),
                Text(
                  ls.getTextDual(
                    english:
                        '${widget.service.requiredDocuments.length} documents required',
                    telugu:
                        '${widget.service.requiredDocuments.length} పత్రాలు అవసరం',
                    hindi:
                        '${widget.service.requiredDocuments.length} दस्तावेज़ आवश्यक',
                    tamil:
                        '${widget.service.requiredDocuments.length} ஆவணங்கள் தேவை',
                    kannada:
                        '${widget.service.requiredDocuments.length} ದಾಖಲೆಗಳು ಅಗತ್ಯ',
                    bengali:
                        '${widget.service.requiredDocuments.length}টি নথি প্রয়োজন',
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.amber.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getServiceBenefits() {
    final isTe = widget.languageService.currentLanguageCode == 'te';
    final isHi = widget.languageService.currentLanguageCode == 'hi';

    // Generate benefits based on service properties
    final benefits = <String>[];

    if (widget.service.isOnlineOnly) {
      benefits.add(isTe
          ? 'పూర్తిగా ఆన్‌లైన్ - ఎక్కడి నుండైనా యాక్సెస్ చేయవచ్చు'
          : isHi
              ? 'पूरी तरह ऑनलाइन - कहीं से भी एक्सेस करें'
              : 'Fully online - access from anywhere');
    } else {
      benefits.add(isTe
          ? 'ఆన్‌లైన్ + ఆఫ్‌లైన్ రెండూ అందుబాటులో ఉన్నాయి'
          : isHi
              ? 'ऑनलाइन + ऑफलाइन दोनों उपलब्ध'
              : 'Available both online and offline');
    }

    if (widget.service.estimatedTime <= 10) {
      benefits.add(isTe
          ? 'త్వరగా పూర్తవుతుంది - ${widget.service.estimatedTime} నిమిషాలు'
          : isHi
              ? 'जल्दी पूरा होता है - ${widget.service.estimatedTime} मिनट'
              : 'Quick to complete - ${widget.service.estimatedTime} minutes');
    }

    benefits.add(isTe
        ? 'భారత ప్రభుత్వం ద్వారా అధికారికంగా ధృవీకరించబడింది'
        : isHi
            ? 'भारत सरकार द्वारा आधिकारिक रूप से सत्यापित'
            : 'Officially verified by Government of India');

    benefits.add(isTe
        ? 'దశల వారీ మార్గదర్శకత్వం అందుబాటులో ఉంది'
        : isHi
            ? 'चरण-दर-चरण मार्गदर्शन उपलब्ध'
            : 'Step-by-step guidance available');

    return benefits;
  }

  List<String> _getQuickSteps() {
    final isTe = widget.languageService.currentLanguageCode == 'te';
    final isHi = widget.languageService.currentLanguageCode == 'hi';

    // Use actual process steps from service if available
    if (widget.service.process.isNotEmpty) {
      return widget.service.process.take(4).map((step) {
        if (isTe) return step.titleInTelugu;
        return step.title;
      }).toList();
    }

    // Fallback generic steps
    return [
      isTe
          ? 'అధికారిక పోర్టల్ వెబ్‌సైట్‌ను సందర్శించండి'
          : isHi
              ? 'आधिकारिक पोर्टल वेबसाइट पर जाएं'
              : 'Visit the official portal website',
      isTe
          ? 'అవసరమైన వివరాలను నమోదు చేయండి'
          : isHi
              ? 'आवश्यक विवरण दर्ज करें'
              : 'Enter required details',
      isTe
          ? 'అవసరమైన పత్రాలను అప్‌లోడ్ చేయండి'
          : isHi
              ? 'आवश्यक दस्तावेज़ अपलोड करें'
              : 'Upload required documents',
      isTe
          ? 'సమర్పించి నిర్ధారణ పొందండి'
          : isHi
              ? 'सबमिट करें और पुष्टि प्राप्त करें'
              : 'Submit and receive confirmation',
    ];
  }
}
