import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_constants.dart';

/// APAIMS Services Screen - AP Agriculture Information Management System
/// Provides market prices, weather advisory, soil health, pest management, crop planning
class APAIMSServicesScreen extends StatefulWidget {
  const APAIMSServicesScreen({super.key});

  @override
  State<APAIMSServicesScreen> createState() => _APAIMSServicesScreenState();
}

class _APAIMSServicesScreenState extends State<APAIMSServicesScreen> {
  String _selectedCategory = 'all';

  // APAIMS Service categories
  final List<Map<String, String>> _categories = [
    {'id': 'all', 'en': 'All Services', 'te': 'అన్ని సేవలు'},
    {'id': 'market', 'en': 'Market Prices', 'te': 'మార్కెట్ ధరలు'},
    {'id': 'weather', 'en': 'Weather', 'te': 'వాతావరణం'},
    {'id': 'soil', 'en': 'Soil Health', 'te': 'మట్టి ఆరోగ్యం'},
    {'id': 'pest', 'en': 'Pest Mgmt', 'te': 'చీడపీడలు'},
    {'id': 'advisory', 'en': 'Crop Advisory', 'te': 'పంట సలహా'},
  ];

  // All APAIMS services
  final List<_APAIMSItem> _services = [
    _APAIMSItem(
      id: 'market_prices',
      titleEn: 'Real-time Market Prices',
      titleTe: 'రియల్-టైమ్ మార్కెట్ ధరలు',
      category: 'market',
      icon: Icons.trending_up_rounded,
      color: const Color(0xFF2E7D32),
      shortDescEn: 'Live mandi rates & MSP for all crops across AP',
      shortDescTe: 'AP అంతటా అన్ని పంటలకు లైవ్ మండి రేట్లు & MSP',
      benefitsEn: [
        'Compare prices across different market yards',
        'Know MSP before selling crops',
        'View weekly/monthly price trends',
        'Plan selling time for maximum profit',
        'Available for 100+ crops',
      ],
      benefitsTe: [
        'వేర్వేరు మార్కెట్ యార్డ్‌లలో ధరలు పోల్చండి',
        'పంటలు అమ్మడానికి ముందు MSP తెలుసుకోండి',
        'ధర ట్రెండ్‌లు చూడండి',
        'గరిష్ట లాభం కోసం అమ్మే సమయం ప్లాన్ చేయండి',
      ],
      detailEn: '''**Real-time Market Prices** 💰

**What You Get:**
• Live prices from 200+ market yards in AP
• Minimum Support Price (MSP) comparison
• District-wise price comparison
• Weekly & monthly price trend charts
• SMS alerts for price changes

**Current MSP Rates (2025-26):**
• Paddy (Common): ₹2,300/quintal
• Paddy (Grade A): ₹2,320/quintal
• Cotton (Medium Staple): ₹7,020/quintal
• Cotton (Long Staple): ₹7,520/quintal
• Groundnut: ₹6,377/quintal
• Maize: ₹2,090/quintal
• Jowar: ₹3,371/quintal
• Sunflower: ₹6,760/quintal
• Black Gram: ₹7,000/quintal
• Green Gram: ₹8,558/quintal

**How to Check:**
1. Visit apaims.ap.gov.in
2. Click "Market Prices"
3. Select District → Market Yard → Crop
4. View today's prices

**Rythu Bazaar Benefits:**
• Direct farmer-to-consumer sales
• No commission agents
• 15-20% better prices than middlemen
• Locations in all district HQs

**Portal:** apaims.ap.gov.in
**Helpline:** 1800-180-1551''',
      detailTe: '''**రియల్-టైమ్ మార్కెట్ ధరలు** 💰

**మీకు ఏం దొరుకుతుంది:**
• AP లో 200+ మార్కెట్ యార్డ్‌ల నుండి లైవ్ ధరలు
• MSP పోలిక
• జిల్లా వారీ ధరల పోలిక
• SMS అలర్ట్‌లు

**MSP రేట్లు:**
• వరి: ₹2,300/క్వింటాల్
• పత్తి: ₹7,020/క్వింటాల్
• వేరుశనగ: ₹6,377/క్వింటాల్

**ఎలా చెక్ చేయాలి:**
1. apaims.ap.gov.in సందర్శించండి
2. "మార్కెట్ ధరలు" నొక్కండి
3. జిల్లా → మార్కెట్ యార్డ్ → పంట ఎంచుకోండి

**రైతు బజార్ ప్రయోజనాలు:**
• నేరుగా వినియోగదారునికి
• కమీషన్ ఏజెంట్లు లేరు
• 15-20% మెరుగైన ధరలు

**హెల్ప్‌లైన్:** 1800-180-1551''',
    ),
    _APAIMSItem(
      id: 'weather_advisory',
      titleEn: 'Weather Advisory',
      titleTe: 'వాతావరణ సలహా',
      category: 'weather',
      icon: Icons.cloud_rounded,
      color: const Color(0xFF1565C0),
      shortDescEn: '5-7 day forecasts with crop-specific weather alerts',
      shortDescTe: 'పంట సంబంధిత వాతావరణ హెచ్చరికలతో 5-7 రోజుల అంచనా',
      benefitsEn: [
        'District & mandal-level weather forecasts',
        'Crop-specific weather alerts',
        'Free SMS notifications in Telugu',
        'Rainfall prediction for irrigation planning',
        'Wind speed alerts for spraying decisions',
      ],
      benefitsTe: [
        'జిల్లా & మండల స్థాయి వాతావరణ అంచనాలు',
        'తెలుగులో ఉచిత SMS నోటిఫికేషన్లు',
        'నీటిపారుదల ప్రణాళిక కోసం వర్షపాతం అంచనా',
      ],
      detailEn: '''**Weather Advisory for Farmers** 🌦️

**What You Get:**
• 5-7 day rainfall forecast
• Temperature (min/max) for your mandal
• Humidity & wind speed data
• Crop-specific weather alerts
• Extreme weather early warnings

**Weather-based Crop Advisories:**
🌧️ **Heavy Rain Alert:**
→ Drain excess water from fields
→ Postpone pesticide spraying
→ Harvest mature crops immediately

☀️ **Heat Wave Alert:**
→ Increase irrigation frequency
→ Apply mulching to retain moisture
→ Avoid noon-time field work

🌬️ **Strong Wind Alert:**
→ Provide support for tall crops
→ Delay chemical spraying
→ Secure farm structures

**Free SMS Service:**
Register your mobile at apaims.ap.gov.in
• Daily weather updates in Telugu
• Crop-specific advisories
• Extreme weather warnings

**Portal:** apaims.ap.gov.in
**Helpline:** 1800-180-1551''',
      detailTe: '''**వాతావరణ సలహా** 🌦️

**వాతావరణ ఆధారిత సలహాలు:**
🌧️ భారీ వర్షం → అదనపు నీరు తీయండి, మందు పిచికారీ వాయిదా
☀️ హీట్ వేవ్ → నీటిపారుదల పెంచండి
🌬️ గాలులు → పొడవైన పంటలకు అండ ఇవ్వండి

**ఉచిత SMS సేవ:**
apaims.ap.gov.in లో మొబైల్ రిజిస్టర్ చేయండి
• రోజువారీ తెలుగులో వాతావరణ అప్‌డేట్లు

**హెల్ప్‌లైన్:** 1800-180-1551''',
    ),
    _APAIMSItem(
      id: 'soil_health',
      titleEn: 'Soil Health Card',
      titleTe: 'సాయిల్ హెల్త్ కార్డ్',
      category: 'soil',
      icon: Icons.eco_rounded,
      color: const Color(0xFF795548),
      shortDescEn:
          'Soil test results with crop-wise fertilizer recommendations',
      shortDescTe: 'పంటల వారీ ఎరువు సిఫార్సులతో మట్టి పరీక్ష ఫలితాలు',
      benefitsEn: [
        'Know your soil NPK levels',
        'Get personalized fertilizer recommendations',
        'Save 20-30% on fertilizer costs',
        'Improve crop yield by 10-15%',
        'Free government service',
      ],
      benefitsTe: [
        'మీ మట్టి NPK స్థాయిలు తెలుసుకోండి',
        'వ్యక్తిగత ఎరువు సిఫార్సులు',
        'ఎరువు ఖర్చులో 20-30% ఆదా',
        'దిగుబడి 10-15% మెరుగుపరచండి',
        'ఉచిత ప్రభుత్వ సేవ',
      ],
      detailEn: '''**Soil Health Card** 🌱

**What is Soil Health Card?**
A government card showing your farm soil's nutrient status with crop-wise fertilizer recommendations.

**Soil Parameters Tested:**
• pH level (acidity/alkalinity)
• Nitrogen (N) - for leaf growth
• Phosphorus (P) - for root development
• Potassium (K) - for flowering/fruiting
• Organic Carbon - soil fertility indicator
• Micronutrients: Zinc, Iron, Copper, Manganese, Boron

**How to Get Your Card:**
1. Visit **apaims.ap.gov.in** → Soil Health
2. Or visit **soilhealth.dac.gov.in**
3. Enter State → District → Search by name
4. View results & download card

**To Get Fresh Soil Test:**
1. Collect soil from 6-8 spots in your field
2. Depth: 6 inches from surface
3. Mix samples → Take 500g
4. Submit to nearest Krishi Vigyan Kendra (KVK)
5. Results in 15-30 days (FREE)

**Benefits:**
✅ Right fertilizer = 20-30% cost savings
✅ Better yield with balanced nutrients
✅ Prevent soil degradation
✅ Required for some govt subsidy schemes

**Portal:** apaims.ap.gov.in & soilhealth.dac.gov.in''',
      detailTe: '''**సాయిల్ హెల్త్ కార్డ్** 🌱

**ఎలా పొందాలి:**
1. **apaims.ap.gov.in** → సాయిల్ హెల్త్
2. లేదా **soilhealth.dac.gov.in**
3. కొత్త పరీక్ష: KVK లో మట్టి నమూనా ఇవ్వండి (ఉచితం)

**ప్రయోజనాలు:**
✅ ఎరువు ఖర్చులో 20-30% ఆదా
✅ సమతుల్య పోషకాలతో మెరుగైన దిగుబడి
✅ కొన్ని ప్రభుత్వ రాయితీ పథకాలకు అవసరం

**హెల్ప్‌లైన్:** 1800-180-1551''',
    ),
    _APAIMSItem(
      id: 'pest_mgmt',
      titleEn: 'Pest & Disease Management',
      titleTe: 'చీడపీడల నిర్వహణ',
      category: 'pest',
      icon: Icons.bug_report_rounded,
      color: const Color(0xFFC62828),
      shortDescEn: 'Pest surveillance alerts & integrated pest management',
      shortDescTe: 'చీడపీడల నిరీక్షణ హెచ్చరికలు & సమగ్ర చీడపీడల నిర్వహణ',
      benefitsEn: [
        'Early warning for pest outbreaks',
        'Crop-specific pest identification',
        'IPM guidelines to reduce chemical use',
        'Report outbreaks for quick government response',
        'Save crop with timely action',
      ],
      benefitsTe: [
        'చీడపీడల వ్యాప్తికి ముందు హెచ్చరిక',
        'పంట సంబంధిత చీడపీడల గుర్తింపు',
        'రసాయన వాడకం తగ్గించడానికి IPM మార్గదర్శకాలు',
        'సకాలంలో చర్యతో పంట రక్షించండి',
      ],
      detailEn: '''**Pest & Disease Management** 🐛🛡️

**Current Pest Alerts for AP:**

**Paddy (Rice):**
• Stem Borer → Light trap + Trichogramma cards
• Brown Plant Hopper (BPH) → Avoid excess nitrogen
• Blast Disease → Fungicide spray (Tricyclazole)

**Cotton:**
• Pink Bollworm → Pheromone traps (5/acre)
• Whitefly → Neem oil spray
• Sucking Pests → Yellow sticky traps

**Chilli:**
• Thrips → Blue sticky traps + Spinosad spray
• Fruit Borer → Neem-based pesticides
• Leaf Curl Virus → Remove infected plants

**Groundnut:**
• Leaf Miner → Neem oil + chemical spray
• Tikka Disease → Mancozeb fungicide
• Red Hairy Caterpillar → Hand pick + light traps

**Integrated Pest Management (IPM):**
1. Cultural: Crop rotation, resistant varieties
2. Biological: Trichogramma, NPV (Nuclear Polyhedrosis Virus)
3. Mechanical: Traps (pheromone, light, sticky)
4. Chemical: Last resort, use recommended dose only

**Report Pest Outbreak:**
📞 Kisan Helpline: 1800-180-1551
📱 APAIMS portal → Report section
🏢 Agriculture Extension Office

**Portal:** apaims.ap.gov.in''',
      detailTe: '''**చీడపీడల నిర్వహణ** 🐛🛡️

**IPM పద్ధతులు:**
1. సాంస్కృతిక: పంట మార్పిడి, నిరోధక రకాలు
2. జీవసంబంధ: ట్రైకోగ్రామా, NPV
3. యాంత్రిక: ట్రాప్‌లు
4. రసాయన: చివరి ప్రయత్నం

**చీడపీడల నివేదన:**
📞 కిసాన్ హెల్ప్‌లైన్: 1800-180-1551
🏢 వ్యవసాయ విస్తరణ కార్యాలయం

**పోర్టల్:** apaims.ap.gov.in''',
    ),
    _APAIMSItem(
      id: 'crop_advisory',
      titleEn: 'Crop Planning & Advisory',
      titleTe: 'పంట ప్రణాళిక & సలహా',
      category: 'advisory',
      icon: Icons.agriculture_rounded,
      color: const Color(0xFF00695C),
      shortDescEn: 'Best crops for your area, season-wise sowing guidance',
      shortDescTe:
          'మీ ప్రాంతానికి ఉత్తమ పంటలు, సీజన్ వారీ విత్తన మార్గదర్శకత్వం',
      benefitsEn: [
        'Area-specific crop recommendations',
        'Season-wise sowing calendar',
        'Best varieties for your district',
        'Irrigation & fertilizer schedule',
        'Expected yield & income estimate',
      ],
      benefitsTe: [
        'ప్రాంత నిర్దిష్ట పంట సిఫార్సులు',
        'సీజన్ వారీ విత్తన క్యాలెండర్',
        'మీ జిల్లాకు ఉత్తమ రకాలు',
        'అంచనా దిగుబడి & ఆదాయ అంచనా',
      ],
      detailEn: '''**Crop Planning & Advisory** 🌾

**Kharif Season (June - October):**
• Paddy (Rice) - Main crop
• Cotton - Guntur, Prakasam, Kurnool
• Maize - East Godavari, Guntur
• Groundnut - Anantapur, Kurnool
• Chilli - Guntur belt
• Sugarcane - Krishna, West Godavari

**Rabi Season (October - March):**
• Bengal Gram (Chickpea)
• Sunflower
• Black Gram
• Green Gram
• Rabi Paddy - Delta areas

**Crop Selection Guidance:**
1. Check soil health card recommendations
2. Consider water availability (rain-fed vs irrigated)
3. Review last 3-year market price trends
4. Choose government-recommended varieties
5. Plan intercropping for risk reduction

**APAIMS Crop Advisory Features:**
• District-wise best crop recommendations
• Input requirement calculator
• Cost of cultivation estimates
• Expected yield per acre
• Break-even analysis

**Register for Personalized Advisory:**
1. Visit apaims.ap.gov.in
2. Register with Aadhaar + Mobile
3. Select village, survey number, crops
4. Get weekly advisories via SMS

**Helpline:** 1800-180-1551
**Portal:** apaims.ap.gov.in''',
      detailTe: '''**పంట ప్రణాళిక & సలహా** 🌾

**ఖరీఫ్ (జూన్-అక్టోబర్):** వరి, పత్తి, మొక్కజొన్న, వేరుశనగ
**రబీ (అక్టోబర్-మార్చి):** శనగ, పొద్దుతిరుగుడు, మినుములు

**పంట ఎంపిక మార్గదర్శకత్వం:**
1. సాయిల్ హెల్త్ కార్డ్ సిఫార్సులు చెక్ చేయండి
2. నీటి లభ్యత పరిగణించండి
3. మార్కెట్ ధర ట్రెండ్‌లు చూడండి
4. ప్రభుత్వ సిఫార్సు రకాలు ఎంచుకోండి

**హెల్ప్‌లైన్:** 1800-180-1551
**పోర్టల్:** apaims.ap.gov.in''',
    ),
    _APAIMSItem(
      id: 'subsidy_tracker',
      titleEn: 'Input Subsidy Tracker',
      titleTe: 'ఇన్‌పుట్ రాయితీ ట్రాకర్',
      category: 'advisory',
      icon: Icons.receipt_long_rounded,
      color: const Color(0xFFE65100),
      shortDescEn: 'Track fertilizer, seed & equipment subsidies',
      shortDescTe: 'ఎరువులు, విత్తనాలు & పరికరాల రాయితీలను ట్రాక్ చేయండి',
      benefitsEn: [
        'Track subsidy application status',
        'Know available subsidies for your crops',
        'Direct Benefit Transfer (DBT) tracking',
        'Input dealer and availability info',
        'Government scheme eligibility check',
      ],
      benefitsTe: [
        'రాయితీ దరఖాస్తు స్థితి ట్రాక్ చేయండి',
        'మీ పంటలకు అందుబాటులో ఉన్న రాయితీలు',
        'DBT ట్రాకింగ్',
        'ఇన్‌పుట్ డీలర్ సమాచారం',
      ],
      detailEn: '''**Input Subsidy Tracker** 📋💰

**Available Subsidies:**

**Seed Subsidies:**
• Paddy certified seeds: 50% subsidy
• Oilseed crops: 50% subsidy (max ₹1,200/ha)
• Pulses: 50% subsidy

**Fertilizer Subsidies:**
• Urea: Govt fixed price ₹242/45kg bag
• DAP: ₹1,350/50kg bag (after subsidy)
• MoP: ₹800-900/50kg bag
• Neem-coated urea mandate

**Equipment Subsidies:**
• Power Tiller: 50% (max ₹75,000)
• Sprayer: 50% (max ₹3,000)
• Drip Irrigation: 90% for SC/ST, 80% others
• Solar Pumps: 90% subsidy (PM KUSUM)

**How to Track:**
1. Visit apaims.ap.gov.in or DBT portal
2. Enter Aadhaar / Application number
3. View subsidy credit history
4. Check pending applications

**Required Documents:**
• Aadhaar Card
• Bank Passbook (for DBT)
• Land documents (Pattadar Passbook)

**Portal:** apaims.ap.gov.in
**Helpline:** 1800-180-1551''',
      detailTe: '''**ఇన్‌పుట్ రాయితీ ట్రాకర్** 📋💰

**విత్తన రాయితీలు:** 50% రాయితీ
**ఎరువు రాయితీలు:** ప్రభుత్వ ధరలో
**పరికరాల రాయితీలు:** 50-90%

**ఎలా ట్రాక్ చేయాలి:**
1. apaims.ap.gov.in లేదా DBT పోర్టల్
2. ఆధార్ / దరఖాస్తు నంబర్ నమోదు

**హెల్ప్‌లైన్:** 1800-180-1551''',
    ),
  ];

  List<_APAIMSItem> get _filteredServices {
    if (_selectedCategory == 'all') return _services;
    return _services
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: CustomScrollView(
                slivers: [
                  // Premium App Bar
                  SliverAppBar(
                    expandedHeight: 180,
                    pinned: true,
                    backgroundColor: const Color(0xFF00695C),
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF00695C),
                              Color(0xFF00897B),
                              Color(0xFF4DB6AC),
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Decorative circles
                            Positioned(
                              top: -40,
                              right: -40,
                              child: Container(
                                width: 160,
                                height: 160,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -20,
                              left: -20,
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                            ),
                            // Content
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 80, 20, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                            Icons.insights_rounded,
                                            color: Colors.white,
                                            size: 28),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              languageService.getTextDual(
                                                english: 'APAIMS',
                                                telugu: 'APAIMS',
                                              ),
                                              style: const TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                            Text(
                                              languageService.getTextDual(
                                                english:
                                                    'Agriculture Information Management',
                                                telugu:
                                                    'వ్యవసాయ సమాచార నిర్వహణ',
                                              ),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.white
                                                    .withValues(alpha: 0.85),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Category Filter
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            final isSelected = _selectedCategory == cat['id'];
                            return GestureDetector(
                              onTap: () => setState(
                                  () => _selectedCategory = cat['id']!),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? const LinearGradient(colors: [
                                          Color(0xFF00695C),
                                          Color(0xFF00897B),
                                        ])
                                      : null,
                                  color: isSelected ? null : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: isSelected
                                      ? null
                                      : Border.all(color: Colors.grey[300]!),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                              color: const Color(0xFF00695C)
                                                  .withValues(alpha: 0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2))
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  languageService.getTextDual(
                                    english: cat['en']!,
                                    telugu: cat['te']!,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // Key benefits banner
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF00695C).withValues(alpha: 0.08),
                              const Color(0xFF4DB6AC).withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: const Color(0xFF00695C)
                                  .withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lightbulb_outline_rounded,
                                color: Color(0xFF00695C), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                languageService.getTextDual(
                                  english:
                                      'APAIMS provides FREE real-time market prices, weather alerts & crop advisory to all registered farmers',
                                  telugu:
                                      'APAIMS నమోదైన రైతులందరికీ ఉచిత రియల్-టైమ్ మార్కెట్ ధరలు, వాతావరణ హెచ్చరికలు & పంట సలహా అందిస్తుంది',
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[700],
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 12)),

                  // Service Cards
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final svc = _filteredServices[index];
                          return _buildServiceCard(svc, languageService);
                        },
                        childCount: _filteredServices.length,
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceCard(
      _APAIMSItem service, LanguageService languageService) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openDetail(service, languageService),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [
              BoxShadow(
                color: service.color.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: service.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(service.icon, color: service.color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageService.getTextDual(
                            english: service.titleEn,
                            telugu: service.titleTe,
                          ),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: service.color,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          languageService.getTextDual(
                            english: service.shortDescEn,
                            telugu: service.shortDescTe,
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey[600],
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 14, color: Colors.grey[400]),
                ],
              ),
              const SizedBox(height: 12),
              // Benefits preview
              Text(
                languageService.getTextDual(
                    english: 'Key Benefits:', telugu: 'ముఖ్య ప్రయోజనాలు:'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              ...((languageService.currentLanguageCode == 'te'
                      ? service.benefitsTe
                      : service.benefitsEn)
                  .take(3)
                  .map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                size: 12, color: service.color),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(b,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                    height: 1.3,
                                  )),
                            ),
                          ],
                        ),
                      ))),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetail(_APAIMSItem service, LanguageService languageService) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _APAIMSDetailPage(service: service),
      ),
    );
  }
}

// ============ DETAIL PAGE ============

class _APAIMSDetailPage extends StatelessWidget {
  final _APAIMSItem service;
  const _APAIMSDetailPage({required this.service});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        final content = languageService.currentLanguageCode == 'te'
            ? service.detailTe
            : service.detailEn;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          appBar: AppBar(
            title: Text(
              languageService.getTextDual(
                english: service.titleEn,
                telugu: service.titleTe,
              ),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            backgroundColor: service.color,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: service.color.withValues(alpha: 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: service.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child:
                            Icon(service.icon, color: service.color, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              languageService.getTextDual(
                                english: service.titleEn,
                                telugu: service.titleTe,
                              ),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: service.color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              languageService.getTextDual(
                                english: service.shortDescEn,
                                telugu: service.shortDescTe,
                              ),
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Benefits section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: service.color.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: service.color.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star_rounded,
                              color: service.color, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            languageService.getTextDual(
                                english: 'Benefits', telugu: 'ప్రయోజనాలు'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: service.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...(languageService.currentLanguageCode == 'te'
                              ? service.benefitsTe
                              : service.benefitsEn)
                          .map((b) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.check_circle_rounded,
                                        size: 14, color: service.color),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(b,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[700],
                                            height: 1.4,
                                          )),
                                    ),
                                  ],
                                ),
                              )),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Detail content
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _buildFormattedContent(content),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormattedContent(String content) {
    final lines = content.split('\n');
    List<Widget> widgets = [];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 6));
      } else if (line.startsWith('**') && line.endsWith('**')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: Text(
            line.replaceAll('**', ''),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: service.color,
            ),
          ),
        ));
      } else if (line.contains('**')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: _buildRichText(line),
        ));
      } else if (line.startsWith('•') || line.startsWith('→')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.startsWith('→') ? '→ ' : '• ',
                  style: TextStyle(color: service.color, fontSize: 13)),
              Expanded(
                child: Text(
                  line.substring(1).trim(),
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey[700], height: 1.4),
                ),
              ),
            ],
          ),
        ));
      } else if (line.startsWith('✅') ||
          line.startsWith('📞') ||
          line.startsWith('📱') ||
          line.startsWith('🏢')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(line,
              style: TextStyle(
                  fontSize: 13, color: Colors.grey[700], height: 1.4)),
        ));
      } else if (RegExp(r'^\d+\.').hasMatch(line.trim())) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 3),
          child: Text(line,
              style: TextStyle(
                  fontSize: 13, color: Colors.grey[700], height: 1.4)),
        ));
      } else {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(line,
              style: TextStyle(
                  fontSize: 13, color: Colors.grey[700], height: 1.4)),
        ));
      }
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: widgets);
  }

  Widget _buildRichText(String text) {
    final parts = text.split('**');
    List<TextSpan> spans = [];
    for (int i = 0; i < parts.length; i++) {
      spans.add(TextSpan(
        text: parts[i],
        style: TextStyle(
          fontSize: 13,
          fontWeight: i % 2 == 1 ? FontWeight.w700 : FontWeight.normal,
          color: i % 2 == 1 ? service.color : Colors.grey[700],
          height: 1.4,
        ),
      ));
    }
    return RichText(text: TextSpan(children: spans));
  }
}

// ============ MODEL ============

class _APAIMSItem {
  final String id;
  final String titleEn;
  final String titleTe;
  final String category;
  final IconData icon;
  final Color color;
  final String shortDescEn;
  final String shortDescTe;
  final List<String> benefitsEn;
  final List<String> benefitsTe;
  final String detailEn;
  final String detailTe;

  const _APAIMSItem({
    required this.id,
    required this.titleEn,
    required this.titleTe,
    required this.category,
    required this.icon,
    required this.color,
    required this.shortDescEn,
    required this.shortDescTe,
    required this.benefitsEn,
    required this.benefitsTe,
    required this.detailEn,
    required this.detailTe,
  });
}
