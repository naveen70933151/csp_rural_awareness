/// AI Chat Service
/// Provides AI-powered responses using web APIs for dynamic chatbot answers
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Response from AI service
class AIResponse {
  final String text;
  final String textTelugu;
  final bool isSuccess;
  final String? errorMessage;
  final List<String> suggestedActions;
  final Map<String, dynamic>? metadata;

  AIResponse({
    required this.text,
    this.textTelugu = '',
    this.isSuccess = true,
    this.errorMessage,
    this.suggestedActions = const [],
    this.metadata,
  });
}

/// AI Chat Service for dynamic responses
class AIChatService extends ChangeNotifier {
  static final AIChatService _instance = AIChatService._internal();
  static AIChatService get instance => _instance;
  AIChatService._internal();

  bool _isInitialized = false;
  bool _isProcessing = false;
  String? _apiKey;

  // Cache for frequently asked questions
  final Map<String, AIResponse> _responseCache = {};

  bool get isInitialized => _isInitialized;
  bool get isProcessing => _isProcessing;

  /// Initialize the service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      _apiKey = prefs.getString('ai_api_key');
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing AI service: $e');
      _isInitialized = true;
    }
  }

  /// Set API key for AI service
  Future<void> setApiKey(String apiKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ai_api_key', apiKey);
      _apiKey = apiKey;
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving API key: $e');
    }
  }

  /// Generate AI response using knowledge base + web search
  Future<AIResponse> generateResponse(String query,
      {String languageCode = 'en'}) async {
    _isProcessing = true;
    notifyListeners();

    try {
      // Check cache first
      final cacheKey = '${query.toLowerCase().trim()}_$languageCode';
      if (_responseCache.containsKey(cacheKey)) {
        _isProcessing = false;
        notifyListeners();
        return _responseCache[cacheKey]!;
      }

      // Try to get response from knowledge base first
      final knowledgeResponse =
          await _getKnowledgeBaseResponse(query, languageCode);
      if (knowledgeResponse != null) {
        _responseCache[cacheKey] = knowledgeResponse;
        _isProcessing = false;
        notifyListeners();
        return knowledgeResponse;
      }

      // Try external API if available
      if (_apiKey != null && _apiKey!.isNotEmpty) {
        final apiResponse = await _getExternalAIResponse(query, languageCode);
        if (apiResponse != null) {
          _responseCache[cacheKey] = apiResponse;
          _isProcessing = false;
          notifyListeners();
          return apiResponse;
        }
      }

      // Fallback to rule-based response
      final fallbackResponse = _getFallbackResponse(query, languageCode);
      _isProcessing = false;
      notifyListeners();
      return fallbackResponse;
    } catch (e) {
      debugPrint('Error generating AI response: $e');
      _isProcessing = false;
      notifyListeners();
      return _getErrorResponse(languageCode);
    }
  }

  /// Get response from local knowledge base
  Future<AIResponse?> _getKnowledgeBaseResponse(
      String query, String languageCode) async {
    final lowerQuery = query.toLowerCase();

    // Portal-specific knowledge base
    final knowledgeBase = _getKnowledgeBase();

    for (final entry in knowledgeBase.entries) {
      for (final keyword in entry.value['keywords'] as List<String>) {
        if (lowerQuery.contains(keyword.toLowerCase())) {
          return AIResponse(
            text: entry.value['responseEn'] as String,
            textTelugu: entry.value['responseTe'] as String,
            suggestedActions: List<String>.from(entry.value['actions'] ?? []),
            metadata: {'source': 'knowledge_base', 'topic': entry.key},
          );
        }
      }
    }

    return null;
  }

  /// Get response from external AI API
  Future<AIResponse?> _getExternalAIResponse(
      String query, String languageCode) async {
    try {
      // Using a free AI API endpoint (can be replaced with OpenAI, Google AI, etc.)
      final response = await http
          .post(
            Uri.parse('https://api.cohere.ai/v1/generate'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: jsonEncode({
              'model': 'command',
              'prompt': _buildPrompt(query, languageCode),
              'max_tokens': 500,
              'temperature': 0.7,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['generations']?[0]?['text'] ?? '';
        if (text.isNotEmpty) {
          return AIResponse(
            text: text.trim(),
            textTelugu: '', // Would need translation API
            metadata: {'source': 'ai_api'},
          );
        }
      }
    } catch (e) {
      debugPrint('External AI API error: $e');
    }
    return null;
  }

  /// Build prompt for AI
  String _buildPrompt(String query, String languageCode) {
    return '''You are an expert assistant for Indian government portals and agricultural schemes.
    
Context: This is a mobile app helping rural farmers in India (especially Andhra Pradesh) understand and use government portals like:
- Meebhoomi (Land Records)
- PM Kisan (Farmer Income Support)
- PMFBY (Crop Insurance)
- Dharani (Land Registration)

User Query: $query

Provide a helpful, accurate, and concise response. If the query is about a specific procedure, provide step-by-step instructions.
If you're unsure, recommend contacting the relevant helpline or visiting the official portal.

Response (in ${languageCode == 'te' ? 'Telugu' : 'English'}):''';
  }

  /// Fallback rule-based response
  AIResponse _getFallbackResponse(String query, String languageCode) {
    final lowerQuery = query.toLowerCase();

    // Greetings
    if (_containsAny(lowerQuery,
        ['hello', 'hi', 'hey', 'namaste', 'good morning', 'good evening'])) {
      return AIResponse(
        text:
            'Hello! I\'m here to help you with government portal services. How can I assist you today?',
        textTelugu:
            'నమస్కారం! ప్రభుత్వ పోర్టల్ సేవలలో మీకు సహాయం చేయడానికి నేను ఇక్కడ ఉన్నాను. నేను మీకు ఈ రోజు ఎలా సహాయం చేయగలను?',
        suggestedActions: [
          'Check Land Records',
          'PM Kisan Status',
          'Crop Insurance',
          'FAQs'
        ],
      );
    }

    // Thank you
    if (_containsAny(lowerQuery, ['thank', 'thanks', 'dhanyavaad'])) {
      return AIResponse(
        text:
            'You\'re welcome! Feel free to ask if you need any more help with government services.',
        textTelugu:
            'మీకు స్వాగతం! ప్రభుత్వ సేవలకు సంబంధించి మరింత సహాయం కావాలంటే అడగండి.',
      );
    }

    // Default response
    return AIResponse(
      text:
          'I understand you need help with "$query". For detailed assistance, please try:\n\n'
          '• Check our FAQs section\n'
          '• Use specific portal names like "Meebhoomi" or "PM Kisan"\n'
          '• Contact helpline: 1800-180-1551\n\n'
          'What specific service would you like help with?',
      textTelugu:
          '"$query" గురించి మీకు సహాయం కావాలని నేను అర్థం చేసుకున్నాను. వివరమైన సహాయం కోసం దయచేసి ప్రయత్నించండి:\n\n'
          '• మా FAQs విభాగాన్ని తనిఖీ చేయండి\n'
          '• "మీభూమి" లేదా "PM కిసాన్" వంటి నిర్దిష్ట పోర్టల్ పేర్లను ఉపయోగించండి\n'
          '• హెల్ప్‌లైన్‌కు కాల్ చేయండి: 1800-180-1551\n\n'
          'మీకు ఏ నిర్దిష్ట సేవలో సహాయం కావాలి?',
      suggestedActions: ['Meebhoomi', 'PM Kisan', 'PMFBY', 'FAQs', 'Helplines'],
    );
  }

  /// Error response
  AIResponse _getErrorResponse(String languageCode) {
    return AIResponse(
      text:
          'I apologize, but I\'m having trouble processing your request right now. '
          'Please try again or contact our helpline at 1800-180-1551 for immediate assistance.',
      textTelugu:
          'క్షమించండి, మీ అభ్యర్థనను ప్రాసెస్ చేయడంలో నాకు ఇప్పుడు సమస్య ఉంది. '
          'దయచేసి మళ్ళీ ప్రయత్నించండి లేదా తక్షణ సహాయం కోసం 1800-180-1551 హెల్ప్‌లైన్‌ను సంప్రదించండి.',
      isSuccess: false,
      errorMessage: 'Service temporarily unavailable',
    );
  }

  /// Check if query contains any of the keywords
  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Comprehensive knowledge base
  Map<String, Map<String, dynamic>> _getKnowledgeBase() {
    return {
      'meebhoomi_overview': {
        'keywords': [
          'meebhoomi',
          'mee bhoomi',
          'land record',
          'bhumi',
          'adangal',
          'pahani'
        ],
        'responseEn':
            '''**Meebhoomi** is the official land records portal of Andhra Pradesh.

**What you can do:**
• Check land records (Adangal/1B)
• View Pattadar Passbook details
• Download ROR certificates
• Check Village Map
• Verify land ownership

**How to access:**
1. Visit meebhoomi.ap.gov.in
2. Select District → Mandal → Village
3. Enter Survey Number or Pattadar Name
4. View and download your records

**Helpline:** 1800-425-4440 (Toll-free)''',
        'responseTe':
            '''**మీభూమి** ఆంధ్రప్రదేశ్ అధికారిక భూమి రికార్డుల పోర్టల్.

**మీరు ఏమి చేయవచ్చు:**
• భూమి రికార్డులు తనిఖీ చేయండి (అడంగల్/1B)
• పట్టాదార్ పాస్‌బుక్ వివరాలు చూడండి
• ROR సర్టిఫికెట్లు డౌన్‌లోడ్ చేయండి
• గ్రామ మ్యాప్ చూడండి
• భూమి యాజమాన్యం ధృవీకరించండి

**యాక్సెస్ ఎలా:**
1. meebhoomi.ap.gov.in సందర్శించండి
2. జిల్లా → మండలం → గ్రామం ఎంచుకోండి
3. సర్వే నంబర్ లేదా పట్టాదార్ పేరు నమోదు చేయండి
4. మీ రికార్డులను చూడండి మరియు డౌన్‌లోడ్ చేయండి

**హెల్ప్‌లైన్:** 1800-425-4440 (టోల్-ఫ్రీ)''',
        'actions': [
          'Open Meebhoomi Portal',
          'Check Land Records',
          'Download Adangal'
        ],
      },
      'pm_kisan_overview': {
        'keywords': [
          'pm kisan',
          'kisan samman',
          'farmer support',
          '6000',
          'installment',
          'beneficiary'
        ],
        'responseEn':
            '''**PM Kisan Samman Nidhi Yojana** provides ₹6,000/year to farmers.

**Benefits:**
• ₹6,000 per year (₹2,000 × 3 installments)
• Direct bank transfer
• No middlemen involved

**Eligibility:**
• Landholding farmer families
• Not government employees
• Not income tax payers

**How to register:**
1. Visit pmkisan.gov.in
2. Click "New Farmer Registration"
3. Enter Aadhaar & land details
4. Submit & track application

**Check Status:**
• Visit pmkisan.gov.in/BeneficiaryStatus
• Enter Aadhaar/Mobile/Account number

**Helpline:** 155261 / 1800-180-1551''',
        'responseTe':
            '''**PM కిసాన్ సమ్మాన్ నిధి యోజన** రైతులకు సంవత్సరానికి ₹6,000 అందిస్తుంది.

**ప్రయోజనాలు:**
• సంవత్సరానికి ₹6,000 (₹2,000 × 3 వాయిదాలు)
• నేరుగా బ్యాంక్ బదిలీ
• మధ్యవర్తులు లేరు

**అర్హత:**
• భూమి కలిగిన రైతు కుటుంబాలు
• ప్రభుత్వ ఉద్యోగులు కాదు
• ఆదాయపు పన్ను చెల్లింపుదారులు కాదు

**నమోదు ఎలా:**
1. pmkisan.gov.in సందర్శించండి
2. "New Farmer Registration" క్లిక్ చేయండి
3. ఆధార్ & భూమి వివరాలు నమోదు చేయండి
4. సబ్మిట్ చేసి దరఖాస్తును ట్రాక్ చేయండి

**స్థితి తనిఖీ:**
• pmkisan.gov.in/BeneficiaryStatus సందర్శించండి
• ఆధార్/మొబైల్/ఖాతా నంబర్ నమోదు చేయండి

**హెల్ప్‌లైన్:** 155261 / 1800-180-1551''',
        'actions': [
          'Open PM Kisan Portal',
          'Check Beneficiary Status',
          'New Registration'
        ],
      },
      'pmfby_overview': {
        'keywords': [
          'pmfby',
          'fasal bima',
          'crop insurance',
          'insurance',
          'claim',
          'premium'
        ],
        'responseEn':
            '''**Pradhan Mantri Fasal Bima Yojana (PMFBY)** - Crop Insurance Scheme

**Premium Rates:**
• Kharif crops: 2% of sum insured
• Rabi crops: 1.5% of sum insured
• Horticulture: 5% of sum insured

**Coverage:**
• Natural calamities
• Pests & diseases
• Prevented sowing
• Post-harvest losses

**How to Enroll:**
1. Visit pmfby.gov.in or nearest bank/CSC
2. Provide land & crop details
3. Pay premium amount
4. Get policy number

**Report Crop Loss:**
• Within 72 hours of damage
• Call 1800-180-1551
• Use Crop Insurance App

**Important:** Enroll before sowing deadline!''',
        'responseTe':
            '''**ప్రధాన్ మంత్రి ఫసల్ బీమా యోజన (PMFBY)** - పంట బీమా పథకం

**ప్రీమియం రేట్లు:**
• ఖరీఫ్ పంటలు: బీమా మొత్తంలో 2%
• రబీ పంటలు: బీమా మొత్తంలో 1.5%
• ఉద్యానవన: బీమా మొత్తంలో 5%

**కవరేజ్:**
• ప్రకృతి విపత్తులు
• తెగుళ్ళు & వ్యాధులు
• విత్తనం నిరోధించబడింది
• పంట తర్వాత నష్టాలు

**నమోదు ఎలా:**
1. pmfby.gov.in లేదా సమీపంలోని బ్యాంక్/CSC సందర్శించండి
2. భూమి & పంట వివరాలు అందించండి
3. ప్రీమియం మొత్తం చెల్లించండి
4. పాలసీ నంబర్ పొందండి

**పంట నష్టం నివేదించండి:**
• నష్టం జరిగిన 72 గంటల్లోపు
• 1800-180-1551 కు కాల్ చేయండి
• క్రాప్ ఇన్సూరెన్స్ యాప్ ఉపయోగించండి

**ముఖ్యం:** విత్తనం గడువులోపు నమోదు చేసుకోండి!''',
        'actions': [
          'Open PMFBY Portal',
          'Calculate Premium',
          'Report Crop Loss'
        ],
      },
      'survey_number': {
        'keywords': [
          'survey number',
          'survey no',
          'land number',
          'ssn',
          'sub division'
        ],
        'responseEn':
            '''**Survey Number** is the unique land identification number.

**How to find your Survey Number:**
1. Check your Pattadar Passbook
2. Look at sale/purchase deed
3. Ask at MRO/Tehsildar office
4. Search on Meebhoomi portal

**Using Survey Number on Meebhoomi:**
1. Go to meebhoomi.ap.gov.in
2. Click "Land Details" or "Adangal"
3. Select District, Mandal, Village
4. Enter Survey Number
5. View complete land details

**What you'll see:**
• Extent of land
• Owner name
• Land classification
• Encumbrances if any''',
        'responseTe': '''**సర్వే నంబర్** ప్రత్యేక భూమి గుర్తింపు సంఖ్య.

**మీ సర్వే నంబర్ ఎలా కనుగొనాలి:**
1. మీ పట్టాదార్ పాస్‌బుక్ తనిఖీ చేయండి
2. అమ్మకం/కొనుగోలు డీడ్ చూడండి
3. MRO/తహసీల్దార్ కార్యాలయంలో అడగండి
4. మీభూమి పోర్టల్‌లో శోధించండి

**మీభూమిలో సర్వే నంబర్ ఉపయోగించడం:**
1. meebhoomi.ap.gov.in కు వెళ్ళండి
2. "Land Details" లేదా "Adangal" క్లిక్ చేయండి
3. జిల్లా, మండలం, గ్రామం ఎంచుకోండి
4. సర్వే నంబర్ నమోదు చేయండి
5. పూర్తి భూమి వివరాలు చూడండి

**మీరు చూస్తారు:**
• భూమి విస్తీర్ణం
• యజమాని పేరు
• భూమి వర్గీకరణ
• ఏవైనా ఆంక్షలు ఉంటే''',
        'actions': [
          'Open Meebhoomi',
          'Search by Survey Number',
          'Download Records'
        ],
      },
      'documents': {
        'keywords': [
          'document',
          'documents required',
          'what documents',
          'papers needed',
          'aadhaar'
        ],
        'responseEn': '''**Common Documents Required for Government Services:**

**For PM Kisan:**
• Aadhaar Card (mandatory)
• Land Records (Pahani/Adangal)
• Bank Passbook (Aadhaar linked)
• Mobile Number

**For Land Records:**
• Aadhaar Card
• Sale Deed/Inheritance deed
• Pattadar Passbook
• Survey Number

**For Crop Insurance (PMFBY):**
• Aadhaar Card
• Land Records
• Bank Account details
• Crop sowing certificate
• Previous season records

**Important Tips:**
• Keep digital copies on phone
• Aadhaar must be linked to bank
• Update documents regularly''',
        'responseTe': '''**ప్రభుత్వ సేవలకు అవసరమైన సాధారణ పత్రాలు:**

**PM కిసాన్ కోసం:**
• ఆధార్ కార్డు (తప్పనిసరి)
• భూమి రికార్డులు (పహణి/అడంగల్)
• బ్యాంక్ పాస్‌బుక్ (ఆధార్ లింక్)
• మొబైల్ నంబర్

**భూమి రికార్డుల కోసం:**
• ఆధార్ కార్డు
• అమ్మకం డీడ్/వారసత్వ డీడ్
• పట్టాదార్ పాస్‌బుక్
• సర్వే నంబర్

**పంట బీమా (PMFBY) కోసం:**
• ఆధార్ కార్డు
• భూమి రికార్డులు
• బ్యాంక్ ఖాతా వివరాలు
• పంట విత్తనం ధృవీకరణ పత్రం
• మునుపటి సీజన్ రికార్డులు

**ముఖ్యమైన చిట్కాలు:**
• ఫోన్‌లో డిజిటల్ కాపీలు ఉంచండి
• ఆధార్ బ్యాంకుకు లింక్ అయి ఉండాలి
• పత్రాలను క్రమం తప్పకుండా అప్‌డేట్ చేయండి''',
        'actions': [
          'Check Document List',
          'Download Checklist',
          'Verify Documents'
        ],
      },
      'helplines': {
        'keywords': [
          'helpline',
          'phone number',
          'call',
          'contact',
          'complaint',
          'toll free'
        ],
        'responseEn': '''**Important Helpline Numbers:**

**Agricultural Services:**
• Kisan Call Center: 1800-180-1551 (Toll-free, 24x7)
• PM Kisan: 155261
• PMFBY: 1800-180-1551

**Land Records:**
• Meebhoomi: 1800-425-4440
• Dharani: 1800-599-0033

**General:**
• Grama Sachivalayam: 1902
• AP AIMS: 0863-2340-999

**Emergency:**
• Police: 100
• Ambulance: 108
• Women Helpline: 181

**Online Complaint:**
• spandana.ap.gov.in
• pgportal.gov.in''',
        'responseTe': '''**ముఖ్యమైన హెల్ప్‌లైన్ నంబర్లు:**

**వ్యవసాయ సేవలు:**
• కిసాన్ కాల్ సెంటర్: 1800-180-1551 (టోల్-ఫ్రీ, 24x7)
• PM కిసాన్: 155261
• PMFBY: 1800-180-1551

**భూమి రికార్డులు:**
• మీభూమి: 1800-425-4440
• ధరణి: 1800-599-0033

**సాధారణ:**
• గ్రామ సచివాలయం: 1902
• AP AIMS: 0863-2340-999

**అత్యవసర:**
• పోలీసులు: 100
• అంబులెన్స్: 108
• మహిళా హెల్ప్‌లైన్: 181

**ఆన్‌లైన్ ఫిర్యాదు:**
• spandana.ap.gov.in
• pgportal.gov.in''',
        'actions': [
          'Call Kisan Helpline',
          'File Complaint',
          'Find Nearest Office'
        ],
      },
      'crop_advisory': {
        'keywords': [
          'crop',
          'advisory',
          'farming',
          'agriculture',
          'seed',
          'fertilizer',
          'pesticide',
          'irrigation',
          'harvest'
        ],
        'responseEn': '''**Crop Advisory & Farming Guidance:**

**Kharif Season (June-October):**
• Rice, Cotton, Maize, Groundnut, Turmeric
• Sowing: June-July
• Harvesting: October-November

**Rabi Season (November-March):**
• Wheat, Bengal Gram, Mustard, Sunflower
• Sowing: November-December
• Harvesting: March-April

**Key Recommendations:**
• Use certified seeds from government outlets
• Soil testing before every season
• Follow recommended fertilizer dosage
• Practice Integrated Pest Management (IPM)
• Maintain proper irrigation schedule

**Government Support:**
• Kisan Call Center: 1800-180-1551 (24x7)
• Subsidized seeds from AP Seeds
• Free soil testing at district labs
• Agricultural extension officers at Grama Sachivalayam

**Important Apps:**
• Kisan Suvidha
• Crop Insurance (PMFBY)
• mKisan (SMS advisory in your language)''',
        'responseTe': '''**పంట సలహా & వ్యవసాయ మార్గదర్శకత్వం:**

**ఖరీఫ్ సీజన్ (జూన్-అక్టోబర్):**
• వరి, పత్తి, మొక్కజొన్న, వేరుశెనగ, పసుపు
• విత్తనం: జూన్-జులై
• పంట కోత: అక్టోబర్-నవంబర్

**రబీ సీజన్ (నవంబర్-మార్చి):**
• గోధుమ, శెనగ, ఆవాలు, పొద్దుతిరుగుడు
• విత్తనం: నవంబర్-డిసెంబర్
• పంట కోత: మార్చి-ఏప్రిల్

**ముఖ్య సిఫార్సులు:**
• ప్రభుత్వ దుకాణాల నుండి ధృవీకరించిన విత్తనాలు ఉపయోగించండి
• ప్రతి సీజన్ ముందు మట్టి పరీక్ష చేయించుకోండి
• సిఫార్సు చేసిన ఎరువుల మోతాదు అనుసరించండి
• సమగ్ర తెగుల నిర్వహణ (IPM) అనుసరించండి
• సరైన నీటిపారుదల షెడ్యూల్ నిర్వహించండి

**ప్రభుత్వ మద్దతు:**
• కిసాన్ కాల్ సెంటర్: 1800-180-1551 (24x7)
• AP Seeds నుండి సబ్సిడీ విత్తనాలు
• జిల్లా ల్యాబ్‌లలో ఉచిత మట్టి పరీక్ష
• గ్రామ సచివాలయంలో వ్యవసాయ విస్తరణ అధికారులు''',
        'actions': ['Seasonal Advisory', 'Soil Testing', 'Call Kisan Helpline'],
      },
      'eligibility': {
        'keywords': [
          'eligible',
          'eligibility',
          'qualify',
          'who can apply',
          'am i eligible',
          'requirements',
          'criteria'
        ],
        'responseEn': '''**Scheme Eligibility Guide:**

**PM Kisan (₹6,000/year):**
✅ Landholding farmer families
✅ All land sizes eligible
❌ Government employees excluded
❌ Income tax payers excluded
❌ Institutional land holders excluded

**PMFBY (Crop Insurance):**
✅ All farmers (loanee & non-loanee)
✅ Share croppers & tenant farmers
✅ Must enroll before sowing deadline
📋 Land documents + Aadhaar required

**Meebhoomi Services:**
✅ Any citizen can check land records
✅ Pattadar can download passbook
✅ Free to access online
📋 Survey number needed for lookup

**Rythu Bharosa (AP):**
✅ APLandholding farmers in AP
✅ Additional ₹13,500/year (AP state scheme)
❌ Government employees excluded

**How to check eligibility:**
Use our Eligibility Checker tool in the app!''',
        'responseTe': '''**పథకం అర్హత మార్గదర్శకం:**

**PM కిసాన్ (₹6,000/సంవత్సరం):**
✅ భూమి కలిగిన రైతు కుటుంబాలు
✅ అన్ని భూమి పరిమాణాలు అర్హత
❌ ప్రభుత్వ ఉద్యోగులు మినహాయించబడ్డారు
❌ ఆదాయపు పన్ను చెల్లింపుదారులు మినహాయించబడ్డారు
❌ సంస్థాగత భూ యజమానులు మినహాయించబడ్డారు

**PMFBY (పంట బీమా):**
✅ అన్ని రైతులు (రుణం తీసుకున్న & తీసుకోని)
✅ కౌలు రైతులు & భాగస్వామ్య రైతులు
✅ విత్తనం గడువులోపు నమోదు చేసుకోవాలి
📋 భూమి పత్రాలు + ఆధార్ అవసరం

**మీభూమి సేవలు:**
✅ ఏ పౌరుడైనా భూమి రికార్డులు తనిఖీ చేయవచ్చు
✅ పట్టాదార్ పాస్‌బుక్ డౌన్‌లోడ్ చేయవచ్చు
✅ ఆన్‌లైన్ యాక్సెస్ ఉచితం
📋 లుకప్ కోసం సర్వే నంబర్ అవసరం

**రైతు భరోసా (AP):**
✅ AP లోని భూమి కలిగిన రైతులు
✅ అదనంగా ₹13,500/సంవత్సరం (AP రాష్ట్ర పథకం)
❌ ప్రభుత్వ ఉద్యోగులు మినహాయించబడ్డారు

**అర్హత ఎలా తనిఖీ చేయాలి:**
యాప్‌లో మా అర్హత పరిశీలకుడు ఉపయోగించండి!''',
        'actions': [
          'Check Eligibility',
          'PM Kisan Registration',
          'PMFBY Enrollment'
        ],
      },
      'dharani': {
        'keywords': [
          'dharani',
          'telangana',
          'ts land',
          'registration telangana',
          'slot booking'
        ],
        'responseEn':
            '''**Dharani Portal - Telangana Land Records & Registration**

**What is Dharani?**
Integrated Land & Registration portal of Telangana state.

**Services Available:**
• Land Records (Pahani, 1B)
• Property Registration
• Slot Booking for Registration
• Encumbrance Certificate
• Mutation/Transfer

**How to Use:**
1. Visit dharani.telangana.gov.in
2. Select service type
3. Enter district, mandal, village details
4. For registration: Book a slot online
5. Visit MRO office on scheduled date

**Important Numbers:**
• Dharani Helpline: 1800-599-0033
• Revenue Helpline: 1800-425-0082

**Documents Needed:**
• Aadhaar Card
• Previous land documents
• Sale agreement/Gift deed
• Encumbrance certificate
• Photographs of buyer & seller''',
        'responseTe':
            '''**ధరణి పోర్టల్ - తెలంగాణ భూమి రికార్డులు & రిజిస్ట్రేషన్**

**ధరణి అంటే ఏమిటి?**
తెలంగాణ రాష్ట్ర సమగ్ర భూమి & రిజిస్ట్రేషన్ పోర్టల్.

**అందుబాటులో ఉన్న సేవలు:**
• భూమి రికార్డులు (పహణీ, 1B)
• ఆస్తి రిజిస్ట్రేషన్
• రిజిస్ట్రేషన్ కోసం స్లాట్ బుకింగ్
• ఎన్‌కంబ్రెన్స్ సర్టిఫికెట్
• మ్యుటేషన్/బదిలీ

**ఎలా ఉపయోగించాలి:**
1. dharani.telangana.gov.in సందర్శించండి
2. సేవ రకం ఎంచుకోండి
3. జిల్లా, మండలం, గ్రామం వివరాలు నమోదు చేయండి
4. రిజిస్ట్రేషన్ కోసం: ఆన్‌లైన్ స్లాట్ బుక్ చేయండి
5. నిర్ణయించిన తేదీన MRO కార్యాలయాన్ని సందర్శించండి

**ముఖ్యమైన నంబర్లు:**
• ధరణి హెల్ప్‌లైన్: 1800-599-0033
• రెవెన్యూ హెల్ప్‌లైన్: 1800-425-0082''',
        'actions': [
          'Open Dharani Portal',
          'Book Registration Slot',
          'Check Land Records'
        ],
      },

      // Land Types Knowledge Base
      'land_types': {
        'keywords': [
          'land type',
          'land types',
          'enam',
          'freehold',
          'patta',
          'ryotwari',
          'zamindari',
          'inam',
          'dkt',
          'poramboke',
          'assigned land',
          'government land',
          'bhoodan',
          'ceiling land',
          'endowment',
          'temple land',
          'wakf',
          'forest land',
          'wetland',
          'dry land',
          'jareebu',
          'banjar',
          'agriculture land',
          'land classification',
          'type of land',
          'what type of land',
          'land category',
          'land use',
        ],
        'response': {
          'en': '''**Land Types in India - Complete Guide** 🌾

**1. Freehold Land (స్వతంత్ర భూమి)**
• **What it is:** Land with absolute ownership rights. The owner has complete control.
• **Why named:** "Free" from government restrictions on transfer.
• **Agriculture use:** Can grow any crop, build farm structures, sell or lease freely.
• **Key fact:** Most preferred for farming and investment.

**2. Patta Land (పట్టా భూమి)**
• **What it is:** Government-granted land title to individuals, usually for agricultural use.
• **Why named:** "Patta" means a document/deed of title issued by revenue authorities.
• **Agriculture use:** Primarily for farming - rice, sugarcane, pulses, vegetables.
• **Key fact:** Patta holders pay land revenue to the government. Can be inherited.

**3. Enam / Inam Land (ఇనాం భూమి)**
• **What it is:** Land granted free of revenue by rulers/government for service or religious purposes.
• **Why named:** "Inam" means "gift" in Urdu/Arabic - gifted for meritorious service.
• **Types:** Personal Inam (individual), Service Inam (government servants), Devasthan Inam (temples).
• **Agriculture use:** Depends on conditions of grant. Some have restrictions on sale.
• **Key fact:** Many Inam lands were abolished/converted to Ryotwari after independence.

**4. Ryotwari Land (రైతువారీ భూమి)**
• **What it is:** Land where individual farmers (ryots) directly hold rights from the government.
• **Why named:** "Ryot" means farmer - direct settlement between farmer and state.
• **Agriculture use:** Full agricultural rights. Dominant system in AP, Telangana, Tamil Nadu, Maharashtra.
• **Key fact:** Farmer pays revenue directly to government. Most common in South India.

**5. DKT Land (D-Khareedari Tenant)**
• **What it is:** Land purchased by tenants from landlords during tenancy reforms.
• **Why named:** "D-Khareedari" means purchased - tenant bought the land they were tilling.
• **Agriculture use:** Full farming rights after purchase. Common in UP, Bihar.

**6. Poramboke Land (పొరంబోక్ భూమి)**
• **What it is:** Government/community land not suitable for cultivation (lakes, rivers, roads).
• **Why named:** Tamil word meaning "beyond the account" - not in revenue records for cultivation.
• **Agriculture use:** Generally cannot be used for private agriculture. Community use only.
• **Key fact:** Illegal encroachment on Poramboke is punishable.

**7. Assigned Land (అసైన్డ్ భూమి)**
• **What it is:** Government land assigned to landless poor, SC/ST communities for livelihood.
• **Why named:** "Assigned" by government order under land ceiling laws.
• **Agriculture use:** Must be used for agriculture. Cannot be sold or transferred for a period.
• **Key fact:** Has restrictions - typically non-transferable for 10-15 years.

**8. Government / Sarkari Land**
• **What it is:** Land owned by central/state government.
• **Agriculture use:** Cannot be used for private cultivation without permission.

**9. Endowment / Temple Land (దేవాదాయ భూమి)**
• **What it is:** Land belonging to temples/religious institutions, managed by Endowments Dept.
• **Agriculture use:** Leased to tenants for farming. Revenue goes to temple maintenance.

**10. Ceiling Surplus Land**
• **What it is:** Land acquired from large landowners exceeding ceiling limits.
• **Agriculture use:** Redistributed to landless farmers for cultivation.

**11. Bhoodan Land (భూదాన్ భూమి)**
• **What it is:** Land donated voluntarily under Bhoodan movement by Vinoba Bhave.
• **Agriculture use:** Given to landless for farming. Restrictions on sale.

**12. Wetland vs Dry Land (తరి vs మెట్ట)**
• **Wetland (Tari/Jareebu):** Irrigated land, suitable for paddy, sugarcane.
• **Dry Land (Metta/Banjar):** Rain-fed, suitable for millets, groundnut, pulses.

📞 **For land records verification:** Contact your local MRO/Tahsildar office or use Meebhoomi/Dharani portals.''',
          'te': '''**భారతదేశంలో భూమి రకాలు - పూర్తి గైడ్** 🌾

**1. ఫ్రీహోల్డ్ భూమి (Freehold)**
• **ఏమిటి:** పూర్తి యాజమాన్య హక్కులతో భూమి. అమ్మకానికి, బదిలీకి స్వేచ్ఛ.
• **వ్యవసాయ ఉపయోగం:** ఏ పంట అయినా వేయవచ్చు, నిర్మాణాలు చేయవచ్చు.

**2. పట్టా భూమి (Patta)**
• **ఏమిటి:** ప్రభుత్వం ద్వారా వ్యక్తులకు మంజూరు చేసిన భూమి.
• **పేరు ఎందుకు:** "పట్టా" అంటే రెవెన్యూ అధికారులు జారీ చేసిన హక్కు పత్రం.
• **వ్యవసాయం:** వరి, చెరకు, పప్పుధాన్యాలు, కూరగాయలు.

**3. ఇనాం భూమి (Enam/Inam)**
• **ఏమిటి:** రాజులు/ప్రభుత్వం సేవ లేదా మతపరమైన ఉద్దేశ్యాల కోసం ఉచితంగా ఇచ్చిన భూమి.
• **పేరు ఎందుకు:** "ఇనాం" అంటే "బహుమతి" - సేవకు ప్రతిఫలం.
• **రకాలు:** వ్యక్తిగత ఇనాం, సేవా ఇనాం, దేవస్థానం ఇనాం.

**4. రైతువారీ భూమి (Ryotwari)**
• **ఏమిటి:** రైతులు నేరుగా ప్రభుత్వం నుండి హక్కులు కలిగి ఉన్న భూమి.
• **వ్యవసాయం:** పూర్తి వ్యవసాయ హక్కులు. AP, తెలంగాణలో ప్రధాన వ్యవస్థ.

**5. పొరంబోక్ భూమి (Poramboke)**
• **ఏమిటి:** సాగుకు అనుకూలం కాని ప్రభుత్వ/సమాజ భూమి.
• **ముఖ్య విషయం:** అక్రమ ఆక్రమణ శిక్షార్హం.

**6. అసైన్డ్ భూమి (Assigned)**
• **ఏమిటి:** భూమిలేని పేదలకు ప్రభుత్వం కేటాయించిన భూమి.
• **వ్యవసాయం:** తప్పనిసరిగా వ్యవసాయానికి ఉపయోగించాలి.

**7. భూదాన్ భూమి (Bhoodan)**
• **ఏమిటి:** వినోబా భావే భూదాన్ ఉద్యమంలో స్వచ్ఛందంగా దానం చేసిన భూమి.

**8. తరి vs మెట్ట భూమి**
• **తరి (Wetland):** నీటిపారుదల భూమి - వరి, చెరకు.
• **మెట్ట (Dry):** వర్షాధార భూమి - జొన్నలు, వేరుశనగ.

📞 **భూమి రికార్డుల సమాచారం:** మీ స్థానిక MRO/తహసీల్దార్ కార్యాలయం లేదా మీభూమి/ధరణి పోర్టల్ ఉపయోగించండి.''',
        },
        'actions': [
          'Check Land Records',
          'Open Meebhoomi Portal',
          'Contact MRO Office'
        ],
      },
    };
  }

  /// Clear response cache
  void clearCache() {
    _responseCache.clear();
    notifyListeners();
  }
}
