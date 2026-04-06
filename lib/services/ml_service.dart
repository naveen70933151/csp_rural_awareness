import '../models/user_model.dart';
import '../models/portal_model.dart';
import '../utils/app_constants.dart';
import 'database_service.dart';

class MLService {
  static final MLService instance = MLService._internal();
  factory MLService() => instance;
  MLService._internal();

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  // Initialize the ML model (simplified implementation)
  Future<void> initialize() async {
    try {
      // Simulate ML model initialization
      await Future.delayed(const Duration(milliseconds: 500));
      _isInitialized = true;
      print('ML recommendation service initialized successfully');
    } catch (e) {
      print('Error initializing ML service: $e');
      _isInitialized = true;
    }
  }

  // Generate recommendations for a user
  Future<List<MLRecommendation>> generateRecommendations(String userId) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // Get user interactions and profile data
      final userInteractions =
          await DatabaseService.instance.getUserInteractions(userId);
      final allPortals = await DatabaseService.instance.getAllPortals();

      // Prepare input features for the ML model
      final inputFeatures = _prepareInputFeatures(userInteractions, allPortals);

      // Generate recommendations using the ML model
      final recommendations =
          await _runInference(userId, inputFeatures, allPortals);

      // Store recommendations in database
      for (final recommendation in recommendations) {
        await _storeRecommendation(recommendation);
      }

      return recommendations;
    } catch (e) {
      print('Error generating recommendations: $e');
      // Return fallback recommendations
      return _getFallbackRecommendations(userId);
    }
  }

  // Prepare input features for the ML model
  List<double> _prepareInputFeatures(
      List<UserInteraction> interactions, List<Portal> portals) {
    // Feature vector for ML model input
    List<double> features = List.filled(AppConstants.mlInputSize, 0.0);

    // Feature 1-3: Portal interaction counts
    features[0] =
        _getPortalInteractionCount(interactions, AppConstants.portalMeebhoomi);
    features[1] =
        _getPortalInteractionCount(interactions, AppConstants.portalPMKisan);
    features[2] =
        _getPortalInteractionCount(interactions, AppConstants.portalPMFBY);

    // Feature 4-6: Service category preferences
    features[3] = _getCategoryInteractionCount(
        interactions, AppConstants.categoryLandRecords);
    features[4] = _getCategoryInteractionCount(
        interactions, AppConstants.categoryAgriculture);
    features[5] = _getCategoryInteractionCount(
        interactions, AppConstants.categoryInsurance);

    // Feature 7-8: Interaction types
    features[6] =
        _getInteractionTypeCount(interactions, AppConstants.interactionView);
    features[7] = _getInteractionTypeCount(
        interactions, AppConstants.interactionBookmark);

    // Feature 9: Time of day preference (0-1 normalized)
    features[8] = _getTimeOfDayPreference(interactions);

    // Feature 10: User activity level
    features[9] =
        interactions.length.toDouble() / 100.0; // Normalized activity level

    return features;
  }

  double _getPortalInteractionCount(
      List<UserInteraction> interactions, String portalId) {
    return interactions.where((i) => i.portalId == portalId).length.toDouble();
  }

  double _getCategoryInteractionCount(
      List<UserInteraction> interactions, String category) {
    // This is a simplified implementation
    // In a real scenario, you'd map service IDs to categories
    switch (category) {
      case AppConstants.categoryLandRecords:
        return interactions
            .where((i) => i.portalId == AppConstants.portalMeebhoomi)
            .length
            .toDouble();
      case AppConstants.categoryAgriculture:
        return interactions
            .where((i) => i.portalId == AppConstants.portalPMKisan)
            .length
            .toDouble();
      case AppConstants.categoryInsurance:
        return interactions
            .where((i) => i.portalId == AppConstants.portalPMFBY)
            .length
            .toDouble();
      default:
        return 0.0;
    }
  }

  double _getInteractionTypeCount(
      List<UserInteraction> interactions, String type) {
    return interactions
        .where((i) => i.interactionType == type)
        .length
        .toDouble();
  }

  double _getTimeOfDayPreference(List<UserInteraction> interactions) {
    if (interactions.isEmpty) return 0.5;

    final avgHour =
        interactions.map((i) => i.timestamp.hour).reduce((a, b) => a + b) /
            interactions.length;

    return avgHour / 24.0; // Normalize to 0-1
  }

  // Run ML model inference (simplified implementation)
  Future<List<MLRecommendation>> _runInference(
    String userId,
    List<double> inputFeatures,
    List<Portal> portals,
  ) async {
    try {
      // Simplified recommendation algorithm based on user features
      final recommendations = <MLRecommendation>[];

      for (final portal in portals) {
        for (final service in portal.services.take(2)) {
          // Top 2 services per portal
          // Calculate confidence based on input features
          double confidence =
              _calculateConfidence(inputFeatures, portal, service);

          if (confidence > AppConstants.mlConfidenceThreshold) {
            recommendations.add(MLRecommendation(
              id: '${userId}_${portal.id}_${service.id}_${DateTime.now().millisecondsSinceEpoch}',
              userId: userId,
              portalId: portal.id,
              serviceId: service.id,
              confidence: confidence,
              reason:
                  _generateRecommendationReason(portal, service, confidence),
              reasonInTelugu: _generateRecommendationReasonTelugu(
                  portal, service, confidence),
              generatedAt: DateTime.now(),
            ));
          }
        }
      }

      // Sort by confidence and return top recommendations
      recommendations.sort((a, b) => b.confidence.compareTo(a.confidence));
      return recommendations.take(5).toList();
    } catch (e) {
      print('Error running inference: $e');
      return _getFallbackRecommendations(userId);
    }
  }

  // Calculate confidence score for a service
  double _calculateConfidence(
      List<double> features, Portal portal, Service service) {
    double baseScore = 0.5;

    // Adjust score based on portal usage
    switch (portal.id) {
      case AppConstants.portalMeebhoomi:
        baseScore += features[0] * 0.1; // Land records interaction
        break;
      case AppConstants.portalPMKisan:
        baseScore += features[1] * 0.1; // Agriculture interaction
        break;
      case AppConstants.portalPMFBY:
        baseScore += features[2] * 0.1; // Insurance interaction
        break;
    }

    // Adjust based on difficulty preference
    switch (service.difficulty) {
      case AppConstants.difficultyEasy:
        baseScore += 0.2;
        break;
      case AppConstants.difficultyMedium:
        baseScore += 0.1;
        break;
      case AppConstants.difficultyHard:
        baseScore -= 0.1;
        break;
    }

    // Adjust based on user activity
    baseScore += features[9] * 0.1; // Activity level

    // Add some randomness for diversity
    baseScore += (DateTime.now().millisecond % 100) / 1000.0;

    return baseScore.clamp(0.0, 1.0);
  }

  // Generate fallback recommendations when ML model is not available
  Future<List<MLRecommendation>> _getFallbackRecommendations(
      String userId) async {
    final recommendations = <MLRecommendation>[];
    final allPortals = await DatabaseService.instance.getAllPortals();

    // Create basic recommendations based on portal popularity
    for (final portal in allPortals) {
      if (portal.services.isNotEmpty) {
        final service = portal.services.first;
        recommendations.add(MLRecommendation(
          id: '${userId}_${portal.id}_${service.id}_fallback',
          userId: userId,
          portalId: portal.id,
          serviceId: service.id,
          confidence: 0.8,
          reason: 'Popular service for rural communities',
          reasonInTelugu: 'గ్రామీణ సమాజాలకు ప్రసిద్ధ సేవ',
          generatedAt: DateTime.now(),
        ));
      }
    }

    return recommendations;
  }

  String _generateRecommendationReason(
      Portal portal, Service service, double confidence) {
    if (confidence > 0.9) {
      return 'Highly recommended based on your profile and interests in ${portal.name}';
    } else if (confidence > 0.8) {
      return 'Recommended service from ${portal.name} that matches your needs';
    } else {
      return 'You might find this ${portal.name} service useful';
    }
  }

  String _generateRecommendationReasonTelugu(
      Portal portal, Service service, double confidence) {
    if (confidence > 0.9) {
      return 'మీ ప్రొఫైల్ మరియు ${portal.nameInTelugu}లో ఆసక్తుల ఆధారంగా అత్యంత సిఫార్సు చేయబడింది';
    } else if (confidence > 0.8) {
      return 'మీ అవసరాలకు సరిపోయే ${portal.nameInTelugu} నుండి సిఫార్సు చేయబడిన సేవ';
    } else {
      return 'ఈ ${portal.nameInTelugu} సేవ మీకు ఉపయోగకరంగా ఉండవచ్చు';
    }
  }

  // Store recommendation in database
  Future<void> _storeRecommendation(MLRecommendation recommendation) async {
    // This would typically store in the database
    // For now, we'll just log it
    print('Storing recommendation: ${recommendation.id}');
  }

  // Update user interaction for learning
  Future<void> recordUserInteraction(UserInteraction interaction) async {
    await DatabaseService.instance.insertUserInteraction(interaction);

    // Optionally trigger recommendation refresh for active users
    final recentInteractions =
        await DatabaseService.instance.getUserInteractions(interaction.userId);
    if (recentInteractions.length % 10 == 0) {
      // Refresh every 10 interactions
      await generateRecommendations(interaction.userId);
    }
  }

  // Get personalized service ranking
  Future<List<Service>> getPersonalizedServiceRanking(
      String userId, List<Service> services) async {
    if (!_isInitialized || services.length <= 1) {
      return services;
    }

    try {
      final userInteractions =
          await DatabaseService.instance.getUserInteractions(userId);

      // Simple ranking based on user interactions
      final serviceScores = <String, double>{};

      for (final service in services) {
        double score = 0.0;

        // Score based on previous interactions with this service
        final serviceInteractions =
            userInteractions.where((i) => i.serviceId == service.id).length;
        score += serviceInteractions * 2.0;

        // Score based on portal interactions
        final portalInteractions = userInteractions
            .where((i) => i.portalId.contains(service.id.split('_')[0]))
            .length;
        score += portalInteractions * 1.0;

        // Score based on difficulty preference (easier services preferred)
        switch (service.difficulty) {
          case AppConstants.difficultyEasy:
            score += 1.0;
            break;
          case AppConstants.difficultyMedium:
            score += 0.5;
            break;
          case AppConstants.difficultyHard:
            score += 0.0;
            break;
        }

        serviceScores[service.id] = score;
      }

      // Sort services by score
      services.sort((a, b) =>
          (serviceScores[b.id] ?? 0.0).compareTo(serviceScores[a.id] ?? 0.0));

      return services;
    } catch (e) {
      print('Error ranking services: $e');
      return services;
    }
  }

  // Dispose resources
  void dispose() {
    _isInitialized = false;
  }
}
