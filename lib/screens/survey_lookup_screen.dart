/// Survey Number Lookup Screen
/// Helps users understand land records with survey number based guidance
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/enhanced_language_service.dart';
import '../models/chatbot_models.dart';
import '../utils/app_colors.dart';

class SurveyLookupScreen extends StatefulWidget {
  const SurveyLookupScreen({super.key});

  @override
  State<SurveyLookupScreen> createState() => _SurveyLookupScreenState();
}

class _SurveyLookupScreenState extends State<SurveyLookupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedDistrict;
  String? _selectedMandal;
  String? _selectedVillage;
  final _surveyNumberController = TextEditingController();
  final _subdivisionController = TextEditingController();
  bool _showResults = false;
  bool _isLoading = false;

  // Sample mandals for selected districts
  final Map<String, List<String>> _mandalsByDistrict = {
    'Guntur': [
      'Guntur',
      'Tenali',
      'Mangalagiri',
      'Ponnur',
      'Amaravathi',
      'Sattenapalli',
      'Narasaraopet',
    ],
    'Krishna': [
      'Vijayawada',
      'Machilipatnam',
      'Gudivada',
      'Nuzvid',
      'Jaggaiahpet',
      'Nandigama',
    ],
    'East Godavari': [
      'Kakinada',
      'Rajahmundry',
      'Amalapuram',
      'Peddapuram',
      'Mandapeta',
    ],
    'West Godavari': [
      'Eluru',
      'Bhimavaram',
      'Tadepalligudem',
      'Narsapur',
      'Palacole',
    ],
    'Prakasam': [
      'Ongole',
      'Markapur',
      'Chirala',
      'Kandukur',
      'Addanki',
    ],
    'Nellore': [
      'Nellore',
      'Kavali',
      'Gudur',
      'Atmakur',
      'Venkatagiri',
    ],
    'Chittoor': [
      'Chittoor',
      'Tirupati',
      'Madanapalli',
      'Punganur',
      'Palamaner',
    ],
    'YSR Kadapa': [
      'Kadapa',
      'Proddatur',
      'Rajampet',
      'Badvel',
      'Pulivendla',
    ],
    'Anantapur': [
      'Anantapur',
      'Hindupur',
      'Dharmavaram',
      'Tadipatri',
      'Guntakal',
    ],
    'Kurnool': [
      'Kurnool',
      'Nandyal',
      'Adoni',
      'Yemmiganur',
      'Dhone',
    ],
    'Visakhapatnam': [
      'Visakhapatnam',
      'Anakapalli',
      'Gajuwaka',
      'Pendurthi',
      'Narsipatnam',
    ],
    'Srikakulam': [
      'Srikakulam',
      'Palasa',
      'Tekkali',
      'Amadalavalasa',
      'Narasannapeta',
    ],
    'Vizianagaram': [
      'Vizianagaram',
      'Parvathipuram',
      'Bobbili',
      'Salur',
      'Rajam',
    ],
  };

  // Sample villages for selected mandals
  final Map<String, List<String>> _villagesByMandal = {
    'Guntur': [
      'Gorantla',
      'Pedakakani',
      'Budampadu',
      'Nallapadu',
      'Ankireddipalem'
    ],
    'Vijayawada': [
      'Patamata',
      'Bhavanipuram',
      'Krishnalanka',
      'Machavaram',
      'Gunadala'
    ],
    'Kakinada': [
      'Suryaraopeta',
      'Jagannaickpur',
      'Sarpavaram',
      'Ramanayyapeta',
      'Madhavpatnam'
    ],
    // Add more as needed
  };

  @override
  void dispose() {
    _surveyNumberController.dispose();
    _subdivisionController.dispose();
    super.dispose();
  }

  List<String> _getMandals() {
    if (_selectedDistrict == null) return [];
    return _mandalsByDistrict[_selectedDistrict] ?? [];
  }

  List<String> _getVillages() {
    if (_selectedMandal == null) return [];
    return _villagesByMandal[_selectedMandal] ??
        ['Village 1', 'Village 2', 'Village 3', 'Village 4', 'Village 5'];
  }

  void _searchLandRecords() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _showResults = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final isEnglish = languageService.currentLanguageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEnglish ? 'Land Records Lookup' : 'భూమి రికార్డుల శోధన'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            _buildInfoCard(isEnglish),
            const SizedBox(height: 20),

            // Search Form
            _buildSearchForm(isEnglish),

            // Results
            if (_showResults) ...[
              const SizedBox(height: 24),
              _buildResults(isEnglish),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(bool isEnglish) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryGreen.withOpacity(0.1),
            AppColors.lightGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primaryGreen),
              const SizedBox(width: 8),
              Text(
                isEnglish ? 'About This Tool' : 'ఈ సాధనం గురించి',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isEnglish
                ? 'This is an educational tool to help you understand how to look up land records. '
                    'Enter your location details to see what information you can find on official portals.'
                : 'భూమి రికార్డులను ఎలా శోధించాలో అర్థం చేసుకోవడానికి ఇది ఒక విద్యా సాధనం. '
                    'అధికారిక పోర్టల్‌లలో మీరు ఏ సమాచారాన్ని కనుగొనగలరో చూడటానికి మీ స్థాన వివరాలను నమోదు చేయండి.',
            style: TextStyle(color: Colors.grey[700], fontSize: 13),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, color: Colors.orange, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEnglish
                        ? 'For official records, visit webland.ap.gov.in'
                        : 'అధికారిక రికార్డుల కోసం, webland.ap.gov.in సందర్శించండి',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchForm(bool isEnglish) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEnglish
                ? 'Enter Location Details'
                : 'స్థాన వివరాలను నమోదు చేయండి',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // District Dropdown
          DropdownButtonFormField<String>(
            value: _selectedDistrict,
            decoration: InputDecoration(
              labelText: isEnglish ? 'District' : 'జిల్లా',
              prefixIcon: const Icon(Icons.location_city),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: APLocationData.districts.map((district) {
              return DropdownMenuItem(
                value: district,
                child: Text(district),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedDistrict = value;
                _selectedMandal = null;
                _selectedVillage = null;
              });
            },
            validator: (value) {
              if (value == null) {
                return isEnglish
                    ? 'Please select a district'
                    : 'దయచేసి జిల్లా ఎంచుకోండి';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Mandal Dropdown
          DropdownButtonFormField<String>(
            value: _selectedMandal,
            decoration: InputDecoration(
              labelText: isEnglish ? 'Mandal' : 'మండలం',
              prefixIcon: const Icon(Icons.location_on),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _getMandals().map((mandal) {
              return DropdownMenuItem(
                value: mandal,
                child: Text(mandal),
              );
            }).toList(),
            onChanged: _selectedDistrict == null
                ? null
                : (value) {
                    setState(() {
                      _selectedMandal = value;
                      _selectedVillage = null;
                    });
                  },
            validator: (value) {
              if (value == null) {
                return isEnglish
                    ? 'Please select a mandal'
                    : 'దయచేసి మండలం ఎంచుకోండి';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Village Dropdown
          DropdownButtonFormField<String>(
            value: _selectedVillage,
            decoration: InputDecoration(
              labelText: isEnglish ? 'Village' : 'గ్రామం',
              prefixIcon: const Icon(Icons.home_work),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _getVillages().map((village) {
              return DropdownMenuItem(
                value: village,
                child: Text(village),
              );
            }).toList(),
            onChanged: _selectedMandal == null
                ? null
                : (value) {
                    setState(() {
                      _selectedVillage = value;
                    });
                  },
            validator: (value) {
              if (value == null) {
                return isEnglish
                    ? 'Please select a village'
                    : 'దయచేసి గ్రామం ఎంచుకోండి';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Survey Number
          TextFormField(
            controller: _surveyNumberController,
            decoration: InputDecoration(
              labelText: isEnglish ? 'Survey Number' : 'సర్వే నంబర్',
              prefixIcon: const Icon(Icons.numbers),
              hintText: isEnglish ? 'e.g., 123/1' : 'ఉదా., 123/1',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            keyboardType: TextInputType.text,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return isEnglish
                    ? 'Please enter survey number'
                    : 'దయచేసి సర్వే నంబర్ నమోదు చేయండి';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Subdivision (Optional)
          TextFormField(
            controller: _subdivisionController,
            decoration: InputDecoration(
              labelText:
                  isEnglish ? 'Subdivision (Optional)' : 'ఉప విభాగం (ఐచ్ఛికం)',
              prefixIcon: const Icon(Icons.layers),
              hintText: isEnglish ? 'e.g., A, B, 1, 2' : 'ఉదా., A, B, 1, 2',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Search Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _searchLandRecords,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isEnglish
                          ? 'Search Land Records'
                          : 'భూమి రికార్డులను శోధించండి',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(bool isEnglish) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEnglish
              ? 'What You Can Check on Official Portal'
              : 'అధికారిక పోర్టల్‌లో మీరు తనిఖీ చేయగలిగేది',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Demo Data Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildResultRow(
                icon: Icons.location_on,
                label: isEnglish ? 'Location' : 'స్థానం',
                value:
                    '$_selectedVillage, $_selectedMandal, $_selectedDistrict',
              ),
              const Divider(),
              _buildResultRow(
                icon: Icons.numbers,
                label: isEnglish ? 'Survey No.' : 'సర్వే నం.',
                value: _surveyNumberController.text,
              ),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                isEnglish
                    ? 'Available Records on Meebhoomi:'
                    : 'మీభూమిలో అందుబాటులో ఉన్న రికార్డులు:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildRecordTypeCard(
                title: 'Li Adangal',
                titleTelugu: 'లీ అదంగాల్',
                description: 'Village account showing land ownership',
                descriptionTelugu: 'భూమి యాజమాన్యాన్ని చూపించే గ్రామ ఖాతా',
                isEnglish: isEnglish,
                icon: Icons.description,
              ),
              const SizedBox(height: 8),
              _buildRecordTypeCard(
                title: 'ROR-1B',
                titleTelugu: 'ఆర్‌ఓఆర్-1బి',
                description: 'Record of Rights with ownership details',
                descriptionTelugu: 'యాజమాన్య వివరాలతో హక్కుల రికార్డు',
                isEnglish: isEnglish,
                icon: Icons.verified,
              ),
              const SizedBox(height: 8),
              _buildRecordTypeCard(
                title: 'Pattadar Passbook',
                titleTelugu: 'పట్టాదార్ పాస్‌బుక్',
                description: 'Digital ownership document',
                descriptionTelugu: 'డిజిటల్ యాజమాన్య పత్రం',
                isEnglish: isEnglish,
                icon: Icons.badge,
              ),
              const SizedBox(height: 8),
              _buildRecordTypeCard(
                title: 'Village Map',
                titleTelugu: 'గ్రామ మ్యాప్',
                description: 'Survey boundaries and plot location',
                descriptionTelugu: 'సర్వే సరిహద్దులు మరియు ప్లాట్ స్థానం',
                isEnglish: isEnglish,
                icon: Icons.map,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Steps to Access
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEnglish
                    ? 'Steps to Access Official Records:'
                    : 'అధికారిక రికార్డులను యాక్సెస్ చేయడానికి దశలు:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 12),
              _buildStep(
                  '1',
                  isEnglish
                      ? 'Visit webland.ap.gov.in'
                      : 'webland.ap.gov.in సందర్శించండి'),
              _buildStep(
                  '2',
                  isEnglish
                      ? 'Select the service (Li Adangal, ROR-1B, etc.)'
                      : 'సేవను ఎంచుకోండి (లీ అదంగాల్, ఆర్‌ఓఆర్-1బి, మొదలైనవి)'),
              _buildStep(
                  '3',
                  isEnglish
                      ? 'Enter the location details shown above'
                      : 'పైన చూపిన స్థాన వివరాలను నమోదు చేయండి'),
              _buildStep(
                  '4',
                  isEnglish
                      ? 'View and download your records'
                      : 'మీ రికార్డులను చూడండి మరియు డౌన్‌లోడ్ చేయండి'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Open Official Portal Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              // Show a dialog explaining how to access the portal
              _showPortalInstructions();
            },
            icon: const Icon(Icons.open_in_new),
            label: Text(
              isEnglish
                  ? 'How to Access Official Portal'
                  : 'అధికారిక పోర్టల్‌ను ఎలా యాక్సెస్ చేయాలి',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryGreen,
              side: const BorderSide(color: AppColors.primaryGreen),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryGreen),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordTypeCard({
    required String title,
    required String titleTelugu,
    required String description,
    required String descriptionTelugu,
    required bool isEnglish,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primaryGreen, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish ? title : titleTelugu,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  isEnglish ? description : descriptionTelugu,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showPortalInstructions() {
    final languageService =
        Provider.of<LanguageService>(context, listen: false);
    final isEnglish = languageService.currentLanguageCode == 'en';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isEnglish ? 'Access Meebhoomi Portal' : 'మీభూమి పోర్టల్ యాక్సెస్',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEnglish
                  ? 'To access official land records:'
                  : 'అధికారిక భూమి రికార్డులను యాక్సెస్ చేయడానికి:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(isEnglish
                ? '1. Open any web browser'
                : '1. ఏదైనా వెబ్ బ్రౌజర్ తెరవండి'),
            Text(isEnglish
                ? '2. Type: webland.ap.gov.in'
                : '2. టైప్ చేయండి: webland.ap.gov.in'),
            Text(
                isEnglish ? '3. Select your service' : '3. మీ సేవను ఎంచుకోండి'),
            Text(isEnglish
                ? '4. Enter location details'
                : '4. స్థాన వివరాలను నమోదు చేయండి'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Colors.blue, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEnglish
                          ? 'Best time: Early morning or late evening'
                          : 'ఉత్తమ సమయం: తెల్లవారుజామున లేదా సాయంత్రం',
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isEnglish ? 'Close' : 'మూసివేయండి'),
          ),
        ],
      ),
    );
  }
}
