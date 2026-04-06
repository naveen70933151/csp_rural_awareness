import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class RecommendationCard extends StatelessWidget {
  final MLRecommendation recommendation;
  final VoidCallback onTap;

  const RecommendationCard({
    super.key,
    required this.recommendation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return SizedBox(
          width: 280,
          child: Card(
            elevation: AppConstants.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with confidence indicator
                    Row(
                      children: [
                        Icon(
                          Icons.recommend,
                          color:
                              AppColors.getPortalColor(recommendation.portalId),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            languageService.getTextDual(
                              english: 'Recommended',
                              telugu: 'సిఫార్సు చేయబడింది',
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.getPortalColor(
                                  recommendation.portalId),
                            ),
                          ),
                        ),
                        _buildConfidenceIndicator(),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Portal name
                    Text(
                      languageService.getPortalName(recommendation.portalId),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Recommendation reason
                    Expanded(
                      child: Text(
                        languageService.getTextDual(
                          english: recommendation.reason,
                          telugu: recommendation.reasonInTelugu,
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Action button
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            languageService.getTextDual(
                              english: 'Learn More',
                              telugu: 'మరింత తెలుసుకోండి',
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.getPortalColor(
                                  recommendation.portalId),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color:
                              AppColors.getPortalColor(recommendation.portalId),
                        ),
                      ],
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

  Widget _buildConfidenceIndicator() {
    Color indicatorColor;
    if (recommendation.confidence > 0.8) {
      indicatorColor = AppColors.success;
    } else if (recommendation.confidence > 0.6) {
      indicatorColor = AppColors.warning;
    } else {
      indicatorColor = AppColors.info;
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: indicatorColor,
        shape: BoxShape.circle,
      ),
    );
  }
}
