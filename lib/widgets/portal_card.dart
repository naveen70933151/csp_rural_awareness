import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/portal_model.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class PortalCard extends StatefulWidget {
  final Portal portal;
  final VoidCallback onTap;

  const PortalCard({
    super.key,
    required this.portal,
    required this.onTap,
  });

  @override
  State<PortalCard> createState() => _PortalCardState();
}

class _PortalCardState extends State<PortalCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        final portalColor = _getPortalThemeColor(widget.portal.id);
        final portalGradient = _getPortalGradient(widget.portal.id);
        final portalIcon = _getPortalIcon(widget.portal.id);
        final categoryLabel = _getCategoryLabel(widget.portal.category);

        return AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            );
          },
          child: GestureDetector(
            onTapDown: (_) {
              setState(() => _isPressed = true);
              _controller.forward();
            },
            onTapUp: (_) {
              setState(() => _isPressed = false);
              _controller.reverse();
              widget.onTap();
            },
            onTapCancel: () {
              setState(() => _isPressed = false);
              _controller.reverse();
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color:
                        portalColor.withValues(alpha: _isPressed ? 0.15 : 0.25),
                    blurRadius: _isPressed ? 8 : 16,
                    offset: Offset(0, _isPressed ? 2 : 6),
                    spreadRadius: _isPressed ? 0 : 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Background
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                    ),

                    // Government-style header banner
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: portalGradient,
                        ),
                        child: Stack(
                          children: [
                            // Decorative pattern in banner
                            Positioned(
                              top: -15,
                              right: -15,
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -10,
                              left: -10,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.07),
                                ),
                              ),
                            ),
                            // Ashoka emblem style pattern (govt feel)
                            Positioned(
                              top: 8,
                              left: 12,
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      portalIcon,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (widget.portal.isActive)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.25),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 5,
                                                height: 5,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF76FF03),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              const Text(
                                                'ACTIVE',
                                                style: TextStyle(
                                                  fontSize: 7,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      const SizedBox(height: 2),
                                      _buildCategoryChip(
                                          categoryLabel, Colors.white),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Official URL badge
                            Positioned(
                              bottom: 6,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.language_rounded,
                                      size: 8,
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      _getShortUrl(widget.portal.officialUrl),
                                      style: TextStyle(
                                        fontSize: 7,
                                        color: Colors.white
                                            .withValues(alpha: 0.85),
                                        fontWeight: FontWeight.w500,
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
                    // Content layer - below banner
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 78, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            languageService.getTextDual(
                              english: widget.portal.name,
                              telugu: widget.portal.nameInTelugu,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: portalColor,
                              letterSpacing: 0.3,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 6),

                          // Description
                          Expanded(
                            child: Text(
                              languageService.getTextDual(
                                english: widget.portal.description,
                                telugu: widget.portal.descriptionInTelugu,
                              ),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey[600],
                                height: 1.4,
                                letterSpacing: 0.1,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Bottom bar: Services + CTA arrow
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: portalColor.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: portalColor.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Row(
                              children: [
                                // Services count icon
                                Icon(
                                  Icons.apps_rounded,
                                  size: 14,
                                  color: portalColor.withValues(alpha: 0.7),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.portal.services.length} ${languageService.getTextDual(english: 'services', telugu: 'సేవలు')}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: portalColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  languageService.getTextDual(
                                    english: 'Explore',
                                    telugu: 'చూడండి',
                                  ),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: portalColor,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: portalColor,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }

  Widget _buildCategoryChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: 0.9),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  /// Extract short domain from URL for display
  String _getShortUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.replaceFirst('www.', '');
    } catch (_) {
      return url;
    }
  }

  String _getCategoryLabel(String category) {
    switch (category.toLowerCase()) {
      case 'land_records':
        return 'LAND RECORDS';
      case 'agriculture':
        return 'AGRICULTURE';
      case 'insurance':
        return 'INSURANCE';
      case 'registration':
        return 'REGISTRATION';
      case 'apaims':
        return 'APAIMS';
      default:
        return 'PORTAL';
    }
  }

  Color _getPortalThemeColor(String portalId) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return const Color(0xFF1565C0);
      case 'pmkisan':
        return const Color(0xFF2E7D32);
      case 'pmfby':
        return const Color(0xFFE65100);
      case 'aplandrecords':
        return const Color(0xFF00838F);
      case 'apregistration':
        return const Color(0xFF6A1B9A);
      case 'dharani':
        return const Color(0xFF283593);
      case 'tsregistration':
        return const Color(0xFFC62828);
      case 'apaims':
        return const Color(0xFF00695C);
      default:
        return AppColors.primaryGreen;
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
          colors: [Color(0xFFE65100), Color(0xFFFF9800)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'aplandrecords':
        return const LinearGradient(
          colors: [Color(0xFF00838F), Color(0xFF4DD0E1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'apregistration':
        return const LinearGradient(
          colors: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'dharani':
        return const LinearGradient(
          colors: [Color(0xFF283593), Color(0xFF5C6BC0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'tsregistration':
        return const LinearGradient(
          colors: [Color(0xFFC62828), Color(0xFFEF5350)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'apaims':
        return const LinearGradient(
          colors: [Color(0xFF00695C), Color(0xFF4DB6AC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return LinearGradient(
          colors: [AppColors.primaryGreen, AppColors.lightGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  IconData _getPortalIcon(String portalId) {
    switch (portalId.toLowerCase()) {
      case AppConstants.portalMeebhoomi:
        return Icons.landscape_rounded;
      case AppConstants.portalPMKisan:
        return Icons.agriculture_rounded;
      case AppConstants.portalPMFBY:
        return Icons.shield_rounded;
      case 'dharani':
        return Icons.apartment_rounded;
      case 'aplandrecords':
        return Icons.description_rounded;
      case 'apregistration':
        return Icons.how_to_reg_rounded;
      case 'tsregistration':
        return Icons.assignment_rounded;
      case 'apaims':
        return Icons.insights_rounded;
      default:
        return Icons.account_balance_rounded;
    }
  }
}
