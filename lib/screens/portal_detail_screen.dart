import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/portal_model.dart';
import '../services/enhanced_language_service.dart';
import '../services/url_launcher_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/language_selector.dart';
import '../widgets/portal_summary_widget.dart';
import '../widgets/compact_service_card.dart';

class PortalDetailScreen extends StatefulWidget {
  final Portal portal;
  final String? initialServiceId;

  const PortalDetailScreen({
    super.key,
    required this.portal,
    this.initialServiceId,
  });

  @override
  State<PortalDetailScreen> createState() => _PortalDetailScreenState();
}

class _PortalDetailScreenState extends State<PortalDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            title: Text(
              languageService.getTextDual(
                english: widget.portal.name,
                telugu: widget.portal.nameInTelugu,
              ),
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: LanguageSelector(),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              tabs: [
                Tab(
                  text: languageService.getTextDual(
                    english: 'Overview',
                    telugu: 'అవలోకనం',
                  ),
                ),
                Tab(
                  text: languageService.getTextDual(
                    english: 'Services',
                    telugu: 'సేవలు',
                  ),
                ),
              ],
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        PortalSummaryWidget(
                          portal: widget.portal,
                          languageService: languageService,
                        ),
                        const SizedBox(height: 16),
                        _buildVisitPortalButton(languageService),
                      ],
                    ),
                  ),
                  _buildServicesTab(languageService),
                ],
              ),
            ),
          ),
          // Visit Portal button moved inline to avoid collision with chatbot FAB
        );
      },
    );
  }

  Future<void> _openOfficialPortal() async {
    final url = widget.portal.officialUrl;
    if (url.isNotEmpty) {
      final success = await UrlLauncherService.instance.openUrl(url);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open portal: $url'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Portal URL not available'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Widget _buildVisitPortalButton(LanguageService languageService) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: _openOfficialPortal,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        icon: const Icon(Icons.open_in_new, size: 24),
        label: Text(
          languageService.getTextDual(
            english: 'Visit Official Portal',
            telugu: 'అధికారిక పోర్టల్ సందర్శించండి',
          ),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildServicesTab(LanguageService languageService) {
    if (widget.portal.services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              languageService.getTextDual(
                english: 'No services available',
                telugu: 'సేవలు అందుబాటులో లేవు',
              ),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Portal description
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Text(
              languageService.getTextDual(
                english: widget.portal.description,
                telugu: widget.portal.descriptionInTelugu,
              ),
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          // Services header
          Row(
            children: [
              Icon(Icons.build, color: AppColors.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                languageService.getTextDual(
                  english: 'Available Services',
                  telugu: 'అందుబాటులో ఉన్న సేవలు',
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.portal.services.length} ${languageService.getTextDual(english: 'services', telugu: 'సేవలు')}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Services list
          ...widget.portal.services.map((service) => CompactServiceCard(
                service: service,
                portalId: widget.portal.id,
                languageService: languageService,
              )),
        ],
      ),
    );
  }
}
