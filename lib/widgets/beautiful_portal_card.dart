import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/portal_model.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';

class BeautifulPortalCard extends StatelessWidget {
  final Portal portal;
  final VoidCallback onTap;

  const BeautifulPortalCard({
    super.key,
    required this.portal,
    required this.onTap,
  });

  String _getPortalImage(String portalId) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return 'https://www.meebhoomi.ap.gov.in/images/logo.png';
      case 'pmkisan':
        return 'https://pmkisan.gov.in/Images/pmkisan_logo.png';
      case 'pmfby':
        return 'https://pmfby.gov.in/static/images/pmfby_logo.png';
      default:
        return 'https://www.india.gov.in/sites/all/themes/starter/images/emblem-dark.png';
    }
  }

  String _getPortalBanner(String portalId) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=800&q=80';
      case 'pmkisan':
        return 'https://images.unsplash.com/photo-1625246333195-78d9c38ad449?w=800&q=80';
      case 'pmfby':
        return 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=800&q=80';
      default:
        return 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=800&q=80';
    }
  }

  LinearGradient _getPortalGradient(String portalId) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'pmkisan':
        return const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'pmfby':
        return const LinearGradient(
          colors: [Color(0xFFE65100), Color(0xFFFFB74D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  IconData _getPortalIcon(String portalId) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return Icons.landscape_rounded;
      case 'pmkisan':
        return Icons.agriculture_rounded;
      case 'pmfby':
        return Icons.security_rounded;
      default:
        return Icons.public_rounded;
    }
  }

  String _getSimpleDescription(String portalId, bool isTelugu) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return isTelugu
            ? '🏠 మీ భూమి వివరాలు చూడండి\n📄 పట్టా & అదంగల్ డౌన్‌లోడ్\n✅ ఆన్‌లైన్‌లో ఉచితంగా'
            : '🏠 Check your land records\n📄 Download Pattadar & Adangal\n✅ Free online service';
      case 'pmkisan':
        return isTelugu
            ? '💰 సంవత్సరానికి ₹6,000 పొందండి\n👨‍🌾 చిన్న రైతులకు సహాయం\n📱 ఆధార్ & బ్యాంక్ అకౌంట్ కావాలి'
            : '💰 Get ₹6,000 per year\n👨‍🌾 Help for small farmers\n📱 Need Aadhaar & Bank account';
      case 'pmfby':
        return isTelugu
            ? '🌾 పంట బీమా రక్షణ\n🌧️ వరదలు, కరువు నుండి రక్షణ\n💵 నష్టానికి పరిహారం'
            : '🌾 Crop Insurance Protection\n🌧️ Protection from floods & drought\n💵 Compensation for crop loss';
      default:
        return isTelugu ? 'ప్రభుత్వ సేవలు' : 'Government Services';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        final isTelugu = languageService.currentLanguageCode == 'te';
        
        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.getPortalColor(portal.id).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Background Image with gradient overlay
                  Positioned.fill(
                    child: Image.network(
                      _getPortalBanner(portal.id),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: _getPortalGradient(portal.id),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Gradient Overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.2),
                            Colors.black.withOpacity(0.85),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Row - Logo and Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Portal Logo
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.network(
                                    _getPortalImage(portal.id),
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        _getPortalIcon(portal.id),
                                        size: 35,
                                        color: AppColors.getPortalColor(portal.id),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            
                            // Status Badge
                            if (portal.isActive)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade400,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isTelugu ? 'యాక్టివ్' : 'Active',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        const Spacer(),

                        // Portal Name
                        Text(
                          languageService.getTextDual(
                            english: portal.name,
                            telugu: portal.nameInTelugu,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black54,
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Simple Description with emojis
                        Text(
                          _getSimpleDescription(portal.id, isTelugu),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.6,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Bottom Row - Services count and Arrow
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Services Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.apps_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${portal.services.length} ${isTelugu ? 'సేవలు' : 'Services'}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Arrow Button
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.getPortalColor(portal.id),
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Language Indicator
                  Positioned(
                    top: 16,
                    right: 100,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.translate_rounded,
                            size: 14,
                            color: Colors.black87,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isTelugu ? 'తెలుగు' : 'EN',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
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
}
