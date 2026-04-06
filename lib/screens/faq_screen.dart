/// FAQ Knowledge Base Screen
/// Searchable frequently asked questions
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chatbot_models.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class FAQScreen extends StatefulWidget {
  final String? initialCategory;

  const FAQScreen({super.key, this.initialCategory});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _searchQuery = '';
  List<FAQItem> _allFAQs = [];

  @override
  void initState() {
    super.initState();
    _loadFAQs();
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadFAQs() {
    // Comprehensive FAQ database
    _allFAQs = [
      // Meebhoomi Portal FAQs
      FAQItem(
        id: 'faq_1',
        category: 'meebhoomi',
        question: 'What is Meebhoomi portal?',
        questionTelugu: 'మీభూమి పోర్టల్ అంటే ఏమిటి?',
        answer:
            'Meebhoomi is the official land records portal of Andhra Pradesh government. It provides access to land records, including Adangal, ROR-1B, and Pattadar Passbook details. You can search your land records using survey number, Aadhaar, or village details.',
        answerTelugu:
            'మీభూమి అనేది ఆంధ్రప్రదేశ్ ప్రభుత్వ అధికారిక భూమి రికార్డుల పోర్టల్. ఇది అడంగల్, ROR-1B మరియు పట్టాదార్ పాస్‌బుక్ వివరాలతో సహా భూమి రికార్డులకు యాక్సెస్ ను అందిస్తుంది. మీరు సర్వే నంబర్, ఆధార్ లేదా గ్రామ వివరాలను ఉపయోగించి మీ భూమి రికార్డులను శోధించవచ్చు.',
        relatedLinks: ['https://meebhoomi.ap.gov.in'],
        tags: ['land', 'records', 'adangal', 'ror', 'passbook'],
      ),
      FAQItem(
        id: 'faq_2',
        category: 'meebhoomi',
        question: 'How to check land records online on Meebhoomi?',
        questionTelugu:
            'మీభూమిలో భూమి రికార్డులను ఆన్‌లైన్‌లో ఎలా తనిఖీ చేయాలి?',
        answer:
            '1. Visit meebhoomi.ap.gov.in\n2. Click on "Land Details" or "Adangal"\n3. Select your District, Mandal, and Village\n4. Enter Survey Number or Pattadar Name\n5. Click Search to view your land records\n6. You can also download or print the records',
        answerTelugu:
            '1. meebhoomi.ap.gov.in ను సందర్శించండి\n2. "Land Details" లేదా "Adangal" పై క్లిక్ చేయండి\n3. మీ జిల్లా, మండలం మరియు గ్రామాన్ని ఎంచుకోండి\n4. సర్వే నంబర్ లేదా పట్టాదార్ పేరు నమోదు చేయండి\n5. మీ భూమి రికార్డులను వీక్షించడానికి శోధన క్లిక్ చేయండి\n6. మీరు రికార్డులను డౌన్‌లోడ్ లేదా ప్రింట్ కూడా చేయవచ్చు',
        relatedLinks: ['https://meebhoomi.ap.gov.in'],
        tags: ['how-to', 'online', 'check', 'land', 'records'],
      ),
      FAQItem(
        id: 'faq_3',
        category: 'meebhoomi',
        question: 'What is Adangal (Li) in Meebhoomi?',
        questionTelugu: 'మీభూమిలో అడంగల్ (Li) అంటే ఏమిటి?',
        answer:
            'Adangal (also called Li) is the village account register that contains crop-wise and landowner-wise details. It shows the extent of land, type of ownership, crops grown, and cultivation details. It is maintained at the village level by the Revenue department.',
        answerTelugu:
            'అడంగల్ (Li అని కూడా పిలుస్తారు) అనేది పంట-వారీగా మరియు భూ యజమాని-వారీగా వివరాలను కలిగి ఉన్న గ్రామ ఖాతా రిజిస్టర్. ఇది భూమి విస్తీర్ణం, యాజమాన్య రకం, పండించిన పంటలు మరియు సాగు వివరాలను చూపిస్తుంది. ఇది రెవెన్యూ విభాగం ద్వారా గ్రామ స్థాయిలో నిర్వహించబడుతుంది.',
        relatedLinks: ['https://meebhoomi.ap.gov.in'],
        tags: ['adangal', 'li', 'village', 'register'],
      ),
      FAQItem(
        id: 'faq_4',
        category: 'meebhoomi',
        question: 'What is ROR-1B in land records?',
        questionTelugu: 'భూమి రికార్డులలో ROR-1B అంటే ఏమిటి?',
        answer:
            'ROR-1B (Record of Rights-1B) is a document that contains ownership details of agricultural land. It includes survey number, extent, classification of land, and ownership particulars. This is an important document for proving land ownership.',
        answerTelugu:
            'ROR-1B (హక్కుల రికార్డు-1B) అనేది వ్యవసాయ భూమి యాజమాన్య వివరాలను కలిగి ఉన్న పత్రం. ఇందులో సర్వే నంబర్, విస్తీర్ణం, భూమి వర్గీకరణ మరియు యాజమాన్య వివరాలు ఉంటాయి. భూమి యాజమాన్యాన్ని నిరూపించడానికి ఇది ముఖ్యమైన పత్రం.',
        relatedLinks: ['https://meebhoomi.ap.gov.in'],
        tags: ['ror', '1b', 'ownership', 'rights'],
      ),

      // PM Kisan FAQs
      FAQItem(
        id: 'faq_5',
        category: 'pm_kisan',
        question: 'What is PM Kisan Samman Nidhi Yojana?',
        questionTelugu: 'PM కిసాన్ సమ్మాన్ నిధి యోజన అంటే ఏమిటి?',
        answer:
            'PM Kisan is a government scheme that provides income support of Rs 6,000 per year to all landholding farmer families across India. The amount is released in three equal installments of Rs 2,000 each directly into the bank accounts of farmers.',
        answerTelugu:
            'PM కిసాన్ అనేది భారతదేశం అంతటా అన్ని భూమి కలిగిన రైతు కుటుంబాలకు సంవత్సరానికి రూ.6,000 ఆదాయ సహాయాన్ని అందించే ప్రభుత్వ పథకం. ఈ మొత్తం రైతుల బ్యాంక్ ఖాతాలలోకి నేరుగా ప్రతి రూ.2,000 చొప్పున మూడు సమాన విడతలలో విడుదల చేయబడుతుంది.',
        relatedLinks: ['https://pmkisan.gov.in'],
        tags: ['pm', 'kisan', 'scheme', 'support', 'income'],
      ),
      FAQItem(
        id: 'faq_6',
        category: 'pm_kisan',
        question: 'Who is eligible for PM Kisan?',
        questionTelugu: 'PM కిసాన్‌కు ఎవరు అర్హులు?',
        answer:
            'All landholding farmer families are eligible except:\n• Constitutional post holders\n• Serving or retired government employees (with pension > Rs.10,000)\n• Income Tax payers\n• Professionals like doctors, engineers, lawyers, CAs\n• Institutional landholders',
        answerTelugu:
            'కింది వారు మినహా అన్ని భూమి కలిగిన రైతు కుటుంబాలు అర్హులు:\n• రాజ్యాంగ పదవీదారులు\n• సేవలో ఉన్న లేదా పదవీ విరమణ పొందిన ప్రభుత్వ ఉద్యోగులు (పెన్షన్ > రూ.10,000)\n• ఆదాయపు పన్ను చెల్లింపుదారులు\n• డాక్టర్లు, ఇంజనీర్లు, లాయర్లు, CAs వంటి నిపుణులు\n• సంస్థాగత భూ హక్కుదారులు',
        relatedLinks: ['https://pmkisan.gov.in'],
        tags: ['eligibility', 'criteria', 'who', 'can', 'apply'],
      ),
      FAQItem(
        id: 'faq_7',
        category: 'pm_kisan',
        question: 'How to register for PM Kisan?',
        questionTelugu: 'PM కిసాన్ కోసం ఎలా నమోదు చేసుకోవాలి?',
        answer:
            '1. Visit pmkisan.gov.in or CSC center\n2. Click "New Farmer Registration"\n3. Enter Aadhaar Number\n4. Fill in personal and land details\n5. Upload required documents\n6. Submit and get registration number\n7. Track status online',
        answerTelugu:
            '1. pmkisan.gov.in లేదా CSC కేంద్రాన్ని సందర్శించండి\n2. "New Farmer Registration" పై క్లిక్ చేయండి\n3. ఆధార్ నంబర్ నమోదు చేయండి\n4. వ్యక్తిగత మరియు భూమి వివరాలను నింపండి\n5. అవసరమైన పత్రాలను అప్‌లోడ్ చేయండి\n6. సబ్మిట్ చేసి రిజిస్ట్రేషన్ నంబర్ పొందండి\n7. స్థితిని ఆన్‌లైన్‌లో ట్రాక్ చేయండి',
        relatedLinks: ['https://pmkisan.gov.in/RegistrationForm.aspx'],
        tags: ['register', 'apply', 'new', 'farmer'],
      ),
      FAQItem(
        id: 'faq_8',
        category: 'pm_kisan',
        question: 'What documents are required for PM Kisan registration?',
        questionTelugu: 'PM కిసాన్ నమోదుకు ఏ పత్రాలు అవసరం?',
        answer:
            '• Aadhaar Card (mandatory)\n• Land Records (Pahani, Pattadar Passbook, ROR)\n• Bank Account (linked to Aadhaar)\n• Mobile Number\n• Caste Certificate (if applicable)',
        answerTelugu:
            '• ఆధార్ కార్డు (తప్పనిసరి)\n• భూమి రికార్డులు (పహాణి, పట్టాదార్ పాస్‌బుక్, ROR)\n• బ్యాంక్ ఖాతా (ఆధార్‌తో లింక్ చేయబడింది)\n• మొబైల్ నంబర్\n• కుల ధృవీకరణ పత్రం (వర్తిస్తే)',
        relatedLinks: ['https://pmkisan.gov.in'],
        tags: ['documents', 'required', 'aadhaar', 'land', 'records'],
      ),
      FAQItem(
        id: 'faq_9',
        category: 'pm_kisan',
        question: 'How to check PM Kisan payment status?',
        questionTelugu: 'PM కిసాన్ చెల్లింపు స్థితిని ఎలా తనిఖీ చేయాలి?',
        answer:
            '1. Visit pmkisan.gov.in\n2. Click on "Beneficiary Status"\n3. Enter Aadhaar Number, Mobile, or Account Number\n4. Click "Get Data"\n5. View payment history and status',
        answerTelugu:
            '1. pmkisan.gov.in సందర్శించండి\n2. "Beneficiary Status" పై క్లిక్ చేయండి\n3. ఆధార్ నంబర్, మొబైల్ లేదా ఖాతా నంబర్ నమోదు చేయండి\n4. "Get Data" క్లిక్ చేయండి\n5. చెల్లింపు చరిత్ర మరియు స్థితిని చూడండి',
        relatedLinks: ['https://pmkisan.gov.in/BeneficiaryStatus.aspx'],
        tags: ['status', 'payment', 'check', 'beneficiary'],
      ),

      // PMFBY FAQs
      FAQItem(
        id: 'faq_10',
        category: 'pmfby',
        question: 'What is Pradhan Mantri Fasal Bima Yojana (PMFBY)?',
        questionTelugu: 'ప్రధాన్ మంత్రి ఫసల్ బీమా యోజన (PMFBY) అంటే ఏమిటి?',
        answer:
            'PMFBY is a government crop insurance scheme that provides financial protection to farmers against crop loss due to natural calamities, pests, and diseases. Farmers pay a nominal premium (1.5% for Rabi, 2% for Kharif, 5% for horticulture) and get coverage for the full sum insured.',
        answerTelugu:
            'PMFBY అనేది ప్రకృతి విపత్తులు, తెగుళ్ళు మరియు వ్యాధుల వల్ల పంట నష్టానికి రైతులకు ఆర్థిక రక్షణ కల్పించే ప్రభుత్వ పంట బీమా పథకం. రైతులు నామమాత్ర ప్రీమియం (రబీకి 1.5%, ఖరీఫ్‌కు 2%, హార్టికల్చర్‌కు 5%) చెల్లించి బీమా చేసిన మొత్తం సొమ్ముకు కవరేజ్ పొందుతారు.',
        relatedLinks: ['https://pmfby.gov.in'],
        tags: ['crop', 'insurance', 'pmfby', 'protection'],
      ),
      FAQItem(
        id: 'faq_11',
        category: 'pmfby',
        question: 'How to apply for crop insurance under PMFBY?',
        questionTelugu: 'PMFBY కింద పంట బీమాకు ఎలా దరఖాస్తు చేయాలి?',
        answer:
            '1. Visit pmfby.gov.in or CSC center\n2. Register as a farmer\n3. Select your crop and season\n4. Enter land and bank details\n5. Pay the premium amount\n6. Get insurance policy number',
        answerTelugu:
            '1. pmfby.gov.in లేదా CSC కేంద్రాన్ని సందర్శించండి\n2. రైతుగా నమోదు చేసుకోండి\n3. మీ పంట మరియు సీజన్‌ను ఎంచుకోండి\n4. భూమి మరియు బ్యాంక్ వివరాలను నమోదు చేయండి\n5. ప్రీమియం మొత్తం చెల్లించండి\n6. బీమా పాలసీ నంబర్ పొందండి',
        relatedLinks: ['https://pmfby.gov.in'],
        tags: ['apply', 'enroll', 'insurance', 'crop'],
      ),
      FAQItem(
        id: 'faq_12',
        category: 'pmfby',
        question: 'How to file a crop loss claim in PMFBY?',
        questionTelugu: 'PMFBYలో పంట నష్ట క్లెయిమ్ ఎలా దాఖలు చేయాలి?',
        answer:
            '1. Report crop loss within 72 hours of damage\n2. Call toll-free number 1800-180-1551\n3. Or use PMFBY app or portal\n4. Provide policy number and crop damage details\n5. Submit photos of damaged crops\n6. Survey team will assess the damage',
        answerTelugu:
            '1. నష్టం జరిగిన 72 గంటల్లోపు పంట నష్టం నివేదించండి\n2. టోల్-ఫ్రీ నంబర్ 1800-180-1551 కు కాల్ చేయండి\n3. లేదా PMFBY యాప్ లేదా పోర్టల్ ఉపయోగించండి\n4. పాలసీ నంబర్ మరియు పంట నష్టం వివరాలు అందించండి\n5. దెబ్బతిన్న పంటల ఫోటోలు సబ్మిట్ చేయండి\n6. సర్వే బృందం నష్టాన్ని అంచనా వేస్తుంది',
        relatedLinks: ['https://pmfby.gov.in'],
        tags: ['claim', 'loss', 'damage', 'report'],
      ),

      // Dharani Portal FAQs
      FAQItem(
        id: 'faq_13',
        category: 'dharani',
        question: 'What is Dharani portal?',
        questionTelugu: 'ధరణి పోర్టల్ అంటే ఏమిటి?',
        answer:
            'Dharani is the integrated land records management portal of Telangana. It provides services for land registration, mutation, and record viewing. Similar services are being developed for Andhra Pradesh through Dharani integration.',
        answerTelugu:
            'ధరణి అనేది తెలంగాణ యొక్క సమగ్ర భూమి రికార్డుల నిర్వహణ పోర్టల్. ఇది భూమి నమోదు, మ్యుటేషన్ మరియు రికార్డు వీక్షణ కోసం సేవలను అందిస్తుంది. ధరణి ఏకీకరణ ద్వారా ఆంధ్రప్రదేశ్ కోసం ఇలాంటి సేవలు అభివృద్ధి చేయబడుతున్నాయి.',
        relatedLinks: ['https://dharani.telangana.gov.in'],
        tags: ['dharani', 'telangana', 'registration', 'mutation'],
      ),

      // General FAQs
      FAQItem(
        id: 'faq_14',
        category: 'general',
        question: 'What is a survey number?',
        questionTelugu: 'సర్వే నంబర్ అంటే ఏమిటి?',
        answer:
            'A survey number is a unique identification number assigned to each piece of land during land survey. It helps identify the exact location and boundaries of a land parcel. Survey numbers are essential for all land-related transactions and records.',
        answerTelugu:
            'సర్వే నంబర్ అనేది భూమి సర్వే సమయంలో ప్రతి భూమి ముక్కకు కేటాయించిన ఏకైక గుర్తింపు సంఖ్య. ఇది భూమి పార్సెల్ యొక్క ఖచ్చితమైన స్థానం మరియు సరిహద్దులను గుర్తించడంలో సహాయపడుతుంది. అన్ని భూమి-సంబంధిత లావాదేవీలు మరియు రికార్డులకు సర్వే నంబర్లు అవసరం.',
        relatedLinks: [],
        tags: ['survey', 'number', 'land', 'identification'],
      ),
      FAQItem(
        id: 'faq_15',
        category: 'general',
        question: 'How to get Pattadar Passbook?',
        questionTelugu: 'పట్టాదార్ పాస్‌బుక్ ఎలా పొందాలి?',
        answer:
            'You can get Pattadar Passbook through:\n1. Meeseva centers\n2. MRO (Mandal Revenue Office)\n3. Applying online through e-Dharani portal\n4. Grama Sachivalayam\n\nDocuments needed: Aadhaar, existing land records, sale deed (if purchased)',
        answerTelugu:
            'మీరు పట్టాదార్ పాస్‌బుక్ ను ఈ క్రింది విధంగా పొందవచ్చు:\n1. మీసేవ కేంద్రాలు\n2. MRO (మండల రెవెన్యూ కార్యాలయం)\n3. e-ధరణి పోర్టల్ ద్వారా ఆన్‌లైన్‌లో దరఖాస్తు చేయడం\n4. గ్రామ సచివాలయం\n\nఅవసరమైన పత్రాలు: ఆధార్, ఇప్పటికే ఉన్న భూమి రికార్డులు, విక్రయ పత్రం (కొనుగోలు చేసినట్లయితే)',
        relatedLinks: ['https://meebhoomi.ap.gov.in'],
        tags: ['passbook', 'pattadar', 'get', 'apply'],
      ),
      FAQItem(
        id: 'faq_16',
        category: 'general',
        question: 'What is land mutation and how to apply?',
        questionTelugu: 'భూమి మ్యుటేషన్ అంటే ఏమిటి మరియు ఎలా దరఖాస్తు చేయాలి?',
        answer:
            'Land mutation is the process of transferring land ownership in government records after purchase, inheritance, or gift. To apply:\n1. Visit MRO or Meeseva center\n2. Submit mutation application\n3. Attach sale deed/death certificate/gift deed\n4. Pay fees and get acknowledgment\n5. Track status online',
        answerTelugu:
            'భూమి మ్యుటేషన్ అనేది కొనుగోలు, వారసత్వం లేదా బహుమతి తర్వాత ప్రభుత్వ రికార్డులలో భూమి యాజమాన్యాన్ని బదిలీ చేసే ప్రక్రియ. దరఖాస్తు చేయడానికి:\n1. MRO లేదా మీసేవ కేంద్రాన్ని సందర్శించండి\n2. మ్యుటేషన్ దరఖాస్తును సమర్పించండి\n3. విక్రయ పత్రం/మరణ ధృవీకరణ పత్రం/గిఫ్ట్ డీడ్ జతచేయండి\n4. ఫీజులు చెల్లించి రసీదు పొందండి\n5. స్థితిని ఆన్‌లైన్‌లో ట్రాక్ చేయండి',
        relatedLinks: [],
        tags: ['mutation', 'transfer', 'ownership', 'apply'],
      ),
      FAQItem(
        id: 'faq_17',
        category: 'general',
        question: 'Important helpline numbers for farmers',
        questionTelugu: 'రైతులకు ముఖ్యమైన హెల్ప్‌లైన్ నంబర్లు',
        answer:
            '• Kisan Call Center: 1800-180-1551 (Toll-free)\n• PM Kisan Helpline: 155261\n• PMFBY: 1800-180-1551\n• Meebhoomi: 1800-425-4440\n• Agriculture Dept AP: 0863-2340-999\n• Grama Sachivalayam: 1902',
        answerTelugu:
            '• కిసాన్ కాల్ సెంటర్: 1800-180-1551 (టోల్-ఫ్రీ)\n• PM కిసాన్ హెల్ప్‌లైన్: 155261\n• PMFBY: 1800-180-1551\n• మీభూమి: 1800-425-4440\n• వ్యవసాయ విభాగం AP: 0863-2340-999\n• గ్రామ సచివాలయం: 1902',
        relatedLinks: [],
        tags: ['helpline', 'numbers', 'contact', 'toll-free'],
      ),
      FAQItem(
        id: 'faq_18',
        category: 'general',
        question: 'What is CSC (Common Service Center)?',
        questionTelugu: 'CSC (కామన్ సర్వీస్ సెంటర్) అంటే ఏమిటి?',
        answer:
            'CSC (Common Service Center) is a government-authorized center that provides various digital services to citizens in rural areas. Services include:\n• Aadhaar enrollment/update\n• PM Kisan registration\n• PMFBY enrollment\n• Banking services\n• Utility bill payments\n• Government certificate applications',
        answerTelugu:
            'CSC (కామన్ సర్వీస్ సెంటర్) అనేది గ్రామీణ ప్రాంతాల్లో పౌరులకు వివిధ డిజిటల్ సేవలను అందించే ప్రభుత్వ అధీకృత కేంద్రం. సేవలలో ఇవి ఉన్నాయి:\n• ఆధార్ నమోదు/అప్‌డేట్\n• PM కిసాన్ రిజిస్ట్రేషన్\n• PMFBY నమోదు\n• బ్యాంకింగ్ సేవలు\n• యుటిలిటీ బిల్ చెల్లింపులు\n• ప్రభుత్వ ధృవీకరణ పత్రం దరఖాస్తులు',
        relatedLinks: ['https://csc.gov.in'],
        tags: ['csc', 'center', 'services', 'rural'],
      ),
    ];
  }

  List<FAQItem> get _filteredFAQs {
    return _allFAQs.where((faq) {
      // Category filter
      if (_selectedCategory != 'all' && faq.category != _selectedCategory) {
        return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return faq.question.toLowerCase().contains(query) ||
            faq.questionTelugu.toLowerCase().contains(query) ||
            faq.answer.toLowerCase().contains(query) ||
            faq.answerTelugu.toLowerCase().contains(query) ||
            faq.tags.any((tag) => tag.toLowerCase().contains(query));
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final isEnglish = languageService.currentLanguageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEnglish ? 'FAQ & Help' : 'తరచుగా అడిగే ప్రశ్నలు & సహాయం'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.primaryGreen.withOpacity(0.05),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: isEnglish
                        ? 'Search FAQs...'
                        : 'తరచుగా అడిగే ప్రశ్నలు శోధించండి...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),

              // Category Filter
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryChip('all', isEnglish ? 'All' : 'అన్నీ'),
                    _buildCategoryChip(
                        'meebhoomi', isEnglish ? 'Meebhoomi' : 'మీభూమి'),
                    _buildCategoryChip(
                        'pm_kisan', isEnglish ? 'PM Kisan' : 'PM కిసాన్'),
                    _buildCategoryChip('pmfby', 'PMFBY'),
                    _buildCategoryChip(
                        'dharani', isEnglish ? 'Dharani' : 'ధరణి'),
                    _buildCategoryChip(
                        'general', isEnglish ? 'General' : 'సాధారణ'),
                  ],
                ),
              ),

              // FAQ List
              Expanded(
                child: _filteredFAQs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              isEnglish
                                  ? 'No FAQs found'
                                  : 'తరచుగా అడిగే ప్రశ్నలు కనుగొనబడలేదు',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredFAQs.length,
                        itemBuilder: (context, index) {
                          return _buildFAQCard(_filteredFAQs[index], isEnglish);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String value, String label) {
    final isSelected = _selectedCategory == value;

    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = value;
          });
        },
        backgroundColor: Colors.grey[200],
        selectedColor: AppColors.primaryGreen.withOpacity(0.2),
        checkmarkColor: AppColors.primaryGreen,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryGreen : Colors.grey[700],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildFAQCard(FAQItem faq, bool isEnglish) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getCategoryIcon(faq.category),
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
          title: Text(
            isEnglish
                ? faq.question
                : (faq.questionTelugu.isNotEmpty
                    ? faq.questionTelugu
                    : faq.question),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          children: [
            const Divider(),
            const SizedBox(height: 8),
            Text(
              isEnglish
                  ? faq.answer
                  : (faq.answerTelugu.isNotEmpty
                      ? faq.answerTelugu
                      : faq.answer),
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (faq.relatedLinks.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: faq.relatedLinks.map((link) {
                  return InkWell(
                    onTap: () {
                      // Would launch URL in production
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEnglish ? 'Visit: $link' : 'సందర్శించండి: $link',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.link,
                            size: 14,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getShortLink(link),
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'meebhoomi':
        return Icons.landscape;
      case 'pm_kisan':
        return Icons.agriculture;
      case 'pmfby':
        return Icons.security;
      case 'dharani':
        return Icons.article;
      case 'general':
        return Icons.help_outline;
      default:
        return Icons.help;
    }
  }

  String _getShortLink(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (e) {
      return url;
    }
  }
}
