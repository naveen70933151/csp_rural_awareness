import '../models/portal_model.dart';

class WebDataService {
  static List<Portal> getMockPortals() {
    return [
      Portal(
        id: '1',
        name: 'Meebhoomi',
        nameInTelugu: 'మీభూమి',
        description:
            'Land records and property-related services portal for Andhra Pradesh.',
        descriptionInTelugu:
            'ఆంధ్రప్రదేశ్ భూమి రికార్డులు మరియు ఆస్తి సంబంధిత సేవల పోర్టల్.',
        officialUrl: 'https://webland.ap.gov.in',
        services: [
          Service(
            id: '1',
            name: 'Land Records Verification',
            nameInTelugu: 'భూమి రికార్డుల ధృవీకరణ',
            description: 'Verify land ownership and property details online.',
            descriptionInTelugu:
                'ఆన్‌లైన్‌లో భూమి యాజమాన్యం మరియు ఆస్తి వివరాలను ధృవీకరించండి.',
            requiredDocuments: [
              'Aadhaar Card',
              'Survey Number',
              'Village Name'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డ్',
              'సర్వే నంబర్',
              'గ్రామ పేరు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Visit Meebhoomi Portal',
                titleInTelugu: 'మీభూమి పోర్టల్‌ను సందర్శించండి',
                description: 'Go to the official Meebhoomi website',
                descriptionInTelugu: 'అధికారిక మీభూమి వెబ్‌సైట్‌కు వెళ్లండి',
                imageUrl: '',
                tips: [
                  'Use a good internet connection',
                  'Keep documents ready'
                ],
                tipsInTelugu: [
                  'మంచి ఇంటర్నెట్ కనెక్షన్ ఉపయోగించండి',
                  'పత్రాలను సిద్ధంగా ఉంచండి'
                ],
              ),
              ProcessStep(
                stepNumber: 2,
                title: 'Search by Survey Number',
                titleInTelugu: 'సర్వే నంబర్ ద్వారా శోధించండి',
                description:
                    'Enter district, mandal, village and survey number to view records',
                descriptionInTelugu:
                    'జిల్లా, మండలం, గ్రామం మరియు సర్వే నంబర్‌ను నమోదు చేసి రికార్డులను చూడండి',
                imageUrl: '',
                tips: [
                  'Double-check the survey number format',
                  'Use sub-division number if available'
                ],
                tipsInTelugu: [
                  'సర్వే నంబర్ ఫార్మాట్‌ని రెండుసార్లు తనిఖీ చేయండి',
                  'ఉప-విభాగ నంబర్ ఉంటే ఉపయోగించండి'
                ],
              ),
              ProcessStep(
                stepNumber: 3,
                title: 'Download 1-B/Pahani',
                titleInTelugu: '1-బి/పహనీ డౌన్‌లోడ్ చేయండి',
                description:
                    'View and download certified copies of 1-B and Pahani for legal use',
                descriptionInTelugu:
                    'చట్టబద్ధమైన ఉపయోగం కోసం 1-బి మరియు పహనీ ధృవీకరించబడిన కాపీలను చూడండి మరియు డౌన్‌లోడ్ చేయండి',
                imageUrl: '',
                tips: [
                  'Use the certified copy for official purposes',
                  'Verify owner name and extent'
                ],
                tipsInTelugu: [
                  'అధికారిక ప్రయోజనాల కోసం ధృవీకరించిన కాపీని ఉపయోగించండి',
                  'యజమాని పేరు మరియు ఎక్స్టెంట్‌ను ధృవీకరించండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 15,
            isOnlineOnly: true,
          ),
          Service(
            id: '2',
            name: 'Adangal/1-B Extract',
            nameInTelugu: 'అడంగల్/1-బి ఎక్స్‌ట్రాక్ట్',
            description:
                'Get extracts of Adangal and 1-B for loans, subsidies and legal verification.',
            descriptionInTelugu:
                'ఋణాలు, సబ్సిడీలు మరియు చట్టపరమైన ధృవీకరణ కోసం అడంగల్ మరియు 1-బి ఎక్స్‌ట్రాక్ట్ పొందండి.',
            requiredDocuments: [
              'Survey Number',
              'Aadhaar Card',
              'Village Name'
            ],
            requiredDocumentsInTelugu: [
              'సర్వే నంబర్',
              'ఆధార్ కార్డ్',
              'గ్రామ పేరు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Select Adangal/1-B',
                titleInTelugu: 'అడంగల్/1-బి ఎంచుకోండి',
                description:
                    'Choose the record type and enter land particulars to fetch extract',
                descriptionInTelugu:
                    'రికార్డ్ రకాన్ని ఎంచుకుని ఎక్స్‌ట్రాక్ట్ తెచ్చుకోవడానికి భూమి వివరాలను నమోదు చేయండి',
                imageUrl: '',
                tips: [
                  'Verify year/season for Adangal',
                  'Use correct district and mandal'
                ],
                tipsInTelugu: [
                  'అడంగల్ కోసం సంవత్సరం/సీజన్‌ను ధృవీకరించండి',
                  'సరైన జిల్లా, మండలాన్ని ఉపయోగించండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/meebhoomi.png',
        category: 'Land Records',
        isActive: true,
      ),
      Portal(
        id: '2',
        name: 'PM Kisan',
        nameInTelugu: 'పిఎం కిసాన్',
        description: 'Pradhan Mantri Kisan Samman Nidhi scheme for farmers.',
        descriptionInTelugu:
            'రైతుల కోసం ప్రధాన మంత్రి కిసాన్ సమ్మాన్ నిధి పథకం.',
        officialUrl: 'https://pmkisan.gov.in',
        services: [
          Service(
            id: '2',
            name: 'Check Payment Status',
            nameInTelugu: 'చెల్లింపు స్థితిని తనిఖీ చేయండి',
            description: 'Check the status of PM Kisan payments.',
            descriptionInTelugu:
                'పిఎం కిసాన్ చెల్లింపుల స్థితిని తనిఖీ చేయండి.',
            requiredDocuments: ['Aadhaar Card', 'Bank Account Details'],
            requiredDocumentsInTelugu: ['ఆధార్ కార్డ్', 'బ్యాంక్ ఖాతా వివరాలు'],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Visit PM Kisan Portal',
                titleInTelugu: 'పిఎం కిసాన్ పోర్టల్‌ను సందర్శించండి',
                description: 'Go to the official PM Kisan website',
                descriptionInTelugu:
                    'అధికారిక పిఎం కిసాన్ వెబ్‌సైట్‌కు వెళ్లండి',
                imageUrl: '',
                tips: ['Keep registration number ready', 'Check regularly'],
                tipsInTelugu: [
                  'రిజిస్ట్రేషన్ నంబర్‌ను సిద్ధంగా ఉంచండి',
                  'క్రమం తప్పకుండా తనిఖీ చేయండి'
                ],
              ),
              ProcessStep(
                stepNumber: 2,
                title: 'Enter Aadhaar/Account',
                titleInTelugu: 'ఆధార్/ఖాతా నమోదు చేయండి',
                description:
                    'Provide your Aadhaar number or bank account to fetch payment records',
                descriptionInTelugu:
                    'చెల్లింపు రికార్డులను పొందడానికి మీ ఆధార్ నంబర్ లేదా బ్యాంక్ ఖాతా ఇవ్వండి',
                imageUrl: '',
                tips: [
                  'Mask Aadhaar in public places',
                  'Match bank IFSC correctly'
                ],
                tipsInTelugu: [
                  'పబ్లిక్ ప్రదేశాల్లో ఆధార్‌ను దాచండి',
                  'బ్యాంక్ IFSC సరిగా నమోదు చేయండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
          Service(
            id: '2_2',
            name: 'New Farmer Registration',
            nameInTelugu: 'కొత్త రైతు నమోదు',
            description:
                'Register eligible farmers to receive PM Kisan benefits of ₹6,000 per year.',
            descriptionInTelugu:
                'అర్హులైన రైతులను ప్రతి సంవత్సరం ₹6,000 PM కిసాన్ ప్రయోజనాలు పొందేందుకు నమోదు చేయండి.',
            requiredDocuments: [
              'Aadhaar Card',
              'Bank Passbook',
              'Land Records (1-B/Pahani)'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డ్',
              'బ్యాంక్ పాస్‌బుక్',
              'భూమి రికార్డులు (1-బి/పహనీ)'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Verify Aadhaar',
                titleInTelugu: 'ఆధార్ ధృవీకరించండి',
                description:
                    'Complete eKYC using Aadhaar OTP to validate your identity',
                descriptionInTelugu:
                    'మీ గుర్తింపును ధృవీకరించడానికి ఆధార్ OTP ఉపయోగించి eKYC పూర్తి చేయండి',
                imageUrl: '',
                tips: [
                  'Mobile must be linked with Aadhaar',
                  'Use the latest OTP only'
                ],
                tipsInTelugu: [
                  'మొబైల్ ఆధార్‌తో లింక్ అయి ఉండాలి',
                  'తాజా OTP మాత్రమే ఉపయోగించండి'
                ],
              ),
              ProcessStep(
                stepNumber: 2,
                title: 'Submit Land Details',
                titleInTelugu: 'భూమి వివరాలు సమర్పించండి',
                description:
                    'Enter land particulars as per revenue records for eligibility check',
                descriptionInTelugu:
                    'అర్హత తనిఖీ కోసం రెవిన్యూ రికార్డుల ప్రకారం భూమి వివరాలను నమోదు చేయండి',
                imageUrl: '',
                tips: [
                  'Name on land records should match Aadhaar',
                  'Include all survey numbers'
                ],
                tipsInTelugu: [
                  'భూమి రికార్డుల上的 పేరు ఆధార్‌తో సరిపోలాలి',
                  'అన్ని సర్వే నంబర్లు చేర్చండి'
                ],
              ),
            ],
            difficulty: 'Medium',
            estimatedTime: 20,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/pm_kisan.png',
        category: 'Agricultural',
        isActive: true,
      ),
      Portal(
        id: '3',
        name: 'PMFBY',
        nameInTelugu: 'పిఎంఎఫ్‌బివై',
        description: 'Pradhan Mantri Fasal Bima Yojana for crop insurance.',
        descriptionInTelugu: 'పంట బీమా కోసం ప్రధాన మంత్రి ఫసల్ బీమా యోజన.',
        officialUrl: 'https://pmfby.gov.in',
        services: [
          Service(
            id: '3',
            name: 'Apply for Crop Insurance',
            nameInTelugu: 'పంట బీమా కోసం దరఖాస్తు చేయండి',
            description: 'Apply for crop insurance under PMFBY scheme.',
            descriptionInTelugu:
                'పిఎంఎఫ్‌బివై పథకం కింద పంట బీమా కోసం దరఖాస్తు చేయండి.',
            requiredDocuments: [
              'Aadhaar Card',
              'Land Records',
              'Bank Passbook'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డ్',
              'భూమి రికార్డులు',
              'బ్యాంక్ పాస్‌బుక్'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Visit PMFBY Portal',
                titleInTelugu: 'పిఎంఎఫ్‌బివై పోర్టల్‌ను సందర్శించండి',
                description: 'Go to the official PMFBY website',
                descriptionInTelugu:
                    'అధికారిక పిఎంఎఫ్‌బివై వెబ్‌సైట్‌కు వెళ్లండి',
                imageUrl: '',
                tips: [
                  'Apply before sowing season',
                  'Keep all documents ready'
                ],
                tipsInTelugu: [
                  'విత్తన కాలం ముందు దరఖాస్తు చేయండి',
                  'అన్ని పత్రాలను సిద్ధంగా ఉంచండి'
                ],
              ),
              ProcessStep(
                stepNumber: 2,
                title: 'Choose Crop and Area',
                titleInTelugu: 'పంట మరియు ప్రాంతం ఎంచుకోండి',
                description:
                    'Select crop type, insurance season and acreage to compute premium',
                descriptionInTelugu:
                    'ప్రీమియం లెక్కించడానికి పంట రకం, బీమా సీజన్ మరియు ఎకరేజ్‌ను ఎంచుకోండి',
                imageUrl: '',
                tips: [
                  'Verify notified crop for your village',
                  'Cross-check acreage with 1-B'
                ],
                tipsInTelugu: [
                  'మీ గ్రామానికి నోటిఫైడ్ పంటను ధృవీకరించండి',
                  'ఎకరేజ్‌ను 1-బితో సరిపోల్చండి'
                ],
              ),
              ProcessStep(
                stepNumber: 3,
                title: 'Pay Premium',
                titleInTelugu: 'ప్రీమియం చెల్లించండి',
                description:
                    'Complete the premium payment online and save acknowledgment',
                descriptionInTelugu:
                    'ప్రీమియం చెల్లింపును ఆన్‌లైన్‌లో పూర్తి చేసి అంగీకార పత్రాన్ని సేవ్ చేయండి',
                imageUrl: '',
                tips: [
                  'Use UPI/net banking for faster payment',
                  'Keep receipt for future claims'
                ],
                tipsInTelugu: [
                  'త్వరిత చెల్లింపుల కోసం UPI/నెట్ బ్యాంకింగ్ ఉపయోగించండి',
                  'భవిష్యత్ క్లెయిమ్‌ల కోసం రసీదును ఉంచండి'
                ],
              ),
            ],
            difficulty: 'Medium',
            estimatedTime: 30,
            isOnlineOnly: false,
          ),
          Service(
            id: '3_2',
            name: 'Track Claim Status',
            nameInTelugu: 'క్లెయిమ్ స్థితి ట్రాక్ చేయండి',
            description:
                'Track your PMFBY insurance claim status and settlement updates.',
            descriptionInTelugu:
                'మీ PMFBY బీమా క్లెయిమ్ స్థితి మరియు సెటిల్‌మెంట్ అప్‌డేట్‌లను ట్రాక్ చేయండి.',
            requiredDocuments: ['Application/Policy Number', 'Aadhaar Card'],
            requiredDocumentsInTelugu: ['దరఖాస్తు/పాలసీ నంబర్', 'ఆధార్ కార్డ్'],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Enter Policy Details',
                titleInTelugu: 'పాలసీ వివరాలు నమోదు చేయండి',
                description:
                    'Provide policy or application number to fetch claim progress',
                descriptionInTelugu:
                    'క్లెయిమ్ పురోగతిని పొందడానికి పాలసీ లేదా దరఖాస్తు నంబర్‌ను ఇవ్వండి',
                imageUrl: '',
                tips: [
                  'Match applicant name as per records',
                  'Check after crop cutting experiments'
                ],
                tipsInTelugu: [
                  'రికార్డులకు అనుగుణంగా దరఖాస్తుదారు పేరును సరిపోల్చండి',
                  'క్రాప్ కట్టింగ్ ఎక్స్‌పెరిమెంట్స్ అనంతరం తనిఖీ చేయండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 5,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/pmfby.png',
        category: 'Insurance',
        isActive: true,
      ),
      Portal(
        id: '4',
        name: 'AP Land Records',
        nameInTelugu: 'ఏపి భూమి రికార్డులు',
        description:
            'Comprehensive land records and property services for Andhra Pradesh citizens.',
        descriptionInTelugu:
            'ఆంధ్రప్రదేశ్ పౌరుల కోసం సమగ్ర భూమి రికార్డులు మరియు ఆస్తి సేవలు.',
        officialUrl: 'https://webland.ap.gov.in',
        services: [
          Service(
            id: '4_1',
            name: 'Village Revenue Records',
            nameInTelugu: 'గ్రామ రెవిన్యూ రికార్డులు',
            description:
                'Access comprehensive village-wise land revenue records and ownership details.',
            descriptionInTelugu:
                'గ్రామవారీ భూమి రెవిన్యూ రికార్డులు మరియు యాజమాన్య వివరాలను యాక్సెస్ చేయండి.',
            requiredDocuments: [
              'Aadhaar Card',
              'Survey Number',
              'Village Code'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డ్',
              'సర్వే నంబర్',
              'గ్రామ కోడ్'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Visit AP Land Records Portal',
                titleInTelugu: 'ఏపి భూమి రికార్డుల పోర్టల్‌ను సందర్శించండి',
                description: 'Navigate to the official AP land records website',
                descriptionInTelugu:
                    'అధికారిక ఏపి భూమి రికార్డుల వెబ్‌సైట్‌కు వెళ్లండి',
                imageUrl: '',
                tips: ['Keep survey numbers ready', 'Verify village details'],
                tipsInTelugu: [
                  'సర్వే నంబర్లను సిద్ధంగా ఉంచండి',
                  'గ్రామ వివరాలను ధృవీకరించండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
          Service(
            id: '4_2',
            name: 'Land Classification Services',
            nameInTelugu: 'భూమి వర్గీकरण సేవలు',
            description:
                'Check land classification, soil type, and agricultural suitability information.',
            descriptionInTelugu:
                'భూమి వర్గీकरण, నేల రకం మరియు వ్యవసాయ అనుకూలత సమాచారాన్ని తనిఖీ చేయండి.',
            requiredDocuments: [
              'Land Survey Number',
              'Revenue Village Details'
            ],
            requiredDocumentsInTelugu: [
              'భూమి సర్వే నంబర్',
              'రెవిన్యూ గ్రామ వివరాలు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Access Classification Module',
                titleInTelugu: 'వర్గీകరణ మాడ్యూల్‌ను యాక్సెస్ చేయండి',
                description: 'Use the land classification search feature',
                descriptionInTelugu: 'భూమి వర్గీकरण శోధన ఫీచర్‌ను ఉపయోగించండి',
                imageUrl: '',
                tips: ['Know your survey number', 'Check soil reports'],
                tipsInTelugu: [
                  'మీ సర్వే నంబర్ తెలుసుకోండి',
                  'నేల నివేదికలను తనిఖీ చేయండి'
                ],
              ),
            ],
            difficulty: 'Medium',
            estimatedTime: 15,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/ap_land.png',
        category: 'Land Records',
        isActive: true,
      ),
      Portal(
        id: '5',
        name: 'AP Registration',
        nameInTelugu: 'ఏపి రజిస్ట్రేషన్',
        description:
            'Property registration and document services for Andhra Pradesh.',
        descriptionInTelugu:
            'ఆంధ్రప్రదేశ్ కోసం ఆస్తి రజిస్ట్రేషన్ మరియు పత్ర సేవలు.',
        officialUrl: 'https://registration.ap.gov.in',
        services: [
          Service(
            id: '5_1',
            name: 'Property Registration',
            nameInTelugu: 'ఆస్తి రజిస్ట్రేషన్',
            description:
                'Complete property registration process and documentation services.',
            descriptionInTelugu:
                'పూర్తి ఆస్తి రజిస్ట్రేషన్ ప్రక్రియ మరియు డాక్యుమెంటేషన్ సేవలు.',
            requiredDocuments: [
              'Sale Deed',
              'Title Documents',
              'Identity Proof',
              'Address Proof'
            ],
            requiredDocumentsInTelugu: [
              'అమ్మకపత్రం',
              'టైటిల్ పత్రాలు',
              'గుర్తింపు రుజువు',
              'చిరునామా రుజువు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Document Verification',
                titleInTelugu: 'పత్ర ధృవీకరణ',
                description:
                    'Verify all required documents are complete and valid',
                descriptionInTelugu:
                    'అవసరమైన అన్ని పత్రాలు పూర్తి మరియు చెల్లుబాటులో ఉన్నాయని ధృవీకరించండి',
                imageUrl: '',
                tips: [
                  'Get documents notarized',
                  'Check stamp duty requirements'
                ],
                tipsInTelugu: [
                  'పత్రాలను నోటరీ చేయించండి',
                  'స్టాంప్ డ్యూటీ అవసరాలను తనిఖీ చేయండి'
                ],
              ),
            ],
            difficulty: 'Hard',
            estimatedTime: 60,
            isOnlineOnly: false,
          ),
          Service(
            id: '5_2',
            name: 'Document Verification',
            nameInTelugu: 'పత్ర ధృవీకరణ',
            description:
                'Verify authenticity of registered property documents and certificates.',
            descriptionInTelugu:
                'రిజిస్టర్డ్ ఆస్తి పత్రాలు మరియు సర్టిఫికేట్ల ప్రామాణికతను ధృవీకరించండి.',
            requiredDocuments: ['Registration Number', 'Document Details'],
            requiredDocumentsInTelugu: ['రిజిస్ట్రేషన్ నంబర్', 'పత్ర వివరాలు'],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Enter Document Details',
                titleInTelugu: 'పత్ర వివరాలను నమోదు చేయండి',
                description:
                    'Provide registration number and document information',
                descriptionInTelugu:
                    'రిజిస్ట్రేషన్ నంబర్ మరియు పత్ర సమాచారాన్ని అందించండి',
                imageUrl: '',
                tips: ['Have registration number ready', 'Check document date'],
                tipsInTelugu: [
                  'రిజిస్ట్రేషన్ నంబర్ సిద్ధంగా ఉంచండి',
                  'పత్ర తేదీని తనిఖీ చేయండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 5,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/ap_registration.png',
        category: 'Registration',
        isActive: true,
      ),
      Portal(
        id: '6',
        name: 'Dharani',
        nameInTelugu: 'ధరణి',
        description:
            'Telangana\'s integrated land records management system for comprehensive land services.',
        descriptionInTelugu:
            'సమగ్ర భూమి సేవల కోసం తెలంగాణ సమగ్ర భూమి రికార్డుల నిర్వహణ వ్యవస్థ.',
        officialUrl: 'https://dharani.telangana.gov.in',
        services: [
          Service(
            id: '6_1',
            name: 'Land Records Search',
            nameInTelugu: 'భూమి రికార్డుల శోధన',
            description:
                'Search and access comprehensive land records and ownership details in Telangana.',
            descriptionInTelugu:
                'తెలంగాణలో సమగ్ర భూమి రికార్డులు మరియు యాజమాన్య వివరాలను శోధించండి మరియు యాక్సెస్ చేయండి.',
            requiredDocuments: [
              'Survey Number',
              'District Name',
              'Mandal Name',
              'Village Name'
            ],
            requiredDocumentsInTelugu: [
              'సర్వే నంబర్',
              'జిల్లా పేరు',
              'మండల పేరు',
              'గ్రామ పేరు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Access Dharani Portal',
                titleInTelugu: 'ధరణి పోర్టల్‌ను యాక్సెస్ చేయండి',
                description:
                    'Visit the official Dharani website and navigate to land records section',
                descriptionInTelugu:
                    'అధికారిక ధరణి వెబ్‌సైట్‌ను సందర్శించి భూమి రికార్డుల విభాగానికి వెళ్లండి',
                imageUrl: '',
                tips: [
                  'Select correct district and mandal',
                  'Use precise survey numbers'
                ],
                tipsInTelugu: [
                  'సరైన జిల్లా మరియు మండలాన్ని ఎంచుకోండి',
                  'ఖచ్చితమైన సర్వే నంబర్లను ఉపయోగించండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 8,
            isOnlineOnly: true,
          ),
          Service(
            id: '6_2',
            name: 'Pahani and 1-B Register',
            nameInTelugu: 'పహనీ మరియు 1-బి రిజిస్టర్',
            description:
                'Access official Pahani and 1-B register documents for land verification.',
            descriptionInTelugu:
                'భూమి ధృవీకరణ కోసం అధికారిక పహనీ మరియు 1-బి రిజిస్టర్ పత్రాలను యాక్సెస్ చేయండి.',
            requiredDocuments: ['Survey Number', 'Sub-division Number'],
            requiredDocumentsInTelugu: ['సర్వే నంబర్', 'ఉప-విభాగ నంబర్'],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Select Record Type',
                titleInTelugu: 'రికార్డ్ రకాన్ని ఎంచుకోండి',
                description:
                    'Choose between Pahani or 1-B register based on your requirement',
                descriptionInTelugu:
                    'మీ అవసరం ఆధారంగా పహనీ లేదా 1-బి రిజిస్టర్ మధ్య ఎంచుకోండి',
                imageUrl: '',
                tips: [
                  'Pahani for ownership details',
                  '1-B for transaction history'
                ],
                tipsInTelugu: [
                  'యాజమాన్య వివరాల కోసం పహనీ',
                  'లావాదేవీ చరిత్ర కోసం 1-బి'
                ],
              ),
            ],
            difficulty: 'Medium',
            estimatedTime: 12,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/dharani.png',
        category: 'Land Records',
        isActive: true,
      ),
      Portal(
        id: '7',
        name: 'TS Registration',
        nameInTelugu: 'టిఎస్ రిజిస్ట్రేషన్',
        description:
            'Telangana State property registration and document verification services.',
        descriptionInTelugu:
            'తెలంగాణ రాష్ట్ర ఆస్తి రిజిస్ట్రేషన్ మరియు పత్ర ధృవీకరణ సేవలు.',
        officialUrl: 'https://registration.telangana.gov.in',
        services: [
          Service(
            id: '7_1',
            name: 'Property Registration Services',
            nameInTelugu: 'ఆస్తి రిజిస్ట్రేషన్ సేవలు',
            description:
                'Complete property registration process including document preparation and registration.',
            descriptionInTelugu:
                'పత్ర తయారీ మరియు రిజిస్ట్రేషన్‌తో సహా పూర్తి ఆస్తి రిజిస్ట్రేషన్ ప్రక్రియ.',
            requiredDocuments: [
              'Sale Agreement',
              'Title Deeds',
              'Survey Settlement',
              'Identity Documents'
            ],
            requiredDocumentsInTelugu: [
              'అమ్మకపు ఒప్పందం',
              'టైటిల్ డీడ్స్',
              'సర్వే సెటిల్‌మెంట్',
              'గుర్తింపు పత్రాలు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Document Preparation',
                titleInTelugu: 'పత్ర తయారీ',
                description:
                    'Prepare all required documents and get them verified by legal experts',
                descriptionInTelugu:
                    'అవసరమైన అన్ని పత్రాలను తయారు చేసి న్యాయ నిపుణులచే ధృవీకరించండి',
                imageUrl: '',
                tips: [
                  'Get legal consultation',
                  'Verify all documents thoroughly'
                ],
                tipsInTelugu: [
                  'న్యాయ సలహా తీసుకోండి',
                  'అన్ని పత్రాలను క్షుణ్ణంగా ధృవీకరించండి'
                ],
              ),
            ],
            difficulty: 'Hard',
            estimatedTime: 90,
            isOnlineOnly: false,
          ),
          Service(
            id: '7_2',
            name: 'Document Authentication',
            nameInTelugu: 'పత్ర ప్రామాణీकरण',
            description:
                'Verify the authenticity of registered property documents and certificates.',
            descriptionInTelugu:
                'రిజిస్టర్డ్ ఆస్తి పత్రాలు మరియు సర్టిఫికేట్ల ప్రామాణికతను ధృవీకరించండి.',
            requiredDocuments: [
              'Document Registration Number',
              'Registration Year'
            ],
            requiredDocumentsInTelugu: [
              'పత్ర రిజిస్ట్రేషన్ నంబర్',
              'రిజిస్ట్రేషన్ సంవత్సరం'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Enter Registration Details',
                titleInTelugu: 'రిజిస్ట్రేషన్ వివరాలను నమోదు చేయండి',
                description:
                    'Provide document registration number and year for verification',
                descriptionInTelugu:
                    'ధృవీకరణ కోసం పత్ర రిజిస్ట్రేషన్ నంబర్ మరియు సంవత్సరాన్ని అందించండి',
                imageUrl: '',
                tips: [
                  'Keep registration certificate handy',
                  'Check registration office details'
                ],
                tipsInTelugu: [
                  'రిజిస్ట్రేషన్ సర్టిఫికేట్‌ను సిద్ధంగా ఉంచండి',
                  'రిజిస్ట్రేషన్ కార్యాలయ వివరాలను తనిఖీ చేయండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 3,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/ts_registration.png',
        category: 'Registration',
        isActive: true,
      ),
      Portal(
        id: 'apaims',
        name: 'APAIMS',
        nameInTelugu: 'ఎపిఐఎంఎస్',
        description:
            'AP Agriculture Information & Management System - Complete crop and farmer management portal for Andhra Pradesh.',
        descriptionInTelugu:
            'ఎపి వ్యవసాయ సమాచార & నిర్వహణ వ్యవస్థ - ఆంధ్రప్రదేశ్ కోసం సంపూర్ణ పంట మరియు రైతు నిర్వహణ పోర్టల్.',
        officialUrl: 'https://apaims.ap.gov.in',
        services: [
          Service(
            id: 'apaims_ecrop',
            name: 'E-Crop Registration',
            nameInTelugu: 'ఈ-క్రాప్ నమోదు',
            description:
                'Online crop booking and registration for each season.',
            descriptionInTelugu:
                'ప్రతి సీజన్‌లో ఆన్‌లైన్ పంట బుకింగ్ మరియు రిజిస్ట్రేషన్.',
            requiredDocuments: [
              'Aadhaar Card',
              'Land Passbook',
              'Survey Number',
              'Mobile Number'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డు',
              'భూమి పాస్‌బుక్',
              'సర్వే నంబర్',
              'మొబైల్ నంబర్'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Visit RBK / APAIMS Portal',
                titleInTelugu: 'RBK / APAIMS పోర్టల్ సందర్శించండి',
                description:
                    'Go to the nearest Rythu Bharosa Kendra or visit APAIMS portal online',
                descriptionInTelugu:
                    'సమీపంలోని రైతు భరోసా కేంద్రానికి వెళ్లండి లేదా APAIMS పోర్టల్‌ను ఆన్‌లైన్‌లో సందర్శించండి',
                imageUrl: '',
                tips: [
                  'Carry all original documents',
                  'Visit during crop season'
                ],
                tipsInTelugu: [
                  'అన్ని ఒరిజినల్ పత్రాలు తీసుకెళ్లండి',
                  'పంట సీజన్‌లో సందర్శించండి'
                ],
              ),
            ],
            difficulty: 'Medium',
            estimatedTime: 20,
            isOnlineOnly: false,
          ),
          Service(
            id: 'apaims_crop_insurance',
            name: 'Crop Insurance Status',
            nameInTelugu: 'పంట బీమా స్థితి',
            description: 'Check crop insurance enrollment and claim status.',
            descriptionInTelugu:
                'పంట బీమా నమోదు మరియు క్లెయిమ్ స్థితిని తనిఖీ చేయండి.',
            requiredDocuments: [
              'Aadhaar Number',
              'E-Crop ID',
              'Season Details'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ నంబర్',
              'ఈ-క్రాప్ ఐడి',
              'సీజన్ వివరాలు'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Login with Aadhaar',
                titleInTelugu: 'ఆధార్‌తో లాగిన్ చేయండి',
                description:
                    'Enter your Aadhaar number and verify OTP to access insurance status',
                descriptionInTelugu:
                    'బీమా స్థితిని యాక్సెస్ చేయడానికి మీ ఆధార్ నంబర్ నమోదు చేసి OTP ధృవీకరించండి',
                imageUrl: '',
                tips: [
                  'Keep phone ready for OTP',
                  'Check for both Kharif and Rabi seasons'
                ],
                tipsInTelugu: [
                  'OTP కోసం ఫోన్ సిద్ధంగా ఉంచండి',
                  'ఖరీఫ్ మరియు రబీ సీజన్లు రెండింటినీ తనిఖీ చేయండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
          Service(
            id: 'apaims_input_subsidy',
            name: 'Input Subsidy Status',
            nameInTelugu: 'ఇన్‌పుట్ సబ్సిడీ స్థితి',
            description:
                'Track agricultural input subsidy for seeds, fertilizers, and pesticides.',
            descriptionInTelugu:
                'విత్తనాలు, ఎరువులు మరియు పురుగుమందులకు వ్యవసాయ ఇన్‌పుట్ సబ్సిడీని ట్రాక్ చేయండి.',
            requiredDocuments: [
              'Aadhaar Card',
              'Application Number',
              'Bank Account'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డు',
              'దరఖాస్తు నంబర్',
              'బ్యాంకు ఖాతా'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Check Application Status',
                titleInTelugu: 'దరఖాస్తు స్థితి తనిఖీ చేయండి',
                description:
                    'Enter your application number or Aadhaar to check subsidy disbursement status',
                descriptionInTelugu:
                    'సబ్సిడీ విడుదల స్థితిని తనిఖీ చేయడానికి మీ దరఖాస్తు నంబర్ లేదా ఆధార్ నమోదు చేయండి',
                imageUrl: '',
                tips: [
                  'Apply during announced window',
                  'Keep bank details updated'
                ],
                tipsInTelugu: [
                  'ప్రకటించిన విండోలో దరఖాస్తు చేయండి',
                  'బ్యాంకు వివరాలను అప్‌డేట్ చేయండి'
                ],
              ),
            ],
            difficulty: 'Easy',
            estimatedTime: 5,
            isOnlineOnly: true,
          ),
          Service(
            id: 'apaims_farmer_reg',
            name: 'Farmer Registration',
            nameInTelugu: 'రైతు నమోదు',
            description:
                'Register as a farmer in APAIMS for all AP agricultural schemes.',
            descriptionInTelugu:
                'AP వ్యవసాయ పథకాలన్నింటికీ APAIMS లో రైతుగా నమోదు చేసుకోండి.',
            requiredDocuments: [
              'Aadhaar Card',
              'Land Records',
              'Bank Passbook',
              'Photo',
              'Mobile Number'
            ],
            requiredDocumentsInTelugu: [
              'ఆధార్ కార్డు',
              'భూమి రికార్డులు',
              'బ్యాంకు పాస్‌బుక్',
              'ఫోటో',
              'మొబైల్ నంబర్'
            ],
            process: [
              ProcessStep(
                stepNumber: 1,
                title: 'Visit Nearest RBK',
                titleInTelugu: 'సమీపంలోని RBK సందర్శించండి',
                description:
                    'Go to the nearest Rythu Bharosa Kendra with all original documents',
                descriptionInTelugu:
                    'అన్ని ఒరిజినల్ పత్రాలతో సమీపంలోని రైతు భరోసా కేంద్రానికి వెళ్లండి',
                imageUrl: '',
                tips: [
                  'Carry original and photocopies',
                  'Ensure Aadhaar is linked to mobile'
                ],
                tipsInTelugu: [
                  'ఒరిజినల్ మరియు జిరాక్స్ కాపీలు తీసుకెళ్లండి',
                  'ఆధార్ మొబైల్‌కు లింక్ అయినట్లు నిర్ధారించుకోండి'
                ],
              ),
            ],
            difficulty: 'Medium',
            estimatedTime: 30,
            isOnlineOnly: false,
          ),
        ],
        iconPath: 'assets/icons/apaims.png',
        category: 'Agriculture',
        isActive: true,
      ),
      Portal(
        id: 'pmkusum',
        name: 'PM-KUSUM',
        nameInTelugu: 'పిఎం-కుసుమ్',
        description:
            'Solar pump and farmer energy support scheme under PM-KUSUM.',
        descriptionInTelugu:
            'పిఎం-కుసుమ్ కింద సోలార్ పంప్ మరియు రైతు విద్యుత్ మద్దతు పథకం.',
        officialUrl: 'https://pmkusum.mnre.gov.in',
        services: [
          Service(
            id: 'pmkusum_1',
            name: 'Scheme Components',
            nameInTelugu: 'పథకం భాగాలు',
            description:
                'View PM-KUSUM components for solar pumps and decentralized solar plants.',
            descriptionInTelugu:
                'సోలార్ పంపులు మరియు వికేంద్రీకృత సౌర ప్లాంట్ల కోసం పథకం భాగాలను చూడండి.',
            requiredDocuments: ['Aadhaar Card', 'Land Details'],
            requiredDocumentsInTelugu: ['ఆధార్ కార్డు', 'భూమి వివరాలు'],
            process: [],
            difficulty: 'easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
          Service(
            id: 'pmkusum_2',
            name: 'Eligibility Guidelines',
            nameInTelugu: 'అర్హత మార్గదర్శకాలు',
            description: 'Check beneficiary eligibility and subsidy pattern.',
            descriptionInTelugu:
                'లబ్ధిదారుల అర్హత మరియు సబ్సిడీ నమూనా తనిఖీ చేయండి.',
            requiredDocuments: ['Aadhaar Card', 'Bank Account'],
            requiredDocumentsInTelugu: ['ఆధార్ కార్డు', 'బ్యాంకు ఖాతా'],
            process: [],
            difficulty: 'easy',
            estimatedTime: 8,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/pmkusum.png',
        category: 'Agriculture',
        isActive: true,
      ),
      Portal(
        id: 'nfsm',
        name: 'NFSM',
        nameInTelugu: 'ఎన్‌ఎఫ్‌ఎస్‌ఎం',
        description:
            'National Food Security Mission for pulses, rice, wheat and millets.',
        descriptionInTelugu:
            'పప్పులు, బియ్యం, గోధుమలు మరియు మిల్లెట్ల కోసం జాతీయ ఆహార భద్రతా మిషన్.',
        officialUrl: 'https://nfsm.gov.in',
        services: [
          Service(
            id: 'nfsm_1',
            name: 'Mission Components',
            nameInTelugu: 'మిషన్ భాగాలు',
            description: 'Explore component-wise support for major crops.',
            descriptionInTelugu:
                'ప్రధాన పంటల కోసం భాగాల వారీ మద్దతును పరిశీలించండి.',
            requiredDocuments: ['Farmer ID'],
            requiredDocumentsInTelugu: ['రైతు ఐడి'],
            process: [],
            difficulty: 'easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
          Service(
            id: 'nfsm_2',
            name: 'Assistance Pattern',
            nameInTelugu: 'సహాయం నమూనా',
            description:
                'Understand subsidy and benefit pattern under NFSM schemes.',
            descriptionInTelugu:
                'ఎన్‌ఎఫ్‌ఎస్‌ఎం పథకాల కింద సబ్సిడీ మరియు ప్రయోజన నమూనా తెలుసుకోండి.',
            requiredDocuments: ['Aadhaar Card', 'Land Records'],
            requiredDocumentsInTelugu: ['ఆధార్ కార్డు', 'భూమి రికార్డులు'],
            process: [],
            difficulty: 'medium',
            estimatedTime: 12,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/nfsm.png',
        category: 'Agriculture',
        isActive: true,
      ),
      Portal(
        id: 'midh',
        name: 'MIDH',
        nameInTelugu: 'ఎంఐడిహెచ్',
        description:
            'Mission for Integrated Development of Horticulture (MIDH).',
        descriptionInTelugu: 'సమగ్ర హార్టికల్చర్ అభివృద్ధి మిషన్ (ఎంఐడిహెచ్).',
        officialUrl: 'https://midh.gov.in',
        services: [
          Service(
            id: 'midh_1',
            name: 'Horticulture Subsidy',
            nameInTelugu: 'హార్టికల్చర్ సబ్సిడీ',
            description:
                'View subsidy components for fruits, vegetables and nursery.',
            descriptionInTelugu:
                'పండ్లు, కూరగాయలు మరియు నర్సరీ కోసం సబ్సిడీ భాగాలు చూడండి.',
            requiredDocuments: ['Aadhaar Card', 'Land Details'],
            requiredDocumentsInTelugu: ['ఆధార్ కార్డు', 'భూమి వివరాలు'],
            process: [],
            difficulty: 'easy',
            estimatedTime: 10,
            isOnlineOnly: true,
          ),
          Service(
            id: 'midh_2',
            name: 'Beneficiary Guidelines',
            nameInTelugu: 'లబ్ధిదారుల మార్గదర్శకాలు',
            description:
                'Check beneficiary eligibility and implementation guidelines.',
            descriptionInTelugu:
                'లబ్ధిదారుల అర్హత మరియు అమలు మార్గదర్శకాలు చూడండి.',
            requiredDocuments: ['Farmer ID', 'Bank Account'],
            requiredDocumentsInTelugu: ['రైతు ఐడి', 'బ్యాంకు ఖాతా'],
            process: [],
            difficulty: 'easy',
            estimatedTime: 8,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/midh.png',
        category: 'Agriculture',
        isActive: true,
      ),
      Portal(
        id: 'agmarknet',
        name: 'Agmarknet',
        nameInTelugu: 'అగ్‌మార్క్‌నెట్',
        description:
            'Official mandi prices and arrivals market intelligence portal.',
        descriptionInTelugu:
            'అధికారిక మండి ధరలు మరియు మార్కెట్ రాకల సమాచార పోర్టల్.',
        officialUrl: 'https://agmarknet.gov.in',
        services: [
          Service(
            id: 'agmarknet_1',
            name: 'Daily Market Prices',
            nameInTelugu: 'రోజువారీ మార్కెట్ ధరలు',
            description: 'Check daily commodity prices by market and district.',
            descriptionInTelugu:
                'మార్కెట్ మరియు జిల్లా వారీగా రోజువారీ సరుకు ధరలు తనిఖీ చేయండి.',
            requiredDocuments: [],
            requiredDocumentsInTelugu: [],
            process: [],
            difficulty: 'easy',
            estimatedTime: 5,
            isOnlineOnly: true,
          ),
          Service(
            id: 'agmarknet_2',
            name: 'Arrivals and Trends',
            nameInTelugu: 'రాకలు మరియు ధోరణులు',
            description: 'Track arrivals and historical price trends.',
            descriptionInTelugu: 'రాకలు మరియు గత ధర ధోరణులను ట్రాక్ చేయండి.',
            requiredDocuments: [],
            requiredDocumentsInTelugu: [],
            process: [],
            difficulty: 'easy',
            estimatedTime: 6,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/agmarknet.png',
        category: 'Agriculture',
        isActive: true,
      ),
      Portal(
        id: 'apagrisnet',
        name: 'AP Agrisnet',
        nameInTelugu: 'ఏపీ అగ్రిస్నెట్',
        description:
            'Andhra Pradesh agriculture information and scheme portal.',
        descriptionInTelugu:
            'ఆంధ్రప్రదేశ్ వ్యవసాయ సమాచారం మరియు పథకాల పోర్టల్.',
        officialUrl: 'https://apagrisnet.gov.in',
        services: [
          Service(
            id: 'apagrisnet_1',
            name: 'Crop Advisories',
            nameInTelugu: 'పంట సలహాలు',
            description:
                'Access crop-wise advisories and package of practices.',
            descriptionInTelugu:
                'పంట వారీ సలహాలు మరియు సాగు పద్ధతి ప్యాకేజీలను యాక్సెస్ చేయండి.',
            requiredDocuments: [],
            requiredDocumentsInTelugu: [],
            process: [],
            difficulty: 'easy',
            estimatedTime: 8,
            isOnlineOnly: true,
          ),
          Service(
            id: 'apagrisnet_2',
            name: 'Scheme Information',
            nameInTelugu: 'పథకాల సమాచారం',
            description:
                'Find AP agriculture scheme links and department services.',
            descriptionInTelugu:
                'ఏపీ వ్యవసాయ పథకాల లింకులు మరియు శాఖ సేవలు తెలుసుకోండి.',
            requiredDocuments: [],
            requiredDocumentsInTelugu: [],
            process: [],
            difficulty: 'easy',
            estimatedTime: 6,
            isOnlineOnly: true,
          ),
        ],
        iconPath: 'assets/icons/apagrisnet.png',
        category: 'Agriculture',
        isActive: true,
      ),
    ];
  }
}
