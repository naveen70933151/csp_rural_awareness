import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

/// Agriculture Services Screen
/// Groups all agriculture/land-related portal services
class AgricultureServicesScreen extends StatefulWidget {
  const AgricultureServicesScreen({super.key});

  @override
  State<AgricultureServicesScreen> createState() =>
      _AgricultureServicesScreenState();
}

class _AgricultureServicesScreenState extends State<AgricultureServicesScreen> {
  String _selectedCategory = 'all';

  // Agriculture service categories
  static const List<Map<String, String>> _categories = [
    {'id': 'all', 'en': 'All Services', 'te': 'అన్ని సేవలు'},
    {'id': 'land_records', 'en': 'Land Records', 'te': 'భూమి రికార్డులు'},
    {'id': 'schemes', 'en': 'Govt Schemes', 'te': 'ప్రభుత్వ పథకాలు'},
    {'id': 'insurance', 'en': 'Crop Insurance', 'te': 'పంట బీమా'},
    {'id': 'advisory', 'en': 'Crop Advisory', 'te': 'పంట సలహా'},
  ];

  // All agriculture services data
  static final List<AgriServiceItem> _allServices = [
    // === LAND RECORDS ===
    AgriServiceItem(
      id: 'adangal',
      titleEn: 'Adangal (Li Adangal)',
      titleTe: 'అదంగాల్ (లీ అదంగాల్)',
      category: 'land_records',
      icon: Icons.description,
      color: const Color(0xFF2E7D32),
      shortDescEn:
          'Village-wise land account showing ownership & cultivation details',
      shortDescTe: 'గ్రామవారీ భూమి ఖాతా - యాజమాన్యం & సాగు వివరాలు',
      detailEn: '''**What is Adangal (Li Adangal)?** 📋

Adangal is the village-level land account maintained by the Village Revenue Officer (VRO). It is the most important land record in Andhra Pradesh.

**Information in Adangal:**
• Survey number & sub-division
• Land extent (acres, cents, guntas)
• Pattadar (owner) name
• Nature of land (wet/dry/garden)
• Source of irrigation (canal/bore/rain-fed)
• Current crop being cultivated
• Tax/revenue details
• Encumbrances (if any)

**How to Check Adangal on Meebhoomi:**
1. Visit **webland.ap.gov.in**
2. Click on **"Know Your Land Status"** or **"Li Adangal"**
3. Select: District → Mandal → Village
4. Enter your **Survey Number**
5. Click **Search** to view your Adangal

**Why Adangal is Important:**
• Proof of land ownership for bank loans
• Required for PM Kisan registration
• Needed for crop insurance (PMFBY)
• Used in property transactions
• Required for government subsidy schemes

**Who Maintains It:**
Village Revenue Officer (VRO) / Village Revenue Assistant (VRA)

**Helpline:** 1800-599-0987 (Meebhoomi Toll-Free)''',
      detailTe: '''**అదంగాల్ (లీ అదంగాల్) అంటే ఏమిటి?** 📋

అదంగాల్ గ్రామ రెవెన్యూ అధికారి (VRO) నిర్వహించే గ్రామ స్థాయి భూమి ఖాతా. ఆంధ్రప్రదేశ్‌లో ఇది అత్యంత ముఖ్యమైన భూమి రికార్డు.

**అదంగాల్‌లో సమాచారం:**
• సర్వే నంబర్ & ఉప-విభాగం
• భూమి విస్తీర్ణం (ఎకరాలు, సెంట్లు, గుంటలు)
• పట్టాదార్ (యజమాని) పేరు
• భూమి స్వభావం (తడి/పొడి/తోట)
• నీటిపారుదల వనరు (కాలువ/బోరు/వర్షాధారిత)
• ప్రస్తుతం సాగు చేస్తున్న పంట
• పన్ను/రెవెన్యూ వివరాలు
• ఎంకంబరెన్స్‌లు (ఉంటే)

**మీభూమిలో అదంగాల్ ఎలా చెక్ చేయాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"Know Your Land Status"** లేదా **"Li Adangal"** క్లిక్ చేయండి
3. ఎంచుకోండి: జిల్లా → మండలం → గ్రామం
4. మీ **సర్వే నంబర్** నమోదు చేయండి
5. చూడటానికి **శోధన** క్లిక్ చేయండి

**అదంగాల్ ఎందుకు ముఖ్యం:**
• బ్యాంక్ రుణాల కోసం భూమి యాజమాన్య రుజువు
• PM కిసాన్ రిజిస్ట్రేషన్ కోసం అవసరం
• పంట బీమా (PMFBY) కోసం అవసరం
• ఆస్తి లావాదేవీలలో ఉపయోగం
• ప్రభుత్వ సబ్సిడీ పథకాలకు అవసరం

**ఎవరు నిర్వహిస్తారు:**
గ్రామ రెవెన్యూ అధికారి (VRO) / గ్రామ రెవెన్యూ సహాయకుడు (VRA)

**హెల్ప్‌లైన్:** 1800-599-0987 (మీభూమి టోల్-ఫ్రీ)''',
    ),

    AgriServiceItem(
      id: 'ror_1b',
      titleEn: 'ROR-1B (Record of Rights)',
      titleTe: 'ఆర్‌ఓఆర్-1బి (హక్కుల రికార్డు)',
      category: 'land_records',
      icon: Icons.verified,
      color: const Color(0xFF1565C0),
      shortDescEn:
          'Legal ownership document with survey details & encumbrances',
      shortDescTe: 'సర్వే వివరాలు & ఎంకంబరెన్స్‌లతో చట్టపరమైన యాజమాన్య పత్రం',
      detailEn: '''**What is ROR-1B?** 📜

ROR-1B (Record of Rights - Form 1B) is the official legal document that establishes land ownership in Andhra Pradesh. It is the primary document for proving your rights over a piece of land.

**Information in ROR-1B:**
• Pattadar (owner) name & father's name
• Survey number & sub-division (sub-lot)
• Total land extent
• Classification (wet/dry/garden/manavari)
• Nature of title (patta/inam/assigned etc.)
• Encumbrances (mortgages, liens, court orders)
• Mutation history (ownership transfers)

**How to Get ROR-1B from Meebhoomi:**
1. Visit **webland.ap.gov.in**
2. Click on **"ROR-1B"** from the menu
3. Select: District → Mandal → Village
4. Enter **Survey Number**
5. View online or **Download as PDF**

**Difference: Adangal vs ROR-1B:**
| Feature | Adangal | ROR-1B |
|---------|---------|--------|
| Focus | Cultivation & revenue | Legal ownership |
| Updated by | VRO regularly | On mutation/transfer |
| Shows crops | Yes | No |
| Legal proof | Partial | Primary |
| Encumbrances | Basic | Detailed |

**When You Need ROR-1B:**
• Property sale/purchase
• Bank loan applications
• Court disputes
• Government scheme applications
• Title verification

**Helpline:** 1800-599-0987''',
      detailTe: '''**ఆర్‌ఓఆర్-1బి అంటే ఏమిటి?** 📜

ఆర్‌ఓఆర్-1బి (హక్కుల రికార్డు - ఫారం 1బి) ఆంధ్రప్రదేశ్‌లో భూమి యాజమాన్యాన్ని నిర్ధారించే అధికారిక చట్టపరమైన పత్రం.

**ఆర్‌ఓఆర్-1బిలో సమాచారం:**
• పట్టాదార్ (యజమాని) పేరు & తండ్రి పేరు
• సర్వే నంబర్ & ఉప-విభాగం
• మొత్తం భూమి విస్తీర్ణం
• వర్గీకరణ (తడి/పొడి/తోట/మానావరి)
• టైటిల్ స్వభావం (పట్టా/ఇనాం/అసైన్డ్ మొ.)
• ఎంకంబరెన్స్‌లు (తనఖాలు, లియన్‌లు, కోర్టు ఆర్డర్లు)
• మ్యుటేషన్ చరిత్ర (యాజమాన్య బదిలీలు)

**మీభూమి నుండి ఆర్‌ఓఆర్-1బి ఎలా పొందాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. మెనూ నుండి **"ROR-1B"** క్లిక్ చేయండి
3. ఎంచుకోండి: జిల్లా → మండలం → గ్రామం
4. **సర్వే నంబర్** నమోదు చేయండి
5. ఆన్‌లైన్‌లో చూడండి లేదా **PDF డౌన్‌లోడ్ చేయండి**

**ఆర్‌ఓఆర్-1బి ఎప్పుడు అవసరం:**
• ఆస్తి అమ్మకం/కొనుగోలు
• బ్యాంక్ రుణ దరఖాస్తులు
• కోర్టు వివాదాలు
• ప్రభుత్వ పథకం దరఖాస్తులు
• టైటిల్ ధృవీకరణ

**హెల్ప్‌లైన్:** 1800-599-0987''',
    ),

    AgriServiceItem(
      id: 'pattadar_passbook',
      titleEn: 'Pattadar Passbook',
      titleTe: 'పట్టాదార్ పాస్‌బుక్',
      category: 'land_records',
      icon: Icons.menu_book,
      color: const Color(0xFF6A1B9A),
      shortDescEn: 'Digital land ownership passbook with transaction history',
      shortDescTe: 'లావాదేవీల చరిత్రతో డిజిటల్ భూమి యాజమాన్య పాస్‌బుక్',
      detailEn: '''**Pattadar Passbook** 📖

The Pattadar Passbook is a digitized ownership document issued to landholders in AP. It serves as a portable proof of ownership.

**Contents of Pattadar Passbook:**
• Owner's photo & details
• Complete survey number details
• Land extent and classification
• Boundary details (North/South/East/West)
• Previous ownership history
• Aadhaar linkage status
• QR code for digital verification

**How to Check Status:**
1. Visit **webland.ap.gov.in**
2. Click **"Pattadar Passbook Status"**
3. Enter your District, Mandal, Village
4. Enter Survey Number or Aadhaar Number
5. View passbook status

**How to Apply for New Passbook:**
• Visit your local MRO (Mandal Revenue Office)
• Apply at MeeSeva center
• Required documents: Adangal, ROR-1B, Aadhaar, Photo

**Helpline:** 1800-599-0987''',
      detailTe: '''**పట్టాదార్ పాస్‌బుక్** 📖

పట్టాదార్ పాస్‌బుక్ AP లో భూ యజమానులకు జారీ చేయబడిన డిజిటైజ్డ్ యాజమాన్య పత్రం.

**పట్టాదార్ పాస్‌బుక్‌లో విషయాలు:**
• యజమాని ఫోటో & వివరాలు
• పూర్తి సర్వే నంబర్ వివరాలు
• భూమి విస్తీర్ణం మరియు వర్గీకరణ
• సరిహద్దు వివరాలు (ఉత్తర/దక్షిణ/తూర్పు/పడమర)
• మునుపటి యాజమాన్య చరిత్ర
• ఆధార్ లింకేజ్ స్థితి
• డిజిటల్ ధృవీకరణ కోసం QR కోడ్

**స్థితి ఎలా చెక్ చేయాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"Pattadar Passbook Status"** క్లిక్ చేయండి
3. జిల్లా, మండలం, గ్రామం నమోదు చేయండి
4. సర్వే నంబర్ లేదా ఆధార్ నంబర్ నమోదు చేయండి
5. పాస్‌బుక్ స్థితి చూడండి

**కొత్త పాస్‌బుక్ కోసం దరఖాస్తు:**
• స్థానిక MRO (మండల రెవెన్యూ కార్యాలయం) సందర్శించండి
• మీసేవా కేంద్రంలో దరఖాస్తు చేయండి
• అవసరమైన పత్రాలు: అదంగాల్, ఆర్‌ఓఆర్-1బి, ఆధార్, ఫోటో

**హెల్ప్‌లైన్:** 1800-599-0987''',
    ),

    AgriServiceItem(
      id: 'aadhaar_seeding',
      titleEn: 'Aadhaar Seeding Status',
      titleTe: 'ఆధార్ సీడింగ్ స్థితి',
      category: 'land_records',
      icon: Icons.fingerprint,
      color: const Color(0xFFE65100),
      shortDescEn: 'Check if your Aadhaar is linked with land records',
      shortDescTe: 'మీ ఆధార్ భూమి రికార్డులతో లింక్ అయిందో చెక్ చేయండి',
      detailEn: '''**Aadhaar Seeding with Land Records** 🔗

Aadhaar seeding means linking your Aadhaar number with your land records on Meebhoomi. This is mandatory for PM Kisan benefits.

**Why Aadhaar Seeding is Important:**
• Required for PM Kisan Samman Nidhi
• Prevents duplicate/fraudulent claims
• Enables direct benefit transfer (DBT)
• Digital identity verification

**How to Check Aadhaar Seeding Status:**
1. Visit **webland.ap.gov.in**
2. Click **"Aadhaar Seeding Status"**
3. Enter District, Mandal, Village, Survey Number
4. View seeding status (Seeded / Not Seeded)

**How to Get Aadhaar Seeded:**
• Visit MeeSeva / e-Seva center
• Visit Mandal Revenue Office (MRO)
• Required: Aadhaar card + Land documents

**Helpline:** 1800-599-0987''',
      detailTe: '''**భూమి రికార్డులతో ఆధార్ సీడింగ్** 🔗

ఆధార్ సీడింగ్ అంటే మీభూమిలో మీ భూమి రికార్డులతో మీ ఆధార్ నంబర్‌ను లింక్ చేయడం. PM కిసాన్ ప్రయోజనాలకు ఇది తప్పనిసరి.

**ఆధార్ సీడింగ్ ఎందుకు ముఖ్యం:**
• PM కిసాన్ సమ్మాన్ నిధికి అవసరం
• డూప్లికేట్/మోసపూరిత దావాలను నిరోధిస్తుంది
• ప్రత్యక్ష ప్రయోజన బదిలీ (DBT) ఎనేబుల్ చేస్తుంది
• డిజిటల్ గుర్తింపు ధృవీకరణ

**ఆధార్ సీడింగ్ స్థితి చెక్ చేయడం:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"Aadhaar Seeding Status"** క్లిక్ చేయండి
3. జిల్లా, మండలం, గ్రామం, సర్వే నంబర్ నమోదు చేయండి
4. సీడింగ్ స్థితి చూడండి

**ఆధార్ సీడింగ్ ఎలా చేయించుకోవాలి:**
• మీసేవా / ఈ-సేవా కేంద్రానికి వెళ్ళండి
• మండల రెవెన్యూ కార్యాలయం (MRO) సందర్శించండి
• అవసరం: ఆధార్ కార్డు + భూమి పత్రాలు

**హెల్ప్‌లైన్:** 1800-599-0987''',
    ),

    AgriServiceItem(
      id: 'village_map',
      titleEn: 'Village Map / FMB',
      titleTe: 'గ్రామ మ్యాప్ / FMB',
      category: 'land_records',
      icon: Icons.map,
      color: const Color(0xFF00695C),
      shortDescEn:
          'View survey boundaries, plot locations & Field Measurement Book',
      shortDescTe:
          'సర్వే సరిహద్దులు, ప్లాట్ స్థానాలు & ఫీల్డ్ మెజర్‌మెంట్ బుక్ చూడండి',
      detailEn: '''**Village Map & FMB (Field Measurement Book)** 🗺️

Village Map shows the layout of all survey numbers in a village. FMB contains detailed measurements of each plot.

**What Village Map Shows:**
• All survey numbers in the village
• Plot boundaries and shapes
• Roads, canals, rivers near plots
• Adjoining survey numbers
• North direction indicator

**What is FMB (Field Measurement Book)?**
• Detailed measurement of specific survey numbers
• Boundary lengths (in links/meters)
• Area calculation
• Sketch of the plot

**How to Access Village Map:**
1. Visit **webland.ap.gov.in**
2. Click on **"Village Map"**
3. Select District → Mandal → Village
4. View or download the map

**When You Need This:**
• Land purchase verification
• Boundary disputes
• Construction planning
• Government scheme applications

**Helpline:** 1800-599-0987''',
      detailTe: '''**గ్రామ మ్యాప్ & FMB (ఫీల్డ్ మెజర్‌మెంట్ బుక్)** 🗺️

గ్రామ మ్యాప్ ఒక గ్రామంలోని అన్ని సర్వే నంబర్ల లేఔట్‌ను చూపిస్తుంది. FMB ప్రతి ప్లాట్ యొక్క వివరమైన కొలతలను కలిగి ఉంటుంది.

**గ్రామ మ్యాప్ ఏమి చూపిస్తుంది:**
• గ్రామంలోని అన్ని సర్వే నంబర్లు
• ప్లాట్ సరిహద్దులు మరియు ఆకారాలు
• ప్లాట్ల సమీపంలోని రోడ్లు, కాలువలు, నదులు
• పక్క సర్వే నంబర్లు

**FMB అంటే ఏమిటి?**
• నిర్దిష్ట సర్వే నంబర్ల వివరమైన కొలత
• సరిహద్దు పొడవులు
• విస్తీర్ణ లెక్కింపు
• ప్లాట్ స్కెచ్

**గ్రామ మ్యాప్ ఎలా యాక్సెస్ చేయాలి:**
1. **webland.ap.gov.in** సందర్శించండి
2. **"Village Map"** క్లిక్ చేయండి
3. జిల్లా → మండలం → గ్రామం ఎంచుకోండి
4. మ్యాప్ చూడండి లేదా డౌన్‌లోడ్ చేయండి

**హెల్ప్‌లైన్:** 1800-599-0987''',
    ),

    // === GOVERNMENT SCHEMES ===
    AgriServiceItem(
      id: 'pm_kisan',
      titleEn: 'PM Kisan Samman Nidhi',
      titleTe: 'పిఎం కిసాన్ సమ్మాన్ నిధి',
      category: 'schemes',
      icon: Icons.currency_rupee,
      color: const Color(0xFF1B5E20),
      shortDescEn:
          '₹6,000/year financial assistance for farmers in 3 installments',
      shortDescTe: 'రైతులకు 3 వాయిదాలలో సంవత్సరానికి ₹6,000 ఆర్థిక సహాయం',
      detailEn: '''**PM Kisan Samman Nidhi** 🌾

Central government scheme providing direct income support to small & marginal farmers.

**Benefits:**
• ₹6,000 per year in 3 installments of ₹2,000 each
• Direct bank transfer (DBT)
• Installments: April-July, August-November, December-March

**Eligibility:**
✅ All landholding farmer families
❌ Government employees
❌ Income tax payers
❌ Professionals (doctors, lawyers, CAs)
❌ Monthly pension ≥ ₹10,000
❌ Institutional landholders

**How to Register:**
1. Visit **pmkisan.gov.in**
2. Click "New Farmer Registration"
3. Enter Aadhaar number
4. Fill land details, bank details
5. Submit for verification

**Required Documents:**
• Aadhaar Card (mandatory)
• Bank Passbook / Cancelled Cheque
• Land ownership documents (Adangal/ROR-1B)
• Mobile number linked to Aadhaar

**Check Status:**
• Beneficiary Status: pmkisan.gov.in → Beneficiary Status
• Payment Status: pmkisan.gov.in → Beneficiary List

**Helpline:** 155261 | 011-24300606
**Email:** pmkisan-ict@gov.in''',
      detailTe: '''**పిఎం కిసాన్ సమ్మాన్ నిధి** 🌾

చిన్న & ఉపాంత రైతులకు నేరుగా ఆదాయ మద్దతు అందించే కేంద్ర ప్రభుత్వ పథకం.

**ప్రయోజనాలు:**
• ₹2,000 చొప్పున 3 వాయిదాలలో సంవత్సరానికి ₹6,000
• నేరుగా బ్యాంక్ బదిలీ (DBT)
• వాయిదాలు: ఏప్రిల్-జూలై, ఆగస్టు-నవంబర్, డిసెంబర్-మార్చి

**అర్హత:**
✅ అన్ని భూమి యజమాన రైతు కుటుంబాలు
❌ ప్రభుత్వ ఉద్యోగులు
❌ ఆదాయపు పన్ను చెల్లింపుదారులు
❌ వృత్తి నిపుణులు (డాక్టర్లు, లాయర్లు, CAs)
❌ నెలవారీ పెన్షన్ ≥ ₹10,000

**ఎలా నమోదు చేసుకోవాలి:**
1. **pmkisan.gov.in** సందర్శించండి
2. "New Farmer Registration" క్లిక్ చేయండి
3. ఆధార్ నంబర్ నమోదు చేయండి
4. భూమి వివరాలు, బ్యాంక్ వివరాలు నింపండి
5. ధృవీకరణ కోసం సమర్పించండి

**అవసరమైన పత్రాలు:**
• ఆధార్ కార్డు (తప్పనిసరి)
• బ్యాంక్ పాస్‌బుక్ / రద్దు చేసిన చెక్
• భూమి యాజమాన్య పత్రాలు (అదంగాల్/ఆర్‌ఓఆర్-1బి)
• ఆధార్‌తో లింక్ చేసిన మొబైల్ నంబర్

**హెల్ప్‌లైన్:** 155261 | 011-24300606''',
    ),

    AgriServiceItem(
      id: 'pmfby',
      titleEn: 'PMFBY Crop Insurance',
      titleTe: 'PMFBY పంట బీమా',
      category: 'insurance',
      icon: Icons.shield,
      color: const Color(0xFFBF360C),
      shortDescEn: 'Crop insurance against natural calamities with low premium',
      shortDescTe: 'తక్కువ ప్రీమియంతో ప్రకృతి విపత్తులకు పంట బీమా',
      detailEn: '''**PMFBY - Pradhan Mantri Fasal Bima Yojana** 🌱

Crop insurance scheme protecting farmers against crop loss due to natural calamities.

**Premium Rates:**
• Kharif crops: 2% of sum insured
• Rabi crops: 1.5% of sum insured
• Commercial/Horticulture: 5% of sum insured

**Coverage:**
• Natural calamities (drought, flood, cyclone, hailstorm)
• Pest and disease attacks
• Prevented sowing due to adverse weather
• Post-harvest losses (up to 14 days)
• Localized calamities (landslide, inundation)

**How to Apply:**
1. **Through Bank** (for loanee farmers — automatic)
2. **Through CSC** centers with documents
3. **Online** at pmfby.gov.in

**Required Documents:**
• Aadhaar Card
• Bank account details
• Land ownership proof (Adangal/ROR-1B)
• Sowing certificate from agriculture officer
• Crop details (area sown)

**Important Deadlines:**
• Kharif enrollment: Usually by July 31
• Rabi enrollment: Usually by December 31

**Claim Process:**
1. Report crop loss within 72 hours
2. Call helpline or report on app
3. Assessment by insurance company
4. Claim settlement to bank account

**Helpline:** 1800-180-1111 (Toll-free)
**Website:** pmfby.gov.in''',
      detailTe: '''**PMFBY - ప్రధానమంత్రి ఫసల్ బీమా యోజన** 🌱

ప్రకృతి విపత్తుల వల్ల పంట నష్టానికి వ్యతిరేకంగా రైతులను రక్షించే పంట బీమా పథకం.

**ప్రీమియం రేట్లు:**
• ఖరీఫ్ పంటలు: బీమా మొత్తంలో 2%
• రబీ పంటలు: బీమా మొత్తంలో 1.5%
• వాణిజ్య/ఉద్యానవన: బీమా మొత్తంలో 5%

**కవరేజ్:**
• ప్రకృతి విపత్తులు (కరువు, వరదలు, తుఫాను, వడగళ్ళు)
• చీడపీడల మరియు వ్యాధుల దాడులు
• ప్రతికూల వాతావరణం వల్ల విత్తడం నిరోధించడం
• కోత తర్వాత నష్టాలు (14 రోజుల వరకు)

**దరఖాస్తు ఎలా చేయాలి:**
1. **బ్యాంక్ ద్వారా** (రుణ రైతులకు — ఆటోమేటిక్)
2. **CSC** కేంద్రాల ద్వారా
3. **ఆన్‌లైన్** pmfby.gov.in లో

**హెల్ప్‌లైన్:** 1800-180-1111 (టోల్-ఫ్రీ)''',
    ),

    AgriServiceItem(
      id: 'soil_health',
      titleEn: 'Soil Health Card',
      titleTe: 'సాయిల్ హెల్త్ కార్డ్',
      category: 'advisory',
      icon: Icons.eco,
      color: const Color(0xFF33691E),
      shortDescEn: 'Get soil analysis report & fertilizer recommendations',
      shortDescTe: 'నేల విశ్లేషణ నివేదిక & ఎరువుల సిఫార్సులు పొందండి',
      detailEn: '''**Soil Health Card Scheme** 🧪

Government scheme that provides soil health reports to farmers, recommending appropriate fertilizers and nutrients.

**What Soil Health Card Contains:**
• Soil nutrient status (N, P, K, S, Zn, Fe, Cu, Mn, B)
• Soil pH (acidity/alkalinity)
• Organic carbon content
• Electrical conductivity
• Crop-wise fertilizer recommendations
• Soil amendment suggestions

**How to Get Soil Health Card:**
1. Visit **soilhealth.dac.gov.in**
2. Enter your details (state, district, village)
3. Check if your soil sample has been tested
4. Download your Soil Health Card

**Or Physical Process:**
• Contact your Agriculture Extension Officer
• Soil sample will be collected from your farm
• Test results in Soil Health Card format
• Valid for 2 years (test every 3 years recommended)

**Benefits:**
• Save money on unnecessary fertilizers
• Improve crop yield
• Maintain long-term soil fertility
• Environmental protection

**Helpline:** 1800-180-1551 (Kisan Call Center)''',
      detailTe: '''**సాయిల్ హెల్త్ కార్డ్ పథకం** 🧪

రైతులకు నేల ఆరోగ్య నివేదికలు అందించే ప్రభుత్వ పథకం, తగిన ఎరువులు మరియు పోషకాలను సిఫార్సు చేస్తుంది.

**సాయిల్ హెల్త్ కార్డ్‌లో ఏమి ఉంటుంది:**
• నేల పోషక స్థితి (N, P, K, S, Zn, Fe, Cu, Mn, B)
• నేల pH (ఆమ్లత్వం/క్షారత్వం)
• సేంద్రియ కార్బన్ కంటెంట్
• విద్యుత్ వాహకత
• పంట వారీ ఎరువుల సిఫార్సులు

**సాయిల్ హెల్త్ కార్డ్ ఎలా పొందాలి:**
1. **soilhealth.dac.gov.in** సందర్శించండి
2. వివరాలు నమోదు చేయండి
3. నేల నమూనా పరీక్ష చేయబడిందో చెక్ చేయండి
4. సాయిల్ హెల్త్ కార్డ్ డౌన్‌లోడ్ చేయండి

**హెల్ప్‌లైన్:** 1800-180-1551''',
    ),

    AgriServiceItem(
      id: 'crop_advisory',
      titleEn: 'Crop Selection Advisory',
      titleTe: 'పంట ఎంపిక సలహా',
      category: 'advisory',
      icon: Icons.agriculture,
      color: const Color(0xFF827717),
      shortDescEn: 'Season-wise crop recommendations for your region',
      shortDescTe: 'మీ ప్రాంతానికి సీజన్ వారీ పంట సిఫార్సులు',
      detailEn: '''**Crop Selection Advisory** 🌾

Choose the right crop based on season, water availability, and soil type.

**Kharif Season (June-October):**
🌾 Rice (Paddy) — Wet lands, good irrigation
🌿 Cotton — Dry/black soil, moderate water
🥜 Groundnut — Sandy soil, rain-fed areas
🌽 Maize — All soil types, moderate water
🫘 Red Gram (Tur) — Dry lands, low water

**Rabi Season (November-March):**
🌾 Wheat — Cool weather, irrigated
🫘 Bengal Gram — Dry/medium soil
🌻 Sunflower — All soil types
🥬 Vegetables — Garden land, irrigated

**Zaid Season (March-June):**
🍉 Watermelon — Sandy/river bed
🥒 Cucumber — Light soil, irrigated
🫛 Moong — Short duration, any soil

**Factors for Crop Selection:**
• Water availability (canal/bore/rain)
• Soil type & health report
• Market price trends
• Insurance availability (PMFBY)
• Government MSP rates

**Contact Agriculture Officer:** 1800-180-1551''',
      detailTe: '''**పంట ఎంపిక సలహా** 🌾

సీజన్, నీటి లభ్యత మరియు నేల రకం ఆధారంగా సరైన పంటను ఎంచుకోండి.

**ఖరీఫ్ సీజన్ (జూన్-అక్టోబర్):**
🌾 వరి — తడి భూములు, మంచి నీటిపారుదల
🌿 పత్తి — పొడి/నల్ల నేల, మితమైన నీరు
🥜 వేరుశెనగ — ఇసుక నేల, వర్షాధారిత ప్రాంతాలు
🌽 మొక్కజొన్న — అన్ని నేల రకాలు
🫘 కందులు — పొడి భూములు, తక్కువ నీరు

**రబీ సీజన్ (నవంబర్-మార్చి):**
🌾 గోధుమ — చల్లని వాతావరణం, నీటిపారుదల
🫘 శెనగలు — పొడి/మధ్యస్థ నేల
🌻 పొద్దుతిరుగుడు — అన్ని నేల రకాలు
🥬 కూరగాయలు — తోట భూమి, నీటిపారుదల

**పంట ఎంపిక కారకాలు:**
• నీటి లభ్యత (కాలువ/బోరు/వర్షం)
• నేల రకం & ఆరోగ్య నివేదిక
• మార్కెట్ ధర ట్రెండ్లు
• బీమా లభ్యత (PMFBY)

**వ్యవసాయ అధికారిని సంప్రదించండి:** 1800-180-1551''',
    ),
  ];

  List<AgriServiceItem> get _filteredServices {
    if (_selectedCategory == 'all') return _allServices;
    return _allServices.where((s) => s.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, lang, _) {
        final isEn = lang.currentLanguageCode == 'en';
        return Scaffold(
          backgroundColor: const Color(0xFFF1F8E9),
          appBar: AppBar(
            title: Text(
              isEn ? 'Agriculture Services' : 'వ్యవసాయ సేవలు',
            ),
            backgroundColor: AppColors.primaryGreen,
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
                              selectedColor: AppColors.primaryGreen,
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

  Widget _buildServiceCard(AgriServiceItem service, bool isEn) {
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

  void _showServiceDetail(AgriServiceItem service, bool isEn) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ServiceDetailPage(service: service, isEn: isEn),
      ),
    );
  }
}

/// Detail page for a single service
class _ServiceDetailPage extends StatelessWidget {
  final AgriServiceItem service;
  final bool isEn;

  const _ServiceDetailPage({required this.service, required this.isEn});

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

            // Detail content (rendered as simple styled text)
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
        // Bold heading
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
          line.startsWith('✗') ||
          line.startsWith('🌾') ||
          line.startsWith('🌿') ||
          line.startsWith('🥜') ||
          line.startsWith('🌽') ||
          line.startsWith('🫘') ||
          line.startsWith('🌻') ||
          line.startsWith('🥬') ||
          line.startsWith('🍉') ||
          line.startsWith('🥒') ||
          line.startsWith('🫛')) {
        // Bullet point
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
          child: Text(
            line,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ));
      } else if (line.startsWith('1.') ||
          line.startsWith('2.') ||
          line.startsWith('3.') ||
          line.startsWith('4.') ||
          line.startsWith('5.') ||
          line.startsWith('6.')) {
        // Numbered list
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
          child: Text(
            line,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ));
      } else {
        // Normal text (strip inline bold markers)
        final cleanLine = line.replaceAll('**', '');
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 2),
          child: Text(
            cleanLine,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

/// Model for agriculture service items
class AgriServiceItem {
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

  const AgriServiceItem({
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
