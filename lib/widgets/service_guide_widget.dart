import 'package:flutter/material.dart';
import '../models/portal_model.dart';
import '../services/enhanced_language_service.dart';

class ServiceGuideWidget extends StatelessWidget {
  final Service service;
  final String portalId;
  final LanguageService languageService;

  const ServiceGuideWidget({
    super.key,
    required this.service,
    required this.portalId,
    required this.languageService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.help_outline,
                color: Colors.green.shade700,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getServiceGuideTitle(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _getServiceSummary(),
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildRequiredDocuments(),
          const SizedBox(height: 16),
          _buildDetailedSteps(),
          const SizedBox(height: 16),
          _buildTipsAndWarnings(),
        ],
      ),
    );
  }

  String _getServiceGuideTitle() {
    if (languageService.currentLanguageCode == 'te') {
      return 'ఈ సేవను ఎలా ఉపయోగించాలి';
    }
    return 'How to Use This Service';
  }

  String _getServiceSummary() {
    final serviceKey = '${_normalizePortalKey(portalId)}_${service.id}';

    if (languageService.currentLanguageCode == 'te') {
      return _getTeluguServiceSummary(serviceKey);
    }
    return _getEnglishServiceSummary(serviceKey);
  }

  String _getEnglishServiceSummary(String serviceKey) {
    switch (serviceKey) {
      // Meebhoomi Services
      case 'meebhoomi_1':
        return 'Land Records Verification allows you to instantly verify land ownership, survey numbers, and property boundaries online. This service connects directly to the AP Land Records database to provide authentic information about your land holdings.';

      case 'meebhoomi_2':
        return 'Title Search helps you research the complete ownership history of any property. You can trace past transactions, verify clear titles, and check for any legal disputes or encumbrances on the property.';

      // PM Kisan Services
      case 'pmkisan_1':
        return 'Beneficiary Status Check lets you verify your enrollment in PM Kisan scheme and track payment history. You can see all your received installments and check if your details are correctly updated in the system.';

      case 'pmkisan_2':
        return 'New Registration allows eligible farmers to enroll in the PM Kisan scheme to receive ₹6,000 annual income support. The system validates your eligibility based on land records and Aadhaar verification.';

      // PMFBY Services
      case 'pmfby_1':
        return 'Crop Insurance Registration enables farmers to protect their crops against natural calamities. You can select your crops, coverage amount, and pay premiums online. Claims are processed automatically based on weather data and crop cutting experiments.';

      // AP Land Records Services
      case '4_1':
        return 'Village Revenue Records provides comprehensive access to Pahani, 1-B Register, and Survey Settlement records. You can view ownership details, land classification, survey numbers, and revenue information for any village in AP.';

      case '4_2':
        return 'Land Classification Services helps you understand soil type, land category (wet/dry/garden), irrigation facilities, and agricultural suitability. This information is crucial for crop planning and land valuation.';

      // AP Registration Services
      case '5_1':
        return 'Property Registration Service guides you through the complete property registration process including document preparation, stamp duty calculation, and appointment booking. All transactions are recorded in the official registration database.';

      case '5_2':
        return 'Document Verification allows you to instantly verify the authenticity of any registered property document using its registration number. This helps prevent fraud and ensures document legitimacy for property transactions.';

      // Dharani Services
      case '6_1':
        return 'Land Records Search in Dharani provides unified access to all land records in Telangana. You can view Pahani, 1-B Register, survey settlements, and ownership details in a single integrated platform.';

      case '6_2':
        return 'Pahani and 1-B Register access provides official land ownership documents that are legally valid for all purposes. These documents show current ownership, previous transactions, and land boundaries with survey numbers.';

      // TS Registration Services
      case '7_1':
        return 'Property Registration Services in Telangana offers end-to-end property registration including pre-registration verification, document preparation, stamp duty payment, and final registration with digital signatures.';

      case '7_2':
        return 'Document Authentication service verifies the genuineness of any property document registered in Telangana. You can check registration details, verify signatures, and confirm document authenticity online.';

      default:
        return 'This service provides essential government functionality with step-by-step guidance. Follow the detailed instructions below to complete your transaction successfully.';
    }
  }

  String _getTeluguServiceSummary(String serviceKey) {
    switch (serviceKey) {
      // Meebhoomi Services
      case 'meebhoomi_1':
        return 'భూమి రికార్డుల ధృవీకరణ మీకు భూమి యాజమాన్యం, సర్వే నంబర్లు మరియు ఆస్తి సరిహద్దులను ఆన్‌లైన్‌లో తక్షణమే ధృవీకరించడానికి అనుమతిస్తుంది. ఈ సేవ మీ భూమి హోల్డింగ్‌ల గురించి ప్రామాణిక సమాచారాన్ని అందించడానికి AP భూమి రికార్డుల డేటాబేస్‌కు నేరుగా కనెక్ట్ అవుతుంది.';

      case 'meebhoomi_2':
        return 'టైటిల్ శోధన ఏదైనా ఆస్తి యొక్క పూర్తి యాజమాన్య చరిత్రను పరిశోధించడంలో మీకు సహాయపడుతుంది. మీరు గత లావాదేవీలను ట్రేస్ చేయవచ్చు, స్పష్టమైన టైటిల్‌లను ధృవీకరించవచ్చు మరియు ఆస్తిపై ఏవైనా చట్టపరమైన వివాదాలు లేదా ఎన్‌కంబరెన్స్‌లను తనిఖీ చేయవచ్చు.';

      // PM Kisan Services
      case 'pmkisan_1':
        return 'లబ్ధిదారుల స్థితి తనిఖీ PM కిసాన్ స్కీమ్‌లో మీ నమోదును ధృవీకరించడానికి మరియు చెల్లింపు చరిత్రను ట్రాక్ చేయడానికి అనుమతిస్తుంది. మీరు మీ అన్ని అందుకున్న వాయిదాలను చూడవచ్చు మరియు మీ వివరాలు సిస్టమ్‌లో సరిగ్గా అప్‌డేట్ చేయబడిందో లేదో తనిఖీ చేయవచ్చు.';

      case 'pmkisan_2':
        return 'కొత్త రిజిస్ట్రేషన్ అర్హులైన రైతులను PM కిసాన్ స్కీమ్‌లో నమోదు చేసుకోవడానికి ₹6,000 వార్షిక ఆదాయ మద్దతు పొందడానికి అనుమతిస్తుంది. సిస్టమ్ భూమి రికార్డులు మరియు ఆధార్ ధృవీకరణ ఆధారంగా మీ అర్హతను ధృవీకరిస్తుంది.';

      // PMFBY Services
      case 'pmfby_1':
        return 'పంట బీమా రిజిస్ట్రేషన్ రైతులను ప్రకృతి వైపరీత్యాలకు వ్యతిరేకంగా తమ పంటలను రక్షించుకోవడానికి అనుమతిస్తుంది. మీరు మీ పంటలను ఎంచుకోవచ్చు, కవరేజ్ మొత్తం మరియు ప్రీమియంలను ఆన్‌లైన్‌లో చెల్లించవచ్చు. వాతావరణ డేటా మరియు పంట కట్టింగ్ ప్రయోగాల ఆధారంగా క్లెయిమ్‌లు స్వయంచాలకంగా ప్రాసెస్ చేయబడతాయి.';

      // AP Land Records Services
      case '4_1':
        return 'గ్రామ రెవిన్యూ రికార్డులు పహనీ, 1-బి రిజిస్టర్ మరియు సర్వే సెటిల్‌మెంట్ రికార్డులకు సమగ్ర ప్రాప్యతను అందిస్తుంది. మీరు AP లోని ఏ గ్రామానికైనా యాజమాన్య వివరాలు, భూమి వర్గీకరణ, సర్వే నంబర్లు మరియు రెవిన్యూ సమాచారాన్ని చూడవచ్చు.';

      case '4_2':
        return 'భూమి వర్గీकరణ సేవలు మట్టి రకం, భూమి వర్గం (తడి/పొడి/తోట), నీటిపారుదల సౌకర్యాలు మరియు వ్యవసాయ అనుకూలతను అర్థం చేసుకోవడంలో మీకు సహాయపడుతుంది. పంట ప్రణాళిక మరియు భూమి మూల్యాంకనానికి ఈ సమాచారం కీలకం.';

      // AP Registration Services
      case '5_1':
        return 'ఆస్తి రిజిస్ట్రేషన్ సేవ పత్ర తయారీ, స్టాంప్ డ్యూటీ గణన మరియు అపాయింట్‌మెంట్ బుకింగ్‌తో సహా పూర్తి ఆస్తి రిజిస్ట్రేషన్ ప్రక్రియ ద్వారా మీకు మార్గదర్శనం చేస్తుంది. అన్ని లావాదేవీలు అధికారిక రిజిస్ట్రేషన్ డేటాబేస్‌లో రికార్డ్ చేయబడతాయి.';

      case '5_2':
        return 'పత్ర ధృవీకరణ దాని రిజిస్ట్రేషన్ నంబర్‌ను ఉపయోగించి ఏదైనా రిజిస్టర్డ్ ఆస్తి పత్రం యొక్క ప్రామాణికతను తక్షణమే ధృవీకరించడానికి అనుమతిస్తుంది. ఇది మోసాన్ని నిరోధించడంలో మరియు ఆస్తి లావాదేవీల కోసం పత్రం చట్టబద్ధతను నిర్ధారించడంలో సహాయపడుతుంది.';

      // Dharani Services
      case '6_1':
        return 'ధరణిలో భూమి రికార్డుల శోధన తెలంగాణలోని అన్ని భూమి రికార్డులకు ఏకీకృత ప్రాప్యతను అందిస్తుంది. మీరు ఒకే సమగ్ర ప్లాట్‌ఫామ్‌లో పహనీ, 1-బి రిజిస్టర్, సర్వే సెటిల్‌మెంట్‌లు మరియు యాజమాన్య వివరాలను చూడవచ్చు.';

      case '6_2':
        return 'పహనీ మరియు 1-బి రిజిస్టర్ యాక్సెస్ అన్ని ప్రయోజనాలకు చట్టపరంగా చెల్లుబాటులో ఉండే అధికారిక భూమి యాజమాన్య పత్రాలను అందిస్తుంది. ఈ పత్రాలు ప్రస్తుత యాజమాన్యం, మునుపటి లావాదేవీలు మరియు సర్వే నంబర్లతో భూమి సరిహద్దులను చూపుతాయి.';

      // TS Registration Services
      case '7_1':
        return 'తెలంగాణలో ఆస్తి రిజిస్ట్రేషన్ సేవలు ప్రీ-రిజిస్ట్రేషన్ ధృవీకరణ, పత్ర తయారీ, స్టాంప్ డ్యూటీ చెల్లింపు మరియు డిజిటల్ సంతకాలతో చివరి రిజిస్ట్రేషన్‌తో సహా ఎండ్-టు-ఎండ్ ఆస్తి రిజిస్ట్రేషన్‌ను అందిస్తుంది.';

      case '7_2':
        return 'పత్ర ప్రామాణీકరణ సేవ తెలంగాణలో రిజిస్టర్ చేయబడిన ఏదైనా ఆస్తి పత్రం యొక్క వాస్తవికతను ధృవీకరిస్తుంది. మీరు రిజిస్ట్రేషన్ వివరాలను తనిఖీ చేయవచ్చు, సంతకాలను ధృవీకరించవచ్చు మరియు పత్రం ప్రామాణికతను ఆన్‌లైన్‌లో నిర్ధారించవచ్చు.';

      default:
        return 'ఈ సేవ దశల వారీ మార్గదర్శకత్వంతో అవసరమైన ప్రభుత్వ కార్యాచరణను అందిస్తుంది. మీ లావాదేవీని విజయవంతంగా పూర్తి చేయడానికి దిగువ వివరణాత్మక సూచనలను అనుసరించండి.';
    }
  }

  Widget _buildRequiredDocuments() {
    final isTelugu = languageService.currentLanguageCode == 'te';
    final docs = isTelugu
        ? service.requiredDocumentsInTelugu
        : service.requiredDocuments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isTelugu ? 'అవసరమైన పత్రాలు:' : 'Required Documents:',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ...docs.map((doc) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade600,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          doc,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.only(left: 24),
                    child: Text(
                      _getDocumentUsageHint(doc, isTelugu: isTelugu),
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildDetailedSteps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageService.currentLanguageCode == 'te'
              ? 'వివరణాত్మక దశలు:'
              : 'Detailed Steps:',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ...service.process.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.green.shade600,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        languageService.currentLanguageCode == 'te'
                            ? step.titleInTelugu
                            : step.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  languageService.currentLanguageCode == 'te'
                      ? step.descriptionInTelugu
                      : step.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
                if (step.tips.isNotEmpty || step.tipsInTelugu.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ..._zipTips(step).asMap().entries.map((tipEntry) {
                    final tip = languageService.currentLanguageCode == 'te'
                        ? tipEntry.value.value
                        : tipEntry.value.key;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: Colors.orange.shade600,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: Colors.orange.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildTipsAndWarnings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageService.currentLanguageCode == 'te'
              ? 'ముఖ్యమైన గమనికలు:'
              : 'Important Notes:',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber.shade200),
          ),
          child: Column(
            children: _getServiceSpecificNotes()
                .map((note) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: Colors.amber.shade700,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              note,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.amber.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  List<String> _getServiceSpecificNotes() {
    final serviceKey = '${_normalizePortalKey(portalId)}_${service.id}';

    if (languageService.currentLanguageCode == 'te') {
      return _getTeluguServiceNotes(serviceKey);
    }
    return _getEnglishServiceNotes(serviceKey);
  }

  // Map numeric mock IDs to stable portal slugs for summaries/notes
  String _normalizePortalKey(String id) {
    switch (id) {
      case '1':
        return 'meebhoomi';
      case '2':
        return 'pmkisan';
      case '3':
        return 'pmfby';
      default:
        return id; // keep as-is for cases like '4','5','6','7' used directly
    }
  }

  List<String> _getEnglishServiceNotes(String serviceKey) {
    switch (serviceKey) {
      case 'meebhoomi_1':
        return [
          'Service is available 24/7 except during maintenance hours',
          'Ensure your Aadhaar is linked to land records for faster access',
          'Keep your survey numbers handy for quick searches'
        ];

      case 'pmkisan_1':
        return [
          'Payment status updates may take 24-48 hours to reflect',
          'Contact your nearest agriculture office if status shows error',
          'Ensure bank account details are correctly updated'
        ];

      case '4_1':
        return [
          'Village revenue records are updated regularly by revenue officials',
          'Some historical records may require manual verification',
          'Download official copies for legal purposes'
        ];

      case '5_1':
        return [
          'Property registration requires physical presence at sub-registrar office',
          'Calculate stamp duty accurately to avoid delays',
          'Book appointment in advance during peak seasons'
        ];

      case '6_1':
        return [
          'Dharani integrates all land records in a single platform',
          'Some services may require digital signature authentication',
          'Village revenue officers can help with complex queries'
        ];

      case '7_1':
        return [
          'All property registrations in Telangana must go through this portal',
          'Digital payment options available for stamp duty',
          'SMS alerts keep you updated on registration status'
        ];

      default:
        return [
          'Keep all required documents ready before starting',
          'Follow official guidelines for best results',
          'Contact support if you face any technical issues'
        ];
    }
  }

  List<String> _getTeluguServiceNotes(String serviceKey) {
    switch (serviceKey) {
      case 'meebhoomi_1':
        return [
          'నిర్వహణ సమయాలు మినహా సేవ 24/7 అందుబాటులో ఉంటుంది',
          'వేగవంతమైన ప్రాప్యత కోసం మీ ఆధార్‌ను భూమి రికార్డులకు లింక్ చేసినట్లు నిర్ధారించుకోండి',
          'త్వరిత శోధనల కోసం మీ సర్వే నంబర్లను సిద్ధంగా ఉంచండి'
        ];

      case 'pmkisan_1':
        return [
          'చెల్లింపు స్థితి అప్‌డేట్‌లు ప్రతిబింబించడానికి 24-48 గంటలు పట్టవచ్చు',
          'స్థితి ఎర్రర్ చూపిస్తే మీ సమీప వ్యవసాయ కార్యాలయాన్ని సంప్రదించండి',
          'బ్యాంక్ ఖాతా వివరాలు సరిగ్గా అప్‌డేట్ చేయబడినట్లు నిర్ధారించుకోండి'
        ];

      case '4_1':
        return [
          'గ్రామ రెవిన్యూ రికార్డులు రెవిన్యూ అధికారులచే క్రమం తప్పకుండా అప్‌డేట్ చేయబడతాయి',
          'కొన్ని చారిత్రక రికార్డులకు మాన్యువల్ ధృవీకరణ అవసరం కావచ్చు',
          'చట్టపరమైన ప్రయోజనాల కోసం అధికారిక కాపీలను డౌన్‌లోడ్ చేయండి'
        ];

      case '5_1':
        return [
          'ఆస్తి రిజిస్ట్రేషన్‌కు సబ్‌రిజిస్ట్రార్ కార్యాలయంలో భౌతిక ఉపస్థితి అవసరం',
          'ఆలస్యాలను నివారించడానికి స్టాంప్ డ్యూటీని ఖచ్చితంగా లెక్కించండి',
          'పీక్ సీజన్‌లలో ముందుగానే అపాయింట్‌మెంట్ బుక్ చేసుకోండి'
        ];

      case '6_1':
        return [
          'ధరణి అన్ని భూమి రికార్డులను ఒకే ప్లాట్‌ఫామ్‌లో ఏకీకృతం చేస్తుంది',
          'కొన్ني సేవలకు డిజిటల్ సంతకం ధృవీకరణ అవసరం కావచ్చు',
          'గ్రామ రెవిన్యూ అధికారులు సంక్లిష్టమైన ప్రశ్నలకు సహాయం చేయగలరు'
        ];

      case '7_1':
        return [
          'తెలంగాణలోని అన్ని ఆస్తి రిజిస్ట్రేషన్‌లు ఈ పోర్టల్ ద్వారా జరగాలి',
          'స్టాంప్ డ్యూటీ కోసం డిజిటల్ చెల్లింపు ఎంపికలు అందుబాటులో ఉన్నాయి',
          'SMS అలర్ట్‌లు రిజిస్ట్రేషన్ స్థితిపై మిమ్మల్ని అప్‌డేట్‌గా ఉంచుతాయి'
        ];

      default:
        return [
          'ప్రారంభించే ముందు అవసరమైన అన్ని పత్రాలను సిద్ధంగా ఉంచండి',
          'ఉత్తమ ఫలితాల కోసం అధికారిక మార్గదర్శకాలను అనుసరించండి',
          'మీరు ఏవైనా సాంకేతిక సమస్యలను ఎదుర్కొంటే మద్దతును సంప్రదించండి'
        ];
    }
  }

  // Returns list of pairs (en, te) matching by index with safe bounds
  List<MapEntry<String, String>> _zipTips(ProcessStep step) {
    final en = step.tips;
    final te = step.tipsInTelugu;
    final len = en.length < te.length ? en.length : te.length;
    if (len == 0) {
      // If one list is empty, pair items with themselves to avoid OOB
      if (en.isNotEmpty) return en.map((s) => MapEntry(s, s)).toList();
      if (te.isNotEmpty) return te.map((s) => MapEntry(s, s)).toList();
      return const [];
    }
    return List.generate(len, (i) => MapEntry(en[i], te[i]));
  }

  String _getDocumentUsageHint(String doc, {required bool isTelugu}) {
    final d = doc.toLowerCase();
    if (!isTelugu) {
      if (d.contains('aadhaar')) {
        return 'Used for identity verification and OTP-based authentication.';
      }
      if (d.contains('bank')) {
        return 'Required for payment transfers and benefit credits.';
      }
      if (d.contains('survey') ||
          d.contains('1-b') ||
          d.contains('pahani') ||
          d.contains('land')) {
        return 'Helps locate and verify land details during search.';
      }
      if (d.contains('registration number')) {
        return 'Used to fetch and verify your registered document.';
      }
      if (d.contains('sale deed') || d.contains('title')) {
        return 'Establishes legal ownership and property details.';
      }
      if (d.contains('village')) {
        return 'Narrows down records to the correct revenue village.';
      }
      if (d.contains('passbook')) {
        return 'Proof of bank account for receiving payments.';
      }
      return 'Keep this ready to speed up the process.';
    } else {
      if (d.contains('ఆధార్')) {
        return 'గుర్తింపు ధృవీకరణ మరియు OTP ఆధారిత ఆథెంటికేషన్ కోసం ఉపయోగిస్తారు.';
      }
      if (d.contains('బ్యాంక్')) {
        return 'చెల్లింపులు మరియు ప్రయోజనాలు జమ కావడానికి అవసరం.';
      }
      if (d.contains('సర్వే') ||
          d.contains('1-బి') ||
          d.contains('పహనీ') ||
          d.contains('భూమి')) {
        return 'శోధనలో భూమి వివరాలను గుర్తించి ధృవీకరించడంలో సహాయపడుతుంది.';
      }
      if (d.contains('రిజిస్ట్రేషన్ నంబర్')) {
        return 'మీ రిజిస్టర్డ్ పత్రాన్ని పొందడానికి మరియు ధృవీకరించడానికి ఉపయోగిస్తారు.';
      }
      if (d.contains('అమ్మక') || d.contains('టైటిల్')) {
        return 'చట్టబద్ధమైన యాజమాన్యం మరియు ఆస్తి వివరాలను నిర్ధారిస్తుంది.';
      }
      if (d.contains('గ్రామ')) {
        return 'సరైన రెవిన్యూ గ్రామానికి రికార్డులను పరిమితం చేయడంలో సహాయపడుతుంది.';
      }
      if (d.contains('పాస్‌బుక్')) {
        return 'చెల్లింపులు స్వీకరించడానికి బ్యాంక్ ఖాతా రుజువు.';
      }
      return 'ప్రక్రియ వేగంగా పూర్తవడానికి దీన్ని సిద్ధంగా ఉంచండి.';
    }
  }
}
