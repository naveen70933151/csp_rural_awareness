import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../services/url_launcher_service.dart';
import '../services/activity_tracker_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import 'faq_screen.dart';
import 'eligibility_checker_screen.dart';
import 'survey_lookup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ActivityTrackerService _activityTracker =
      ActivityTrackerService.instance;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 720;

    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            title: Text(
              languageService.getTextDual(
                english: 'Profile',
                telugu: 'ప్రొఫైల్',
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal:
                  isWide ? screenWidth * 0.1 : AppConstants.defaultPadding,
              vertical: AppConstants.defaultPadding,
            ),
            child: Column(
              children: [
                // Profile Header
                _buildProfileHeader(languageService),

                const SizedBox(height: 16),

                // Language Selection Card
                _buildLanguageCard(languageService),

                const SizedBox(height: 16),

                // Settings Section
                _buildSettingsCard(languageService),

                const SizedBox(height: 16),

                // Support Section
                _buildSupportCard(languageService),

                const SizedBox(height: 16),

                // Activity Stats
                _buildActivityStats(languageService),

                const SizedBox(height: 32),

                // App Version
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(LanguageService languageService) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
              child: const Icon(Icons.person,
                  size: 40, color: AppColors.primaryGreen),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageService.getTextDual(
                      english: 'Demo User',
                      telugu: 'డెమో యూజర్',
                    ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    languageService.getTextDual(
                      english: 'Rural Community Member',
                      telugu: 'గ్రామీణ సమాజ సభ్యుడు',
                    ),
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 16, color: AppColors.secondaryText),
                      const SizedBox(width: 4),
                      Text(
                        languageService.getTextDual(
                          english: 'Andhra Pradesh, India',
                          telugu: 'ఆంధ్రప్రదేశ్, భారతదేశం',
                        ),
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageCard(LanguageService languageService) {
    final currentLangCode = languageService.currentLanguageCode;
    final languages = LanguageService.getSupportedLanguages();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.translate,
                      color: AppColors.primaryGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  languageService.getTextDual(
                    english: 'App Language',
                    telugu: 'యాప్ భాష',
                  ),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${languages.length} languages',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.primaryGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Language grid - show all languages
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: languages.map((lang) {
                final isSelected = lang['code'] == currentLangCode;
                return InkWell(
                  onTap: () => languageService.changeLanguage(lang['code']!),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryGreen
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryGreen
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryGreen.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          lang['nativeName']!,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lang['name']!,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected
                                ? Colors.white70
                                : AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(LanguageService languageService) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          // Notifications - functional toggle with persistence
          SwitchListTile(
            secondary:
                const Icon(Icons.notifications, color: AppColors.primaryGreen),
            title: Text(
              languageService.getTextDual(
                english: 'Notifications',
                telugu: 'నోటిఫికేషన్లు',
                hindi: 'सूचनाएँ',
                tamil: 'அறிவிப்புகள்',
                kannada: 'ಅಧಿಸೂಚನೆಗಳು',
                bengali: 'বিজ্ঞপ্তি',
              ),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              _activityTracker.notificationsEnabled
                  ? languageService.getTextDual(
                      english: 'Scheme updates & alerts enabled',
                      telugu: 'పథక నవీకరణలు & అలర్ట్‌లు ఆన్ చేయబడ్డాయి',
                      hindi: 'योजना अपडेट और अलर्ट सक्रिय',
                      tamil:
                          'திட்ட புதுப்பிப்புகள் & எச்சரிக்கைகள் இயக்கப்பட்டன',
                    )
                  : languageService.getTextDual(
                      english: 'Notifications are off',
                      telugu: 'నోటిఫికేషన్లు ఆఫ్',
                      hindi: 'सूचनाएँ बंद हैं',
                      tamil: 'அறிவிப்புகள் முடக்கப்பட்டன',
                    ),
              style:
                  const TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),
            value: _activityTracker.notificationsEnabled,
            onChanged: (val) {
              _activityTracker.setNotificationsEnabled(val);
              setState(() {});
            },
            activeColor: AppColors.primaryGreen,
          ),
          const Divider(height: 1),
          // Bookmarks - navigate to search
          _buildSettingsItem(
            icon: Icons.bookmark,
            title: languageService.getTextDual(
              english: 'Saved Portals',
              telugu: 'సేవ్ చేసిన పోర్టల్‌లు',
            ),
            subtitle: languageService.getTextDual(
              english: 'Quick access to your bookmarks',
              telugu: 'మీ బుక్‌మార్క్‌లకు త్వరిత యాక్సెస్',
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(languageService.getTextDual(
                    english: 'No bookmarks yet. Browse portals to save them!',
                    telugu:
                        'ఇంకా బుక్‌మార్క్‌లు లేవు. పోర్టల్‌లను బ్రౌజ్ చేసి సేవ్ చేయండి!',
                  )),
                  backgroundColor: AppColors.info,
                ),
              );
            },
          ),
          const Divider(height: 1),
          // History
          _buildSettingsItem(
            icon: Icons.history,
            title: languageService.getTextDual(
              english: 'Recent Activity',
              telugu: 'ఇటీవలి కార్యాచరణ',
            ),
            subtitle: languageService.getTextDual(
              english: 'Portals and services you viewed',
              telugu: 'మీరు చూసిన పోర్టల్‌లు మరియు సేవలు',
            ),
            onTap: () => _showRecentActivity(context, languageService),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(LanguageService languageService) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _buildSettingsItem(
            icon: Icons.help,
            title: languageService.getTextDual(
              english: 'Help & Support',
              telugu: 'సహాయం మరియు మద్దతు',
            ),
            subtitle: languageService.getTextDual(
              english: 'FAQs, guides and support',
              telugu: 'తరచుగా అడిగే ప్రశ్నలు, గైడ్లు మరియు మద్దతు',
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FAQScreen()),
            ),
          ),
          const Divider(height: 1),
          _buildSettingsItem(
            icon: Icons.phone_in_talk,
            title: languageService.getTextDual(
              english: 'Helplines',
              telugu: 'హెల్ప్‌లైన్‌లు',
            ),
            subtitle: languageService.getTextDual(
              english: 'Call government helplines',
              telugu: 'ప్రభుత్వ హెల్ప్‌లైన్‌లకు కాల్ చేయండి',
            ),
            onTap: () => _showHelplineDialog(context, languageService),
          ),
          const Divider(height: 1),
          _buildSettingsItem(
            icon: Icons.fact_check,
            title: languageService.getTextDual(
              english: 'Eligibility Checker',
              telugu: 'అర్హత పరిశీలకుడు',
            ),
            subtitle: languageService.getTextDual(
              english: 'Check scheme eligibility',
              telugu: 'పథక అర్హత తనిఖీ చేయండి',
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const EligibilityCheckerScreen()),
            ),
          ),
          const Divider(height: 1),
          _buildSettingsItem(
            icon: Icons.map,
            title: languageService.getTextDual(
              english: 'Land Records',
              telugu: 'భూమి రికార్డులు',
            ),
            subtitle: languageService.getTextDual(
              english: 'Survey number lookup',
              telugu: 'సర్వే నంబర్ శోధన',
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SurveyLookupScreen()),
            ),
          ),
          const Divider(height: 1),
          _buildSettingsItem(
            icon: Icons.feedback,
            title: languageService.getTextDual(
              english: 'Feedback',
              telugu: 'అభిప్రాయం',
            ),
            subtitle: languageService.getTextDual(
              english: 'Share your thoughts',
              telugu: 'మీ ఆలోచనలను పంచుకోండి',
            ),
            onTap: () => _showFeedbackDialog(context, languageService),
          ),
          const Divider(height: 1),
          _buildSettingsItem(
            icon: Icons.info,
            title: languageService.getTextDual(
              english: 'About',
              telugu: 'గురించి',
            ),
            subtitle: languageService.getTextDual(
              english: 'App version and info',
              telugu: 'అప్ వెర్షన్ మరియు సమాచారం',
            ),
            onTap: () => _showAboutDialog(context, languageService),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityStats(LanguageService languageService) {
    final stats = _activityTracker.stats;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              languageService.getTextDual(
                english: 'Your Activity',
                telugu: 'మీ కార్యాచరణ',
                hindi: 'आपकी गतिविधि',
                tamil: 'உங்கள் செயல்பாடு',
                kannada: 'ನಿಮ್ಮ ಚಟುವಟಿಕೆ',
                bengali: 'আপনার কার্যকলাপ',
              ),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    value: '${stats['services_viewed'] ?? 0}',
                    label: languageService.getTextDual(
                      english: 'Services\nViewed',
                      telugu: 'చూసిన\nసేవలు',
                      hindi: 'देखी गई\nसेवाएँ',
                      tamil: 'பார்த்த\nசேவைகள்',
                    ),
                    icon: Icons.visibility,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    value: '${stats['bookmarks'] ?? 0}',
                    label: languageService.getTextDual(
                      english: 'Bookmarks',
                      telugu: 'బుక్‌మార్క్‌లు',
                      hindi: 'बुकमार्क',
                      tamil: 'புத்தகக்குறிகள்',
                    ),
                    icon: Icons.bookmark,
                    color: AppColors.accentOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    value: '${stats['searches'] ?? 0}',
                    label: languageService.getTextDual(
                      english: 'Searches',
                      telugu: 'వెతకలు',
                      hindi: 'खोज',
                      tamil: 'தேடல்கள்',
                    ),
                    icon: Icons.search,
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRecentActivity(
      BuildContext context, LanguageService languageService) {
    final langCode = languageService.currentLanguageCode;
    final activities = _activityTracker.activities;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              languageService.getTextDual(
                english: 'Recent Activity',
                telugu: 'ఇటీవలి కార్యాచరణ',
                hindi: 'हाल की गतिविधि',
                tamil: 'சமீபத்திய செயல்பாடு',
                kannada: 'ಇತ್ತೀಚಿನ ಚಟುವಟಿಕೆ',
                bengali: 'সাম্প্রতিক কার্যকলাপ',
              ),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            if (activities.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text(
                      languageService.getTextDual(
                        english: 'No recent activity. Start exploring portals!',
                        telugu:
                            'ఇటీవలి కార్యాచరణ లేదు. పోర్టల్‌లను అన్వేషించడం ప్రారంభించండి!',
                        hindi:
                            'कोई हाल की गतिविधि नहीं। पोर्टल एक्सप्लोर करना शुरू करें!',
                      ),
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: activities.length > 10 ? 10 : activities.length,
                  itemBuilder: (context, index) {
                    final activity = activities[index];
                    return _buildActivityItem(
                      icon:
                          IconData(activity.icon, fontFamily: 'MaterialIcons'),
                      title: activity.getLocalizedTitle(langCode),
                      time: _activityTracker.getTimeAgo(
                          activity.timestamp, langCode),
                      color: Color(activity.color),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String time,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(time,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryGreen),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
      ),
      trailing: const Icon(Icons.arrow_forward_ios,
          size: 16, color: AppColors.secondaryText),
      onTap: onTap,
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style:
                const TextStyle(fontSize: 10, color: AppColors.secondaryText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showHelplineDialog(
      BuildContext context, LanguageService languageService) {
    final isEnglish = languageService.currentLanguageCode == 'en';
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
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isEnglish ? 'Government Helplines' : 'ప్రభుత్వ హెల్ప్‌లైన్‌లు',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildHelplineItem(context,
                icon: Icons.agriculture,
                name: isEnglish ? 'Kisan Call Center' : 'కిసాన్ కాల్ సెంటర్',
                number: '1800-180-1551',
                description: isEnglish ? 'Toll-free, 24x7' : 'టోల్-ఫ్రీ, 24x7'),
            _buildHelplineItem(context,
                icon: Icons.account_balance,
                name: 'PM Kisan',
                number: '155261',
                description:
                    isEnglish ? 'PM Kisan Helpline' : 'PM కిసాన్ హెల్ప్‌లైన్'),
            _buildHelplineItem(context,
                icon: Icons.landscape,
                name: isEnglish ? 'Meebhoomi' : 'మీభూమి',
                number: '1800-425-4440',
                description: isEnglish ? 'Land Records' : 'భూమి రికార్డులు'),
            _buildHelplineItem(context,
                icon: Icons.home_work,
                name: isEnglish ? 'Grama Sachivalayam' : 'గ్రామ సచివాలయం',
                number: '1902',
                description: isEnglish ? 'Village Services' : 'గ్రామ సేవలు'),
            _buildHelplineItem(context,
                icon: Icons.security,
                name: 'PMFBY',
                number: '1800-180-1551',
                description: isEnglish ? 'Crop Insurance' : 'పంట బీమా'),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildHelplineItem(
    BuildContext context, {
    required IconData icon,
    required String name,
    required String number,
    required String description,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primaryGreen),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$number • $description'),
      trailing: IconButton(
        icon: const Icon(Icons.phone, color: AppColors.primaryGreen),
        onPressed: () {
          Navigator.pop(context);
          UrlLauncherService.instance.makeCall(number);
        },
      ),
      onTap: () {
        Navigator.pop(context);
        UrlLauncherService.instance.makeCall(number);
      },
    );
  }

  void _showFeedbackDialog(
      BuildContext context, LanguageService languageService) {
    final isEnglish = languageService.currentLanguageCode == 'en';
    final feedbackController = TextEditingController();
    int selectedRating = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(isEnglish ? 'Send Feedback' : 'అభిప్రాయం పంపండి'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish
                      ? 'Rate your experience:'
                      : 'మీ అనుభవాన్ని రేట్ చేయండి:',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < selectedRating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
                      ),
                      onPressed: () =>
                          setState(() => selectedRating = index + 1),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: isEnglish
                        ? 'Tell us your thoughts...'
                        : 'మీ ఆలోచనలు చెప్పండి...',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isEnglish ? 'Cancel' : 'రద్దు చేయండి'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isEnglish
                        ? 'Thank you for your feedback!'
                        : 'మీ అభిప్రాయానికి ధన్యవాదాలు!'),
                    backgroundColor: AppColors.primaryGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(isEnglish ? 'Submit' : 'సమర్పించండి'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          languageService.getTextDual(
            english: 'About Rural Portal Guide',
            telugu: 'గ్రామీణ పోర్టల్ గైడ్ గురించి',
          ),
        ),
        content: Text(
          languageService.getTextDual(
            english: 'Version: ${AppConstants.appVersion}\n\n'
                'Rural Portal Guide helps rural communities in Andhra Pradesh learn about and access government portals and services.\n\n'
                'Features:\n'
                '• Portal information and guidance\n'
                '• Multi-language support (22+ languages)\n'
                '• AI-powered chatbot assistance\n'
                '• Scheme eligibility checker\n'
                '• Offline access to essential information',
            telugu: 'వెర్షన్: ${AppConstants.appVersion}\n\n'
                'గ్రామీణ పోర్టల్ గైడ్ ఆంధ్రప్రదేశ్‌లోని గ్రామీణ సమాజాలకు ప్రభుత్వ పోర్టల్‌లు మరియు సేవల గురించి తెలుసుకోవడంలో సహాయపడుతుంది.\n\n'
                'లక్షణాలు:\n'
                '• పోర్టల్ సమాచారం మరియు మార్గదర్శకత్వం\n'
                '• బహుభాషా మద్దతు (22+ భాషలు)\n'
                '• AI-శక్తి చాట్‌బాట్ సహాయం\n'
                '• పథక అర్హత పరిశీలన\n'
                '• ఆఫ్‌లైన్ యాక్సెస్',
          ),
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(languageService.getTextDual(
                english: 'Close', telugu: 'మూసివేయి')),
          ),
        ],
      ),
    );
  }
}
