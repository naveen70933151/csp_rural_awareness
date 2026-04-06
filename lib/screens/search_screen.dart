import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Simulate search delay
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _searchResults = _getMockSearchResults(query);
        _isSearching = false;
      });
    });
  }

  List<SearchResult> _getMockSearchResults(String query) {
    final allResults = [
      SearchResult(
        title: 'Li Adangal',
        titleTelugu: 'లీ అదంగాల్',
        description: 'Village-wise land record register',
        descriptionTelugu: 'గ్రామ వారీ భూమి రికార్డు రిజిస్టర్',
        portalName: 'Meebhoomi',
        portalId: 'meebhoomi',
        serviceId: 'meebhoomi_li_adangal',
        type: 'service',
      ),
      SearchResult(
        title: 'ROR-1B',
        titleTelugu: 'ఆర్‌ఒర్-1బి',
        description: 'Record of Rights document',
        descriptionTelugu: 'హక్కుల రికార్డు పత్రం',
        portalName: 'Meebhoomi',
        portalId: 'meebhoomi',
        serviceId: 'meebhoomi_ror_1b',
        type: 'service',
      ),
      SearchResult(
        title: 'PM Kisan Registration',
        titleTelugu: 'పిఎం కిసాన్ రిజిస్ట్రేషన్',
        description: 'Register for PM Kisan scheme',
        descriptionTelugu: 'పిఎం కిసాన్ పథకం కోసం నమోదు',
        portalName: 'PM Kisan',
        portalId: 'pmkisan',
        serviceId: 'pmkisan_registration',
        type: 'service',
      ),
      SearchResult(
        title: 'Crop Insurance',
        titleTelugu: 'పంట బీమా',
        description: 'Protect your crops with insurance',
        descriptionTelugu: 'బీమాతో మీ పంటలను రక్షించండి',
        portalName: 'PMFBY',
        portalId: 'pmfby',
        serviceId: 'pmfby_insurance',
        type: 'service',
      ),
      SearchResult(
        title: 'Meebhoomi Portal',
        titleTelugu: 'మీభూమి పోర్టల్',
        description: 'Land records management system',
        descriptionTelugu: 'భూమి రికార్డుల నిర్వహణ వ్యవస్థ',
        portalName: 'Meebhoomi',
        portalId: 'meebhoomi',
        serviceId: '',
        type: 'portal',
      ),
    ];

    final queryLower = query.toLowerCase();
    return allResults.where((result) {
      return result.title.toLowerCase().contains(queryLower) ||
          result.titleTelugu.contains(query) ||
          result.description.toLowerCase().contains(queryLower) ||
          result.descriptionTelugu.contains(query) ||
          result.portalName.toLowerCase().contains(queryLower);
    }).toList();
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
                english: 'Search Services',
                telugu: 'సేవలను వెతకండి',
              ),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _performSearch,
                      decoration: InputDecoration(
                        hintText: languageService.getTextDual(
                          english: 'Search for services, portals...',
                          telugu: 'సేవలు, పోర్టల్‌లను వెతకండి...',
                        ),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _performSearch('');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),

                  // Search Results
                  Expanded(
                    child: _buildSearchResults(languageService),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(LanguageService languageService) {
    if (_searchController.text.trim().isEmpty) {
      return _buildSearchSuggestions(languageService);
    }

    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              languageService.getTextDual(
                english: 'No results found',
                telugu: 'ఫలితాలు కనుగొనబడలేదు',
              ),
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              languageService.getTextDual(
                english: 'Try different keywords',
                telugu: 'వేరే కీవర్డ్‌లను ప్రయత్నించండి',
              ),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding:
          const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  AppColors.getPortalColor(result.portalId).withOpacity(0.1),
              child: Icon(
                result.type == 'portal' ? Icons.public : Icons.build,
                color: AppColors.getPortalColor(result.portalId),
              ),
            ),
            title: Text(
              languageService.getTextDual(
                english: result.title,
                telugu: result.titleTelugu,
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languageService.getTextDual(
                    english: result.description,
                    telugu: result.descriptionTelugu,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result.portalName,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.getPortalColor(result.portalId),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Navigate to appropriate screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    languageService.getTextDual(
                      english: 'Opening ${result.title}',
                      telugu: '${result.titleTelugu} తెరుస్తోంది',
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSearchSuggestions(LanguageService languageService) {
    final suggestions = [
      'Li Adangal',
      'ROR-1B',
      'PM Kisan',
      'Crop Insurance',
      'Land Records',
      'Agriculture',
    ];

    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageService.getTextDual(
              english: 'Popular Searches',
              telugu: 'ప్రసిద్ధ వెతకలు',
            ),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              return ActionChip(
                label: Text(suggestion),
                onPressed: () {
                  _searchController.text = suggestion;
                  _performSearch(suggestion);
                },
                backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                labelStyle: const TextStyle(
                  color: AppColors.primaryGreen,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: AppColors.info.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.info,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      languageService.getTextDual(
                        english: 'Search Tips',
                        telugu: 'వెతక చిట్కాలు',
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  languageService.getTextDual(
                    english: '• Search in both English and Telugu\n',
                    telugu: '• ఇంగ్లీష్ మరియు తెలుగు రెండింటిలోనూ వెతకండి\n',
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.primaryText,
                    height: 1.5,
                  ),
                ),
                Text(
                  languageService.getTextDual(
                    english:
                        '• Use keywords like "land", "kisan", "insurance"\n'
                        '• Try portal names like "Meebhoomi", "PM Kisan"\n'
                        '• Search for document types like "Patta", "1B"',
                    telugu:
                        '• "భూమి", "కిసాన్", "బీమా" వంటి కీవర్డ్‌లను ఉపయోగించండి\n'
                        '• "మీభూమి", "పిఎం కిసాన్" వంటి పోర్టల్ పేర్లను ప్రయత్నించండి\n'
                        '• "పట్టా", "1బి" వంటి పత్రం రకాలను వెతకండి',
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
    );
  }
}

class SearchResult {
  final String title;
  final String titleTelugu;
  final String description;
  final String descriptionTelugu;
  final String portalName;
  final String portalId;
  final String serviceId;
  final String type; // 'portal' or 'service'

  SearchResult({
    required this.title,
    required this.titleTelugu,
    required this.description,
    required this.descriptionTelugu,
    required this.portalName,
    required this.portalId,
    required this.serviceId,
    required this.type,
  });
}
