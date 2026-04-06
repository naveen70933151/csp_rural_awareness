import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

/// Non-Agriculture Services Screen
/// Groups all non-agriculture portals: CDMA, Registration, Tax services etc.
class NonAgricultureServicesScreen extends StatefulWidget {
  const NonAgricultureServicesScreen({super.key});

  @override
  State<NonAgricultureServicesScreen> createState() =>
      _NonAgricultureServicesScreenState();
}

class _NonAgricultureServicesScreenState
    extends State<NonAgricultureServicesScreen> {
  String _selectedCategory = 'all';

  static const List<Map<String, String>> _categories = [
    {'id': 'all', 'en': 'All Services', 'te': 'అన్ని సేవలు'},
    {'id': 'registration', 'en': 'Registration', 'te': 'రిజిస్ట్రేషన్'},
    {'id': 'cdma', 'en': 'CDMA / Urban', 'te': 'CDMA / పట్టణ'},
    {'id': 'tax', 'en': 'Tax Payments', 'te': 'పన్ను చెల్లింపులు'},
    {'id': 'certificates', 'en': 'Certificates', 'te': 'సర్టిఫికేట్లు'},
    {'id': 'utilities', 'en': 'Utilities', 'te': 'యుటిలిటీలు'},
  ];

  static final List<NonAgriServiceItem> _allServices = [
    // === REGISTRATION SERVICES ===
    NonAgriServiceItem(
      id: 'property_registration',
      titleEn: 'Property Registration',
      titleTe: 'ఆస్తి రిజిస్ట్రేషన్',
      category: 'registration',
      icon: Icons.home_work,
      color: const Color(0xFF1565C0),
      shortDescEn: 'Register property sale/purchase deeds online',
      shortDescTe: 'ఆస్తి అమ్మకం/కొనుగోలు డీడ్లను ఆన్‌లైన్‌లో నమోదు చేయండి',
      detailEn: '''**Property Registration Portal** 🏠

The AP Registration & Stamps Department provides online services for property registration.

**Portal:** registration.ap.gov.in

**Services Available:**
• Sale Deed Registration
• Gift Deed Registration
• Mortgage Registration
• Release Deed
• Partition Deed
• Power of Attorney
• Lease Agreement Registration

**How to Register Property Online:**
1. Visit **registration.ap.gov.in**
2. Create account / Login
3. Select document type (Sale Deed, Gift Deed, etc.)
4. Enter property details:
   - District, SRO (Sub-Registrar Office)
   - Property address & survey number
   - Seller & buyer details
   - Sale consideration amount
5. Calculate stamp duty & registration fee
6. Book appointment slot
7. Visit SRO with original documents
8. Biometric verification & registration

**Stamp Duty Rates in AP:**
• Residential: 5% of market value
• Agricultural land: 5% of market value
• Registration fee: 1% (max ₹2 lakhs)
• Transfer duty: 1.5%

**Required Documents:**
• Sale Agreement
• Aadhaar Cards (buyer & seller)
• Encumbrance Certificate (EC)
• Latest tax paid receipts
• Land documents (Adangal, ROR-1B)
• PAN cards (if value > ₹10 lakhs)
• Passport photos (buyer & seller)
• Two witnesses with Aadhaar

**Encumbrance Certificate (EC):**
• Check if property has any legal liabilities
• Available at registration.ap.gov.in
• Enter SRO, document number or property details

**Helpline:** 1800-599-3868
**Portal:** registration.ap.gov.in''',
      detailTe: '''**ఆస్తి రిజిస్ట్రేషన్ పోర్టల్** 🏠

AP రిజిస్ట్రేషన్ & స్టాంపుల శాఖ ఆస్తి రిజిస్ట్రేషన్ కోసం ఆన్‌లైన్ సేవలు అందిస్తుంది.

**పోర్టల్:** registration.ap.gov.in

**అందుబాటులో ఉన్న సేవలు:**
• అమ్మకం డీడ్ రిజిస్ట్రేషన్
• గిఫ్ట్ డీడ్ రిజిస్ట్రేషన్
• తనఖా రిజిస్ట్రేషన్
• విడుదల డీడ్
• విభజన డీడ్
• పవర్ ఆఫ్ అటార్నీ

**ఆన్‌లైన్ రిజిస్ట్రేషన్ ఎలా చేయాలి:**
1. **registration.ap.gov.in** సందర్శించండి
2. ఖాతా సృష్టించండి / లాగిన్
3. డాక్యుమెంట్ రకం ఎంచుకోండి
4. ఆస్తి వివరాలు నమోదు చేయండి
5. స్టాంప్ డ్యూటీ లెక్కించండి
6. అపాయింట్‌మెంట్ బుక్ చేయండి
7. అసలు పత్రాలతో SRO సందర్శించండి

**హెల్ప్‌లైన్:** 1800-599-3868''',
    ),

    NonAgriServiceItem(
      id: 'ec_certificate',
      titleEn: 'Encumbrance Certificate (EC)',
      titleTe: 'ఎంకంబరెన్స్ సర్టిఫికేట్ (EC)',
      category: 'registration',
      icon: Icons.fact_check,
      color: const Color(0xFF4527A0),
      shortDescEn: 'Check property liabilities & legal status before purchase',
      shortDescTe:
          'కొనుగోలుకు ముందు ఆస్తి బాధ్యతలు & చట్టపరమైన స్థితి చెక్ చేయండి',
      detailEn: '''**Encumbrance Certificate (EC)** 📋

An EC is a legal document that certifies property is free from any legal or monetary liabilities.

**What EC Shows:**
• List of all registered transactions on the property
• Mortgages, if any
• Court attachments or orders
• Liens and charges
• Sale/transfer history for the requested period

**How to Get EC Online:**
1. Visit **registration.ap.gov.in**
2. Click **"Encumbrance Search"**
3. Select SRO (Sub-Registrar Office)
4. Enter property details:
   - Document number OR
   - Property details (survey number, address)
5. Select search period (usually last 13+ years)
6. Download EC

**Why EC is Important:**
• Must-have before property purchase
• Required for bank home loans
• Confirms clear title
• Legal protection for buyer

**Fee:** ₹200-₹500 depending on period
**Processing Time:** Instant (online) / 1-3 days (offline)

**Helpline:** 1800-599-3868''',
      detailTe: '''**ఎంకంబరెన్స్ సర్టిఫికేట్ (EC)** 📋

EC అనేది ఆస్తి ఏదైనా చట్టపరమైన లేదా ఆర్థిక బాధ్యతల నుండి ముక్తమని ధృవీకరించే చట్టపరమైన పత్రం.

**EC ఏమి చూపిస్తుంది:**
• ఆస్తిపై నమోదైన అన్ని లావాదేవీల జాబితా
• తనఖాలు, ఉంటే
• కోర్టు అటాచ్‌మెంట్లు లేదా ఆర్డర్లు
• అమ్మకం/బదిలీ చరిత్ర

**ఆన్‌లైన్‌లో EC ఎలా పొందాలి:**
1. **registration.ap.gov.in** సందర్శించండి
2. **"Encumbrance Search"** క్లిక్ చేయండి
3. SRO ఎంచుకోండి
4. ఆస్తి వివరాలు నమోదు చేయండి
5. శోధన కాలం ఎంచుకోండి
6. EC డౌన్‌లోడ్ చేయండి

**హెల్ప్‌లైన్:** 1800-599-3868''',
    ),

    // === CDMA / URBAN SERVICES ===
    NonAgriServiceItem(
      id: 'cdma_approvals',
      titleEn: 'CDMA - Building Permissions',
      titleTe: 'CDMA - భవన అనుమతులు',
      category: 'cdma',
      icon: Icons.apartment,
      color: const Color(0xFFE65100),
      shortDescEn:
          'Apply for building construction permissions & layout approvals',
      shortDescTe: 'భవన నిర్మాణ అనుమతులు & లేఔట్ ఆమోదాల కోసం దరఖాస్తు చేయండి',
      detailEn: '''**CDMA - Building Permissions** 🏗️

CDMA (Commissioner & Director of Municipal Administration) manages urban building permissions in AP.

**Portal:** cdma.ap.gov.in

**Services Available:**
• Building Permission (New Construction)
• Layout Approval
• Occupancy Certificate (OC)
• Building Plan Approval
• Land Use Conversion Certificate
• NOC for Construction

**How to Apply for Building Permission:**
1. Visit **cdma.ap.gov.in** or **igms.ap.gov.in**
2. Register / Login
3. Select municipality/corporation
4. Choose "Building Permission Application"
5. Enter land details:
   - Survey number & door number
   - Plot area & proposed built-up area
   - Number of floors
   - Land use zone
6. Upload required documents
7. Pay processing fee online
8. Track application status

**Required Documents:**
• Land ownership proof (registered deed)
• Latest tax paid receipt
• Site plan drawn by licensed architect
• Structural stability certificate
• NOC from Fire Department (if multi-storied)
• Aadhaar & PAN of applicant

**Fees:** Based on built-up area and locality
**Processing Time:** 21-30 working days

**Helpline:** cdma.ap.gov.in''',
      detailTe: '''**CDMA - భవన అనుమతులు** 🏗️

CDMA (కమిషనర్ & డైరెక్టర్ ఆఫ్ మునిసిపల్ అడ్మినిస్ట్రేషన్) AP లో పట్టణ భవన అనుమతులను నిర్వహిస్తుంది.

**అందుబాటులో ఉన్న సేవలు:**
• భవన అనుమతి (కొత్త నిర్మాణం)
• లేఔట్ ఆమోదం
• కనుపతి సర్టిఫికేట్ (OC)
• భవన ప్లాన్ ఆమోదం

**భవన అనుమతి కోసం దరఖాస్తు ఎలా చేయాలి:**
1. **cdma.ap.gov.in** సందర్శించండి
2. రిజిస్టర్ / లాగిన్
3. మునిసిపాలిటీ ఎంచుకోండి
4. భూమి వివరాలు నమోదు చేయండి
5. అవసరమైన పత్రాలు అప్‌లోడ్ చేయండి
6. ప్రాసెసింగ్ ఫీజు ఆన్‌లైన్‌లో చెల్లించండి

**హెల్ప్‌లైన్:** cdma.ap.gov.in''',
    ),

    NonAgriServiceItem(
      id: 'land_use_conversion',
      titleEn: 'Land Use Conversion',
      titleTe: 'భూమి వినియోగ మార్పిడి',
      category: 'cdma',
      icon: Icons.swap_horiz,
      color: const Color(0xFF00838F),
      shortDescEn: 'Convert agricultural land to residential/commercial use',
      shortDescTe: 'వ్యవసాయ భూమిని నివాస/వాణిజ్య వినియోగానికి మార్చండి',
      detailEn: '''**Land Use Conversion** 🔄

Process to convert agricultural land to non-agricultural (residential/commercial) use.

**When Conversion is Needed:**
• Building a house on agricultural land
• Setting up a commercial establishment
• Industrial use of farm land
• Layout development

**Process (AP):**
1. Apply to **District Collector** office
2. Through CDMA portal for municipal areas
3. Revenue Department processes for rural areas

**Steps:**
1. Obtain NOC from Village/Mandal authorities
2. Submit application with required documents
3. Pay conversion charges
4. Inspection by Revenue Inspector
5. Receive conversion order from Collector

**Required Documents:**
• Land ownership proof (Registered deed)
• Adangal, ROR-1B
• Village map / FMB sketch
• Tax paid receipts
• Aadhaar & ID proof
• NOC from surrounding institutions (if applicable)
• Building plan (if for construction)

**Conversion Charges:**
• Varies by zone (urban/rural/peri-urban)
• Based on guideline value of land
• Additional charges for different zones

**Time:** 30-60 days (varies)
**Helpline:** Contact District Collector Office''',
      detailTe: '''**భూమి వినియోగ మార్పిడి** 🔄

వ్యవసాయ భూమిని వ్యవసాయేతర (నివాస/వాణిజ్య) ఉపయోగానికి మార్చే ప్రక్రియ.

**మార్పిడి ఎప్పుడు అవసరం:**
• వ్యవసాయ భూమిలో ఇల్లు కట్టడం
• వాణిజ్య సంస్థ ఏర్పాటు
• వ్యవసాయ భూమిలో పారిశ్రామిక ఉపయోగం
• లేఔట్ అభివృద్ధి

**దశలు:**
1. గ్రామ/మండల అధికారుల నుండి NOC పొందండి
2. అవసరమైన పత్రాలతో దరఖాస్తు సమర్పించండి
3. మార్పిడి ఛార్జీలు చెల్లించండి
4. రెవెన్యూ ఇన్‌స్పెక్టర్ తనిఖీ
5. కలెక్టర్ నుండి మార్పిడి ఆర్డర్ పొందండి

**హెల్ప్‌లైన్:** జిల్లా కలెక్టర్ కార్యాలయం సంప్రదించండి''',
    ),

    // === TAX PAYMENT SERVICES ===
    NonAgriServiceItem(
      id: 'house_tax',
      titleEn: 'House Tax Payment',
      titleTe: 'ఇంటి పన్ను చెల్లింపు',
      category: 'tax',
      icon: Icons.receipt_long,
      color: const Color(0xFFC62828),
      shortDescEn: 'Pay property/house tax online to your municipality',
      shortDescTe: 'మీ మునిసిపాలిటీకి ఆస్తి/ఇంటి పన్ను ఆన్‌లైన్‌లో చెల్లించండి',
      detailEn: '''**House Tax (Property Tax) Payment** 🏠💰

Property tax is levied by local municipalities/corporations on all buildings and lands within their jurisdiction.

**How House Tax is Calculated:**
• Based on plinth area of building
• Location/zone of the property
• Type of construction (RCC/Tiled/Thatched)
• Usage (Residential/Commercial/Industrial)
• Age of the building

**Government Rate Structure (AP):**
| Category | Rate (per sq ft/year) |
|----------|----------------------|
| Residential (RCC) | ₹1.50 - ₹6.00 |
| Residential (Tiled) | ₹1.00 - ₹3.00 |
| Commercial | ₹3.00 - ₹12.00 |
| Vacant Land | ₹0.50 - ₹2.00 |

**How to Pay House Tax Online:**
1. Visit **cdma.ap.gov.in** → Property Tax
2. OR visit your specific municipality website
3. Enter **Assessment Number** or **Door Number**
4. View tax details & outstanding amount
5. Choose payment method (Net Banking/UPI/Card)
6. Pay and download receipt

**For Panchayat Areas:**
• Visit **panchayat.ap.gov.in**
• Enter Panchayat, Ward, Assessment details
• Pay online

**Penalty for Late Payment:**
• 2% per month penalty on arrears
• Pay before March 31 to avoid penalty

**Tax Exemptions:**
• Government buildings
• Religious/Charitable institutions
• Buildings < specified plinth area
• SC/ST (partial exemption in some areas)

**Portal:** cdma.ap.gov.in / respective municipality site
**Helpline:** Municipal helpline of your area''',
      detailTe: '''**ఇంటి పన్ను (ఆస్తి పన్ను) చెల్లింపు** 🏠💰

స్థానిక మునిసిపాలిటీలు/కార్పొరేషన్లు తమ పరిధిలోని అన్ని భవనాలు మరియు భూములపై ఆస్తి పన్ను విధిస్తాయి.

**ఇంటి పన్ను ఎలా లెక్కిస్తారు:**
• భవనం ప్లింత్ ఏరియా ఆధారంగా
• ఆస్తి యొక్క లొకేషన్/జోన్
• నిర్మాణ రకం (RCC/టైల్డ్/గడ్డి)
• వినియోగం (నివాస/వాణిజ్య/పారిశ్రామిక)
• భవనం వయస్సు

**ఆన్‌లైన్‌లో ఇంటి పన్ను ఎలా చెల్లించాలి:**
1. **cdma.ap.gov.in** → ప్రాపర్టీ ట్యాక్స్ సందర్శించండి
2. **అసెస్‌మెంట్ నంబర్** లేదా **డోర్ నంబర్** నమోదు చేయండి
3. పన్ను వివరాలు & బాకీ మొత్తం చూడండి
4. చెల్లింపు పద్ధతి ఎంచుకోండి (నెట్ బ్యాంకింగ్/UPI/కార్డ్)
5. చెల్లించి రసీదు డౌన్‌లోడ్ చేయండి

**ఆలస్యంగా చెల్లింపుపై జరిమానా:**
• బకాయిలపై నెలకు 2% జరిమానా
• జరిమానా నుండి తప్పించుకోవడానికి మార్చి 31 లోపు చెల్లించండి

**హెల్ప్‌లైన్:** మీ ప్రాంత మునిసిపల్ హెల్ప్‌లైన్''',
    ),

    NonAgriServiceItem(
      id: 'water_tax',
      titleEn: 'Water Tax Payment',
      titleTe: 'నీటి పన్ను చెల్లింపు',
      category: 'tax',
      icon: Icons.water_drop,
      color: const Color(0xFF0277BD),
      shortDescEn: 'Pay municipal water charges & connection fees online',
      shortDescTe:
          'మునిసిపల్ నీటి ఛార్జీలు & కనెక్షన్ ఫీజులు ఆన్‌లైన్‌లో చెల్లించండి',
      detailEn: '''**Water Tax Payment** 💧

Municipal water tax/charges for piped water supply connections.

**Water Tax Calculation:**
• Based on pipe diameter (½ inch, ¾ inch, 1 inch)
• Residential vs Commercial use
• Metered vs Unmetered connection
• Zone classification

**Government Water Rates (AP Approximate):**
| Connection Type | Monthly Rate |
|----------------|-------------|
| Residential (½") | ₹60 - ₹150 |
| Residential (¾") | ₹100 - ₹250 |
| Commercial (½") | ₹200 - ₹500 |
| Commercial (1") | ₹500 - ₹1,500 |

**How to Pay Water Tax Online:**
1. Visit your **Municipality/Corporation** website
2. OR visit **cdma.ap.gov.in**
3. Navigate to **Water Tax / Charges** section
4. Enter **Consumer Number** or **Connection ID**
5. View outstanding amount
6. Pay via Net Banking / UPI / Debit Card
7. Download payment receipt

**New Water Connection:**
1. Apply at municipal office or online
2. Documents: Aadhaar, House tax receipt, Building plan
3. Pay connection fee & deposit
4. Inspector visit for feasibility
5. Connection within 15-30 days

**Common Issues & Solutions:**
• Low pressure: Raise complaint at municipal office
• Leakage: Report on municipal helpline
• Billing dispute: Visit water works section

**Helpline:** Municipal water works helpline''',
      detailTe: '''**నీటి పన్ను చెల్లింపు** 💧

పైప్‌లైన్ నీటి సరఫరా కనెక్షన్‌ల కోసం మునిసిపల్ నీటి పన్ను/ఛార్జీలు.

**ఆన్‌లైన్‌లో నీటి పన్ను ఎలా చెల్లించాలి:**
1. మీ **మునిసిపాలిటీ/కార్పొరేషన్** వెబ్‌సైట్ సందర్శించండి
2. లేదా **cdma.ap.gov.in** సందర్శించండి
3. **నీటి పన్ను / ఛార్జీలు** విభాగానికి నావిగేట్ చేయండి
4. **కన్స్యూమర్ నంబర్** లేదా **కనెక్షన్ ID** నమోదు చేయండి
5. బాకీ మొత్తం చూడండి
6. నెట్ బ్యాంకింగ్ / UPI / డెబిట్ కార్డ్ ద్వారా చెల్లించండి
7. చెల్లింపు రసీదు డౌన్‌లోడ్ చేయండి

**కొత్త నీటి కనెక్షన్:**
1. మునిసిపల్ కార్యాలయంలో లేదా ఆన్‌లైన్‌లో దరఖాస్తు చేయండి
2. పత్రాలు: ఆధార్, ఇంటి పన్ను రసీదు, భవన ప్లాన్
3. కనెక్షన్ ఫీజు & డిపాజిట్ చెల్లించండి

**హెల్ప్‌లైన్:** మునిసిపల్ వాటర్ వర్క్స్ హెల్ప్‌లైన్''',
    ),

    NonAgriServiceItem(
      id: 'land_revenue_tax',
      titleEn: 'Land Revenue / Ground Tax',
      titleTe: 'భూమి రెవెన్యూ / గ్రౌండ్ ట్యాక్స్',
      category: 'tax',
      icon: Icons.landscape,
      color: const Color(0xFF558B2F),
      shortDescEn: 'Pay annual land revenue to the government',
      shortDescTe: 'ప్రభుత్వానికి వార్షిక భూమి రెవెన్యూ చెల్లించండి',
      detailEn: '''**Land Revenue / Ground Tax** 🌍

Annual tax paid by landholders to the government for ownership of land.

**Land Revenue Rates (AP):**
• Wet land (Tari): ₹10 - ₹30 per acre/year
• Dry land (Metta): ₹5 - ₹15 per acre/year
• Garden land: ₹15 - ₹50 per acre/year
• Note: Rates vary by district and revenue classification

**How to Pay:**
1. **Online:** Through Meebhoomi or MeeSeva portal
2. **Offline:** At MRO (Mandal Revenue Office) / Tahsildar office
3. **MeeSeva:** Visit nearest MeeSeva center

**Required Details:**
• Survey Number
• Village, Mandal, District
• Pattadar name

**Why Important:**
• Maintaining land records active
• Proof of possession
• Required for property transactions
• Needed for government scheme applications

**Helpline:** Contact MRO / Tahsildar office''',
      detailTe: '''**భూమి రెవెన్యూ / గ్రౌండ్ ట్యాక్స్** 🌍

భూమి యాజమాన్యం కోసం భూ యజమానులు ప్రభుత్వానికి చెల్లించే వార్షిక పన్ను.

**ఎలా చెల్లించాలి:**
1. **ఆన్‌లైన్:** మీభూమి లేదా మీసేవా పోర్టల్ ద్వారా
2. **ఆఫ్‌లైన్:** MRO / తహసీల్దార్ కార్యాలయంలో
3. **మీసేవా:** సమీపంలోని మీసేవా కేంద్రం సందర్శించండి

**ఎందుకు ముఖ్యం:**
• భూమి రికార్డులను క్రియాశీలంగా ఉంచడం
• ఆధీనంలో ఉన్నట్లు రుజువు
• ఆస్తి లావాదేవీలకు అవసరం

**హెల్ప్‌లైన్:** MRO / తహసీల్దార్ కార్యాలయం సంప్రదించండి''',
    ),

    // === CERTIFICATE SERVICES ===
    NonAgriServiceItem(
      id: 'income_certificate',
      titleEn: 'Income Certificate',
      titleTe: 'ఆదాయ సర్టిఫికేట్',
      category: 'certificates',
      icon: Icons.card_membership,
      color: const Color(0xFF6A1B9A),
      shortDescEn: 'Apply for income certificate through MeeSeva',
      shortDescTe: 'మీసేవా ద్వారా ఆదాయ సర్టిఫికేట్ కోసం దరఖాస్తు చేయండి',
      detailEn: '''**Income Certificate** 📄

An income certificate certifies the annual income of an individual/family. Required for government schemes, scholarships, and fee reductions.

**Who Issues:** Tahsildar / MRO

**How to Apply:**
1. **Online:** Visit **meeseva.ap.gov.in**
2. Select "Revenue Department" → "Income Certificate"
3. Fill application form
4. Upload documents
5. Pay fee (₹35)
6. Track status online

**OR at MeeSeva Center:**
• Visit nearest center with documents
• Fill application
• Get acknowledgment receipt
• Certificate within 3-7 working days

**Required Documents:**
• Aadhaar Card
• Ration Card
• Salary certificate (if employed)
• IT returns (if applicable)
• Self-declaration of income
• Recent passport photo

**Uses:**
• Government scheme applications
• Education fee concessions/scholarships
• Subsidized loans
• BPL/EWS certification

**Fee:** ₹35
**Validity:** 1 year

**Helpline:** 1100 (MeeSeva)''',
      detailTe: '''**ఆదాయ సర్టిఫికేట్** 📄

ఆదాయ సర్టిఫికేట్ వ్యక్తి/కుటుంబ వార్షిక ఆదాయాన్ని ధృవీకరిస్తుంది. ప్రభుత్వ పథకాలు, స్కాలర్‌షిప్‌లు, ఫీజు తగ్గింపులకు అవసరం.

**దరఖాస్తు ఎలా చేయాలి:**
1. **ఆన్‌లైన్:** **meeseva.ap.gov.in** సందర్శించండి
2. "రెవెన్యూ డిపార్ట్‌మెంట్" → "ఆదాయ సర్టిఫికేట్" ఎంచుకోండి
3. దరఖాస్తు ఫారం నింపండి
4. పత్రాలు అప్‌లోడ్ చేయండి
5. ఫీజు (₹35) చెల్లించండి
6. స్థితి ఆన్‌లైన్‌లో ట్రాక్ చేయండి

**ఫీజు:** ₹35
**చెల్లుబాటు:** 1 సంవత్సరం

**హెల్ప్‌లైన్:** 1100 (మీసేవా)''',
    ),

    NonAgriServiceItem(
      id: 'caste_certificate',
      titleEn: 'Caste Certificate',
      titleTe: 'కుల సర్టిఫికేట్',
      category: 'certificates',
      icon: Icons.badge,
      color: const Color(0xFF283593),
      shortDescEn: 'Apply for caste/community certificate',
      shortDescTe: 'కుల/కమ్యూనిటీ సర్టిఫికేట్ కోసం దరఖాస్తు చేయండి',
      detailEn: '''**Caste Certificate** 📋

A caste certificate confirms a person belongs to SC/ST/BC/OBC community. Essential for reservations and government benefits.

**How to Apply:**
1. **Online:** meeseva.ap.gov.in
2. Select "Revenue Department" → "Community/Caste Certificate"
3. Fill application with personal details
4. Upload required documents
5. Pay fee (₹35)

**Required Documents:**
• Aadhaar Card
• Ration Card
• Parents' caste certificate
• Transfer Certificate from school
• Residence proof
• Recent photo

**Processing Time:** 7-15 working days
**Fee:** ₹35
**Validity:** Permanent (lifetime)

**Uses:**
• Government job reservations
• Education admissions & scholarships
• Government housing schemes
• Business subsidies & loans 

**Helpline:** 1100 (MeeSeva)''',
      detailTe: '''**కుల సర్టిఫికేట్** 📋

కుల సర్టిఫికేట్ ఒక వ్యక్తి SC/ST/BC/OBC కమ్యూనిటీకి చెందిన వారని ధృవీకరిస్తుంది.

**దరఖాస్తు ఎలా చేయాలి:**
1. **ఆన్‌లైన్:** meeseva.ap.gov.in
2. "రెవెన్యూ డిపార్ట్‌మెంట్" → "కమ్యూనిటీ/కుల సర్టిఫికేట్" ఎంచుకోండి
3. వ్యక్తిగత వివరాలతో దరఖాస్తు నింపండి
4. అవసరమైన పత్రాలు అప్‌లోడ్ చేయండి
5. ఫీజు (₹35) చెల్లించండి

**ఫీజు:** ₹35
**చెల్లుబాటు:** శాశ్వతం (జీవితకాలం)

**హెల్ప్‌లైన్:** 1100 (మీసేవా)''',
    ),

    // === UTILITIES ===
    NonAgriServiceItem(
      id: 'electricity_bill',
      titleEn: 'Electricity Bill Payment',
      titleTe: 'విద్యుత్ బిల్ చెల్లింపు',
      category: 'utilities',
      icon: Icons.electric_bolt,
      color: const Color(0xFFFF8F00),
      shortDescEn: 'Pay AP electricity bills online (APSPDCL/APEPDCL)',
      shortDescTe: 'AP విద్యుత్ బిల్లులు ఆన్‌లైన్‌లో చెల్లించండి',
      detailEn: '''**Electricity Bill Payment** ⚡

Pay your AP electricity bills online through APSPDCL or APEPDCL portals.

**Portals:**
• **South AP:** apspdcl.in (APSPDCL)
• **East AP:** apepdcl.in (APEPDCL)

**How to Pay Online:**
1. Visit your DISCOM website
2. Enter **Service Number** (on your bill)
3. View current bill & arrears
4. Choose payment method (UPI/Net Banking/Card)
5. Pay and get receipt

**Other Payment Methods:**
• **AP Online:** Visit aponline.gov.in
• **MeeSeva:** Visit nearest center
• **Phone Pay / Google Pay:** Direct UPI payment
• **Bill Desk:** Through bank portals

**Agriculture Tariff:**
• Farmers get subsidized/free electricity in AP
• 9 hours free power for agriculture motors
• Separate meter for agriculture connection

**Domestic Tariff (Approximate):**
| Units/Month | Rate per Unit |
|-------------|--------------|
| 0-30 | ₹1.45 |
| 31-75 | ₹2.60 |
| 76-125 | ₹3.60 |
| 126-225 | ₹5.80 |
| Above 225 | ₹8.75 |

**Helpline:** 
• APSPDCL: 1912
• APEPDCL: 1912
• Emergency: 100''',
      detailTe: '''**విద్యుత్ బిల్ చెల్లింపు** ⚡

APSPDCL లేదా APEPDCL పోర్టల్‌ల ద్వారా AP విద్యుత్ బిల్లులు ఆన్‌లైన్‌లో చెల్లించండి.

**ఆన్‌లైన్‌లో ఎలా చెల్లించాలి:**
1. మీ DISCOM వెబ్‌సైట్ సందర్శించండి
2. **సర్వీస్ నంబర్** నమోదు చేయండి
3. ప్రస్తుత బిల్ చూడండి
4. చెల్లింపు పద్ధతి ఎంచుకోండి
5. చెల్లించి రసీదు పొందండి

**హెల్ప్‌లైన్:** 1912 (APSPDCL & APEPDCL)''',
    ),

    NonAgriServiceItem(
      id: 'meeseva',
      titleEn: 'MeeSeva Portal',
      titleTe: 'మీసేవా పోర్టల్',
      category: 'utilities',
      icon: Icons.miscellaneous_services,
      color: const Color(0xFF00695C),
      shortDescEn: 'One-stop portal for 400+ government services',
      shortDescTe: '400+ ప్రభుత్వ సేవల కోసం ఒకే పోర్టల్',
      detailEn: '''**MeeSeva Portal** 🏛️

MeeSeva is AP Government's one-stop service delivery portal providing 400+ government services.

**Portal:** meeseva.ap.gov.in

**Key Services Available:**
• Revenue certificates (Income, Caste, Residence, etc.)
• Birth & Death certificates
• Driving License services
• Ration card services
• Pension applications
• Land records (Adangal, ROR-1B copies)
• Police NOC
• Property tax payments

**How to Use:**
1. Visit **meeseva.ap.gov.in**
2. Register with mobile number
3. Browse services by department
4. Apply online & pay fees
5. Track application status
6. Download certificates

**OR Visit MeeSeva Center:**
• 5,000+ centers across AP
• Bring Aadhaar & required documents
• Operator will assist you
• Get receipt with tracking number

**Service Charges:** ₹25 - ₹100 per service
**Helpline:** 1100''',
      detailTe: '''**మీసేవా పోర్టల్** 🏛️

మీసేవా 400+ ప్రభుత్వ సేవలను అందించే AP ప్రభుత్వ ఏక-స్టాప్ సేవా పోర్టల్.

**ముఖ్య సేవలు:**
• రెవెన్యూ సర్టిఫికేట్లు (ఆదాయ, కుల, నివాస మొ.)
• జనన & మరణ సర్టిఫికేట్లు
• డ్రైవింగ్ లైసెన్స్ సేవలు
• రేషన్ కార్డ్ సేవలు
• పెన్షన్ దరఖాస్తులు

**ఎలా ఉపయోగించాలి:**
1. **meeseva.ap.gov.in** సందర్శించండి
2. మొబైల్ నంబర్‌తో రిజిస్టర్ చేయండి
3. శాఖ వారీగా సేవలు బ్రౌజ్ చేయండి
4. ఆన్‌లైన్‌లో దరఖాస్తు & ఫీజు చెల్లించండి
5. దరఖాస్తు స్థితి ట్రాక్ చేయండి

**హెల్ప్‌లైన్:** 1100''',
    ),
  ];

  List<NonAgriServiceItem> get _filteredServices {
    if (_selectedCategory == 'all') return _allServices;
    return _allServices.where((s) => s.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, lang, _) {
        final isEn = lang.currentLanguageCode == 'en';
        return Scaffold(
          backgroundColor: const Color(0xFFF3E5F5).withOpacity(0.3),
          appBar: AppBar(
            title: Text(
              isEn ? 'Non-Agriculture Services' : 'వ్యవసాయేతర సేవలు',
            ),
            backgroundColor: const Color(0xFF4527A0),
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: Column(
                children: [
                  // Category filter chips
                  Container(
                    color: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final isSelected = _selectedCategory == cat['id'];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(isEn ? cat['en']! : cat['te']!),
                              selected: isSelected,
                              selectedColor: const Color(0xFF4527A0),
                              labelStyle: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.black87,
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              onSelected: (selected) {
                                setState(() => _selectedCategory = cat['id']!);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // Services list
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _filteredServices.length,
                      itemBuilder: (context, index) {
                        final service = _filteredServices[index];
                        return _buildServiceCard(service, isEn);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceCard(NonAgriServiceItem service, bool isEn) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showServiceDetail(service, isEn),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: service.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(service.icon, color: service.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? service.titleEn : service.titleTe,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: service.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEn ? service.shortDescEn : service.shortDescTe,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: service.color),
            ],
          ),
        ),
      ),
    );
  }

  void _showServiceDetail(NonAgriServiceItem service, bool isEn) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _NonAgriServiceDetailPage(service: service, isEn: isEn),
      ),
    );
  }
}

/// Detail page for a non-agriculture service
class _NonAgriServiceDetailPage extends StatelessWidget {
  final NonAgriServiceItem service;
  final bool isEn;

  const _NonAgriServiceDetailPage({required this.service, required this.isEn});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEn ? service.titleEn : service.titleTe,
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: service.color,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: service.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: service.color.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Icon(service.icon, color: service.color, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    isEn ? service.titleEn : service.titleTe,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: service.color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isEn ? service.shortDescEn : service.shortDescTe,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Detail content
            _buildMarkdownContent(
              isEn ? service.detailEn : service.detailTe,
              service.color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarkdownContent(String content, Color accentColor) {
    final lines = content.split('\n');
    final widgets = <Widget>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
      } else if (line.startsWith('**') && line.endsWith('**')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            line.replaceAll('**', ''),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
        ));
      } else if (line.startsWith('•') ||
          line.startsWith('✅') ||
          line.startsWith('❌') ||
          line.startsWith('✓') ||
          line.startsWith('✗')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
          child: Text(line, style: const TextStyle(fontSize: 14, height: 1.5)),
        ));
      } else if (RegExp(r'^\d+\.').hasMatch(line.trim())) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
          child: Text(line, style: const TextStyle(fontSize: 14, height: 1.5)),
        ));
      } else if (line.startsWith('|')) {
        // Table row - render as simple text
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 4, top: 1, bottom: 1),
          child: Text(
            line.replaceAll('|', '  ').trim(),
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'monospace',
              color: Colors.grey[800],
            ),
          ),
        ));
      } else {
        final cleanLine = line.replaceAll('**', '');
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 2),
          child: Text(cleanLine,
              style: const TextStyle(fontSize: 14, height: 1.5)),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

/// Model for non-agriculture service items
class NonAgriServiceItem {
  final String id;
  final String titleEn;
  final String titleTe;
  final String category;
  final IconData icon;
  final Color color;
  final String shortDescEn;
  final String shortDescTe;
  final String detailEn;
  final String detailTe;

  const NonAgriServiceItem({
    required this.id,
    required this.titleEn,
    required this.titleTe,
    required this.category,
    required this.icon,
    required this.color,
    required this.shortDescEn,
    required this.shortDescTe,
    required this.detailEn,
    required this.detailTe,
  });
}
