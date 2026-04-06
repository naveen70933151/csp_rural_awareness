import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../services/database_service.dart';
import '../services/ml_service.dart';
import '../services/auth_service.dart';
import '../services/activity_tracker_service.dart';
import '../models/portal_model.dart';
import '../models/user_model.dart';
import '../widgets/portal_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/language_selector.dart';
import '../widgets/chatbot_widget.dart';
import '../widgets/seasonal_alerts_widget.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import 'portal_detail_screen.dart';
import 'search_screen.dart';
import 'profile_screen.dart';
import 'admin_panel_screen.dart';
import 'survey_lookup_screen.dart';
import 'eligibility_checker_screen.dart';
import 'faq_screen.dart';
import 'agriculture_services_screen.dart';
import 'non_agriculture_services_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Portal> _portals = [];
  List<MLRecommendation> _recommendations = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load portals from database
      final portals = await DatabaseService.instance.getAllPortals();

      // Generate recommendations (using a demo user ID)
      final recommendations =
          await MLService.instance.generateRecommendations('demo_user');

      setState(() {
        _portals = portals;
        _recommendations = recommendations;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _reloadScreen() async {
    setState(() {
      _isLoading = true;
    });
    await _loadData();
  }

  void _onPortalTap(Portal portal) {
    // Track activity
    ActivityTrackerService.instance.logPortalView(
      portal.name,
      portalNameTelugu: portal.nameInTelugu,
    );

    if (portal.id == 'meebhoomi') {
      // Navigate to Meebhoomi portal detail screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PortalDetailScreen(portal: portal),
        ),
      );
    } else {
      // Default behavior for other portals
      final interaction = UserInteraction(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        userId: 'demo_user',
        portalId: portal.id,
        serviceId: portal.services.isNotEmpty ? portal.services.first.id : '',
        interactionType: AppConstants.interactionView,
        timestamp: DateTime.now(),
      );

      MLService.instance.recordUserInteraction(interaction);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PortalDetailScreen(portal: portal),
        ),
      );
    }
  }

  void _onRecommendationTap(MLRecommendation recommendation) {
    // Find the portal and service for this recommendation
    final portal = _portals.firstWhere(
      (p) => p.id == recommendation.portalId,
      orElse: () => _portals.first,
    );

    final service = portal.services.firstWhere(
      (s) => s.id == recommendation.serviceId,
      orElse: () => portal.services.first,
    );

    // Record interaction
    final interaction = UserInteraction(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      userId: recommendation.userId,
      portalId: recommendation.portalId,
      serviceId: recommendation.serviceId,
      interactionType: AppConstants.interactionView,
      timestamp: DateTime.now(),
    );

    MLService.instance.recordUserInteraction(interaction);

    // Navigate to portal detail with specific service
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PortalDetailScreen(
          portal: portal,
          initialServiceId: service.id,
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isWide = screenWidth > 720;
        final isExtraWide = screenWidth > 1200;

        return RefreshIndicator(
          onRefresh: _loadData,
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide
                        ? screenWidth * 0.05
                        : AppConstants.defaultPadding,
                    vertical: AppConstants.defaultPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGreen.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    languageService.getTextDual(
                                      english: 'Welcome to Rural Portal Guide',
                                      telugu: 'గ్రామీణ పోర్టల్ గైడ్‌కు స్వాగతం',
                                      hindi:
                                          'ग्रामीण पोर्टल गाइड में आपका स्वागत है',
                                      tamil:
                                          'கிராமப்புற போர்ட்டல் வழிகாட்டிக்கு வரவேற்கிறோம்',
                                      kannada: 'ಗ್ರಾಮೀಣ ಪೋರ್ಟಲ್ ಗೈಡ್‌ಗೆ ಸ್ವಾಗತ',
                                      bengali: 'গ্রামীণ পোর্টাল গাইডে স্বাগতম',
                                      malayalam:
                                          'ഗ്രാമീണ പോർട്ടൽ ഗൈഡിലേക്ക് സ്വാഗതം',
                                      marathi:
                                          'ग्रामीण पोर्टल मार्गदर्शकात स्वागत',
                                      gujarati:
                                          'ગ્રામીણ પોર્ટલ ગાઈડમાં સ્વાગત છે',
                                      punjabi:
                                          'ਪੇਂਡੂ ਪੋਰਟਲ ਗਾਈਡ ਵਿੱਚ ਜੀ ਆਇਆਂ ਨੂੰ',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    languageService.getTextDual(
                                      english:
                                          'Learn about government portals and services',
                                      telugu:
                                          'ప్రభుత్వ పోర్టల్‌లు మరియు సేవల గురించి తెలుసుకోండి',
                                      hindi:
                                          'सरकारी पोर्टल और सेवाओं के बारे में जानें',
                                      tamil:
                                          'அரசு போர்ட்டல்கள் மற்றும் சேவைகள் பற்றி அறியுங்கள்',
                                      kannada:
                                          'ಸರ್ಕಾರಿ ಪೋರ್ಟಲ್‌ಗಳು ಮತ್ತು ಸೇವೆಗಳ ಬಗ್ಗೆ ತಿಳಿಯಿರಿ',
                                      bengali:
                                          'সরকারি পোর্টাল এবং সেবা সম্পর্কে জানুন',
                                      malayalam:
                                          'സർക്കാർ പോർട്ടലുകളെയും സേവനങ്ങളെയും കുറിച്ച് അറിയുക',
                                      marathi:
                                          'सरकारी पोर्टल आणि सेवांबद्दल जाणून घ्या',
                                      gujarati:
                                          'સરકારી પોર્ટલ અને સેવાઓ વિશે જાણો',
                                      punjabi:
                                          'ਸਰਕਾਰੀ ਪੋਰਟਲ ਅਤੇ ਸੇਵਾਵਾਂ ਬਾਰੇ ਜਾਣੋ',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const LanguageSelector(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Role-specific section
                      _buildRoleSection(languageService),
                      const SizedBox(height: 24),

                      // Quick Actions Section
                      _buildQuickActions(languageService),
                      const SizedBox(height: 24),

                      // Seasonal Alerts
                      const SeasonalAlertsWidget(),
                      const SizedBox(height: 24),

                      // Recommendations Section
                      if (_recommendations.isNotEmpty) ...[
                        Text(
                          languageService.getTextDual(
                            english: 'Recommended for You',
                            telugu: 'మీ కోసం సిఫార్సులు',
                            hindi: 'आपके लिए अनुशंसित',
                            tamil: 'உங்களுக்கான பரிந்துரைகள்',
                            kannada: 'ನಿಮಗಾಗಿ ಶಿಫಾರಸು',
                            bengali: 'আপনার জন্য সুপারিশকৃত',
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _recommendations.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: index == _recommendations.length - 1
                                      ? 0
                                      : 12,
                                ),
                                child: RecommendationCard(
                                  recommendation: _recommendations[index],
                                  onTap: () => _onRecommendationTap(
                                      _recommendations[index]),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Government Portals Section - Premium Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              AppColors.primaryGreen.withValues(alpha: 0.08),
                              AppColors.primaryGreen.withValues(alpha: 0.02),
                              Colors.transparent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                AppColors.primaryGreen.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primaryGreen,
                                    AppColors.lightGreen
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.account_balance_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    languageService.getTextDual(
                                      english: 'Government Portals',
                                      telugu: 'ప్రభుత్వ పోర్టల్‌లు',
                                      hindi: 'सरकारी पोर्टल',
                                      tamil: 'அரசு போர்ட்டல்கள்',
                                      kannada: 'ಸರ್ಕಾರಿ ಪೋರ್ಟಲ್‌ಗಳು',
                                      bengali: 'সরকারি পোর্টাল',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryText,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    languageService.getTextDual(
                                      english:
                                          'Access official AP government services',
                                      telugu:
                                          'AP ప్రభుత్వ సేవలు యాక్సెస్ చేయండి',
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[500],
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_portals.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGreen
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${_portals.length} ${languageService.getTextDual(english: 'portals', telugu: 'పోర్టల్‌లు')}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Portal Grid - Responsive
                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_portals.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: [
                                Icon(Icons.info_outline,
                                    size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 16),
                                Text(
                                  languageService.getTextDual(
                                    english: 'No portals available',
                                    telugu: 'పోర్టల్‌లు అందుబాటులో లేవు',
                                  ),
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isExtraWide ? 4 : (isWide ? 3 : 2),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: isWide ? 1.1 : 0.95,
                          ),
                          itemCount: _portals.length,
                          itemBuilder: (context, index) {
                            return PortalCard(
                              portal: _portals[index],
                              onTap: () => _onPortalTap(_portals[index]),
                            );
                          },
                        ),

                      const SizedBox(height: 32),

                      // Quick Tips Section
                      Container(
                        padding:
                            const EdgeInsets.all(AppConstants.defaultPadding),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.1),
                          borderRadius:
                              BorderRadius.circular(AppConstants.borderRadius),
                          border: Border.all(
                            color: AppColors.lightGreen.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline,
                                  color: AppColors.primaryGreen,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  languageService.getTextDual(
                                    english: 'Quick Tips',
                                    telugu: 'త్వరిత చిట్కాలు',
                                    hindi: 'त्वरित सुझाव',
                                    tamil: 'விரைவு குறிப்புகள்',
                                    kannada: 'ತ್ವರಿತ ಸಲಹೆಗಳು',
                                    bengali: 'দ্রুত টিপস',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              languageService.getTextDual(
                                english:
                                    '• Keep your Aadhaar card ready for most services\n'
                                    '• Have land documents scanned for faster access\n'
                                    '• Use the search feature to find specific services\n'
                                    '• Bookmark frequently used services',
                                telugu:
                                    '• చాలా సేవలకు మీ ఆధార్ కార్డ్‌ను సిద్ధంగా ఉంచండి\n'
                                    '• వేగవంతమైన యాక్సెస్ కోసం భూమి పత్రాలను స్కాన్ చేయించుకోండి\n'
                                    '• నిర్దిష్ట సేవలను కనుగొనడానికి శోధన లక్షణాన్ని ఉపయోగించండి\n'
                                    '• తరచుగా ఉపయోగించే సేవలను బుక్‌మార్క్ చేయండి',
                              ),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.primaryText,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    print('HomeScreen: Checking LanguageService provider availability');
    final languageService =
        Provider.of<LanguageService>(context, listen: false);
    print('HomeScreen: LanguageService provider is available');

    return GlobalChatbotWrapper(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          title: Consumer2<LanguageService, AuthService>(
            builder: (context, languageService, authService, child) {
              return Row(
                children: [
                  Flexible(
                    child: Text(
                      languageService.getTextDual(
                        english: 'Rural Portal Guide',
                        telugu: 'గ్రామీణ పోర్టల్ గైడ్',
                        hindi: 'ग्रामीण पोर्टल गाइड',
                        tamil: 'கிராமப்புற போர்ட்டல் வழிகாட்டி',
                        kannada: 'ಗ್ರಾಮೀಣ ಪೋರ್ಟಲ್ ಮಾರ್ಗದರ್ಶಿ',
                        bengali: 'গ্রামীণ পোর্টাল গাইড',
                        malayalam: 'ഗ്രാമീണ പോർട്ടൽ ഗൈഡ്',
                        marathi: 'ग्रामीण पोर्टल मार्गदर्शक',
                        gujarati: 'ગ્રામીણ પોર્ટલ માર્ગદર્શિકા',
                        punjabi: 'ਪੇਂਡੂ ਪੋਰਟਲ ਗਾਈਡ',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Role badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getRoleBadgeColor(authService.currentRole),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getRoleBadgeLabel(authService.currentRole),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reload',
              onPressed: _reloadScreen,
            ),
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const SearchScreen(),
                  ),
                );
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (String value) async {
                if (value == 'admin') {
                  final authService =
                      Provider.of<AuthService>(context, listen: false);
                  if (authService.isAdmin || authService.isCSC) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AdminPanelScreen(),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Access Denied: Admin or CSC role required'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } else if (value == 'logout') {
                  final authService =
                      Provider.of<AuthService>(context, listen: false);
                  await authService.logout();
                  Navigator.of(context).pushReplacementNamed('/login');
                } else if (value == 'language') {
                  _showLanguageSelector(context);
                } else if (value == 'notifications') {
                  _showNotificationsPanel(context, languageService);
                }
              },
              itemBuilder: (BuildContext context) {
                final authService =
                    Provider.of<AuthService>(context, listen: false);
                return [
                  PopupMenuItem<String>(
                    value: 'language',
                    child: Row(
                      children: [
                        Icon(Icons.language, color: AppColors.primaryGreen),
                        const SizedBox(width: 8),
                        Consumer<LanguageService>(
                          builder: (context, languageService, child) {
                            return Text(
                              languageService.getCommonText('language'),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  // Show Admin Panel only for Admin/CSC roles
                  if (authService.isAdmin || authService.isCSC)
                    PopupMenuItem<String>(
                      value: 'admin',
                      child: Row(
                        children: [
                          Icon(Icons.admin_panel_settings,
                              color: AppColors.primaryGreen),
                          const SizedBox(width: 8),
                          const Text('Admin Panel'),
                        ],
                      ),
                    ),
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        const Icon(Icons.logout, color: Colors.red),
                        const SizedBox(width: 8),
                        Consumer<LanguageService>(
                          builder: (context, languageService, child) {
                            return Text(
                              authService.isGuest
                                  ? (languageService.currentLanguageCode == 'en'
                                      ? 'Sign In'
                                      : 'సైన్ ఇన్')
                                  : languageService.getCommonText('logout'),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'notifications',
                    child: Row(
                      children: [
                        Icon(Icons.notifications,
                            color: AppColors.primaryGreen),
                        const SizedBox(width: 8),
                        const Text('Notifications'),
                      ],
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _buildHomeTab(),
            const SearchScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Consumer<LanguageService>(
          builder: (context, languageService, child) {
            return BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primaryGreen,
              unselectedItemColor: AppColors.secondaryText,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home),
                  label: languageService.getCommonText('home'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.search),
                  label: languageService.getCommonText('search'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person),
                  label: languageService.getCommonText('profile'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickActions(LanguageService languageService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languageService.getTextDual(
            english: 'Quick Actions',
            telugu: 'త్వరిత చర్యలు',
            hindi: 'त्वरित कार्रवाई',
            tamil: 'விரைவு செயல்கள்',
            kannada: 'ತ್ವರಿತ ಕ್ರಿಯೆಗಳು',
            bengali: 'দ্রুত কার্যকলাপ',
          ),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildQuickActionCard(
                icon: Icons.map,
                title: languageService.getTextDual(
                  english: 'Land Records',
                  telugu: 'భూమి రికార్డులు',
                  hindi: 'भूमि रिकॉर्ड',
                  tamil: 'நில பதிவேடுகள்',
                  kannada: 'ಭೂಮಿ ದಾಖಲೆಗಳು',
                  bengali: 'ভূমি রেকর্ড',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SurveyLookupScreen()),
                ),
                color: Colors.blue,
              ),
              const SizedBox(width: 12),
              _buildQuickActionCard(
                icon: Icons.fact_check,
                title: languageService.getTextDual(
                  english: 'Check Eligibility',
                  telugu: 'అర్హత తనిఖీ',
                  hindi: 'पात्रता जाँचें',
                  tamil: 'தகுதியை சரிபார்க்கவும்',
                  kannada: 'ಅರ್ಹತೆ ಪರಿಶೀಲಿಸಿ',
                  bengali: 'যোগ্যতা যাচাই',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const EligibilityCheckerScreen()),
                ),
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              _buildQuickActionCard(
                icon: Icons.help_center,
                title: languageService.getTextDual(
                  english: 'FAQs',
                  telugu: 'తరచుగా అడిగే ప్రశ్నలు',
                  hindi: 'अक्सर पूछे जाने वाले प्रश्न',
                  tamil: 'அடிக்கடி கேள்விகள்',
                  kannada: 'ಪದೇ ಪದೇ ಕೇಳುವ ಪ್ರಶ್ನೆಗಳು',
                  bengali: 'প্রায়ই জিজ্ঞাসিত প্রশ্ন',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FAQScreen()),
                ),
                color: Colors.orange,
              ),
              const SizedBox(width: 12),
              _buildQuickActionCard(
                icon: Icons.agriculture,
                title: languageService.getTextDual(
                  english: 'Agriculture',
                  telugu: 'వ్యవసాయం',
                  hindi: 'कृषि',
                  tamil: 'வேளாண்மை',
                  kannada: 'ಕೃಷಿ',
                  bengali: 'কৃষি',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AgricultureServicesScreen()),
                ),
                color: Colors.teal,
              ),
              const SizedBox(width: 12),
              _buildQuickActionCard(
                icon: Icons.business,
                title: languageService.getTextDual(
                  english: 'Non-Agri',
                  telugu: 'వ్యవసాయేతర',
                  hindi: 'गैर-कृषि',
                  tamil: 'விவசாயமற்ற',
                  kannada: 'ಕೃಷಿಯೇತರ',
                  bengali: 'অ-কৃষি',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NonAgricultureServicesScreen()),
                ),
                color: Colors.indigo,
              ),
              const SizedBox(width: 12),
              _buildQuickActionCard(
                icon: Icons.phone,
                title: languageService.getTextDual(
                  english: 'Helplines',
                  telugu: 'హెల్ప్‌లైన్‌లు',
                  hindi: 'हेल्पलाइन',
                  tamil: 'உதவி எண்கள்',
                  kannada: 'ಸಹಾಯವಾಣಿ',
                  bengali: 'হেল্পলাইন',
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        languageService.getTextDual(
                          english: 'Kisan Helpline: 1800-180-1551',
                          telugu: 'కిసాన్ హెల్ప్‌లైన్: 1800-180-1551',
                        ),
                      ),
                      backgroundColor: AppColors.primaryGreen,
                      duration: const Duration(seconds: 5),
                    ),
                  );
                },
                color: Colors.purple,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Build role-specific section with differentiated content
  Widget _buildRoleSection(LanguageService languageService) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final role = authService.currentRole;

    switch (role) {
      case UserRole.admin:
        return _buildAdminSection(languageService);
      case UserRole.csc:
        return _buildCSCSection(languageService);
      case UserRole.farmer:
        return _buildFarmerSection(languageService);
      case UserRole.guest:
        return _buildGuestSection(languageService);
    }
  }

  Widget _buildAdminSection(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD84315), Color(0xFFE64A19)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD84315).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.admin_panel_settings,
                  color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  languageService.getTextDual(
                    english: 'Admin Dashboard',
                    telugu: 'అడ్మిన్ డాష్‌బోర్డ్',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            languageService.getTextDual(
              english: 'Manage users, portal analytics, and system settings',
              telugu:
                  'వినియోగదారులను, పోర్టల్ విశ్లేషణలు మరియు సిస్టమ్ సెట్టింగ్‌లను నిర్వహించండి',
            ),
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildRoleActionChip(
                icon: Icons.people,
                label: languageService.getTextDual(
                    english: 'Manage Users', telugu: 'వినియోగదారులు'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminPanelScreen())),
              ),
              const SizedBox(width: 10),
              _buildRoleActionChip(
                icon: Icons.analytics,
                label: languageService.getTextDual(
                    english: 'Analytics', telugu: 'విశ్లేషణలు'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminPanelScreen())),
              ),
              const SizedBox(width: 10),
              _buildRoleActionChip(
                icon: Icons.settings,
                label: languageService.getTextDual(
                    english: 'Settings', telugu: 'సెట్టింగ్‌లు'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminPanelScreen())),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCSCSection(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  languageService.getTextDual(
                    english: 'CSC Operator Panel',
                    telugu: 'CSC ఆపరేటర్ ప్యానెల్',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            languageService.getTextDual(
              english:
                  'Help farmers access portals, check eligibility, and submit applications',
              telugu:
                  'రైతులకు పోర్టల్‌లు యాక్సెస్ చేయడం, అర్హత తనిఖీ చేయడం మరియు దరఖాస్తులు సమర్పించడంలో సహాయం చేయండి',
            ),
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildRoleActionChip(
                icon: Icons.person_add,
                label: languageService.getTextDual(
                    english: 'Help Farmer', telugu: 'రైతుకు సహాయం'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EligibilityCheckerScreen())),
              ),
              const SizedBox(width: 10),
              _buildRoleActionChip(
                icon: Icons.fact_check,
                label: languageService.getTextDual(
                    english: 'Eligibility', telugu: 'అర్హత'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EligibilityCheckerScreen())),
              ),
              const SizedBox(width: 10),
              _buildRoleActionChip(
                icon: Icons.assignment,
                label: languageService.getTextDual(
                    english: 'Applications', telugu: 'దరఖాస్తులు'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminPanelScreen())),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFarmerSection(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF388E3C)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.agriculture, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  languageService.getTextDual(
                    english: 'Farmer Dashboard',
                    telugu: 'రైతు డాష్‌బోర్డ్',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            languageService.getTextDual(
              english:
                  'Track your schemes, check payment status, and get crop advisories',
              telugu:
                  'మీ పథకాలను ట్రాక్ చేయండి, చెల్లింపు స్థితిని తనిఖీ చేయండి మరియు పంట సలహాలు పొందండి',
            ),
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildRoleActionChip(
                icon: Icons.payment,
                label: languageService.getTextDual(
                    english: 'PM Kisan Status', telugu: 'PM కిసాన్ స్థితి'),
                onTap: () {
                  final pmKisan =
                      _portals.where((p) => p.id == 'pmkisan').toList();
                  if (pmKisan.isNotEmpty) _onPortalTap(pmKisan.first);
                },
              ),
              const SizedBox(width: 10),
              _buildRoleActionChip(
                icon: Icons.eco,
                label: languageService.getTextDual(
                    english: 'Crop Advisory', telugu: 'పంట సలహా'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AgricultureServicesScreen())),
              ),
              const SizedBox(width: 10),
              _buildRoleActionChip(
                icon: Icons.map,
                label: languageService.getTextDual(
                    english: 'Land Records', telugu: 'భూమి రికార్డులు'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SurveyLookupScreen())),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuestSection(LanguageService languageService) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.grey.shade700, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  languageService.getTextDual(
                    english: 'Browsing as Guest',
                    telugu: 'అతిథిగా బ్రౌజ్ చేస్తున్నారు',
                  ),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            languageService.getTextDual(
              english:
                  'Sign in to access personalized features like eligibility checks, scheme tracking, and chatbot assistance.',
              telugu:
                  'అర్హత తనిఖీలు, పథకం ట్రాకింగ్ మరియు చాట్‌బాట్ సహాయం వంటి వ్యక్తిగత ఫీచర్‌లను యాక్సెస్ చేయడానికి సైన్ ఇన్ చేయండి.',
            ),
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () =>
                  Navigator.of(context).pushReplacementNamed('/login'),
              icon: const Icon(Icons.login, size: 18),
              label: Text(
                languageService.getTextDual(
                    english: 'Sign In for Full Access',
                    telugu: 'పూర్తి యాక్సెస్ కోసం సైన్ ఇన్ చేయండి'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsPanel(
      BuildContext context, LanguageService languageService) {
    final tracker = ActivityTrackerService.instance;
    final langCode = languageService.currentLanguageCode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.notifications,
                        color: AppColors.primaryGreen),
                    const SizedBox(width: 12),
                    Text(
                      languageService.getTextDual(
                        english: 'Notifications',
                        telugu: 'నోటిఫికేషన్లు',
                        hindi: 'सूचनाएँ',
                        tamil: 'அறிவிப்புகள்',
                        kannada: 'ಅಧಿಸೂಚನೆಗಳು',
                        bengali: 'বিজ্ঞপ্তি',
                      ),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (tracker.unreadNotificationsCount > 0)
                      TextButton(
                        onPressed: () {
                          tracker.markAllNotificationsRead();
                          Navigator.pop(context);
                        },
                        child: Text(
                          languageService.getTextDual(
                            english: 'Mark all read',
                            telugu: 'అన్నీ చదివినట్లు గుర్తించు',
                            hindi: 'सभी पढ़ा हुआ करें',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: tracker.notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_none,
                                size: 48, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            Text(
                              languageService.getTextDual(
                                english: 'No notifications yet',
                                telugu: 'ఇంకా నోటిఫికేషన్లు లేవు',
                                hindi: 'अभी कोई सूचना नहीं',
                              ),
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(12),
                        itemCount: tracker.notifications.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final notif = tracker.notifications[index];
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: notif.typeColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(notif.typeIcon,
                                  color: notif.typeColor, size: 20),
                            ),
                            title: Text(
                              notif.getLocalizedTitle(langCode),
                              style: TextStyle(
                                fontWeight: notif.isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notif.getLocalizedBody(langCode),
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[600]),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tracker.getTimeAgo(notif.timestamp, langCode),
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.grey[400]),
                                ),
                              ],
                            ),
                            trailing: notif.isRead
                                ? null
                                : Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryGreen,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                            onTap: () {
                              tracker.markNotificationRead(notif.id);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final languageService =
        Provider.of<LanguageService>(context, listen: false);
    final languages = LanguageService.getSupportedLanguages();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.translate, color: AppColors.primaryGreen),
                    const SizedBox(width: 12),
                    Text(
                      languageService.getCommonText('language'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      '${languages.length} languages',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        MediaQuery.of(context).size.width > 600 ? 4 : 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: languages.length,
                  itemBuilder: (context, index) {
                    final lang = languages[index];
                    final isSelected =
                        languageService.currentLanguageCode == lang['code'];

                    return InkWell(
                      onTap: () {
                        languageService.changeLanguage(lang['code']!);
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryGreen
                              : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryGreen
                                : Colors.grey.shade200,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSelected)
                              const Icon(Icons.check_circle,
                                  color: Colors.white, size: 18),
                            Text(
                              lang['nativeName']!,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.primaryText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              lang['name']!,
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected
                                    ? Colors.white70
                                    : Colors.grey[500],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Role badge helpers
  Color _getRoleBadgeColor(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return const Color(0xFF388E3C);
      case UserRole.csc:
        return const Color(0xFF1976D2);
      case UserRole.admin:
        return const Color(0xFFD84315);
      case UserRole.guest:
        return const Color(0xFF757575);
    }
  }

  String _getRoleBadgeLabel(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return 'FARMER';
      case UserRole.csc:
        return 'CSC';
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.guest:
        return 'GUEST';
    }
  }
}
