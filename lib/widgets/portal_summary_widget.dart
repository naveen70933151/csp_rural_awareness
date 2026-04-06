import 'package:flutter/material.dart';
import '../models/portal_model.dart';
import '../services/enhanced_language_service.dart';

class PortalSummaryWidget extends StatelessWidget {
  final Portal portal;
  final LanguageService languageService;

  const PortalSummaryWidget({
    super.key,
    required this.portal,
    required this.languageService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.blue.shade700,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                _getHowToUseTitle(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _getPortalSummary(),
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildGeneralSteps(),
        ],
      ),
    );
  }

  String _getHowToUseTitle() {
    if (languageService.currentLanguageCode == 'te') {
      return 'ఈ పోర్టల్‌ను ఎలా ఉపయోగించాలి';
    }
    return 'How to Use This Portal';
  }

  String _getPortalSummary() {
    // Return portal-specific summaries based on portal ID
    switch (portal.id) {
      case 'meebhoomi':
        return languageService.currentLanguageCode == 'te'
            ? 'మీభూమి మీ భూమి రికార్డులు, యాజమాన్య వివరాలు మరియు మ్యాప్‌లను ఆన్‌లైన్‌లో చూడడానికి సహాయపడుతుంది. మీ సర్వే నంబర్ లేదా ఆధార్‌ను ఎంటర్ చేసి ప్రారంభించండి.'
            : 'Meebhoomi helps you check your land records, ownership details, and maps online. Just enter your survey number or Aadhaar to get started.';

      case 'pmkisan':
        return languageService.currentLanguageCode == 'te'
            ? 'పిఎం కిసాన్ రైతులకు ప్రత్యక్ష ఆర్థిక మద్దతు అందిస్తుంది. మీ చెల్లింపు స్థితిని తనిఖీ చేయండి మరియు కొత్త దరఖాస్తు చేసుకోండి.'
            : 'PM Kisan provides direct financial support to farmers. Check your payment status and apply for new benefits.';

      case 'aplandrecords':
        return languageService.currentLanguageCode == 'te'
            ? 'ఆంధ్రప్రదేశ్ భూ రికార్డుల పోర్టల్ ద్వారా మీ భూమి వివరాలను శోధించండి మరియు యాజమాన్య ధృవపత్రాలను డౌన్‌లోడ్ చేసుకోండి.'
            : 'Search for your land details and download ownership certificates through Andhra Pradesh Land Records portal.';

      case 'apregistration':
        return languageService.currentLanguageCode == 'te'
            ? 'ఆస్తి రిజిస్ట్రేషన్ కోసం స్టాంప్ డ్యూటీని లెక్కించండి, రిజిస్ట్రేషన్ స్థితిను తనిఖీ చేయండి మరియు మీ రిజిస్టర్డ్ పత్రాలను డౌన్‌లోడ్ చేసుకోండి.'
            : 'Calculate stamp duty for property registration, check registration status, and download your registered documents.';

      case 'dharani':
        return languageService.currentLanguageCode == 'te'
            ? 'ధరణి తెలంగాణ యొక్క ప్రధాన భూ రికార్డుల పోర్టల్. మీ భూమి వివరాలను చూడండి, మ్యుటేషన్ కోసం దరఖాస్తు చేయండి మరియు ఎన్‌కంబరెన్స్ తనిఖీ చేయండి.'
            : 'Dharani is Telangana\'s main land records portal. View your land details, apply for mutation, and check encumbrance.';

      case 'tsregistration':
        return languageService.currentLanguageCode == 'te'
            ? 'తెలంగాణ ఆస్తి రిజిస్ట్రేషన్ పోర్టల్ ద్వారా స్టాంప్ డ్యూటీని లెక్కించండి, అపాయింట్‌మెంట్ బుక్ చేసుకోండి మరియు రిజిస్టర్డ్ పత్రాలను డౌన్‌లోడ్ చేసుకోండి.'
            : 'Calculate stamp duty, book appointments, and download registered documents through Telangana Property Registration portal.';

      case 'rythubandhu':
        return languageService.currentLanguageCode == 'te'
            ? 'రైతు బంధు రైతులకు పెట్టుబడి మద్దతు అందిస్తుంది. మీ చెల్లింపు స్థితిని తనిఖీ చేయండి మరియు లబ్ధిదారుల జాబితాలో మీ పేరును చూడండి.'
            : 'Rythu Bandhu provides investment support to farmers. Check your payment status and see your name in beneficiary list.';

      default:
        return languageService.currentLanguageCode == 'te'
            ? 'ఈ పోర్టల్ ప్రభుత్వ సేవలకు సులభ ప్రాప్యతను అందిస్తుంది. అవసరమైన పత్రాలతో సేవలను ఉపయోగించండి.'
            : 'This portal provides easy access to government services. Use the services with required documents.';
    }
  }

  Widget _buildGeneralSteps() {
    final steps = _getGeneralSteps();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageService.currentLanguageCode == 'te'
              ? 'సాధారణ దశలు:'
              : 'General Steps:',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ...steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade600,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  List<String> _getGeneralSteps() {
    if (languageService.currentLanguageCode == 'te') {
      return [
        'పోర్టల్ వెబ్‌సైట్‌కు వెళ్లండి',
        'మీ సర్వే నంబర్, ఆధార్ లేదా ఇతర అవసరమైన వివరాలను ఎంటర్ చేయండి',
        'మీకు అవసరమైన సేవను ఎంచుకోండి (రికార్డులు చూడడం, సర్టిఫికేట్ డౌన్‌లోడ్, స్థితి తనిఖీ)',
        'మీ అభ్యర్థనను పూర్తి చేయడానికి పోర్టల్‌లోని సూచనలను అనుసరించండి',
      ];
    }
    return [
      'Go to the portal website',
      'Enter your survey number, Aadhaar, or other required details',
      'Select the service you need (view records, download certificate, check status)',
      'Follow the instructions on the portal to complete your request',
    ];
  }
}
