/// Seasonal Alerts Widget
/// Displays important seasonal alerts for farmers
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chatbot_models.dart';
import '../services/enhanced_language_service.dart';
import '../services/url_launcher_service.dart';
import '../utils/app_colors.dart';

class SeasonalAlertsWidget extends StatelessWidget {
  final List<SeasonalAlert>? alerts;
  final bool showAll;

  const SeasonalAlertsWidget({
    super.key,
    this.alerts,
    this.showAll = false,
  });

  List<SeasonalAlert> _getDefaultAlerts() {
    final now = DateTime.now();
    final month = now.month;

    List<SeasonalAlert> defaultAlerts = [];

    // Kharif season alerts (June - October)
    if (month >= 6 && month <= 10) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_kharif_sowing',
        title: 'Kharif Sowing Season',
        titleTelugu: 'ఖరీఫ్ విత్తనం సీజన్',
        description:
            'It\'s kharif sowing season. Register for PMFBY crop insurance before the deadline. Contact your nearest CSC or bank.',
        descriptionTelugu:
            'ఇది ఖరీఫ్ విత్తనం సీజన్. గడువులోపు PMFBY పంట బీమాకు నమోదు చేసుకోండి. మీ సమీపంలోని CSC లేదా బ్యాంకును సంప్రదించండి.',
        alertType: 'scheme_deadline',
        priority: 'high',
        startDate: DateTime(now.year, 6, 1),
        endDate: DateTime(now.year, 7, 31),
        relatedSchemeId: 'PMFBY',
        actionUrl: 'https://pmfby.gov.in',
      ));
    }

    // Rabi season alerts (October - March)
    if (month >= 10 || month <= 3) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_rabi_season',
        title: 'Rabi Season Advisory',
        titleTelugu: 'రబీ సీజన్ సలహా',
        description:
            'Rabi season is here. Prepare your land and register for crop insurance. Check PM Kisan beneficiary status.',
        descriptionTelugu:
            'రబీ సీజన్ వచ్చింది. మీ భూమిని సిద్ధం చేసుకోండి మరియు పంట బీమాకు నమోదు చేసుకోండి. PM కిసాన్ లబ్ధిదారుల స్థితిని తనిఖీ చేయండి.',
        alertType: 'seasonal_info',
        priority: 'medium',
        startDate: DateTime(now.year, 10, 1),
        endDate: DateTime(now.year + 1, 3, 31),
        relatedSchemeId: 'PM Kisan',
        actionUrl: 'https://pmkisan.gov.in',
      ));
    }

    // PM Kisan installment alerts (Apr, Aug, Dec)
    if (month == 4 || month == 8 || month == 12) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_pmkisan_installment',
        title: 'PM Kisan Installment',
        titleTelugu: 'PM కిసాన్ వాయిదా',
        description:
            'PM Kisan installment is being released this month. Check your bank account and verify beneficiary status.',
        descriptionTelugu:
            'PM కిసాన్ వాయిదా ఈ నెలలో విడుదల అవుతోంది. మీ బ్యాంక్ ఖాతాను తనిఖీ చేసి లబ్ధిదారుల స్థితిని ధృవీకరించండి.',
        alertType: 'scheme_deadline',
        priority: 'high',
        startDate: DateTime(now.year, month, 1),
        endDate: DateTime(now.year, month, 28),
        relatedSchemeId: 'PM Kisan',
        actionUrl: 'https://pmkisan.gov.in/BeneficiaryStatus.aspx',
      ));
    }

    // PM Kisan e-KYC Reminder - Always active (mandatory)
    defaultAlerts.add(SeasonalAlert(
      id: 'alert_ekyc_mandatory',
      title: 'PM Kisan e-KYC Mandatory',
      titleTelugu: 'PM కిసాన్ e-KYC తప్పనిసరి',
      description:
          'e-KYC is mandatory for PM Kisan benefits. Complete Aadhaar OTP-based e-KYC at pmkisan.gov.in or visit your nearest CSC. Payment will be blocked without e-KYC.',
      descriptionTelugu:
          'PM కిసాన్ ప్రయోజనాలకు e-KYC తప్పనిసరి. pmkisan.gov.in లో ఆధార్ OTP ఆధారిత e-KYC పూర్తి చేయండి. e-KYC లేకుండా చెల్లింపు నిలిచిపోతుంది.',
      alertType: 'scheme_deadline',
      priority: 'high',
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      relatedSchemeId: 'PM Kisan',
      actionUrl: 'https://pmkisan.gov.in',
    ));

    // Land records update reminder
    defaultAlerts.add(SeasonalAlert(
      id: 'alert_land_records',
      title: 'Land Records Verification',
      titleTelugu: 'భూమి రికార్డుల ధృవీకరణ',
      description:
          'Verify your land records on Meebhoomi portal. Ensure Aadhaar is linked for scheme benefits.',
      descriptionTelugu:
          'మీభూమి పోర్టల్‌లో మీ భూమి రికార్డులను ధృవీకరించండి. పథక ప్రయోజనాల కోసం ఆధార్ అనుసంధానం ఉందని నిర్ధారించుకోండి.',
      alertType: 'general_info',
      priority: 'low',
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      relatedSchemeId: 'Meebhoomi',
      actionUrl: 'https://meebhoomi.ap.gov.in',
    ));

    // APAIMS Market Prices Alert - Always active
    defaultAlerts.add(SeasonalAlert(
      id: 'alert_apaims_prices',
      title: 'Check Today\'s Mandi Prices',
      titleTelugu: 'నేటి మండి ధరలు చెక్ చేయండి',
      description:
          'Check real-time crop market prices before selling. Compare MSP rates with local mandi prices on APAIMS portal. Sell at the right time for maximum profit!',
      descriptionTelugu:
          'అమ్మకానికి ముందు రియల్-టైమ్ పంట మార్కెట్ ధరలు చెక్ చేయండి. APAIMS పోర్టల్‌లో MSP రేట్లను స్థానిక మండి ధరలతో పోల్చండి.',
      alertType: 'general_info',
      priority: 'medium',
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      relatedSchemeId: 'APAIMS',
      actionUrl: 'https://apaims.ap.gov.in',
    ));

    // Soil Health Card Reminder
    if (month >= 1 && month <= 4) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_soil_health',
        title: 'Get Soil Health Card',
        titleTelugu: 'సాయిల్ హెల్త్ కార్డ్ పొందండి',
        description:
            'Best time to get soil tested before Kharif. Submit soil samples at nearest KVK for FREE analysis. Save 20-30% on fertilizer costs with right recommendations.',
        descriptionTelugu:
            'ఖరీఫ్ ముందు మట్టి పరీక్ష చేయించడానికి ఉత్తమ సమయం. ఉచిత విశ్లేషణ కోసం సమీపంలోని KVK లో మట్టి నమూనాలు సమర్పించండి.',
        alertType: 'seasonal_info',
        priority: 'medium',
        startDate: DateTime(now.year, 1, 1),
        endDate: DateTime(now.year, 4, 30),
        relatedSchemeId: 'APAIMS',
        actionUrl: 'https://soilhealth.dac.gov.in',
      ));
    }

    // Fertilizer Subsidy Alert
    defaultAlerts.add(SeasonalAlert(
      id: 'alert_fertilizer_subsidy',
      title: 'Fertilizer Subsidy via DBT',
      titleTelugu: 'DBT ద్వారా ఎరువు రాయితీ',
      description:
          'Government fertilizers available at subsidized rates. Buy from authorized dealers only. Subsidy credited directly to your account via DBT. Report any overcharging to helpline.',
      descriptionTelugu:
          'ప్రభుత్వ ఎరువులు రాయితీ రేట్లలో అందుబాటులో. అధీకృత డీలర్ల నుండి మాత్రమే కొనండి. DBT ద్వారా రాయితీ నేరుగా మీ ఖాతాలో.',
      alertType: 'general_info',
      priority: 'low',
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      relatedSchemeId: 'APAIMS',
      actionUrl: 'https://apaims.ap.gov.in',
    ));

    // Weather advisory (monsoon)
    if (month >= 6 && month <= 9) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_monsoon',
        title: 'Monsoon Weather Alert',
        titleTelugu: 'వర్షాకాలం వాతావరణ హెచ్చరిక',
        description:
            'Heavy rainfall expected. Ensure proper drainage in fields. Report crop damage within 72 hours for insurance claims.',
        descriptionTelugu:
            'భారీ వర్షపాతం అంచనా. పొలాల్లో సరైన పారుదల ఉండేలా చూసుకోండి. బీమా క్లెయిమ్‌ల కోసం పంట నష్టాన్ని 72 గంటల్లోపు నివేదించండి.',
        alertType: 'weather_alert',
        priority: 'high',
        startDate: DateTime(now.year, 6, 1),
        endDate: DateTime(now.year, 9, 30),
        relatedSchemeId: 'PMFBY',
        actionUrl: 'https://pmfby.gov.in',
      ));
    }

    // Summer advisory (March - May)
    if (month >= 3 && month <= 5) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_summer_advisory',
        title: 'Summer Crop Advisory',
        titleTelugu: 'వేసవి పంట సలహా',
        description:
            'High temperatures expected. Increase irrigation frequency, apply mulching. Consider drought-resistant varieties for summer crops. Avoid noon-time field work.',
        descriptionTelugu:
            'అధిక ఉష్ణోగ్రతలు అంచనా. నీటిపారుదల పెంచండి, మల్చింగ్ వేయండి. వేసవి పంటలకు కరువు నిరోధక రకాలు పరిగణించండి.',
        alertType: 'weather_alert',
        priority: 'medium',
        startDate: DateTime(now.year, 3, 1),
        endDate: DateTime(now.year, 5, 31),
        relatedSchemeId: 'APAIMS',
        actionUrl: 'https://apaims.ap.gov.in',
      ));
    }

    // Rabi crop harvest advisory (Feb - Mar)
    if (month >= 2 && month <= 3) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_rabi_harvest',
        title: 'Rabi Harvest Time',
        titleTelugu: 'రబీ పంట కోత సమయం',
        description:
            'Rabi crops are ready for harvest. Check APAIMS for current MSP rates. Register with e-NAM for better prices. Store grain properly to avoid post-harvest losses.',
        descriptionTelugu:
            'రబీ పంటలు కోతకు సిద్ధం. ప్రస్తుత MSP రేట్ల కోసం APAIMS చెక్ చేయండి. మెరుగైన ధరల కోసం e-NAM లో నమోదు చేసుకోండి.',
        alertType: 'seasonal_info',
        priority: 'high',
        startDate: DateTime(now.year, 2, 1),
        endDate: DateTime(now.year, 3, 31),
        relatedSchemeId: 'APAIMS',
        actionUrl: 'https://apaims.ap.gov.in',
      ));
    }

    // AP Pattadar Passbook update notice
    defaultAlerts.add(SeasonalAlert(
      id: 'alert_pattadar_update',
      title: 'Update Pattadar Passbook',
      titleTelugu: 'పట్టాదార్ పాస్‌బుక్ అప్‌డేట్',
      description:
          'Ensure your Pattadar Passbook is updated with correct name & Aadhaar. Visit Meebhoomi or MRO office. Required for all government schemes and bank loans.',
      descriptionTelugu:
          'మీ పట్టాదార్ పాస్‌బుక్ సరైన పేరు & ఆధార్‌తో అప్‌డేట్ చేయబడిందని నిర్ధారించుకోండి. మీభూమి లేదా MRO కార్యాలయం సందర్శించండి.',
      alertType: 'general_info',
      priority: 'low',
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      relatedSchemeId: 'Meebhoomi',
      actionUrl: 'https://meebhoomi.ap.gov.in',
    ));

    // Pest alert (Nov - Feb for Rabi)
    if (month >= 11 || month <= 2) {
      defaultAlerts.add(SeasonalAlert(
        id: 'alert_rabi_pest',
        title: 'Rabi Pest Surveillance',
        titleTelugu: 'రబీ చీడపీడల నిరీక్షణ',
        description:
            'Watch for pod borer in Bengal Gram, aphids in mustard. Use pheromone traps & IPM methods. Report outbreaks to agriculture extension office immediately.',
        descriptionTelugu:
            'బెంగాల్ గ్రామ్‌లో కాయ తొలుచు పురుగు, ఆవాలో పేను కోసం చూడండి. ఫెరోమోన్ ట్రాప్‌లు & IPM పద్ధతులు ఉపయోగించండి.',
        alertType: 'weather_alert',
        priority: 'medium',
        startDate: DateTime(now.year - 1, 11, 1),
        endDate: DateTime(now.year, 2, 28),
        relatedSchemeId: 'APAIMS',
        actionUrl: 'https://apaims.ap.gov.in',
      ));
    }

    // Kisan Credit Card renewal reminder (always)
    defaultAlerts.add(SeasonalAlert(
      id: 'alert_kcc_renewal',
      title: 'Renew Kisan Credit Card',
      titleTelugu: 'కిసాన్ క్రెడిట్ కార్డ్ పునరుద్ధరించండి',
      description:
          'Check your KCC renewal date. Renew on time to avail crop loans at 4% interest (with govt subsidy). Visit your bank branch with updated land documents.',
      descriptionTelugu:
          'మీ KCC పునరుద్ధరణ తేదీ చెక్ చేయండి. 4% వడ్డీతో పంట రుణాలు పొందడానికి సమయానికి పునరుద్ధరించండి.',
      alertType: 'general_info',
      priority: 'low',
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      relatedSchemeId: 'PM Kisan',
      actionUrl: 'https://pmkisan.gov.in',
    ));

    return defaultAlerts.where((alert) {
      return now.isAfter(alert.validFrom) && now.isBefore(alert.validTo);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final isEnglish = languageService.currentLanguageCode == 'en';

    final activeAlerts = alerts ?? _getDefaultAlerts();
    // Sort by priority: high first, then medium, then low
    activeAlerts.sort((a, b) {
      const priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
      return (priorityOrder[a.priority] ?? 3)
          .compareTo(priorityOrder[b.priority] ?? 3);
    });

    final displayAlerts =
        showAll ? activeAlerts : activeAlerts.take(5).toList();

    if (displayAlerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.notifications_active,
                    color: AppColors.primaryGreen,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isEnglish ? 'Alerts & Advisories' : 'హెచ్చరికలు & సలహాలు',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${activeAlerts.length}',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (!showAll && activeAlerts.length > 5)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AllAlertsScreen(
                          alerts: activeAlerts,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    isEnglish
                        ? 'View All (${activeAlerts.length})'
                        : 'అన్నీ చూడండి (${activeAlerts.length})',
                    style: TextStyle(color: AppColors.primaryGreen),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: showAll ? null : 160,
          child: showAll
              ? Column(
                  children: displayAlerts
                      .map(
                          (alert) => _buildAlertCard(context, alert, isEnglish))
                      .toList(),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: displayAlerts.length,
                  itemBuilder: (context, index) {
                    return _buildAlertCard(
                        context, displayAlerts[index], isEnglish,
                        isHorizontal: true);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    SeasonalAlert alert,
    bool isEnglish, {
    bool isHorizontal = false,
  }) {
    final Color cardColor = _getAlertColor(alert.priority);
    final IconData alertIcon = _getAlertIcon(alert.alertType);

    return Container(
      width: isHorizontal ? 280 : null,
      margin: EdgeInsets.only(
        left: isHorizontal ? 4 : 16,
        right: isHorizontal ? 4 : 16,
        bottom: isHorizontal ? 0 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cardColor.withOpacity(0.9),
            cardColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _showAlertDetails(context, alert, isEnglish);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        alertIcon,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _getPriorityLabel(alert.priority, isEnglish),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (alert.relatedScheme != null) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    alert.relatedScheme!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isEnglish
                                ? alert.title
                                : (alert.titleTelugu.isNotEmpty
                                    ? alert.titleTelugu
                                    : alert.title),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    isEnglish
                        ? alert.message
                        : (alert.messageTelugu.isNotEmpty
                            ? alert.messageTelugu
                            : alert.message),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                      height: 1.4,
                    ),
                    maxLines: isHorizontal ? 3 : 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEnglish ? 'Tap for details' : 'వివరాల కోసం నొక్కండి',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 10,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white.withOpacity(0.7),
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAlertDetails(
      BuildContext context, SeasonalAlert alert, bool isEnglish) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getAlertColor(alert.priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getAlertIcon(alert.alertType),
                    color: _getAlertColor(alert.priority),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getAlertColor(alert.priority),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getPriorityLabel(alert.priority, isEnglish),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (alert.relatedScheme != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              alert.relatedScheme!,
                              style: TextStyle(
                                color: AppColors.primaryGreen,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEnglish
                            ? alert.title
                            : (alert.titleTelugu.isNotEmpty
                                ? alert.titleTelugu
                                : alert.title),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              isEnglish
                  ? alert.message
                  : (alert.messageTelugu.isNotEmpty
                      ? alert.messageTelugu
                      : alert.message),
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 15,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isEnglish
                        ? 'Valid: ${_formatDate(alert.validFrom)} - ${_formatDate(alert.validTo)}'
                        : 'వ్యాలిడ్: ${_formatDate(alert.validFrom)} - ${_formatDate(alert.validTo)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (alert.actionUrl != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final url = alert.actionUrl;
                    Navigator.pop(context);

                    if (url == null || url.isEmpty) {
                      return;
                    }

                    final success =
                        await UrlLauncherService.instance.openUrl(url);

                    if (!context.mounted) {
                      return;
                    }

                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEnglish
                                ? 'Could not open portal: $url'
                                : 'పోర్టల్ తెరవడం కాలేదు: $url',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: Text(
                    isEnglish ? 'Visit Portal' : 'పోర్టల్ సందర్శించండి',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Color _getAlertColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red.shade600;
      case 'medium':
        return Colors.orange.shade600;
      case 'low':
        return Colors.blue.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getAlertIcon(String alertType) {
    switch (alertType) {
      case 'scheme_deadline':
        return Icons.timer;
      case 'seasonal_info':
        return Icons.eco;
      case 'weather_alert':
        return Icons.thunderstorm;
      case 'general_info':
        return Icons.info;
      default:
        return Icons.notification_important;
    }
  }

  String _getPriorityLabel(String priority, bool isEnglish) {
    switch (priority) {
      case 'high':
        return isEnglish ? 'URGENT' : 'అత్యవసరం';
      case 'medium':
        return isEnglish ? 'IMPORTANT' : 'ముఖ్యమైన';
      case 'low':
        return isEnglish ? 'INFO' : 'సమాచారం';
      default:
        return priority.toUpperCase();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

/// Screen to view all alerts
class AllAlertsScreen extends StatelessWidget {
  final List<SeasonalAlert> alerts;

  const AllAlertsScreen({super.key, required this.alerts});

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final isEnglish = languageService.currentLanguageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEnglish ? 'All Alerts' : 'అన్ని హెచ్చరికలు',
        ),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: SeasonalAlertsWidget(
          alerts: alerts,
          showAll: true,
        ),
      ),
    );
  }
}
