/// Government Awareness Chatbot Service
/// AI + Rule-based hybrid chatbot for portal guidance
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chatbot_models.dart';
import '../models/portal_model.dart';
import 'database_service.dart';
import 'ai_chat_service.dart';
import 'activity_tracker_service.dart';

class ChatbotService extends ChangeNotifier {
  static final ChatbotService instance = ChatbotService._internal();
  factory ChatbotService() => instance;
  ChatbotService._internal();

  ChatSession? _currentSession;
  List<FAQItem> _faqItems = [];
  List<GovernmentScheme> _schemes = [];
  List<SeasonalAlert> _alerts = [];
  List<CropAdvisory> _cropAdvisories = [];
  bool _isInitialized = false;

  ChatSession? get currentSession => _currentSession;
  List<FAQItem> get faqItems => _faqItems;
  List<GovernmentScheme> get schemes => _schemes;
  List<SeasonalAlert> get activeAlerts =>
      _alerts.where((a) => a.isCurrentlyActive).toList();
  List<CropAdvisory> get cropAdvisories => _cropAdvisories;
  bool get isInitialized => _isInitialized;

  /// Initialize chatbot service
  Future<void> initialize() async {
    if (_isInitialized) return;

    await _loadFAQs();
    await _loadSchemes();
    await _loadAlerts();
    await _loadCropAdvisories();
    await _loadOrCreateSession();

    // Initialize AI service for dynamic responses
    await AIChatService.instance.initialize();

    _isInitialized = true;
    notifyListeners();
  }

  /// Load FAQs from local data
  Future<void> _loadFAQs() async {
    _faqItems = _getDefaultFAQs();
  }

  /// Load government schemes
  Future<void> _loadSchemes() async {
    _schemes = _getDefaultSchemes();
  }

  /// Load seasonal alerts
  Future<void> _loadAlerts() async {
    _alerts = _getDefaultAlerts();
  }

  /// Load crop advisories
  Future<void> _loadCropAdvisories() async {
    _cropAdvisories = _getDefaultCropAdvisories();
  }

  /// Load or create chat session
  Future<void> _loadOrCreateSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionJson = prefs.getString('chat_session');

      if (sessionJson != null) {
        _currentSession = ChatSession.fromJson(jsonDecode(sessionJson));
      } else {
        _startNewSession();
      }
    } catch (e) {
      _startNewSession();
    }
  }

  /// Start a new chat session
  void _startNewSession() {
    final welcomeMessage = _createWelcomeMessage();

    _currentSession = ChatSession(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      messages: [welcomeMessage],
      startedAt: DateTime.now(),
      lastActivityAt: DateTime.now(),
    );
    _saveSession();
    notifyListeners();
  }

  /// Create welcome message with suggestions
  ChatMessage _createWelcomeMessage() {
    return ChatMessage(
      id: 'msg_welcome',
      content:
          'Namaste! 🙏 Welcome to the Government Portal Awareness Assistant. '
          'I can help you understand various government portals and schemes for farmers and land owners in Andhra Pradesh.\n\n'
          'How can I assist you today?',
      contentTelugu: 'నమస్తే! 🙏 ప్రభుత్వ పోర్టల్ అవగాహన సహాయకుడికి స్వాగతం. '
          'ఆంధ్రప్రదేశ్‌లో రైతులు మరియు భూ యజమానులకు వివిధ ప్రభుత్వ పోర్టల్‌లు మరియు పథకాల గురించి అర్థం చేసుకోవడంలో నేను మీకు సహాయం చేయగలను.\n\n'
          'నేడు నేను మీకు ఎలా సహాయం చేయగలను?',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_1',
          text: 'Tell me about Meebhoomi',
          textTelugu: 'మీభూమి గురించి చెప్పండి',
          targetIntent: ChatIntent.portalInfo,
        ),
        ChatSuggestion(
          id: 'sug_2',
          text: 'PM Kisan eligibility',
          textTelugu: 'పిఎం కిసాన్ అర్హత',
          targetIntent: ChatIntent.schemeEligibility,
        ),
        ChatSuggestion(
          id: 'sug_3',
          text: 'Check land records',
          textTelugu: 'భూమి రికార్డులు తనిఖీ చేయండి',
          targetIntent: ChatIntent.landRecords,
        ),
        ChatSuggestion(
          id: 'sug_4',
          text: 'Crop advisory',
          textTelugu: 'పంట సలహా',
          targetIntent: ChatIntent.cropAdvisory,
        ),
        ChatSuggestion(
          id: 'sug_5',
          text: 'Types of land',
          textTelugu: 'భూమి రకాలు',
          targetIntent: ChatIntent.landTypes,
        ),
      ],
    );
  }

  /// Process user message and generate response
  Future<ChatMessage> processMessage(String userMessage) async {
    // Add user message to session
    final userMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: userMessage,
      isBot: false,
      timestamp: DateTime.now(),
    );

    _addMessage(userMsg);

    // Track chatbot activity
    ActivityTrackerService.instance.logChatbotQuery(userMessage);

    // Detect intent
    final intent = _detectIntent(userMessage);

    // Generate response based on intent
    final response = await _generateResponse(userMessage, intent);

    _addMessage(response);
    _saveSession();

    return response;
  }

  /// Add message to current session
  void _addMessage(ChatMessage message) {
    if (_currentSession != null) {
      final updatedMessages = [..._currentSession!.messages, message];
      _currentSession = _currentSession!.copyWith(
        messages: updatedMessages,
        lastActivityAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  /// Save session to local storage
  Future<void> _saveSession() async {
    if (_currentSession != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'chat_session', jsonEncode(_currentSession!.toJson()));
    }
  }

  /// Detect user intent from message
  ChatIntent _detectIntent(String message) {
    final lowerMessage = message.toLowerCase();

    // Greeting patterns
    if (_matchesPatterns(lowerMessage, [
      'hello',
      'hi',
      'namaste',
      'hey',
      'good morning',
      'good afternoon',
      'good evening',
      'నమస్తే',
      'హలో',
    ])) {
      return ChatIntent.greeting;
    }

    // Portal info patterns
    if (_matchesPatterns(lowerMessage, [
      'meebhoomi',
      'dharani',
      'pmkisan',
      'pm kisan',
      'pm-kisan',
      'pmfby',
      'agristack',
      'bhubharathi',
      'webland',
      'portal',
      'website',
      'మీభూమి',
      'ధరణి',
      'పిఎం కిసాన్',
    ])) {
      return ChatIntent.portalInfo;
    }

    // Scheme eligibility patterns
    if (_matchesPatterns(lowerMessage, [
      'eligible',
      'eligibility',
      'qualify',
      'can i apply',
      'am i eligible',
      'who can apply',
      'అర్హత',
      'దరఖాస్తు చేయవచ్చా',
    ])) {
      return ChatIntent.schemeEligibility;
    }

    // Document requirements patterns
    if (_matchesPatterns(lowerMessage, [
      'document',
      'documents',
      'required',
      'papers',
      'what do i need',
      'పత్రాలు',
      'అవసరమైన',
    ])) {
      return ChatIntent.documentRequirements;
    }

    // Process steps patterns
    if (_matchesPatterns(lowerMessage, [
      'how to',
      'steps',
      'process',
      'procedure',
      'apply',
      'register',
      'ఎలా',
      'దశలు',
      'ప్రక్రియ',
    ])) {
      return ChatIntent.processSteps;
    }

    // Land types patterns (must be before landRecords to catch specific queries)
    if (_matchesPatterns(lowerMessage, [
      'land type',
      'land types',
      'type of land',
      'enam',
      'inam',
      'freehold',
      'patta land',
      'ryotwari',
      'zamindari',
      'poramboke',
      'assigned land',
      'bhoodan',
      'ceiling land',
      'endowment land',
      'temple land',
      'wakf land',
      'wetland',
      'dry land',
      'jareebu',
      'banjar',
      'dkt',
      'land classification',
      'land category',
      'భూమి రకాలు',
      'భూమి రకం',
      'ఇనాం',
      'పట్టా భూమి',
      'రైతువారీ',
      'పొరంబోక్',
      'అసైన్డ్',
      'భూదాన్',
      'తరి భూమి',
      'మెట్ట భూమి',
    ])) {
      return ChatIntent.landTypes;
    }

    // Land records patterns
    if (_matchesPatterns(lowerMessage, [
      'land',
      'record',
      'ror',
      'adangal',
      '1b',
      'pattadar',
      'passbook',
      'ownership',
      'భూమి',
      'రికార్డు',
      'అదంగాల్',
      'పట్టాదార్',
    ])) {
      return ChatIntent.landRecords;
    }

    // Survey number patterns
    if (_matchesPatterns(lowerMessage, [
      'survey',
      'number',
      'village',
      'mandal',
      'district',
      'location',
      'సర్వే',
      'నంబర్',
      'గ్రామం',
      'మండలం',
    ])) {
      return ChatIntent.surveyNumber;
    }

    // Crop advisory patterns
    if (_matchesPatterns(lowerMessage, [
      'crop',
      'crops',
      'sowing',
      'harvest',
      'season',
      'kharif',
      'rabi',
      'farming',
      'cultivation',
      'పంట',
      'విత్తడం',
      'కోత',
      'సీజన్',
      'ఖరీఫ్',
      'రబీ',
    ])) {
      return ChatIntent.cropAdvisory;
    }

    // Seasonal info patterns
    if (_matchesPatterns(lowerMessage, [
      'deadline',
      'last date',
      'when',
      'insurance deadline',
      'pmfby deadline',
      'తుది తేదీ',
      'గడువు',
    ])) {
      return ChatIntent.seasonalInfo;
    }

    // Helpline patterns
    if (_matchesPatterns(lowerMessage, [
      'helpline',
      'contact',
      'phone',
      'call',
      'support',
      'help number',
      'సహాయ',
      'ఫోన్',
      'సంప్రదించు',
    ])) {
      return ChatIntent.helpline;
    }

    // Complaint patterns
    if (_matchesPatterns(lowerMessage, [
      'complaint',
      'problem',
      'issue',
      'not working',
      'error',
      'grievance',
      'ఫిర్యాదు',
      'సమస్య',
    ])) {
      return ChatIntent.complaint;
    }

    // House tax patterns
    if (_matchesPatterns(lowerMessage, [
      'house tax',
      'property tax',
      'inti pannu',
      'ఇంటి పన్ను',
      'ఆస్తి పన్ను',
      'municipal tax',
      'building tax',
      'assessment',
    ])) {
      return ChatIntent.houseTax;
    }

    // Water tax patterns
    if (_matchesPatterns(lowerMessage, [
      'water tax',
      'water bill',
      'water charge',
      'water connection',
      'నీటి పన్ను',
      'నీటి బిల్',
      'నీటి కనెక్షన్',
      'pipe water',
    ])) {
      return ChatIntent.waterTax;
    }

    // Property registration patterns
    if (_matchesPatterns(lowerMessage, [
      'registration',
      'stamp duty',
      'sale deed',
      'gift deed',
      'encumbrance',
      'sub registrar',
      'sro',
      'రిజిస్ట్రేషన్',
      'స్టాంప్ డ్యూటీ',
      'అమ్మకం డీడ్',
      'ఎంకంబరెన్స్',
    ])) {
      return ChatIntent.propertyRegistration;
    }

    // CDMA / Urban services patterns
    if (_matchesPatterns(lowerMessage, [
      'cdma',
      'building permission',
      'construction permit',
      'layout approval',
      'occupancy certificate',
      'land use conversion',
      'భవన అనుమతి',
      'నిర్మాణ అనుమతి',
      'భూమి మార్పిడి',
    ])) {
      return ChatIntent.cdmaServices;
    }

    // Certificate patterns
    if (_matchesPatterns(lowerMessage, [
      'income certificate',
      'caste certificate',
      'residence certificate',
      'birth certificate',
      'death certificate',
      'aadhaar',
      'ration card',
      'ఆదాయ సర్టిఫికేట్',
      'కుల సర్టిఫికేట్',
      'నివాస సర్టిఫికేట్',
      'సర్టిఫికేట్',
    ])) {
      return ChatIntent.certificates;
    }

    // Electricity bill patterns
    if (_matchesPatterns(lowerMessage, [
      'electricity',
      'electric bill',
      'power bill',
      'apspdcl',
      'apepdcl',
      'current bill',
      'విద్యుత్',
      'కరెంట్ బిల్',
    ])) {
      return ChatIntent.electricityBill;
    }

    // MeeSeva patterns
    if (_matchesPatterns(lowerMessage, [
      'meeseva',
      'mee seva',
      'e seva',
      'e-seva',
      'government service',
      'మీసేవా',
    ])) {
      return ChatIntent.meeSeva;
    }

    // APAIMS patterns
    if (_matchesPatterns(lowerMessage, [
      'apaims',
      'ap aims',
      'agriculture information',
      'agriculture management',
      'market price',
      'mandi price',
      'rythu bazaar',
      'soil health',
      'pest management',
      'weather forecast',
      'weather info',
      'వాతావరణం',
      'మార్కెట్ ధర',
      'రైతు బజార్',
      'మట్టి ఆరోగ్యం',
      'చీడపీడ',
    ])) {
      return ChatIntent.apaims;
    }

    return ChatIntent.unknown;
  }

  /// Check if message matches any patterns
  bool _matchesPatterns(String message, List<String> patterns) {
    for (final pattern in patterns) {
      if (message.contains(pattern)) {
        return true;
      }
    }
    return false;
  }

  /// Generate response based on intent - AI-first approach
  /// Tries AI-powered response for all intents, falls back to rule-based
  Future<ChatMessage> _generateResponse(
      String userMessage, ChatIntent intent) async {
    // For greetings, use the static handler (predictable & fast)
    if (intent == ChatIntent.greeting) {
      return _handleGreeting();
    }

    // Try AI-powered response first for all other intents
    try {
      final aiResponse =
          await AIChatService.instance.generateResponse(userMessage);
      if (aiResponse.text.isNotEmpty &&
          !aiResponse.text.contains('I understand you') &&
          aiResponse.text.length > 20) {
        return ChatMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          content: aiResponse.text,
          contentTelugu: aiResponse.textTelugu.isNotEmpty
              ? aiResponse.textTelugu
              : aiResponse.text,
          isBot: true,
          timestamp: DateTime.now(),
          suggestions: aiResponse.suggestedActions.isNotEmpty
              ? aiResponse.suggestedActions
                  .map((action) => ChatSuggestion(
                        id: 'sug_ai_${DateTime.now().millisecondsSinceEpoch}_${action.hashCode}',
                        text: action,
                        textTelugu: action,
                      ))
                  .toList()
              : _getDefaultSuggestions(),
        );
      }
    } catch (e) {
      debugPrint('AI response error for intent $intent: $e');
    }

    // Fallback to rule-based handlers if AI doesn't provide a good response
    switch (intent) {
      case ChatIntent.greeting:
        return _handleGreeting();
      case ChatIntent.portalInfo:
        return _handlePortalInfo(userMessage);
      case ChatIntent.schemeEligibility:
        return _handleSchemeEligibility(userMessage);
      case ChatIntent.documentRequirements:
        return _handleDocumentRequirements(userMessage);
      case ChatIntent.processSteps:
        return _handleProcessSteps(userMessage);
      case ChatIntent.landRecords:
        return _handleLandRecords(userMessage);
      case ChatIntent.landTypes:
        return _handleLandTypes(userMessage);
      case ChatIntent.surveyNumber:
        return _handleSurveyNumber(userMessage);
      case ChatIntent.cropAdvisory:
        return _handleCropAdvisory(userMessage);
      case ChatIntent.seasonalInfo:
        return _handleSeasonalInfo(userMessage);
      case ChatIntent.helpline:
        return _handleHelpline(userMessage);
      case ChatIntent.complaint:
        return _handleComplaint(userMessage);
      case ChatIntent.houseTax:
        return _handleHouseTax(userMessage);
      case ChatIntent.waterTax:
        return _handleWaterTax(userMessage);
      case ChatIntent.propertyRegistration:
        return _handlePropertyRegistration(userMessage);
      case ChatIntent.cdmaServices:
        return _handleCDMAServices(userMessage);
      case ChatIntent.certificates:
        return _handleCertificates(userMessage);
      case ChatIntent.electricityBill:
        return _handleElectricityBill(userMessage);
      case ChatIntent.meeSeva:
        return _handleMeeSeva(userMessage);
      case ChatIntent.apaims:
        return _handleAPAIMS(userMessage);
      case ChatIntent.unknown:
        return await _handleUnknown(userMessage);
    }
  }

  /// Handle greeting
  ChatMessage _handleGreeting() {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: 'Hello! How can I help you today? You can ask me about:\n\n'
          '**Agriculture Services:**\n'
          '• Land records (Adangal, ROR-1B, Pattadar Passbook)\n'
          '• Government schemes (PM Kisan, PMFBY)\n'
          '• Crop advisory and seasonal information\n\n'
          '**Non-Agriculture Services:**\n'
          '• House tax & Water tax payment\n'
          '• Property registration & CDMA services\n'
          '• Certificates (Income, Caste) via MeeSeva\n'
          '• Electricity bill payment\n\n'
          'Just type your question or tap a suggestion below!',
      contentTelugu:
          'హలో! నేడు నేను మీకు ఎలా సహాయం చేయగలను? మీరు నన్ను అడగవచ్చు:\n\n'
          '**వ్యవసాయ సేవలు:**\n'
          '• భూమి రికార్డులు (అదంగాల్, ఆర్‌ఓఆర్-1బి, పట్టాదార్ పాస్‌బుక్)\n'
          '• ప్రభుత్వ పథకాలు (పిఎం కిసాన్, PMFBY)\n'
          '• పంట సలహా మరియు సీజన్ సమాచారం\n\n'
          '**వ్యవసాయేతర సేవలు:**\n'
          '• ఇంటి పన్ను & నీటి పన్ను చెల్లింపు\n'
          '• ఆస్తి రిజిస్ట్రేషన్ & CDMA సేవలు\n'
          '• సర్టిఫికేట్లు (ఆదాయ, కుల) మీసేవా ద్వారా\n'
          '• విద్యుత్ బిల్ చెల్లింపు\n\n'
          'మీ ప్రశ్న టైప్ చేయండి లేదా సూచన నొక్కండి!',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: _getDefaultSuggestions(),
    );
  }

  /// Handle portal information queries
  ChatMessage _handlePortalInfo(String message) {
    final lowerMessage = message.toLowerCase();

    // Meebhoomi
    if (lowerMessage.contains('meebhoomi') || lowerMessage.contains('మీభూమి')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Meebhoomi Portal** 🏛️

Meebhoomi is the official land records portal of Andhra Pradesh Government.

**Services Available:**
• Li Adangal - Village-wise land records
• ROR-1B - Record of Rights (ownership proof)
• Aadhaar Seeding Status - Link Aadhaar with land records
• Pattadar Passbook - Digital ownership document
• Village Map - Survey boundaries

**Website:** webland.ap.gov.in

**How to Use:**
1. Visit the portal
2. Select your District > Mandal > Village
3. Enter Survey Number
4. View/Download your land records

**Helpline:** 1800-599-0987 (Toll-free)

Would you like to know about specific services or documents required?''',
        contentTelugu: '''**మీభూమి పోర్టల్** 🏛️

మీభూమి ఆంధ్రప్రదేశ్ ప్రభుత్వ అధికారిక భూమి రికార్డుల పోర్టల్.

**అందుబాటులో ఉన్న సేవలు:**
• లీ అదంగాల్ - గ్రామవారీ భూమి రికార్డులు
• ఆర్‌ఓఆర్-1బి - హక్కుల రికార్డు (యాజమాన్య రుజువు)
• ఆధార్ సీడింగ్ స్థితి - భూమి రికార్డులతో ఆధార్ లింక్
• పట్టాదార్ పాస్‌బుక్ - డిజిటల్ యాజమాన్య పత్రం
• గ్రామ మ్యాప్ - సర్వే సరిహద్దులు

**వెబ్‌సైట్:** webland.ap.gov.in

**ఎలా ఉపయోగించాలి:**
1. పోర్టల్‌ను సందర్శించండి
2. మీ జిల్లా > మండలం > గ్రామం ఎంచుకోండి
3. సర్వే నంబర్ నమోదు చేయండి
4. మీ భూమి రికార్డులను చూడండి/డౌన్‌లోడ్ చేయండి

**హెల్ప్‌లైన్:** 1800-599-0987 (టోల్-ఫ్రీ)

నిర్దిష్ట సేవలు లేదా అవసరమైన పత్రాల గురించి తెలుసుకోవాలనుకుంటున్నారా?''',
        isBot: true,
        timestamp: DateTime.now(),
        hasDisclaimer: true,
        disclaimerText:
            'Note: This is awareness information only. For official transactions, please visit the official portal.',
        actions: [
          ChatAction(
            id: 'action_meebhoomi',
            label: 'View Meebhoomi Guide',
            labelTelugu: 'మీభూమి గైడ్ చూడండి',
            actionType: 'navigate',
            actionValue: 'portal_meebhoomi',
            icon: 'book',
          ),
        ],
        suggestions: [
          ChatSuggestion(
            id: 'sug_meebhoomi_1',
            text: 'How to check Li Adangal?',
            textTelugu: 'లీ అదంగాల్ ఎలా చెక్ చేయాలి?',
          ),
          ChatSuggestion(
            id: 'sug_meebhoomi_2',
            text: 'What is ROR-1B?',
            textTelugu: 'ఆర్‌ఓఆర్-1బి అంటే ఏమిటి?',
          ),
        ],
      );
    }

    // PM Kisan
    if (lowerMessage.contains('pm kisan') ||
        lowerMessage.contains('pmkisan') ||
        lowerMessage.contains('pm-kisan') ||
        lowerMessage.contains('పిఎం కిసాన్')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**PM Kisan Samman Nidhi** 🌾

PM Kisan is a Central Government scheme providing financial assistance to farmers.

**Benefits:**
• ₹6,000 per year (in 3 installments of ₹2,000)
• Direct transfer to bank account
• No middlemen involved

**Eligibility:**
• All landholding farmer families
• Should not be in exclusion criteria (govt. employees, income tax payers, etc.)

**Website:** pmkisan.gov.in

**Registration Process:**
1. Visit pmkisan.gov.in
2. Click on "New Farmer Registration"
3. Enter Aadhaar number
4. Fill in land and bank details
5. Submit for verification

**Helpline:** 155261 or 011-24300606

**Check Your Status:**
You can check beneficiary status, payment status, and Aadhaar status on the portal.''',
        contentTelugu: '''**పిఎం కిసాన్ సమ్మాన్ నిధి** 🌾

పిఎం కిసాన్ రైతులకు ఆర్థిక సహాయం అందించే కేంద్ర ప్రభుత్వ పథకం.

**ప్రయోజనాలు:**
• సంవత్సరానికి ₹6,000 (₹2,000 చొప్పున 3 వాయిదాలలో)
• బ్యాంక్ ఖాతాకు నేరుగా బదిలీ
• మధ్యవర్తులు లేరు

**అర్హత:**
• అన్ని భూమి యజమాన రైతు కుటుంబాలు
• మినహాయింపు ప్రమాణాలలో ఉండకూడదు (ప్రభుత్వ ఉద్యోగులు, ఆదాయపు పన్ను చెల్లింపుదారులు మొదలైనవి)

**వెబ్‌సైట్:** pmkisan.gov.in

**రిజిస్ట్రేషన్ ప్రక్రియ:**
1. pmkisan.gov.in సందర్శించండి
2. "New Farmer Registration" పై క్లిక్ చేయండి
3. ఆధార్ నంబర్ నమోదు చేయండి
4. భూమి మరియు బ్యాంక్ వివరాలు నింపండి
5. ధృవీకరణ కోసం సమర్పించండి

**హెల్ప్‌లైన్:** 155261 లేదా 011-24300606

**మీ స్థితి తనిఖీ చేయండి:**
మీరు పోర్టల్‌లో లబ్ధిదారు స్థితి, చెల్లింపు స్థితి మరియు ఆధార్ స్థితిని తనిఖీ చేయవచ్చు.''',
        isBot: true,
        timestamp: DateTime.now(),
        hasDisclaimer: true,
        disclaimerText:
            'Note: This is awareness information only. For official registration, please visit pmkisan.gov.in',
        actions: [
          ChatAction(
            id: 'action_pmkisan',
            label: 'View PM Kisan Guide',
            labelTelugu: 'పిఎం కిసాన్ గైడ్ చూడండి',
            actionType: 'navigate',
            actionValue: 'portal_pmkisan',
            icon: 'book',
          ),
          ChatAction(
            id: 'action_eligibility',
            label: 'Check Eligibility',
            labelTelugu: 'అర్హత తనిఖీ చేయండి',
            actionType: 'navigate',
            actionValue: 'eligibility_pmkisan',
            icon: 'check',
          ),
        ],
      );
    }

    // PMFBY
    if (lowerMessage.contains('pmfby') ||
        lowerMessage.contains('insurance') ||
        lowerMessage.contains('crop insurance') ||
        lowerMessage.contains('బీమా')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**PMFBY - Crop Insurance Scheme** 🌱

Pradhan Mantri Fasal Bima Yojana provides crop insurance to farmers.

**Benefits:**
• Protection against crop loss due to natural calamities
• Low premium rates (Kharif: 2%, Rabi: 1.5%, Commercial: 5%)
• Quick claim settlement

**Coverage:**
• Natural calamities (drought, flood, cyclone, etc.)
• Pest and disease attacks
• Prevented sowing due to adverse weather

**How to Apply:**
• Through Bank (for loanee farmers - automatic)
• Through CSC centers
• Online at pmfby.gov.in

**Important Deadlines:**
• Kharif: Usually July 31
• Rabi: Usually December 31

**Helpline:** 1800-180-1111 (Toll-free)''',
        contentTelugu: '''**PMFBY - పంట బీమా పథకం** 🌱

ప్రధానమంత్రి ఫసల్ బీమా యోజన రైతులకు పంట బీమా అందిస్తుంది.

**ప్రయోజనాలు:**
• ప్రకృతి విపత్తుల వల్ల పంట నష్టానికి రక్షణ
• తక్కువ ప్రీమియం రేట్లు (ఖరీఫ్: 2%, రబీ: 1.5%, వాణిజ్య: 5%)
• త్వరిత క్లెయిమ్ సెటిల్‌మెంట్

**కవరేజ్:**
• ప్రకృతి విపత్తులు (కరువు, వరదలు, తుఫాను మొదలైనవి)
• చీడపీడల మరియు వ్యాధుల దాడులు
• ప్రతికూల వాతావరణం వల్ల విత్తడం నిరోధించడం

**దరఖాస్తు ఎలా చేయాలి:**
• బ్యాంక్ ద్వారా (రుణ రైతులకు - ఆటోమేటిక్)
• CSC కేంద్రాల ద్వారా
• pmfby.gov.in లో ఆన్‌లైన్

**ముఖ్యమైన గడువులు:**
• ఖరీఫ్: సాధారణంగా జూలై 31
• రబీ: సాధారణంగా డిసెంబర్ 31

**హెల్ప్‌లైన్:** 1800-180-1111 (టోల్-ఫ్రీ)''',
        isBot: true,
        timestamp: DateTime.now(),
        hasDisclaimer: true,
        disclaimerText:
            'Note: Deadlines may vary. Please confirm from official sources.',
      );
    }

    // Dharani
    if (lowerMessage.contains('dharani') || lowerMessage.contains('ధరణి')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Dharani Portal** (Telangana) 🏛️

Dharani is Telangana's integrated land records management system.

**Note:** For Andhra Pradesh, please use **Meebhoomi** portal.

**Dharani Services (Telangana):**
• Land Registration
• Property Transfer
• Land Records Search
• Slot Booking for Registration

**AP Alternative - Meebhoomi:**
For Andhra Pradesh land records, use:
• Meebhoomi: webland.ap.gov.in
• For Registrations: registration.ap.gov.in

Would you like information about Meebhoomi or AP registration services instead?''',
        contentTelugu: '''**ధరణి పోర్టల్** (తెలంగాణ) 🏛️

ధరణి తెలంగాణ సమగ్ర భూమి రికార్డుల నిర్వహణ వ్యవస్థ.

**గమనిక:** ఆంధ్రప్రదేశ్ కోసం, దయచేసి **మీభూమి** పోర్టల్ ఉపయోగించండి.

**ధరణి సేవలు (తెలంగాణ):**
• భూమి రిజిస్ట్రేషన్
• ఆస్తి బదిలీ
• భూమి రికార్డుల శోధన
• నమోదు కోసం స్లాట్ బుకింగ్

**AP ప్రత్యామ్నాయం - మీభూమి:**
ఆంధ్రప్రదేశ్ భూమి రికార్డుల కోసం, ఉపయోగించండి:
• మీభూమి: webland.ap.gov.in
• రిజిస్ట్రేషన్ల కోసం: registration.ap.gov.in

మీభూమి లేదా AP రిజిస్ట్రేషన్ సేవల గురించి సమాచారం కావాలా?''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    // Generic portal info
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Government Portals Available** 🏛️

I can provide information about these portals:

**Land Records:**
• **Meebhoomi** - AP Land Records (webland.ap.gov.in)
• **Dharani** - Telangana Land Records

**Agriculture Schemes:**
• **PM Kisan** - Financial assistance for farmers
• **PMFBY** - Crop Insurance Scheme
• **AgriStack** - Farmer database

**Other Services:**
• **AP AIMS** - Agriculture Information Management
• **BhuBharathi** - Survey & Boundaries
• **CCLA** - Chief Commissioner of Land Administration

Which portal would you like to know more about?''',
      contentTelugu: '''**అందుబాటులో ఉన్న ప్రభుత్వ పోర్టల్స్** 🏛️

ఈ పోర్టల్స్ గురించి నేను సమాచారం అందించగలను:

**భూమి రికార్డులు:**
• **మీభూమి** - AP భూమి రికార్డులు (webland.ap.gov.in)
• **ధరణి** - తెలంగాణ భూమి రికార్డులు

**వ్యవసాయ పథకాలు:**
• **పిఎం కిసాన్** - రైతులకు ఆర్థిక సహాయం
• **PMFBY** - పంట బీమా పథకం
• **AgriStack** - రైతు డేటాబేస్

**ఇతర సేవలు:**
• **AP AIMS** - వ్యవసాయ సమాచార నిర్వహణ
• **BhuBharathi** - సర్వే & సరిహద్దులు
• **CCLA** - చీఫ్ కమిషనర్ ఆఫ్ ల్యాండ్ అడ్మినిస్ట్రేషన్

ఏ పోర్టల్ గురించి మరింత తెలుసుకోవాలనుకుంటున్నారు?''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_portal_1',
          text: 'Meebhoomi',
          textTelugu: 'మీభూమి',
        ),
        ChatSuggestion(
          id: 'sug_portal_2',
          text: 'PM Kisan',
          textTelugu: 'పిఎం కిసాన్',
        ),
        ChatSuggestion(
          id: 'sug_portal_3',
          text: 'PMFBY Insurance',
          textTelugu: 'PMFBY బీమా',
        ),
      ],
    );
  }

  /// Handle scheme eligibility queries
  ChatMessage _handleSchemeEligibility(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Scheme Eligibility Checker** ✅

I can help you check eligibility for various schemes:

**PM Kisan Eligibility:**
✓ All landholding farmer families
✗ Institutional landholders
✗ Government employees
✗ Income tax payers
✗ Professionals (doctors, lawyers, etc.)
✗ Monthly pension ≥ ₹10,000

**PMFBY Eligibility:**
✓ All farmers (loanee and non-loanee)
✓ Sharecroppers and tenant farmers
✓ Must have insurable interest in the crop

**Want to check your eligibility?**
Use our Eligibility Checker tool for personalized assessment.''',
      contentTelugu: '''**పథకం అర్హత పరిశీలకుడు** ✅

వివిధ పథకాలకు అర్హత తనిఖీ చేయడంలో నేను మీకు సహాయం చేయగలను:

**పిఎం కిసాన్ అర్హత:**
✓ అన్ని భూమి యజమాన రైతు కుటుంబాలు
✗ సంస్థాగత భూ యజమానులు
✗ ప్రభుత్వ ఉద్యోగులు
✗ ఆదాయపు పన్ను చెల్లింపుదారులు
✗ వృత్తి నిపుణులు (డాక్టర్లు, లాయర్లు మొదలైనవి)
✗ నెలవారీ పెన్షన్ ≥ ₹10,000

**PMFBY అర్హత:**
✓ అన్ని రైతులు (రుణ మరియు రుణేతర)
✓ కౌలుదారులు మరియు అద్దె రైతులు
✓ పంటలో బీమా యోగ్యమైన ఆసక్తి ఉండాలి

**మీ అర్హత తనిఖీ చేయాలనుకుంటున్నారా?**
వ్యక్తిగత అంచనా కోసం మా అర్హత పరిశీలకుడు సాధనాన్ని ఉపయోగించండి.''',
      isBot: true,
      timestamp: DateTime.now(),
      hasDisclaimer: true,
      disclaimerText:
          'Disclaimer: This is for awareness only. Final eligibility is determined by official authorities.',
      actions: [
        ChatAction(
          id: 'action_check_eligibility',
          label: 'Check My Eligibility',
          labelTelugu: 'నా అర్హత తనిఖీ చేయండి',
          actionType: 'navigate',
          actionValue: 'eligibility_checker',
          icon: 'check_circle',
        ),
      ],
    );
  }

  /// Handle document requirements queries
  ChatMessage _handleDocumentRequirements(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('pm kisan') ||
        lowerMessage.contains('pmkisan') ||
        lowerMessage.contains('పిఎం కిసాన్')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**PM Kisan - Required Documents** 📄

**For New Registration:**
1. **Aadhaar Card** - Mandatory
2. **Bank Account Details:**
   - Account Number
   - IFSC Code
   - Bank Name & Branch
3. **Land Documents:**
   - Pattadar Passbook / RTC
   - Land ownership proof
4. **Mobile Number** - For OTP verification
5. **Passport Size Photo**

**Pro Tips:**
• Ensure Aadhaar is linked with mobile number
• Bank account should be in the farmer's name
• Land records should be updated''',
        contentTelugu: '''**పిఎం కిసాన్ - అవసరమైన పత్రాలు** 📄

**కొత్త రిజిస్ట్రేషన్ కోసం:**
1. **ఆధార్ కార్డు** - తప్పనిసరి
2. **బ్యాంక్ ఖాతా వివరాలు:**
   - ఖాతా నంబర్
   - IFSC కోడ్
   - బ్యాంక్ పేరు & బ్రాంచ్
3. **భూమి పత్రాలు:**
   - పట్టాదార్ పాస్‌బుక్ / RTC
   - భూమి యాజమాన్య రుజువు
4. **మొబైల్ నంబర్** - OTP ధృవీకరణ కోసం
5. **పాస్‌పోర్ట్ సైజ్ ఫోటో**

**ప్రో టిప్స్:**
• ఆధార్ మొబైల్ నంబర్‌తో లింక్ అయిందని నిర్ధారించుకోండి
• బ్యాంక్ ఖాతా రైతు పేరులో ఉండాలి
• భూమి రికార్డులు అప్‌డేట్ అయి ఉండాలి''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    // Generic document info
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Common Documents Required** 📄

**For most government Portal/scheme:**

**Identity Proof:**
• Aadhaar Card
• Voter ID
• Ration Card

**Address Proof:**
• Aadhaar Card
• Electricity Bill
• Gas Connection Proof

**Land Documents:**
• Pattadar Passbook
• Li Adangal
• ROR-1B
• Survey Number details

**Bank Documents:**
• Passbook Copy
• Cancelled Cheque
• Bank Statement

Which scheme's documents would you like to know about specifically?''',
      contentTelugu: '''**సాధారణ అవసరమైన పత్రాలు** 📄

**చాలా ప్రభుత్వ పోర్టల్/పథకానికి:**

**గుర్తింపు రుజువు:**
• ఆధార్ కార్డు
• ఓటర్ ID
• రేషన్ కార్డు

**చిరునామా రుజువు:**
• ఆధార్ కార్డు
• విద్యుత్ బిల్లు
• గ్యాస్ కనెక్షన్ రుజువు

**భూమి పత్రాలు:**
• పట్టాదార్ పాస్‌బుక్
• లీ అదంగాల్
• ఆర్‌ఓఆర్-1బి
• సర్వే నంబర్ వివరాలు

**బ్యాంక్ పత్రాలు:**
• పాస్‌బుక్ కాపీ
• రద్దు చేసిన చెక్
• బ్యాంక్ స్టేట్‌మెంట్

ఏ పథకం పత్రాల గురించి ప్రత్యేకంగా తెలుసుకోవాలనుకుంటున్నారు?''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_doc_1',
          text: 'PM Kisan documents',
          textTelugu: 'పిఎం కిసాన్ పత్రాలు',
        ),
        ChatSuggestion(
          id: 'sug_doc_2',
          text: 'Meebhoomi documents',
          textTelugu: 'మీభూమి పత్రాలు',
        ),
        ChatSuggestion(
          id: 'sug_doc_3',
          text: 'PMFBY documents',
          textTelugu: 'PMFBY పత్రాలు',
        ),
      ],
    );
  }

  /// Handle process steps queries
  ChatMessage _handleProcessSteps(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Step-by-Step Guides Available** 📋

I can guide you through these processes:

**Land Records:**
• How to check Li Adangal on Meebhoomi
• How to download ROR-1B
• How to check Pattadar Passbook status

**Schemes:**
• How to register for PM Kisan
• How to apply for PMFBY crop insurance
• How to check beneficiary status

**Services:**
• How to apply for Aadhaar seeding
• How to update land records
• How to file a grievance

Which process would you like step-by-step guidance for?''',
      contentTelugu: '''**దశల వారీ గైడ్లు అందుబాటులో ఉన్నాయి** 📋

ఈ ప్రక్రియలలో నేను మీకు మార్గదర్శకత్వం చేయగలను:

**భూమి రికార్డులు:**
• మీభూమిలో లీ అదంగాల్ ఎలా చెక్ చేయాలి
• ఆర్‌ఓఆర్-1బి ఎలా డౌన్‌లోడ్ చేయాలి
• పట్టాదార్ పాస్‌బుక్ స్థితి ఎలా చెక్ చేయాలి

**పథకాలు:**
• పిఎం కిసాన్ కోసం ఎలా నమోదు చేసుకోవాలి
• PMFBY పంట బీమా కోసం ఎలా దరఖాస్తు చేయాలి
• లబ్ధిదారు స్థితి ఎలా చెక్ చేయాలి

**సేవలు:**
• ఆధార్ సీడింగ్ కోసం ఎలా దరఖాస్తు చేయాలి
• భూమి రికార్డులు ఎలా అప్‌డేట్ చేయాలి
• ఫిర్యాదు ఎలా ఫైల్ చేయాలి

ఏ ప్రక్రియ కోసం దశల వారీ మార్గదర్శకత్వం కోరుకుంటున్నారు?''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_process_1',
          text: 'Check Li Adangal',
          textTelugu: 'లీ అదంగాల్ చెక్ చేయండి',
        ),
        ChatSuggestion(
          id: 'sug_process_2',
          text: 'PM Kisan registration',
          textTelugu: 'పిఎం కిసాన్ రిజిస్ట్రేషన్',
        ),
        ChatSuggestion(
          id: 'sug_process_3',
          text: 'PMFBY application',
          textTelugu: 'PMFBY దరఖాస్తు',
        ),
      ],
    );
  }

  /// Handle land records queries
  ChatMessage _handleLandRecords(String message) {
    final lowerMsg = message.toLowerCase();

    // Dynamic sub-topic detection for specific land record queries
    if (lowerMsg.contains('adangal') ||
        lowerMsg.contains('అదంగాల్') ||
        lowerMsg.contains('village account')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Li Adangal (Village Account)** 📋

**What is Adangal?**
Li Adangal is a village-level land register maintained by the Village Revenue Officer (VRO). It contains complete details of every piece of land in a village.

**Information Available:**
• Survey number & sub-division
• Land extent (in acres/cents)
• Owner name & Pattadar details
• Nature of land (wet/dry/garden)
• Crops cultivated each season
• Source of irrigation
• Revenue/tax details
• Encumbrance details

**How to Check Your Adangal:**
1. Visit **webland.ap.gov.in**
2. Click on **"Li Adangal"** tab
3. Select District → Mandal → Village
4. Enter your **Survey Number**
5. Click **"View"** to see records
6. Download PDF for reference

**Use Cases:**
• Verify ownership before buying land
• Check cultivation history
• Apply for crop loans
• Required for PMFBY insurance

**Helpline:** 1800-599-0987''',
        contentTelugu: '''**లీ అదంగాల్ (విలేజ్ అకౌంట్)** 📋

**అదంగాల్ అంటే ఏమిటి?**
గ్రామ రెవెన్యూ అధికారి (VRO) నిర్వహించే గ్రామ స్థాయి భూమి రిజిస్టర్. గ్రామంలోని ప్రతి భూమి వివరాలు ఉంటాయి.

**చూడగలిగే సమాచారం:**
• సర్వే నంబర్ & ఉప విభాగం
• భూమి విస్తీర్ణం
• యజమాని పేరు & పట్టాదార్ వివరాలు
• భూమి రకం (తరి/మెట్ట/తోట)
• ప్రతి సీజన్ సాగు చేసిన పంటలు
• నీటిపారుదల మూలం

**ఎలా చెక్ చేయాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"లీ అదంగాల్"** ట్యాబ్ నొక్కండి
3. జిల్లా → మండలం → గ్రామం ఎంచుకోండి
4. **సర్వే నంబర్** నమోదు చేయండి
5. రికార్డులు చూడండి

**హెల్ప్‌లైన్:** 1800-599-0987''',
        isBot: true,
        timestamp: DateTime.now(),
        suggestions: [
          ChatSuggestion(
              id: 'sug_ror',
              text: 'What is ROR-1B?',
              textTelugu: 'ROR-1B అంటే ఏమిటి?',
              targetIntent: ChatIntent.landRecords),
          ChatSuggestion(
              id: 'sug_pattadar',
              text: 'Pattadar Passbook',
              textTelugu: 'పట్టాదార్ పాస్‌బుక్',
              targetIntent: ChatIntent.landRecords),
        ],
      );
    }

    if (lowerMsg.contains('ror') ||
        lowerMsg.contains('1b') ||
        lowerMsg.contains('record of rights') ||
        lowerMsg.contains('హక్కుల రికార్డు')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**ROR-1B (Record of Rights)** 📜

**What is ROR-1B?**
ROR-1B is the official legal ownership document issued by the Revenue Department. It is the strongest proof of land ownership in AP.

**What it Contains:**
• Legal owner name (Pattadar)
• Survey number & sub-divisions
• Land extent in acres/cents
• Nature of land (wet/dry)
• Encumbrance details (mortgages)
• Source of title (sale/inheritance)
• Previous owners (chain of title)

**How to Get ROR-1B:**
1. Visit **webland.ap.gov.in**
2. Click **"ROR-1B"** tab
3. Select District → Mandal → Village
4. Enter **Survey No.** or **Aadhaar No.**
5. View & download PDF

**Why It's Important:**
• Legal proof for bank loans
• Required for property registration
• Verification before land purchase
• Court evidence for disputes
• Essential for government schemes

**Fee:** Free to view online
**Helpline:** 1800-599-0987''',
        contentTelugu: '''**ROR-1B (హక్కుల రికార్డు)** 📜

**ROR-1B అంటే ఏమిటి?**
రెవెన్యూ శాఖ జారీ చేసే అధికారిక చట్టపరమైన యాజమాన్య పత్రం. AP లో భూమి యాజమాన్యానికి బలమైన రుజువు.

**దానిలో ఏముంటుంది:**
• చట్టబద్ధ యజమాని పేరు (పట్టాదార్)
• సర్వే నంబర్ & ఉపవిభాగాలు
• భూమి విస్తీర్ణం
• భూమి రకం (తరి/మెట్ట)
• ఎంకంబరెన్స్ వివరాలు (తనఖాలు)

**ఎలా పొందాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"ROR-1B"** ట్యాబ్ నొక్కండి
3. జిల్లా → మండలం → గ్రామం ఎంచుకోండి
4. సర్వే నంబర్ నమోదు చేయండి
5. PDF డౌన్‌లోడ్ చేయండి

**హెల్ప్‌లైన్:** 1800-599-0987''',
        isBot: true,
        timestamp: DateTime.now(),
        suggestions: [
          ChatSuggestion(
              id: 'sug_adangal',
              text: 'What is Adangal?',
              textTelugu: 'అదంగాల్ అంటే ఏమిటి?',
              targetIntent: ChatIntent.landRecords),
          ChatSuggestion(
              id: 'sug_passbook',
              text: 'Pattadar Passbook',
              textTelugu: 'పట్టాదార్ పాస్‌బుక్',
              targetIntent: ChatIntent.landRecords),
        ],
      );
    }

    if (lowerMsg.contains('pattadar') ||
        lowerMsg.contains('passbook') ||
        lowerMsg.contains('పట్టాదార్') ||
        lowerMsg.contains('పాస్‌బుక్')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Pattadar Passbook** 📕

**What is Pattadar Passbook?**
A digital/physical document issued by Revenue Department confirming land ownership. Like a bank passbook but for your land!

**What it Shows:**
• Pattadar (owner) name
• Survey details & land extent
• Transaction history (sales/gifts)
• Mutation entries
• Updated ownership records

**How to Get Digital Copy:**
1. Visit **webland.ap.gov.in**
2. Select **"Pattadar Passbook"**
3. Enter Aadhaar or Survey Number
4. View & download

**Benefits:**
• Valid ID proof for land ownership
• Required for bank agricultural loans
• Needed for PM Kisan registration
• Used in crop insurance applications

**Physical Copy:** Apply at Tahsildar office with Aadhaar & survey docs
**Helpline:** 1800-599-0987''',
        contentTelugu: '''**పట్టాదార్ పాస్‌బుక్** 📕

**పట్టాదార్ పాస్‌బుక్ అంటే ఏమిటి?**
రెవెన్యూ శాఖ జారీ చేసే భూమి యాజమాన్య ధృవీకరణ పత్రం. బ్యాంక్ పాస్‌బుక్ లాగా, భూమి కోసం!

**ఏం చూపిస్తుంది:**
• పట్టాదార్ (యజమాని) పేరు
• సర్వే వివరాలు & భూమి విస్తీర్ణం
• లావాదేవీల చరిత్ర

**డిజిటల్ కాపీ ఎలా పొందాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"పట్టాదార్ పాస్‌బుక్"** ఎంచుకోండి
3. ఆధార్ లేదా సర్వే నంబర్ నమోదు చేయండి

**హెల్ప్‌లైన్:** 1800-599-0987''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    if (lowerMsg.contains('ownership') ||
        lowerMsg.contains('owner') ||
        lowerMsg.contains('యాజమాన్యం') ||
        lowerMsg.contains('verify')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Verify Land Ownership** ✅

**How to Check Who Owns a Land:**

**Method 1: Meebhoomi Portal**
1. Visit webland.ap.gov.in
2. Click "ROR-1B" or "Li Adangal"
3. Enter Survey Number → View owner name

**Method 2: Aadhaar-based Search**
1. Visit webland.ap.gov.in
2. Click "Know Your Land"
3. Enter Aadhaar Number
4. View all lands linked to that Aadhaar

**Method 3: Encumbrance Certificate**
1. Visit registration.ap.gov.in
2. Get EC for last 15-30 years
3. Shows all transactions & current owner

**Red Flags to Watch:**
⚠️ Owner name mismatch between documents
⚠️ Court cases pending (check EC)
⚠️ Government land sold as private
⚠️ Missing mutation entries

**Always verify through:**
• ROR-1B (ownership proof)
• EC (no legal issues)
• Physical site inspection

**Helpline:** 1800-599-0987''',
        contentTelugu: '''**భూమి యాజమాన్యం ధృవీకరించండి** ✅

**భూమి ఎవరిది ఎలా చెక్ చేయాలి:**

**పద్ధతి 1: మీభూమి పోర్టల్**
1. webland.ap.gov.in సందర్శించండి
2. "ROR-1B" లేదా "లీ అదంగాల్" నొక్కండి
3. సర్వే నంబర్ నమోదు → యజమాని పేరు చూడండి

**పద్ధతి 2: ఆధార్ ఆధారిత శోధన**
1. webland.ap.gov.in సందర్శించండి
2. "Know Your Land" నొక్కండి
3. ఆధార్ నంబర్ నమోదు చేయండి

**హెల్ప్‌లైన్:** 1800-599-0987''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    // Check for "explain" or "what is" or "about" → give educational overview
    if (lowerMsg.contains('explain') ||
        lowerMsg.contains('what') ||
        lowerMsg.contains('about') ||
        lowerMsg.contains('tell me') ||
        lowerMsg.contains('know') ||
        lowerMsg.contains('meaning') ||
        lowerMsg.contains('అంటే')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Understanding Land Records in AP** 🏗️📚

Land records are official government documents that record details about land ownership, usage, and transactions. Here's what you should know:

**Key Land Records:**

📋 **Adangal (అదంగాల్)** — Village-level register
→ Shows who owns what land, crops grown, irrigation source

📜 **ROR-1B (హక్కుల రికార్డు)** — Legal ownership proof
→ Your strongest legal document for land rights

📕 **Pattadar Passbook** — Ownership passbook
→ Like a bank passbook showing land ownership history

🗺️ **Village Map / FMB** — Field Measurement Book
→ Shows boundaries, plot locations, adjoining lands

**Why Land Records Matter:**
✅ Prove ownership for bank loans
✅ Required for buying/selling land
✅ Needed for government schemes (PM Kisan, PMFBY)
✅ Resolve land disputes
✅ Check for encumbrances before purchase

**Where to Access:**
🌐 **Meebhoomi Portal:** webland.ap.gov.in
📞 **Helpline:** 1800-599-0987

Which specific record would you like to know more about?''',
        contentTelugu: '''**AP లో భూమి రికార్డులను అర్థం చేసుకోవడం** 🏗️📚

భూమి రికార్డులు యాజమాన్యం, వినియోగం మరియు లావాదేవీల వివరాలను నమోదు చేసే అధికారిక ప్రభుత్వ పత్రాలు.

**ముఖ్య భూమి రికార్డులు:**

📋 **అదంగాల్** — గ్రామ స్థాయి రిజిస్టర్
→ భూమి ఎవరిది, పంటలు, నీటిపారుదల వివరాలు

📜 **ROR-1B** — చట్టపరమైన యాజమాన్య రుజువు
→ బలమైన చట్టపరమైన పత్రం

📕 **పట్టాదార్ పాస్‌బుక్** — యాజమాన్య పాస్‌బుక్
→ భూమి యాజమాన్య చరిత్ర

🗺️ **విలేజ్ మ్యాప్ / FMB** — ఫీల్డ్ మెజర్‌మెంట్ బుక్
→ సరిహద్దులు, ప్లాట్ స్థానాలు

**భూమి రికార్డులు ఎందుకు ముఖ్యం:**
✅ బ్యాంక్ రుణాల కోసం యాజమాన్య రుజువు
✅ భూమి కొనుగోలు/అమ్మకానికి అవసరం
✅ ప్రభుత్వ పథకాలకు (PM కిసాన్, PMFBY) అవసరం

**ఎక్కడ యాక్సెస్ చేయాలి:**
🌐 **మీభూమి:** webland.ap.gov.in
📞 **హెల్ప్‌లైన్:** 1800-599-0987

ఏ రికార్డు గురించి మరింత తెలుసుకోవాలి?''',
        isBot: true,
        timestamp: DateTime.now(),
        suggestions: [
          ChatSuggestion(
              id: 'sug_adangal_exp',
              text: 'Explain Adangal',
              textTelugu: 'అదంగాల్ వివరించండి',
              targetIntent: ChatIntent.landRecords),
          ChatSuggestion(
              id: 'sug_ror_exp',
              text: 'What is ROR-1B?',
              textTelugu: 'ROR-1B అంటే ఏమిటి?',
              targetIntent: ChatIntent.landRecords),
          ChatSuggestion(
              id: 'sug_passbook_exp',
              text: 'Pattadar Passbook details',
              textTelugu: 'పట్టాదార్ పాస్‌బుక్ వివరాలు',
              targetIntent: ChatIntent.landRecords),
          ChatSuggestion(
              id: 'sug_verify_exp',
              text: 'How to verify ownership?',
              textTelugu: 'యాజమాన్యం ఎలా ధృవీకరించాలి?',
              targetIntent: ChatIntent.landRecords),
        ],
        actions: [
          ChatAction(
            id: 'action_survey_lookup',
            label: 'Land Lookup Tool',
            labelTelugu: 'భూమి శోధన సాధనం',
            actionType: 'navigate',
            actionValue: 'survey_lookup',
            icon: 'search',
          ),
        ],
      );
    }

    // Default: general overview with smart suggestions
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Land Records - Meebhoomi** 📜

You can check these land records on Meebhoomi portal:

**1. Li Adangal** (Village Account)
→ Complete land details village-wise, ownership & cultivation info

**2. ROR-1B** (Record of Rights)
→ Legal ownership document with survey boundaries

**3. Pattadar Passbook**
→ Digital ownership proof with transaction history

**4. Village Map / FMB**
→ Survey boundaries, plot locations

**To Check Records:**
1. Go to **webland.ap.gov.in**
2. Select service (Li Adangal / ROR-1B)
3. Enter District > Mandal > Village
4. Enter Survey Number
5. View and download

**Helpline:** 1800-599-0987

Tap below for specific details:''',
      contentTelugu: '''**భూమి రికార్డులు - మీభూమి** 📜

మీభూమి పోర్టల్‌లో ఈ భూమి రికార్డులను చెక్ చేయవచ్చు:

**1. లీ అదంగాల్** — గ్రామవారీ పూర్తి భూమి వివరాలు
**2. ఆర్‌ఓఆర్-1బి** — చట్టపరమైన యాజమాన్య పత్రం
**3. పట్టాదార్ పాస్‌బుక్** — డిజిటల్ యాజమాన్య రుజువు
**4. విలేజ్ మ్యాప్ / FMB** — సర్వే సరిహద్దులు

**చెక్ చేయడానికి:**
1. **webland.ap.gov.in** కు వెళ్ళండి
2. సేవ ఎంచుకోండి
3. జిల్లా > మండలం > గ్రామం నమోదు చేయండి
4. సర్వే నంబర్ నమోదు చేయండి

**హెల్ప్‌లైన్:** 1800-599-0987''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
            id: 'sug_adangal_def',
            text: 'What is Adangal?',
            textTelugu: 'అదంగాల్ అంటే ఏమిటి?',
            targetIntent: ChatIntent.landRecords),
        ChatSuggestion(
            id: 'sug_ror_def',
            text: 'Explain ROR-1B',
            textTelugu: 'ROR-1B వివరించండి',
            targetIntent: ChatIntent.landRecords),
        ChatSuggestion(
            id: 'sug_verify_def',
            text: 'Verify ownership',
            textTelugu: 'యాజమాన్యం ధృవీకరించండి',
            targetIntent: ChatIntent.landRecords),
      ],
      actions: [
        ChatAction(
          id: 'action_survey_lookup',
          label: 'Land Lookup Tool',
          labelTelugu: 'భూమి శోధన సాధనం',
          actionType: 'navigate',
          actionValue: 'survey_lookup',
          icon: 'search',
        ),
      ],
    );
  }

  /// Handle land types queries
  ChatMessage _handleLandTypes(String message) {
    final lowerMsg = message.toLowerCase();

    // Check for specific land type
    if (lowerMsg.contains('freehold')) {
      return _buildLandTypeResponse(
        'Freehold Land (స్వతంత్ర భూమి)',
        'Land with absolute ownership rights. The owner has complete control over use, transfer, and sale.',
        'ఫ్రీహోల్డ్ భూమి - పూర్తి యాజమాన్య హక్కులతో భూమి. యజమానికి ఉపయోగం, బదిలీ, అమ్మకంపై పూర్తి నియంత్రణ.',
        'Free from government restrictions on transfer.',
        'Can grow any crop, build farm structures, sell/lease freely. Most preferred for farming & investment.',
      );
    }
    if (lowerMsg.contains('patta')) {
      return _buildLandTypeResponse(
        'Patta Land (పట్టా భూమి)',
        'Government-granted land title to individuals, usually for agricultural use. Patta holders pay land revenue.',
        'పట్టా భూమి - ప్రభుత్వం ద్వారా వ్యక్తులకు మంజూరు చేసిన భూమి. వ్యవసాయ ఉపయోగం కోసం.',
        '"Patta" = document/deed of title issued by revenue authorities.',
        'Primarily for farming: rice, sugarcane, pulses, vegetables. Can be inherited. Revenue must be paid.',
      );
    }
    if (lowerMsg.contains('enam') ||
        lowerMsg.contains('inam') ||
        lowerMsg.contains('ఇనాం')) {
      return _buildLandTypeResponse(
        'Enam / Inam Land (ఇనాం భూమి)',
        'Land granted free of revenue by rulers/government for service or religious purposes.',
        'ఇనాం భూమి - పాలకులు/ప్రభుత్వం సేవ లేదా మతపరమైన ఉద్దేశ్యాల కోసం ఉచితంగా ఇచ్చిన భూమి.',
        '"Inam" means "gift" in Urdu/Arabic - gifted for meritorious service.',
        'Types: Personal Inam (individual), Service Inam (govt servants), Devasthan Inam (temples). Some have sale restrictions.',
      );
    }
    if (lowerMsg.contains('ryotwari') || lowerMsg.contains('రైతువారీ')) {
      return _buildLandTypeResponse(
        'Ryotwari Land (రైతువారీ భూమి)',
        'Land where individual farmers (ryots) directly hold rights from the government.',
        'రైతువారీ భూమి - రైతులు నేరుగా ప్రభుత్వం నుండి హక్కులు కలిగి ఉన్న భూమి.',
        '"Ryot" means farmer - direct settlement between farmer and state.',
        'Full agricultural rights. Dominant system in AP, Telangana, TN, Maharashtra. Farmer pays revenue directly.',
      );
    }
    if (lowerMsg.contains('poramboke') || lowerMsg.contains('పొరంబోక్')) {
      return _buildLandTypeResponse(
        'Poramboke Land (పొరంబోక్ భూమి)',
        'Government/community land not suitable for private cultivation (lakes, rivers, roads).',
        'పొరంబోక్ భూమి - సాగుకు అనుకూలం కాని ప్రభుత్వ/సమాజ భూమి.',
        'Tamil word meaning "beyond the account" - not in revenue records for cultivation.',
        'Cannot be used for private agriculture. Community use only. Illegal encroachment is punishable.',
      );
    }
    if (lowerMsg.contains('assigned') || lowerMsg.contains('అసైన్డ్')) {
      return _buildLandTypeResponse(
        'Assigned Land (అసైన్డ్ భూమి)',
        'Government land assigned to landless poor, SC/ST communities for livelihood.',
        'అసైన్డ్ భూమి - భూమిలేని పేదలకు ప్రభుత్వం కేటాయించిన భూమి.',
        '"Assigned" by government order under land ceiling laws.',
        'Must be used for agriculture. Cannot be sold for 10-15 years. Non-transferable initially.',
      );
    }
    if (lowerMsg.contains('bhoodan') || lowerMsg.contains('భూదాన్')) {
      return _buildLandTypeResponse(
        'Bhoodan Land (భూదాన్ భూమి)',
        'Land donated voluntarily under Bhoodan movement by Vinoba Bhave.',
        'భూదాన్ భూమి - వినోబా భావే భూదాన్ ఉద్యమంలో స్వచ్ఛందంగా దానం చేసిన భూమి.',
        'Named after "Bhoodan" (land gift) movement of 1951.',
        'Given to landless for farming. Has restrictions on sale.',
      );
    }

    // General land types overview
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Types of Land in India** 🌾

Here are the major land types and their agricultural significance:

**1. Freehold** - Absolute ownership, can grow any crop freely
**2. Patta** - Government-granted title, primarily for farming
**3. Enam/Inam** - Gifted land for service/religious purposes
**4. Ryotwari** - Direct farmer-government settlement (common in AP/TS)
**5. DKT** - Purchased by tenants from landlords
**6. Poramboke** - Government/community land, not for private farming
**7. Assigned** - Given to landless poor for agriculture
**8. Bhoodan** - Donated land for landless farmers
**9. Endowment** - Temple/religious institution land
**10. Ceiling Surplus** - Redistributed from large landowners
**11. Wetland (Tari)** - Irrigated, for paddy & sugarcane
**12. Dry Land (Metta)** - Rain-fed, for millets & pulses

Ask about any specific type for detailed information!

📞 For verification: Contact your local MRO/Tahsildar office or use Meebhoomi/Dharani portals.''',
      contentTelugu: '''**భారతదేశంలో భూమి రకాలు** 🌾

ప్రధాన భూమి రకాలు మరియు వాటి వ్యవసాయ ప్రాముఖ్యత:

**1. ఫ్రీహోల్డ్** - పూర్తి యాజమాన్యం, ఏ పంట అయినా స్వేచ్ఛగా వేయవచ్చు
**2. పట్టా** - ప్రభుత్వ మంజూరు టైటిల్, ముఖ్యంగా వ్యవసాయానికి
**3. ఇనాం** - సేవ/మతపరమైన ఉద్దేశ్యాల కోసం బహుమతిగా ఇచ్చిన భూమి
**4. రైతువారీ** - రైతు-ప్రభుత్వ ప్రత్యక్ష సంబంధం (AP/TSలో సాధారణం)
**5. DKT** - భూయజమానుల నుండి కౌలుదారులు కొనుగోలు చేసిన భూమి
**6. పొరంబోక్** - ప్రభుత్వ/సమాజ భూమి, ప్రైవేట్ వ్యవసాయానికి కాదు
**7. అసైన్డ్** - భూమిలేని పేదలకు వ్యవసాయం కోసం ఇచ్చిన భూమి
**8. భూదాన్** - భూమిలేని రైతులకు దానం చేసిన భూమి
**9. దేవాదాయ** - గుడి/మత సంస్థల భూమి
**10. సీలింగ్ మిగులు** - పెద్ద భూయజమానుల నుండి పునఃపంపిణీ
**11. తరి భూమి** - నీటిపారుదల, వరి & చెరకు కోసం
**12. మెట్ట భూమి** - వర్షాధారం, జొన్నలు & పప్పుధాన్యాల కోసం

వివరమైన సమాచారం కోసం ఏదైనా నిర్దిష్ట రకం గురించి అడగండి!

📞 ధృవీకరణ కోసం: మీ స్థానిక MRO/తహసీల్దార్ కార్యాలయం లేదా మీభూమి/ధరణి పోర్టల్ ఉపయోగించండి.''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_freehold',
          text: 'Tell me about Freehold land',
          textTelugu: 'ఫ్రీహోల్డ్ భూమి గురించి చెప్పండి',
          targetIntent: ChatIntent.landTypes,
        ),
        ChatSuggestion(
          id: 'sug_patta',
          text: 'What is Patta land?',
          textTelugu: 'పట్టా భూమి అంటే ఏమిటి?',
          targetIntent: ChatIntent.landTypes,
        ),
        ChatSuggestion(
          id: 'sug_enam',
          text: 'Explain Enam/Inam land',
          textTelugu: 'ఇనాం భూమి గురించి వివరించండి',
          targetIntent: ChatIntent.landTypes,
        ),
        ChatSuggestion(
          id: 'sug_ryotwari',
          text: 'What is Ryotwari?',
          textTelugu: 'రైతువారీ అంటే ఏమిటి?',
          targetIntent: ChatIntent.landTypes,
        ),
      ],
    );
  }

  /// Build a response for a specific land type
  ChatMessage _buildLandTypeResponse(
    String title,
    String description,
    String descriptionTelugu,
    String whyNamed,
    String agricultureUse,
  ) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**$title** 🌾

**Description:** $description

**Why named this:** $whyNamed

**Agriculture Use:** $agricultureUse

📞 For land records verification: Contact your local MRO/Tahsildar office or check Meebhoomi/Dharani portal.''',
      contentTelugu: '''**$title** 🌾

**వివరణ:** $descriptionTelugu

**పేరు ఎందుకు:** $whyNamed

**వ్యవసాయ ఉపయోగం:** $agricultureUse

📞 భూమి రికార్డుల ధృవీకరణ: మీ స్థానిక MRO/తహసీల్దార్ కార్యాలయం లేదా మీభూమి/ధరణి పోర్టల్ చూడండి.''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_all_types',
          text: 'Show all land types',
          textTelugu: 'అన్ని భూమి రకాలు చూపించు',
          targetIntent: ChatIntent.landTypes,
        ),
        ChatSuggestion(
          id: 'sug_land_records',
          text: 'Check land records',
          textTelugu: 'భూమి రికార్డులు చూడండి',
          targetIntent: ChatIntent.landRecords,
        ),
      ],
    );
  }

  /// Handle survey number queries
  ChatMessage _handleSurveyNumber(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Survey Number Based Land Info** 🗺️

With your Survey Number, you can check:

**On Meebhoomi (webland.ap.gov.in):**
• Land ownership details
• Land extent (acres/cents)
• Pattadar name
• Li Adangal & ROR-1B documents
• Aadhaar seeding status

**Required Information:**
• District
• Mandal
• Village
• Survey Number
• Sub-division (if applicable)

**What This Tool Shows:**
This app can guide you through the process and explain what each detail means. 

⚠️ **Note:** We don't have direct access to official records. This is an awareness tool to help you understand and access official portals.

Would you like to use our Survey Number Guide?''',
      contentTelugu: '''**సర్వే నంబర్ ఆధారిత భూమి సమాచారం** 🗺️

మీ సర్వే నంబర్‌తో, మీరు చెక్ చేయవచ్చు:

**మీభూమిలో (webland.ap.gov.in):**
• భూమి యాజమాన్య వివరాలు
• భూమి విస్తీర్ణం (ఎకరాలు/సెంట్లు)
• పట్టాదార్ పేరు
• లీ అదంగాల్ & ఆర్‌ఓఆర్-1బి పత్రాలు
• ఆధార్ సీడింగ్ స్థితి

**అవసరమైన సమాచారం:**
• జిల్లా
• మండలం
• గ్రామం
• సర్వే నంబర్
• ఉప-విభాగం (వర్తిస్తే)

**ఈ సాధనం చూపించేది:**
ఈ యాప్ ప్రక్రియలో మీకు మార్గదర్శకత్వం చేయగలదు మరియు ప్రతి వివరం అర్థం ఏమిటో వివరించగలదు.

⚠️ **గమనిక:** మాకు అధికారిక రికార్డులకు నేరుగా యాక్సెస్ లేదు. అధికారిక పోర్టల్‌లను అర్థం చేసుకోవడానికి మరియు యాక్సెస్ చేయడానికి మీకు సహాయపడే అవగాహన సాధనం ఇది.

మా సర్వే నంబర్ గైడ్ ఉపయోగించాలనుకుంటున్నారా?''',
      isBot: true,
      timestamp: DateTime.now(),
      hasDisclaimer: true,
      disclaimerText:
          'This is an educational tool. For official records, visit webland.ap.gov.in',
      actions: [
        ChatAction(
          id: 'action_survey_guide',
          label: 'Survey Number Guide',
          labelTelugu: 'సర్వే నంబర్ గైడ్',
          actionType: 'navigate',
          actionValue: 'survey_guide',
          icon: 'map',
        ),
      ],
    );
  }

  /// Handle crop advisory queries
  ChatMessage _handleCropAdvisory(String message) {
    final currentMonth = DateTime.now().month;
    String season = '';
    String seasonTelugu = '';

    if (currentMonth >= 6 && currentMonth <= 10) {
      season = 'Kharif';
      seasonTelugu = 'ఖరీఫ్';
    } else if (currentMonth >= 11 || currentMonth <= 3) {
      season = 'Rabi';
      seasonTelugu = 'రబీ';
    } else {
      season = 'Zaid';
      seasonTelugu = 'జైద్';
    }

    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Crop Advisory** 🌾

**Current Season:** $season (As per current month)

**Kharif Crops (June-October):**
• Rice (Paddy)
• Cotton
• Groundnut
• Maize
• Red Gram (Tur)

**Rabi Crops (November-March):**
• Wheat
• Bengal Gram (Chana)
• Sunflower
• Mustard
• Vegetables

**Crop selection depends on:**
• Season (Kharif/Rabi/Zaid)
• Water availability (Canal/Bore/Rain-fed)
• Land type (Wet/Dry/Garden)
• Soil type

**Related Schemes:**
• PMFBY - Crop Insurance
• PM Kisan - Financial support
• Soil Health Card - Fertilizer advice

⚠️ **Disclaimer:** This is general guidance. Consult local agriculture officer for area-specific advice.''',
      contentTelugu: '''**పంట సలహా** 🌾

**ప్రస్తుత సీజన్:** $seasonTelugu (ప్రస్తుత నెల ప్రకారం)

**ఖరీఫ్ పంటలు (జూన్-అక్టోబర్):**
• వరి
• పత్తి
• వేరుశెనగ
• మొక్కజొన్న
• కందులు

**రబీ పంటలు (నవంబర్-మార్చి):**
• గోధుమ
• శెనగలు
• పొద్దుతిరుగుడు
• ఆవాలు
• కూరగాయలు

**పంట ఎంపిక దీనిపై ఆధారపడి ఉంటుంది:**
• సీజన్ (ఖరీఫ్/రబీ/జైద్)
• నీటి లభ్యత (కాలువ/బోరు/వర్షాధారిత)
• భూమి రకం (తడి/పొడి/తోట)
• నేల రకం

**సంబంధిత పథకాలు:**
• PMFBY - పంట బీమా
• పిఎం కిసాన్ - ఆర్థిక సహాయం
• సాయిల్ హెల్త్ కార్డ్ - ఎరువుల సలహా

⚠️ **హెచ్చరిక:** ఇది సాధారణ మార్గదర్శకత్వం. ప్రాంత-నిర్దిష్ట సలహా కోసం స్థానిక వ్యవసాయ అధికారిని సంప్రదించండి.''',
      isBot: true,
      timestamp: DateTime.now(),
      hasDisclaimer: true,
      disclaimerText:
          'This is awareness-based guidance only. Consult experts for specific advice.',
      actions: [
        ChatAction(
          id: 'action_crop_tool',
          label: 'Crop Suggestion Tool',
          labelTelugu: 'పంట సూచన సాధనం',
          actionType: 'navigate',
          actionValue: 'crop_advisory',
          icon: 'agriculture',
        ),
      ],
    );
  }

  /// Handle seasonal info queries
  ChatMessage _handleSeasonalInfo(String message) {
    final alerts = activeAlerts;
    final alertsText = alerts.isNotEmpty
        ? alerts.map((a) => '• ${a.title}').join('\n')
        : '• No urgent alerts at the moment';

    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Seasonal Information & Deadlines** 📅

**Current Active Alerts:**
$alertsText

**Important Annual Deadlines:**

**PMFBY Crop Insurance:**
• Kharif: Usually July 31
• Rabi: Usually December 31

**PM Kisan:**
• Continuous enrollment
• Installments: April, August, December

**Meebhoomi Services:**
• Available year-round
• Slot booking for specific services

**Agriculture Activities:**
• Kharif Sowing: June-July
• Rabi Sowing: October-November
• Zaid: March-June

⚠️ Deadlines may vary yearly. Please confirm from official sources.''',
      contentTelugu: '''**సీజన్ సమాచారం & గడువులు** 📅

**ప్రస్తుత క్రియాశీల హెచ్చరికలు:**
$alertsText

**ముఖ్యమైన వార్షిక గడువులు:**

**PMFBY పంట బీమా:**
• ఖరీఫ్: సాధారణంగా జూలై 31
• రబీ: సాధారణంగా డిసెంబర్ 31

**పిఎం కిసాన్:**
• నిరంతర నమోదు
• వాయిదాలు: ఏప్రిల్, ఆగస్టు, డిసెంబర్

**మీభూమి సేవలు:**
• సంవత్సరం పొడవునా అందుబాటులో
• నిర్దిష్ట సేవల కోసం స్లాట్ బుకింగ్

**వ్యవసాయ కార్యకలాపాలు:**
• ఖరీఫ్ విత్తడం: జూన్-జూలై
• రబీ విత్తడం: అక్టోబర్-నవంబర్
• జైద్: మార్చి-జూన్

⚠️ గడువులు ప్రతి సంవత్సరం మారవచ్చు. అధికారిక మూలాల నుండి నిర్ధారించండి.''',
      isBot: true,
      timestamp: DateTime.now(),
      hasDisclaimer: true,
      disclaimerText: 'Deadlines are indicative. Confirm from official portal.',
    );
  }

  /// Handle helpline queries
  ChatMessage _handleHelpline(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Government Helplines** 📞

**Land Records - Meebhoomi:**
• Toll-free: 1800-599-0987
• Website: webland.ap.gov.in

**PM Kisan:**
• Helpline: 155261
• Phone: 011-24300606
• Email: pmkisan-ict@gov.in

**PMFBY Crop Insurance:**
• Toll-free: 1800-180-1111

**Kisan Call Center:**
• Number: 1800-180-1551 (24x7)
• All agriculture queries

**AP Agriculture:**
• Toll-free: 1800-425-4440

**Grievance Portals:**
• CPGRAMS: pgportal.gov.in
• Spandana (AP): spandana.ap.gov.in

These helplines can assist with queries, complaints, and guidance.''',
      contentTelugu: '''**ప్రభుత్వ హెల్ప్‌లైన్లు** 📞

**భూమి రికార్డులు - మీభూమి:**
• టోల్-ఫ్రీ: 1800-599-0987
• వెబ్‌సైట్: webland.ap.gov.in

**పిఎం కిసాన్:**
• హెల్ప్‌లైన్: 155261
• ఫోన్: 011-24300606
• ఇమెయిల్: pmkisan-ict@gov.in

**PMFBY పంట బీమా:**
• టోల్-ఫ్రీ: 1800-180-1111

**కిసాన్ కాల్ సెంటర్:**
• నంబర్: 1800-180-1551 (24x7)
• అన్ని వ్యవసాయ ప్రశ్నలు

**AP వ్యవసాయం:**
• టోల్-ఫ్రీ: 1800-425-4440

**ఫిర్యాదు పోర్టల్స్:**
• CPGRAMS: pgportal.gov.in
• స్పందన (AP): spandana.ap.gov.in

ఈ హెల్ప్‌లైన్లు ప్రశ్నలు, ఫిర్యాదులు మరియు మార్గదర్శకత్వంలో సహాయపడతాయి.''',
      isBot: true,
      timestamp: DateTime.now(),
      actions: [
        ChatAction(
          id: 'action_call_kisan',
          label: 'Call Kisan Helpline',
          labelTelugu: 'కిసాన్ హెల్ప్‌లైన్‌కు కాల్ చేయండి',
          actionType: 'call',
          actionValue: '18001801551',
          icon: 'phone',
        ),
      ],
    );
  }

  /// Handle complaint queries
  ChatMessage _handleComplaint(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Filing Complaints & Grievances** 📝

**For Portal Issues:**

**Meebhoomi Problems:**
• Call: 1800-599-0987
• Visit nearest MeeSeva center
• Contact Revenue Department

**PM Kisan Issues:**
• Payment not received
• Wrong bank details
• Aadhaar linking issues
• Call: 155261
• Portal: pmkisan.gov.in (grievance section)

**General Government Grievances:**
• Spandana Portal: spandana.ap.gov.in
• CPGRAMS: pgportal.gov.in

**CSC Support:**
• Visit nearest Common Service Center
• They can help file online complaints

**Tips:**
• Keep complaint number for tracking
• Attach supporting documents
• Follow up regularly

What type of complaint do you want to file?''',
      contentTelugu: '''**ఫిర్యాదులు & ఫిర్యాదులు దాఖలు** 📝

**పోర్టల్ సమస్యల కోసం:**

**మీభూమి సమస్యలు:**
• కాల్ చేయండి: 1800-599-0987
• సమీపంలోని మీసేవా కేంద్రాన్ని సందర్శించండి
• రెవెన్యూ విభాగాన్ని సంప్రదించండి

**పిఎం కిసాన్ సమస్యలు:**
• చెల్లింపు అందలేదు
• తప్పు బ్యాంక్ వివరాలు
• ఆధార్ లింకింగ్ సమస్యలు
• కాల్: 155261
• పోర్టల్: pmkisan.gov.in (ఫిర్యాదు విభాగం)

**సాధారణ ప్రభుత్వ ఫిర్యాదులు:**
• స్పందన పోర్టల్: spandana.ap.gov.in
• CPGRAMS: pgportal.gov.in

**CSC సపోర్ట్:**
• సమీపంలోని కామన్ సర్వీస్ సెంటర్ సందర్శించండి
• వారు ఆన్‌లైన్ ఫిర్యాదులు దాఖలు చేయడంలో సహాయపడగలరు

**చిట్కాలు:**
• ట్రాకింగ్ కోసం ఫిర్యాదు నంబర్ ఉంచండి
• సహాయక పత్రాలను జత చేయండి
• క్రమం తప్పకుండా ఫాలో అప్ చేయండి

ఏ రకమైన ఫిర్యాదు దాఖలు చేయాలనుకుంటున్నారు?''',
      isBot: true,
      timestamp: DateTime.now(),
    );
  }

  // ========== NON-AGRICULTURE SERVICE HANDLERS ==========

  /// Handle house tax queries
  ChatMessage _handleHouseTax(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**House Tax (Property Tax) Payment** 🏠💰

Property tax is levied by local municipalities on all buildings & lands.

**How House Tax is Calculated:**
• Plinth area of building
• Location/zone of property
• Type of construction (RCC/Tiled/Thatched)
• Usage (Residential/Commercial/Industrial)
• Age of building

**Approximate Rates in AP:**
• Residential (RCC): ₹1.50 - ₹6.00 per sq ft/year
• Residential (Tiled): ₹1.00 - ₹3.00 per sq ft/year
• Commercial: ₹3.00 - ₹12.00 per sq ft/year
• Vacant Land: ₹0.50 - ₹2.00 per sq ft/year

**How to Pay Online:**
1. Visit **cdma.ap.gov.in** → Property Tax
2. Enter **Assessment Number** or **Door Number**
3. View tax details & outstanding amount
4. Pay via Net Banking / UPI / Card
5. Download receipt

**For Panchayat Areas:**
• Visit panchayat.ap.gov.in
• Enter Panchayat, Ward, Assessment details

**Penalty:** 2% per month on arrears
**Pay before March 31** to avoid penalty

**Portal:** cdma.ap.gov.in''',
      contentTelugu: '''**ఇంటి పన్ను (ఆస్తి పన్ను) చెల్లింపు** 🏠💰

స్థానిక మునిసిపాలిటీలు అన్ని భవనాలు & భూములపై ఆస్తి పన్ను విధిస్తాయి.

**ఇంటి పన్ను ఎలా లెక్కిస్తారు:**
• భవనం ప్లింత్ ఏరియా
• ఆస్తి లొకేషన్/జోన్
• నిర్మాణ రకం (RCC/టైల్డ్/గడ్డి)
• వినియోగం (నివాస/వాణిజ్య)

**ఆన్‌లైన్‌లో ఎలా చెల్లించాలి:**
1. **cdma.ap.gov.in** → ప్రాపర్టీ ట్యాక్స్ సందర్శించండి
2. **అసెస్‌మెంట్ నంబర్** నమోదు చేయండి
3. పన్ను వివరాలు చూడండి
4. నెట్ బ్యాంకింగ్ / UPI / కార్డ్ ద్వారా చెల్లించండి
5. రసీదు డౌన్‌లోడ్ చేయండి

**జరిమానా:** బకాయిలపై నెలకు 2%
**మార్చి 31 లోపు చెల్లించండి**''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_water_tax',
          text: 'How to pay water tax?',
          textTelugu: 'నీటి పన్ను ఎలా చెల్లించాలి?',
          targetIntent: ChatIntent.waterTax,
        ),
        ChatSuggestion(
          id: 'sug_electricity',
          text: 'Electricity bill payment',
          textTelugu: 'విద్యుత్ బిల్ చెల్లింపు',
          targetIntent: ChatIntent.electricityBill,
        ),
      ],
    );
  }

  /// Handle water tax queries
  ChatMessage _handleWaterTax(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Water Tax Payment** 💧

Municipal water charges for piped water supply connections.

**Water Rates (AP Approximate):**
• Residential (½"): ₹60 - ₹150/month
• Residential (¾"): ₹100 - ₹250/month
• Commercial (½"): ₹200 - ₹500/month
• Commercial (1"): ₹500 - ₹1,500/month

**How to Pay Online:**
1. Visit your **Municipality** website OR **cdma.ap.gov.in**
2. Go to **Water Tax / Charges** section
3. Enter **Consumer Number** or **Connection ID**
4. View outstanding amount
5. Pay via Net Banking / UPI / Card
6. Download receipt

**New Water Connection:**
1. Apply at municipal office or online
2. Documents: Aadhaar, House tax receipt, Building plan
3. Pay connection fee & deposit
4. Inspector visit → Connection within 15-30 days

**Common Issues:**
• Low pressure → Complain at municipal office
• Leakage → Report on helpline
• Billing dispute → Visit water works section

**Portal:** cdma.ap.gov.in
**Helpline:** Municipal water works helpline''',
      contentTelugu: '''**నీటి పన్ను చెల్లింపు** 💧

పైప్‌లైన్ నీటి సరఫరా కనెక్షన్‌ల కోసం మునిసిపల్ నీటి ఛార్జీలు.

**ఆన్‌లైన్‌లో ఎలా చెల్లించాలి:**
1. మీ **మునిసిపాలిటీ** వెబ్‌సైట్ లేదా **cdma.ap.gov.in** సందర్శించండి
2. **నీటి పన్ను** విభాగానికి వెళ్ళండి
3. **కన్స్యూమర్ నంబర్** నమోదు చేయండి
4. బాకీ మొత్తం చూడండి
5. నెట్ బ్యాంకింగ్ / UPI ద్వారా చెల్లించండి

**కొత్త కనెక్షన్:**
• మునిసిపల్ కార్యాలయంలో దరఖాస్తు చేయండి
• పత్రాలు: ఆధార్, ఇంటి పన్ను రసీదు

**పోర్టల్:** cdma.ap.gov.in''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_house_tax',
          text: 'How to pay house tax?',
          textTelugu: 'ఇంటి పన్ను ఎలా చెల్లించాలి?',
          targetIntent: ChatIntent.houseTax,
        ),
        ChatSuggestion(
          id: 'sug_meeseva',
          text: 'MeeSeva services',
          textTelugu: 'మీసేవా సేవలు',
          targetIntent: ChatIntent.meeSeva,
        ),
      ],
    );
  }

  /// Handle property registration queries
  ChatMessage _handlePropertyRegistration(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Property Registration** 🏠📋

AP Registration & Stamps Department for property registration.

**Portal:** registration.ap.gov.in

**Services:**
• Sale Deed Registration
• Gift Deed Registration
• Mortgage Registration
• Encumbrance Certificate (EC)
• Certified Copy of documents

**Stamp Duty Rates:**
• Residential/Agricultural: 5% of market value
• Registration fee: 1% (max ₹2 lakhs)
• Transfer duty: 1.5%

**How to Register Online:**
1. Visit **registration.ap.gov.in**
2. Create account / Login
3. Select document type
4. Enter property & party details
5. Calculate stamp duty
6. Book appointment slot at SRO
7. Visit SRO with original documents
8. Biometric verification → Registration done

**Encumbrance Certificate (EC):**
• Confirms property has no legal liabilities
• Available online at registration.ap.gov.in
• Fee: ₹200-₹500

**Required Documents:**
• Sale Agreement / Deed
• Aadhaar (buyer & seller)
• Land documents (Adangal, ROR-1B)
• Tax paid receipts
• PAN cards (if value > ₹10 lakhs)
• Two witnesses with Aadhaar

**Helpline:** 1800-599-3868''',
      contentTelugu: '''**ఆస్తి రిజిస్ట్రేషన్** 🏠📋

AP రిజిస్ట్రేషన్ & స్టాంపుల శాఖ.

**పోర్టల్:** registration.ap.gov.in

**సేవలు:**
• అమ్మకం డీడ్ రిజిస్ట్రేషన్
• గిఫ్ట్ డీడ్ రిజిస్ట్రేషన్
• తనఖా రిజిస్ట్రేషన్
• ఎంకంబరెన్స్ సర్టిఫికేట్ (EC)

**ఆన్‌లైన్ రిజిస్ట్రేషన్:**
1. **registration.ap.gov.in** సందర్శించండి
2. ఖాతా సృష్టించండి / లాగిన్
3. డాక్యుమెంట్ రకం ఎంచుకోండి
4. ఆస్తి వివరాలు నమోదు చేయండి
5. స్టాంప్ డ్యూటీ లెక్కించండి
6. SRO లో అపాయింట్‌మెంట్ బుక్ చేయండి

**హెల్ప్‌లైన్:** 1800-599-3868''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_ec',
          text: 'What is Encumbrance Certificate?',
          textTelugu: 'ఎంకంబరెన్స్ సర్టిఫికేట్ అంటే ఏమిటి?',
          targetIntent: ChatIntent.propertyRegistration,
        ),
        ChatSuggestion(
          id: 'sug_cdma',
          text: 'Building permissions (CDMA)',
          textTelugu: 'భవన అనుమతులు (CDMA)',
          targetIntent: ChatIntent.cdmaServices,
        ),
      ],
    );
  }

  /// Handle CDMA / Urban services queries
  ChatMessage _handleCDMAServices(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**CDMA - Urban Services** 🏗️

CDMA (Commissioner & Director of Municipal Administration) manages urban services in AP.

**Portal:** cdma.ap.gov.in

**Building Permission:**
1. Visit cdma.ap.gov.in or igms.ap.gov.in
2. Register / Login
3. Select municipality
4. Apply for "Building Permission"
5. Upload land documents, site plan
6. Pay processing fee
7. Track status → Approval within 21-30 days

**Land Use Conversion:**
• Convert agricultural land to residential/commercial
• Apply to District Collector office
• Required: Land docs, NOC, building plan
• Pay conversion charges
• Processing: 30-60 days

**Other CDMA Services:**
• Layout Approval
• Occupancy Certificate (OC)
• Trade License
• Property Tax Assessment
• Grievance filing

**Required Documents (Building Permission):**
• Land ownership proof
• Latest tax receipt
• Site plan by licensed architect
• Structural stability certificate
• Fire NOC (multi-storied)

**Portal:** cdma.ap.gov.in''',
      contentTelugu: '''**CDMA - పట్టణ సేవలు** 🏗️

CDMA AP లో పట్టణ సేవలను నిర్వహిస్తుంది.

**భవన అనుమతి:**
1. cdma.ap.gov.in సందర్శించండి
2. రిజిస్టర్ / లాగిన్
3. మునిసిపాలిటీ ఎంచుకోండి
4. "భవన అనుమతి" కోసం దరఖాస్తు
5. పత్రాలు అప్‌లోడ్ చేయండి
6. ఫీజు చెల్లించండి
7. 21-30 రోజుల్లో ఆమోదం

**భూమి వినియోగ మార్పిడి:**
• వ్యవసాయ భూమిని నివాస/వాణిజ్యానికి మార్చడం
• జిల్లా కలెక్టర్ కార్యాలయంలో దరఖాస్తు
• 30-60 రోజులు ప్రాసెసింగ్

**పోర్టల్:** cdma.ap.gov.in''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_house_tax_cdma',
          text: 'Pay house tax',
          textTelugu: 'ఇంటి పన్ను చెల్లించండి',
          targetIntent: ChatIntent.houseTax,
        ),
        ChatSuggestion(
          id: 'sug_registration',
          text: 'Property registration',
          textTelugu: 'ఆస్తి రిజిస్ట్రేషన్',
          targetIntent: ChatIntent.propertyRegistration,
        ),
      ],
    );
  }

  /// Handle certificates queries
  ChatMessage _handleCertificates(String message) {
    final lowerMsg = message.toLowerCase();

    if (lowerMsg.contains('income') || lowerMsg.contains('ఆదాయ')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Income Certificate** 📄

**How to Apply:**
1. Visit **meeseva.ap.gov.in**
2. Select "Revenue Dept" → "Income Certificate"
3. Fill form, upload documents
4. Pay ₹35 fee
5. Track status → Certificate in 3-7 days

**Required:** Aadhaar, Ration Card, Salary/Income proof
**Fee:** ₹35 | **Validity:** 1 year
**Helpline:** 1100 (MeeSeva)''',
        contentTelugu: '''**ఆదాయ సర్టిఫికేట్** 📄

**దరఖాస్తు ఎలా చేయాలి:**
1. **meeseva.ap.gov.in** సందర్శించండి
2. "రెవెన్యూ" → "ఆదాయ సర్టిఫికేట్" ఎంచుకోండి
3. ఫారం నింపండి, పత్రాలు అప్‌లోడ్ చేయండి
4. ₹35 ఫీజు చెల్లించండి

**ఫీజు:** ₹35 | **చెల్లుబాటు:** 1 సంవత్సరం
**హెల్ప్‌లైన్:** 1100''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    if (lowerMsg.contains('caste') || lowerMsg.contains('కుల')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**Caste Certificate** 📋

**How to Apply:**
1. Visit **meeseva.ap.gov.in**
2. Select "Revenue Dept" → "Caste Certificate"
3. Fill personal & caste details
4. Upload: Aadhaar, Parents' caste cert, TC
5. Pay ₹35 fee

**Processing:** 7-15 working days
**Fee:** ₹35 | **Validity:** Permanent
**Helpline:** 1100 (MeeSeva)''',
        contentTelugu: '''**కుల సర్టిఫికేట్** 📋

**దరఖాస్తు:**
1. **meeseva.ap.gov.in** సందర్శించండి
2. "రెవెన్యూ" → "కుల సర్టిఫికేట్" ఎంచుకోండి
3. వివరాలు నింపండి
4. ₹35 ఫీజు చెల్లించండి

**ఫీజు:** ₹35 | **చెల్లుబాటు:** శాశ్వతం
**హెల్ప్‌లైన్:** 1100''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    // Generic certificates info
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Government Certificates** 📄

Available through **MeeSeva** (meeseva.ap.gov.in):

**Revenue Certificates:**
• Income Certificate (₹35, valid 1 year)
• Caste/Community Certificate (₹35, permanent)
• Residence Certificate (₹35)
• No Earning Member Certificate

**Civil Registration:**
• Birth Certificate
• Death Certificate

**Other:**
• Driving License (transport.ap.gov.in)
• Ration Card
• Aadhaar updates (uidai.gov.in)

**How to Apply:**
1. Visit meeseva.ap.gov.in OR nearest MeeSeva center
2. Select department & service
3. Fill form & upload documents
4. Pay online / at counter
5. Track status with receipt number

**Helpline:** 1100 (MeeSeva)''',
      contentTelugu: '''**ప్రభుత్వ సర్టిఫికేట్లు** 📄

**మీసేవా** (meeseva.ap.gov.in) ద్వారా అందుబాటులో:

**రెవెన్యూ సర్టిఫికేట్లు:**
• ఆదాయ సర్టిఫికేట్ (₹35, 1 సంవత్సరం)
• కుల సర్టిఫికేట్ (₹35, శాశ్వతం)
• నివాస సర్టిఫికేట్ (₹35)

**సివిల్ రిజిస్ట్రేషన్:**
• జనన సర్టిఫికేట్
• మరణ సర్టిఫికేట్

**దరఖాస్తు ఎలా చేయాలి:**
1. meeseva.ap.gov.in లేదా సమీపంలోని మీసేవా కేంద్రం
2. శాఖ & సేవ ఎంచుకోండి
3. ఫారం నింపండి & పత్రాలు అప్‌లోడ్
4. ఆన్‌లైన్ చెల్లింపు

**హెల్ప్‌లైన్:** 1100''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_income_cert',
          text: 'Income certificate',
          textTelugu: 'ఆదాయ సర్టిఫికేట్',
          targetIntent: ChatIntent.certificates,
        ),
        ChatSuggestion(
          id: 'sug_caste_cert',
          text: 'Caste certificate',
          textTelugu: 'కుల సర్టిఫికేట్',
          targetIntent: ChatIntent.certificates,
        ),
        ChatSuggestion(
          id: 'sug_meeseva_cert',
          text: 'All MeeSeva services',
          textTelugu: 'అన్ని మీసేవా సేవలు',
          targetIntent: ChatIntent.meeSeva,
        ),
      ],
    );
  }

  /// Handle electricity bill queries
  ChatMessage _handleElectricityBill(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**Electricity Bill Payment** ⚡

**AP Electricity Providers:**
• South AP: **APSPDCL** (apspdcl.in)
• East AP: **APEPDCL** (apepdcl.in)

**How to Pay Online:**
1. Visit your DISCOM website
2. Enter **Service Number** (on your bill)
3. View current bill
4. Pay via UPI / Net Banking / Card
5. Get digital receipt

**Other Payment Options:**
• AP Online (aponline.gov.in)
• MeeSeva centers
• PhonePe / Google Pay (UPI)
• Bank portals

**Domestic Tariff (Approximate):**
• 0-30 units: ₹1.45/unit
• 31-75: ₹2.60/unit
• 76-125: ₹3.60/unit
• 126-225: ₹5.80/unit
• Above 225: ₹8.75/unit

**Agriculture Tariff:**
• 9 hours free power for agriculture motors
• Separate meter required

**Helpline:** 1912 (APSPDCL & APEPDCL)''',
      contentTelugu: '''**విద్యుత్ బిల్ చెల్లింపు** ⚡

**AP విద్యుత్ ప్రొవైడర్లు:**
• దక్షిణ AP: **APSPDCL** (apspdcl.in)
• తూర్పు AP: **APEPDCL** (apepdcl.in)

**ఆన్‌లైన్‌లో ఎలా చెల్లించాలి:**
1. మీ DISCOM వెబ్‌సైట్ సందర్శించండి
2. **సర్వీస్ నంబర్** నమోదు చేయండి
3. బిల్ చూడండి
4. UPI / నెట్ బ్యాంకింగ్ ద్వారా చెల్లించండి

**వ్యవసాయ టారిఫ్:**
• వ్యవసాయ మోటార్లకు 9 గంటలు ఉచిత విద్యుత్

**హెల్ప్‌లైన్:** 1912''',
      isBot: true,
      timestamp: DateTime.now(),
    );
  }

  /// Handle MeeSeva queries
  ChatMessage _handleMeeSeva(String message) {
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**MeeSeva - One-Stop Government Services** 🏛️

MeeSeva provides 400+ government services in AP.

**Portal:** meeseva.ap.gov.in

**Key Services:**
• **Revenue:** Income, Caste, Residence certificates
• **Civil:** Birth & Death certificates
• **Transport:** Driving License, Vehicle registration
• **Food & Civil Supplies:** Ration card services
• **Pension:** Old age, Widow, Disabled pensions
• **Land:** Adangal, ROR-1B copies
• **Police:** NOC, Character certificate
• **Tax:** Property tax payments

**How to Use:**
1. Visit **meeseva.ap.gov.in**
2. Register with mobile number
3. Browse services by department
4. Apply online & pay fees
5. Track application status
6. Download certificates

**Visit MeeSeva Center:**
• 5,000+ centers across AP
• Bring Aadhaar & required documents
• Operator will assist you
• Get receipt with tracking number

**Charges:** ₹25 - ₹100 per service
**Helpline:** 1100''',
      contentTelugu: '''**మీసేవా - ఏక-స్టాప్ ప్రభుత్వ సేవలు** 🏛️

మీసేవా AP లో 400+ ప్రభుత్వ సేవలు అందిస్తుంది.

**పోర్టల్:** meeseva.ap.gov.in

**ముఖ్య సేవలు:**
• **రెవెన్యూ:** ఆదాయ, కుల, నివాస సర్టిఫికేట్లు
• **సివిల్:** జనన & మరణ సర్టిఫికేట్లు
• **రవాణా:** డ్రైవింగ్ లైసెన్స్
• **ఆహారం:** రేషన్ కార్డ్ సేవలు
• **పెన్షన్:** వృద్ధాప్య, వితంతు పెన్షన్లు
• **భూమి:** అదంగాల్, ఆర్‌ఓఆర్-1బి కాపీలు

**ఎలా ఉపయోగించాలి:**
1. **meeseva.ap.gov.in** సందర్శించండి
2. మొబైల్ నంబర్‌తో రిజిస్టర్
3. సేవలు బ్రౌజ్ చేయండి
4. ఆన్‌లైన్ దరఖాస్తు & ఫీజు చెల్లింపు

**ఛార్జీలు:** ₹25 - ₹100
**హెల్ప్‌లైన్:** 1100''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
          id: 'sug_cert',
          text: 'Get certificates',
          textTelugu: 'సర్టిఫికేట్లు పొందండి',
          targetIntent: ChatIntent.certificates,
        ),
        ChatSuggestion(
          id: 'sug_house_tax_ms',
          text: 'Pay house tax',
          textTelugu: 'ఇంటి పన్ను చెల్లించండి',
          targetIntent: ChatIntent.houseTax,
        ),
        ChatSuggestion(
          id: 'sug_land_rec',
          text: 'Land records',
          textTelugu: 'భూమి రికార్డులు',
          targetIntent: ChatIntent.landRecords,
        ),
      ],
    );
  }

  /// Handle APAIMS queries
  ChatMessage _handleAPAIMS(String message) {
    final lowerMsg = message.toLowerCase();

    if (lowerMsg.contains('market') ||
        lowerMsg.contains('price') ||
        lowerMsg.contains('mandi') ||
        lowerMsg.contains('rythu') ||
        lowerMsg.contains('ధర') ||
        lowerMsg.contains('మార్కెట్')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**APAIMS - Market Prices** 💰🌾

**Real-time Crop Market Prices via APAIMS:**

**How to Check:**
1. Visit **apaims.ap.gov.in**
2. Go to **"Market Prices"** section
3. Select your District → Market Yard
4. View today's prices for all crops

**Key Markets (Rythu Bazaar):**
• Direct farmer-to-consumer markets
• No middlemen = better prices
• Locations across all districts

**Price Information Available:**
• Minimum Support Price (MSP)
• Local mandi prices
• District-wise comparison
• Price trends (weekly/monthly)

**Current MSP Highlights:**
• Paddy: ₹2,300/quintal (Kharif)
• Cotton: ₹7,020/quintal
• Groundnut: ₹6,377/quintal
• Maize: ₹2,090/quintal

**Tip:** Always compare MSP with local market price before selling!

**Portal:** apaims.ap.gov.in
**Helpline:** 1800-180-1551''',
        contentTelugu: '''**APAIMS - మార్కెట్ ధరలు** 💰🌾

**APAIMS ద్వారా రియల్-టైమ్ పంట మార్కెట్ ధరలు:**

**ఎలా చెక్ చేయాలి:**
1. **apaims.ap.gov.in** సందర్శించండి
2. **"మార్కెట్ ధరలు"** విభాగానికి వెళ్ళండి
3. జిల్లా → మార్కెట్ యార్డ్ ఎంచుకోండి
4. ఈ రోజు ధరలు చూడండి

**రైతు బజార్:**
• రైతు నుండి నేరుగా వినియోగదారునికి
• మధ్యవర్తులు లేరు = మంచి ధరలు

**పోర్టల్:** apaims.ap.gov.in
**హెల్ప్‌లైన్:** 1800-180-1551''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    if (lowerMsg.contains('weather') ||
        lowerMsg.contains('forecast') ||
        lowerMsg.contains('వాతావరణం') ||
        lowerMsg.contains('climate')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**APAIMS - Weather Advisory** 🌦️

**Weather Information for Farmers:**

**How to Access:**
1. Visit **apaims.ap.gov.in**
2. Select **"Weather Advisory"**
3. Choose your District/Mandal
4. Get 5-7 day weather forecast

**Information Provided:**
• Temperature (min/max)
• Rainfall prediction
• Humidity levels
• Wind speed & direction
• Crop-specific weather alerts

**Weather-Based Advisories:**
🌧️ Heavy rain → Drain excess water, postpone spraying
☀️ Heat wave → Increase irrigation, mulching
🌬️ Strong winds → Support tall crops, delay spraying
🌫️ Fog/dew → Watch for fungal diseases

**SMS Alerts:**
Register mobile at apaims.ap.gov.in for daily weather SMS in Telugu

**Portal:** apaims.ap.gov.in
**Helpline:** 1800-180-1551''',
        contentTelugu: '''**APAIMS - వాతావరణ సలహా** 🌦️

**ఎలా యాక్సెస్ చేయాలి:**
1. **apaims.ap.gov.in** సందర్శించండి
2. **"వాతావరణ సలహా"** ఎంచుకోండి
3. జిల్లా/మండలం ఎంచుకోండి

**SMS అలర్ట్‌లు:**
రోజువారీ తెలుగులో వాతావరణ SMS కోసం apaims.ap.gov.in లో మొబైల్ రిజిస్టర్ చేయండి

**పోర్టల్:** apaims.ap.gov.in
**హెల్ప్‌లైన్:** 1800-180-1551''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    if (lowerMsg.contains('soil') ||
        lowerMsg.contains('మట్టి') ||
        lowerMsg.contains('health')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**APAIMS - Soil Health** 🌱

**Soil Health Card via APAIMS:**

**What is Soil Health Card?**
Government-issued card showing nutrient status of your farm soil with crop-wise fertilizer recommendations.

**How to Get:**
1. Visit **apaims.ap.gov.in** → Soil Health
2. Or visit **soilhealth.dac.gov.in**
3. Enter state/district → Search by name/Aadhaar
4. View soil test results & recommendations

**Information on Card:**
• pH level (acidity/alkalinity)
• Nitrogen, Phosphorus, Potassium (NPK)
• Organic carbon content
• Micronutrients (Zinc, Iron, etc.)
• Crop-specific fertilizer advice

**Benefits:**
✅ Save money on unnecessary fertilizers
✅ Improve crop yield by 10-15%
✅ Maintain long-term soil health
✅ Free service from government

**Collect Soil Sample:**
• Take from 6-8 spots in your field
• Depth: 6 inches from surface
• Submit to nearest Krishi Vigyan Kendra

**Portal:** apaims.ap.gov.in''',
        contentTelugu: '''**APAIMS - మట్టి ఆరోగ్యం** 🌱

**సాయిల్ హెల్త్ కార్డ్:**
మీ పొలం మట్టి పోషక స్థితి, పంటల వారీ ఎరువు సిఫార్సులు చూపించే ప్రభుత్వ కార్డు.

**ఎలా పొందాలి:**
1. **apaims.ap.gov.in** → సాయిల్ హెల్త్
2. జిల్లా ఎంచుకోండి → పేరు/ఆధార్ ద్వారా శోధించండి

**ప్రయోజనాలు:**
✅ అనవసరమైన ఎరువులపై డబ్బు ఆదా
✅ దిగుబడి 10-15% పెంచండి
✅ ఉచిత ప్రభుత్వ సేవ

**పోర్టల్:** apaims.ap.gov.in''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    if (lowerMsg.contains('pest') ||
        lowerMsg.contains('disease') ||
        lowerMsg.contains('చీడ') ||
        lowerMsg.contains('పీడ') ||
        lowerMsg.contains('వ్యాధి')) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '''**APAIMS - Pest & Disease Management** 🐛🛡️

**Pest Advisory via APAIMS:**

**How to Get Advice:**
1. Visit **apaims.ap.gov.in**
2. Go to **"Pest Surveillance"** section
3. Select crop type & district
4. View current pest alerts & management tips

**Common Pest Alerts in AP:**
• **Paddy:** Stem borer, BPH, Blast disease
• **Cotton:** Pink bollworm, Whitefly
• **Chilli:** Thrips, Fruit borer, Leaf curl
• **Groundnut:** Leaf miner, Tikka disease

**Integrated Pest Management (IPM):**
1. Cultural methods (crop rotation, intercropping)
2. Biological control (Trichogramma cards)
3. Mechanical traps (pheromone traps)
4. Chemical spray (as last resort)

**Report Pest Outbreak:**
📞 Call: 1800-180-1551
📱 APAIMS app → Report section
🏢 Visit nearest Agriculture Extension Office

**Portal:** apaims.ap.gov.in''',
        contentTelugu: '''**APAIMS - చీడపీడల నిర్వహణ** 🐛🛡️

**చీడపీడల సలహా:**
1. **apaims.ap.gov.in** సందర్శించండి
2. **"చీడపీడల నిరీక్షణ"** విభాగం
3. పంట రకం & జిల్లా ఎంచుకోండి

**చీడపీడల నివేదన:**
📞 కాల్: 1800-180-1551
🏢 సమీపంలోని వ్యవసాయ కార్యాలయం సందర్శించండి

**పోర్టల్:** apaims.ap.gov.in''',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    // General APAIMS overview
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''**APAIMS - AP Agriculture Information Management System** 🌾📊

APAIMS is Andhra Pradesh's comprehensive agriculture platform providing real-time information to farmers.

**Portal:** apaims.ap.gov.in

**Key Services:**

📊 **Market Prices**
→ Real-time mandi prices, MSP rates, Rythu Bazaar info

🌦️ **Weather Advisory**
→ 5-7 day forecasts, crop-specific weather alerts, SMS updates

🌱 **Soil Health**
→ Soil test results, fertilizer recommendations, Soil Health Cards

🐛 **Pest Surveillance**
→ Pest alerts, disease management, IPM guidance

🌾 **Crop Planning**
→ Best crops for your area, season-wise advice

📋 **Subsidy Tracking**
→ Track input subsidies, seed/fertilizer availability

**Benefits for Farmers:**
✅ Free real-time market intelligence
✅ Weather-based crop advisories in Telugu
✅ Pest/disease early warning system
✅ Reduce input costs with soil-based recommendations
✅ SMS alerts on mobile in your language
✅ Connect with agriculture extension officers

**How to Register:**
1. Visit apaims.ap.gov.in
2. Register with Aadhaar + Mobile
3. Select your village & crops
4. Start receiving personalized advisories

**Helpline:** 1800-180-1551 (Kisan Call Center)''',
      contentTelugu: '''**APAIMS - AP వ్యవసాయ సమాచార నిర్వహణ వ్యవస్థ** 🌾📊

APAIMS రైతులకు రియల్-టైమ్ సమాచారం అందించే AP సమగ్ర వ్యవసాయ వేదిక.

**పోర్టల్:** apaims.ap.gov.in

**ముఖ్య సేవలు:**
📊 **మార్కెట్ ధరలు** → రియల్-టైమ్ మండి ధరలు, MSP రేట్లు
🌦️ **వాతావరణ సలహా** → 5-7 రోజుల అంచనా, SMS అప్‌డేట్లు
🌱 **మట్టి ఆరోగ్యం** → మట్టి పరీక్ష, ఎరువు సిఫార్సులు
🐛 **చీడపీడల నిరీక్షణ** → చీడపీడల హెచ్చరికలు
🌾 **పంట ప్రణాళిక** → మీ ప్రాంతానికి ఉత్తమ పంటలు

**రైతులకు ప్రయోజనాలు:**
✅ ఉచిత రియల్-టైమ్ మార్కెట్ సమాచారం
✅ తెలుగులో వాతావరణ సలహాలు
✅ SMS అలర్ట్‌లు మీ భాషలో
✅ వ్యవసాయ విస్తరణ అధికారులతో అనుసంధానం

**రిజిస్టర్ ఎలా చేయాలి:**
1. apaims.ap.gov.in సందర్శించండి
2. ఆధార్ + మొబైల్‌తో రిజిస్టర్
3. గ్రామం & పంటలు ఎంచుకోండి

**హెల్ప్‌లైన్:** 1800-180-1551''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: [
        ChatSuggestion(
            id: 'sug_apaims_market',
            text: 'Market prices',
            textTelugu: 'మార్కెట్ ధరలు',
            targetIntent: ChatIntent.apaims),
        ChatSuggestion(
            id: 'sug_apaims_weather',
            text: 'Weather advisory',
            textTelugu: 'వాతావరణ సలహా',
            targetIntent: ChatIntent.apaims),
        ChatSuggestion(
            id: 'sug_apaims_soil',
            text: 'Soil health card',
            textTelugu: 'మట్టి ఆరోగ్య కార్డు',
            targetIntent: ChatIntent.apaims),
        ChatSuggestion(
            id: 'sug_apaims_pest',
            text: 'Pest management',
            textTelugu: 'చీడపీడల నిర్వహణ',
            targetIntent: ChatIntent.apaims),
      ],
    );
  }

  /// Handle unknown queries
  Future<ChatMessage> _handleUnknown(String message) async {
    // Try to find in FAQ
    final matchingFaq = _searchFAQs(message);
    if (matchingFaq != null) {
      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: '**${matchingFaq.question}**\n\n${matchingFaq.answer}',
        contentTelugu:
            '**${matchingFaq.questionTelugu}**\n\n${matchingFaq.answerTelugu}',
        isBot: true,
        timestamp: DateTime.now(),
      );
    }

    // Try AI-powered response
    try {
      final aiResponse = await AIChatService.instance.generateResponse(message);
      if (aiResponse.text.isNotEmpty &&
          !aiResponse.text.contains('I understand you')) {
        return ChatMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          content: aiResponse.text,
          contentTelugu: aiResponse.textTelugu.isNotEmpty
              ? aiResponse.textTelugu
              : aiResponse.text,
          isBot: true,
          timestamp: DateTime.now(),
          suggestions: aiResponse.suggestedActions.isNotEmpty
              ? aiResponse.suggestedActions
                  .map((action) => ChatSuggestion(
                        id: 'sug_ai_${DateTime.now().millisecondsSinceEpoch}',
                        text: action,
                        textTelugu: action,
                      ))
                  .toList()
              : _getDefaultSuggestions(),
        );
      }
    } catch (e) {
      debugPrint('AI response error: $e');
    }

    // Fallback response
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: '''I understand you're asking about "$message".

Let me help you better. I can assist with:

**Land & Property:**
• Land records (Meebhoomi)
• Survey number details
• Ownership verification

**Agriculture:**
• PM Kisan scheme
• Crop insurance (PMFBY)
• Seasonal advisories

**Services:**
• Document requirements
• Step-by-step guides
• Helpline numbers

Please choose a topic or ask a specific question!''',
      contentTelugu: '''మీరు "$message" గురించి అడుగుతున్నారని అర్థమైంది.

మీకు మెరుగ్గా సహాయపడనివ్వండి. నేను సహాయం చేయగలను:

**భూమి & ఆస్తి:**
• భూమి రికార్డులు (మీభూమి)
• సర్వే నంబర్ వివరాలు
• యాజమాన్య ధృవీకరణ

**వ్యవసాయం:**
• పిఎం కిసాన్ పథకం
• పంట బీమా (PMFBY)
• సీజన్ సలహాలు

**సేవలు:**
• పత్రాల అవసరాలు
• దశల వారీ గైడ్లు
• హెల్ప్‌లైన్ నంబర్లు

దయచేసి టాపిక్ ఎంచుకోండి లేదా నిర్దిష్ట ప్రశ్న అడగండి!''',
      isBot: true,
      timestamp: DateTime.now(),
      suggestions: _getDefaultSuggestions(),
    );
  }

  /// Search FAQs for matching answer
  FAQItem? _searchFAQs(String query) {
    final lowerQuery = query.toLowerCase();

    for (final faq in _faqItems) {
      for (final keyword in faq.keywords) {
        if (lowerQuery.contains(keyword.toLowerCase())) {
          return faq;
        }
      }
    }
    return null;
  }

  /// Get default suggestions
  List<ChatSuggestion> _getDefaultSuggestions() {
    return [
      ChatSuggestion(
        id: 'sug_default_1',
        text: 'Land Records',
        textTelugu: 'భూమి రికార్డులు',
        targetIntent: ChatIntent.landRecords,
      ),
      ChatSuggestion(
        id: 'sug_default_2',
        text: 'House Tax Payment',
        textTelugu: 'ఇంటి పన్ను చెల్లింపు',
        targetIntent: ChatIntent.houseTax,
      ),
      ChatSuggestion(
        id: 'sug_default_3',
        text: 'Property Registration',
        textTelugu: 'ఆస్తి రిజిస్ట్రేషన్',
        targetIntent: ChatIntent.propertyRegistration,
      ),
      ChatSuggestion(
        id: 'sug_default_4',
        text: 'MeeSeva Services',
        textTelugu: 'మీసేవా సేవలు',
        targetIntent: ChatIntent.meeSeva,
      ),
      ChatSuggestion(
        id: 'sug_default_5',
        text: 'Scheme Eligibility',
        textTelugu: 'పథకం అర్హత',
        targetIntent: ChatIntent.schemeEligibility,
      ),
      ChatSuggestion(
        id: 'sug_default_6',
        text: 'Electricity Bill',
        textTelugu: 'విద్యుత్ బిల్',
        targetIntent: ChatIntent.electricityBill,
      ),
    ];
  }

  /// Clear chat history
  void clearChat() {
    _startNewSession();
  }

  /// Get default FAQs
  List<FAQItem> _getDefaultFAQs() {
    return [
      FAQItem(
        id: 'faq_1',
        question: 'What is Meebhoomi?',
        questionTelugu: 'మీభూమి అంటే ఏమిటి?',
        answer:
            'Meebhoomi is the official land records portal of Andhra Pradesh Government where you can view and download land records like Li Adangal, ROR-1B, Pattadar Passbook, etc.',
        answerTelugu:
            'మీభూమి ఆంధ్రప్రదేశ్ ప్రభుత్వ అధికారిక భూమి రికార్డుల పోర్టల్, ఇక్కడ మీరు లీ అదంగాల్, ఆర్‌ఓఆర్-1బి, పట్టాదార్ పాస్‌బుక్ మొదలైన భూమి రికార్డులను చూడవచ్చు మరియు డౌన్‌లోడ్ చేయవచ్చు.',
        category: 'land_records',
        keywords: ['meebhoomi', 'land', 'records', 'portal'],
        keywordsTelugu: ['మీభూమి', 'భూమి', 'రికార్డులు'],
        relatedPortalId: 'meebhoomi',
        isPopular: true,
      ),
      FAQItem(
        id: 'faq_2',
        question: 'Who is eligible for PM Kisan?',
        questionTelugu: 'పిఎం కిసాన్‌కు ఎవరు అర్హులు?',
        answer:
            'All landholding farmer families are eligible for PM Kisan. However, government employees, income tax payers, professionals (doctors, lawyers, etc.), and those receiving pension above ₹10,000/month are not eligible.',
        answerTelugu:
            'అన్ని భూమి యజమాన రైతు కుటుంబాలు పిఎం కిసాన్‌కు అర్హులు. అయినప్పటికీ, ప్రభుత్వ ఉద్యోగులు, ఆదాయపు పన్ను చెల్లింపుదారులు, వృత్తి నిపుణులు (డాక్టర్లు, లాయర్లు మొదలైనవి), మరియు నెలకు ₹10,000 కంటే ఎక్కువ పెన్షన్ పొందుతున్న వారు అర్హులు కాదు.',
        category: 'schemes',
        keywords: ['pm kisan', 'eligible', 'eligibility', 'benefit', 'farmer'],
        keywordsTelugu: ['పిఎం కిసాన్', 'అర్హత', 'రైతు'],
        relatedPortalId: 'pmkisan',
        isPopular: true,
      ),
      FAQItem(
        id: 'faq_3',
        question: 'How much money do farmers get under PM Kisan?',
        questionTelugu: 'పిఎం కిసాన్ కింద రైతులకు ఎంత డబ్బు వస్తుంది?',
        answer:
            'Eligible farmers receive ₹6,000 per year under PM Kisan, paid in 3 equal installments of ₹2,000 each. The money is directly transferred to their bank accounts.',
        answerTelugu:
            'అర్హులైన రైతులు పిఎం కిసాన్ కింద సంవత్సరానికి ₹6,000 పొందుతారు, ఒక్కొక్కటి ₹2,000 చొప్పున 3 సమాన వాయిదాలలో చెల్లించబడుతుంది. డబ్బు నేరుగా వారి బ్యాంక్ ఖాతాలకు బదిలీ చేయబడుతుంది.',
        category: 'schemes',
        keywords: [
          'pm kisan',
          'money',
          'amount',
          '6000',
          'installment',
          'payment'
        ],
        keywordsTelugu: ['పిఎం కిసాన్', 'డబ్బు', 'మొత్తం', 'వాయిదా'],
        relatedPortalId: 'pmkisan',
        isPopular: true,
      ),
      FAQItem(
        id: 'faq_4',
        question: 'What is ROR-1B?',
        questionTelugu: 'ఆర్‌ఓఆర్-1బి అంటే ఏమిటి?',
        answer:
            'ROR-1B (Record of Rights 1B) is an official land ownership document showing legal rights, survey details, encumbrances, and ownership history of a piece of land. It is available on Meebhoomi portal.',
        answerTelugu:
            'ఆర్‌ఓఆర్-1బి (హక్కుల రికార్డు 1బి) అనేది ఒక భూమి ముక్క యొక్క చట్టపరమైన హక్కులు, సర్వే వివరాలు, ఎంకంబరెన్స్‌లు మరియు యాజమాన్య చరిత్రను చూపించే అధికారిక భూమి యాజమాన్య పత్రం. ఇది మీభూమి పోర్టల్‌లో అందుబాటులో ఉంది.',
        category: 'land_records',
        keywords: ['ror', '1b', 'record', 'rights', 'ownership', 'encumbrance'],
        keywordsTelugu: ['ఆర్‌ఓఆర్', 'హక్కులు', 'యాజమాన్యం'],
        relatedPortalId: 'meebhoomi',
        isPopular: true,
      ),
      FAQItem(
        id: 'faq_5',
        question: 'What is PMFBY?',
        questionTelugu: 'PMFBY అంటే ఏమిటి?',
        answer:
            'PMFBY (Pradhan Mantri Fasal Bima Yojana) is a crop insurance scheme that protects farmers against crop loss due to natural calamities, pests, and diseases. Farmers pay a small premium and get compensation for crop damage.',
        answerTelugu:
            'PMFBY (ప్రధానమంత్రి ఫసల్ బీమా యోజన) అనేది ప్రకృతి విపత్తులు, చీడపీడలు మరియు వ్యాధుల వల్ల పంట నష్టానికి వ్యతిరేకంగా రైతులను రక్షించే పంట బీమా పథకం. రైతులు చిన్న ప్రీమియం చెల్లించి పంట నష్టానికి పరిహారం పొందుతారు.',
        category: 'schemes',
        keywords: ['pmfby', 'crop', 'insurance', 'fasal', 'bima'],
        keywordsTelugu: ['PMFBY', 'పంట', 'బీమా'],
        relatedPortalId: 'pmfby',
        isPopular: true,
      ),
    ];
  }

  /// Get default schemes
  List<GovernmentScheme> _getDefaultSchemes() {
    return [
      GovernmentScheme(
        id: 'scheme_pmkisan',
        name: 'PM Kisan Samman Nidhi',
        nameTelugu: 'పిఎం కిసాన్ సమ్మాన్ నిధి',
        description:
            'Financial assistance of ₹6000 per year to small and marginal farmers',
        descriptionTelugu:
            'చిన్న మరియు ఉపాంత రైతులకు సంవత్సరానికి ₹6000 ఆర్థిక సహాయం',
        portalId: 'pmkisan',
        eligibilityCriteria: [
          EligibilityCriteria(
            id: 'ec_1',
            criteriaType: 'land_ownership',
            question: 'Do you own agricultural land?',
            questionTelugu: 'మీకు వ్యవసాయ భూమి ఉందా?',
            comparisonOperator: 'true',
            requiredValue: true,
          ),
          EligibilityCriteria(
            id: 'ec_2',
            criteriaType: 'government_employee',
            question: 'Are you a government employee?',
            questionTelugu: 'మీరు ప్రభుత్వ ఉద్యోగా?',
            comparisonOperator: 'false',
            requiredValue: false,
          ),
          EligibilityCriteria(
            id: 'ec_3',
            criteriaType: 'income_tax',
            question: 'Do you pay income tax?',
            questionTelugu: 'మీరు ఆదాయపు పన్ను చెల్లిస్తారా?',
            comparisonOperator: 'false',
            requiredValue: false,
          ),
        ],
        benefits: [
          '₹6000 per year in 3 installments',
          'Direct bank transfer',
          'No middlemen involved',
        ],
        benefitsTelugu: [
          '3 వాయిదాలలో సంవత్సరానికి ₹6000',
          'నేరుగా బ్యాంక్ బదిలీ',
          'మధ్యవర్తులు లేరు',
        ],
        requiredDocuments: [
          'Aadhaar Card',
          'Bank Account Details',
          'Land Documents'
        ],
        requiredDocumentsTelugu: [
          'ఆధార్ కార్డు',
          'బ్యాంక్ ఖాతా వివరాలు',
          'భూమి పత్రాలు'
        ],
        applicationProcess:
            'Apply online at pmkisan.gov.in or through CSC centers',
        applicationProcessTelugu:
            'pmkisan.gov.in లో ఆన్‌లైన్‌లో లేదా CSC కేంద్రాల ద్వారా దరఖాస్తు చేయండి',
        helplineNumber: '155261',
        category: 'subsidy',
      ),
      GovernmentScheme(
        id: 'scheme_pmfby',
        name: 'PMFBY - Crop Insurance',
        nameTelugu: 'PMFBY - పంట బీమా',
        description:
            'Crop insurance scheme protecting farmers against natural calamities',
        descriptionTelugu:
            'ప్రకృతి విపత్తులకు వ్యతిరేకంగా రైతులను రక్షించే పంట బీమా పథకం',
        portalId: 'pmfby',
        eligibilityCriteria: [
          EligibilityCriteria(
            id: 'ec_pmfby_1',
            criteriaType: 'farmer',
            question: 'Are you a farmer growing crops?',
            questionTelugu: 'మీరు పంటలు పండించే రైతా?',
            comparisonOperator: 'true',
            requiredValue: true,
          ),
        ],
        benefits: [
          'Protection against crop failure',
          'Low premium rates',
          'Quick claim settlement',
        ],
        benefitsTelugu: [
          'పంట వైఫల్యానికి వ్యతిరేకంగా రక్షణ',
          'తక్కువ ప్రీమియం రేట్లు',
          'త్వరిత క్లెయిమ్ సెటిల్‌మెంట్',
        ],
        requiredDocuments: [
          'Land documents',
          'Bank details',
          'Aadhaar Card',
          'Sowing certificate'
        ],
        requiredDocumentsTelugu: [
          'భూమి పత్రాలు',
          'బ్యాంక్ వివరాలు',
          'ఆధార్ కార్డు',
          'విత్తడం సర్టిఫికేట్'
        ],
        applicationProcess: 'Through banks or CSC centers or pmfby.gov.in',
        applicationProcessTelugu:
            'బ్యాంకులు లేదా CSC కేంద్రాల ద్వారా లేదా pmfby.gov.in',
        helplineNumber: '1800-180-1111',
        category: 'insurance',
      ),
    ];
  }

  /// Get default alerts
  List<SeasonalAlert> _getDefaultAlerts() {
    final now = DateTime.now();
    return [
      SeasonalAlert(
        id: 'alert_kharif_insurance',
        title: 'Kharif Crop Insurance Enrollment',
        titleTelugu: 'ఖరీఫ్ పంట బీమా నమోదు',
        description:
            'Last date for Kharif crop insurance enrollment is approaching. Enroll before July 31.',
        descriptionTelugu:
            'ఖరీఫ్ పంట బీమా నమోదుకు చివరి తేదీ సమీపిస్తోంది. జూలై 31 లోపు నమోదు చేసుకోండి.',
        alertType: 'insurance',
        season: 'kharif',
        startDate: DateTime(now.year, 6, 1),
        endDate: DateTime(now.year, 7, 31),
        relatedSchemeId: 'scheme_pmfby',
        priority: 'high',
      ),
      SeasonalAlert(
        id: 'alert_kharif_sowing',
        title: 'Kharif Sowing Season',
        titleTelugu: 'ఖరీఫ్ విత్తన సీజన్',
        description:
            'Kharif sowing season is here. Prepare your fields and select appropriate crops.',
        descriptionTelugu:
            'ఖరీఫ్ విత్తన సీజన్ వచ్చింది. మీ పొలాలను సిద్ధం చేసుకోండి మరియు సరైన పంటలను ఎంచుకోండి.',
        alertType: 'sowing',
        season: 'kharif',
        startDate: DateTime(now.year, 6, 1),
        endDate: DateTime(now.year, 8, 15),
        priority: 'medium',
      ),
      SeasonalAlert(
        id: 'alert_rabi_sowing',
        title: 'Rabi Sowing Season',
        titleTelugu: 'రబీ విత్తన సీజన్',
        description:
            'Rabi season is starting. Plan your wheat, gram, and other rabi crops.',
        descriptionTelugu:
            'రబీ సీజన్ ప్రారంభమవుతోంది. గోధుమలు, శెనగలు మరియు ఇతర రబీ పంటలను ప్లాన్ చేయండి.',
        alertType: 'sowing',
        season: 'rabi',
        startDate: DateTime(now.year, 10, 15),
        endDate: DateTime(now.year, 12, 15),
        priority: 'medium',
      ),
    ];
  }

  /// Get default crop advisories
  List<CropAdvisory> _getDefaultCropAdvisories() {
    return [
      CropAdvisory(
        id: 'crop_rice',
        cropName: 'Rice (Paddy)',
        cropNameTelugu: 'వరి',
        season: 'kharif',
        landType: 'wet',
        waterRequirement: 'high',
        sowingPeriod: 'June - July',
        sowingPeriodTelugu: 'జూన్ - జూలై',
        harvestPeriod: 'November - December',
        harvestPeriodTelugu: 'నవంబర్ - డిసెంబర్',
        suitableDistricts: [
          'East Godavari',
          'West Godavari',
          'Krishna',
          'Guntur'
        ],
        relatedSchemes: ['scheme_pmfby', 'scheme_pmkisan'],
        description:
            'Rice is best suited for areas with good water availability. Requires 150-200cm rainfall.',
        descriptionTelugu:
            'వరి మంచి నీటి లభ్యత ఉన్న ప్రాంతాలకు ఉత్తమం. 150-200cm వర్షపాతం అవసరం.',
      ),
      CropAdvisory(
        id: 'crop_cotton',
        cropName: 'Cotton',
        cropNameTelugu: 'పత్తి',
        season: 'kharif',
        landType: 'dry',
        waterRequirement: 'medium',
        sowingPeriod: 'May - June',
        sowingPeriodTelugu: 'మే - జూన్',
        harvestPeriod: 'October - January',
        harvestPeriodTelugu: 'అక్టోబర్ - జనవరి',
        suitableDistricts: ['Guntur', 'Kurnool', 'Prakasam', 'Anantapur'],
        relatedSchemes: ['scheme_pmfby', 'scheme_pmkisan'],
        description:
            'Cotton grows well in black soil and requires moderate water. Good for dry land farming.',
        descriptionTelugu:
            'పత్తి నల్ల నేలలో బాగా పెరుగుతుంది మరియు మితమైన నీరు అవసరం. డ్రై ల్యాండ్ వ్యవసాయానికి మంచిది.',
      ),
      CropAdvisory(
        id: 'crop_groundnut',
        cropName: 'Groundnut',
        cropNameTelugu: 'వేరుశెనగ',
        season: 'kharif',
        landType: 'dry',
        waterRequirement: 'low',
        sowingPeriod: 'June - July',
        sowingPeriodTelugu: 'జూన్ - జూలై',
        harvestPeriod: 'October - November',
        harvestPeriodTelugu: 'అక్టోబర్ - నవంబర్',
        suitableDistricts: ['Anantapur', 'Kurnool', 'Chittoor', 'YSR Kadapa'],
        relatedSchemes: ['scheme_pmfby', 'scheme_pmkisan'],
        description:
            'Groundnut is ideal for sandy loam soil and rain-fed areas. Drought tolerant crop.',
        descriptionTelugu:
            'వేరుశెనగ ఇసుక లోమ్ నేల మరియు వర్షాధారిత ప్రాంతాలకు ఆదర్శం. కరువును తట్టుకునే పంట.',
      ),
    ];
  }
}
