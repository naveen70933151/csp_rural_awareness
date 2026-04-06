import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/portal_model.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'web_data_service.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  factory DatabaseService() => instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) return null; // Return null for web platform
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create portals table
    await db.execute('''
      CREATE TABLE portals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        nameInTelugu TEXT NOT NULL,
        description TEXT NOT NULL,
        descriptionInTelugu TEXT NOT NULL,
        officialUrl TEXT NOT NULL,
        iconPath TEXT NOT NULL,
        category TEXT NOT NULL,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create services table
    await db.execute('''
      CREATE TABLE services (
        id TEXT PRIMARY KEY,
        portalId TEXT NOT NULL,
        name TEXT NOT NULL,
        nameInTelugu TEXT NOT NULL,
        description TEXT NOT NULL,
        descriptionInTelugu TEXT NOT NULL,
        requiredDocuments TEXT NOT NULL,
        requiredDocumentsInTelugu TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        estimatedTime INTEGER NOT NULL,
        isOnlineOnly INTEGER DEFAULT 1,
        createdAt TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (portalId) REFERENCES portals (id)
      )
    ''');

    // Create process_steps table
    await db.execute('''
      CREATE TABLE process_steps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        serviceId TEXT NOT NULL,
        stepNumber INTEGER NOT NULL,
        title TEXT NOT NULL,
        titleInTelugu TEXT NOT NULL,
        description TEXT NOT NULL,
        descriptionInTelugu TEXT NOT NULL,
        imageUrl TEXT,
        tips TEXT NOT NULL,
        tipsInTelugu TEXT NOT NULL,
        FOREIGN KEY (serviceId) REFERENCES services (id)
      )
    ''');

    // Create user_profiles table
    await db.execute('''
      CREATE TABLE user_profiles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        village TEXT NOT NULL,
        district TEXT NOT NULL,
        state TEXT NOT NULL,
        preferredLanguage TEXT NOT NULL,
        interests TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        lastActive TEXT NOT NULL
      )
    ''');

    // Create users table for authentication
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        phone TEXT NOT NULL,
        passwordHash TEXT NOT NULL,
        village TEXT,
        district TEXT,
        state TEXT,
        preferredLanguage TEXT NOT NULL DEFAULT 'en',
        isVerified INTEGER NOT NULL DEFAULT 0,
        registrationDate TEXT NOT NULL,
        lastLoginDate TEXT NOT NULL
      )
    ''');

    // Create user_interactions table
    await db.execute('''
      CREATE TABLE user_interactions (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        portalId TEXT NOT NULL,
        serviceId TEXT NOT NULL,
        interactionType TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        metadata TEXT,
        FOREIGN KEY (userId) REFERENCES user_profiles (id)
      )
    ''');

    // Create ml_recommendations table
    await db.execute('''
      CREATE TABLE ml_recommendations (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        portalId TEXT NOT NULL,
        serviceId TEXT NOT NULL,
        confidence REAL NOT NULL,
        reason TEXT NOT NULL,
        reasonInTelugu TEXT NOT NULL,
        generatedAt TEXT NOT NULL,
        isShown INTEGER DEFAULT 0,
        FOREIGN KEY (userId) REFERENCES user_profiles (id)
      )
    ''');

    // Create bookmarks table
    await db.execute('''
      CREATE TABLE bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        portalId TEXT NOT NULL,
        serviceId TEXT NOT NULL,
        createdAt TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES user_profiles (id),
        UNIQUE(userId, portalId, serviceId)
      )
    ''');

    // Insert initial data
    await _insertInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    // For now, we'll drop and recreate tables
    await db.execute('DROP TABLE IF EXISTS bookmarks');
    await db.execute('DROP TABLE IF EXISTS ml_recommendations');
    await db.execute('DROP TABLE IF EXISTS user_interactions');
    await db.execute('DROP TABLE IF EXISTS user_profiles');
    await db.execute('DROP TABLE IF EXISTS process_steps');
    await db.execute('DROP TABLE IF EXISTS services');
    await db.execute('DROP TABLE IF EXISTS portals');

    await _onCreate(db, newVersion);
  }

  Future<void> _insertInitialData(Database db) async {
    // Insert Meebhoomi portal
    await db.insert('portals', {
      'id': 'meebhoomi',
      'name': 'Meebhoomi',
      'nameInTelugu': 'మీభూమి',
      'description': 'Andhra Pradesh Land Records Management System',
      'descriptionInTelugu': 'ఆంధ్రప్రదేశ్ భూమి రికార్డుల నిర్వహణ వ్యవస్థ',
      'officialUrl': 'https://webland.ap.gov.in',
      'iconPath': 'assets/icons/meebhoomi.png',
      'category': 'land_records',
      'isActive': 1,
    });

    // Insert PM Kisan portal
    await db.insert('portals', {
      'id': 'pmkisan',
      'name': 'PM Kisan',
      'nameInTelugu': 'పిఎం కిసాన్',
      'description': 'Pradhan Mantri Kisan Samman Nidhi Scheme',
      'descriptionInTelugu': 'ప్రధానమంత్రి కిసాన్ సమ్మాన్ నిధి పథకం',
      'officialUrl': 'https://pmkisan.gov.in',
      'iconPath': 'assets/icons/pm_kisan.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert PMFBY portal
    await db.insert('portals', {
      'id': 'pmfby',
      'name': 'PMFBY',
      'nameInTelugu': 'పిఎంఎఫ్‌బివై',
      'description': 'Crop Insurance Scheme for Farmers',
      'descriptionInTelugu': 'రైతుల కోసం పంట బీమా పథకం',
      'officialUrl': 'https://pmfby.gov.in',
      'iconPath': 'assets/icons/pmfby.png',
      'category': 'insurance',
      'isActive': 1,
    });

    // Insert AgriStack portal
    await db.insert('portals', {
      'id': 'agristack',
      'name': 'AgriStack',
      'nameInTelugu': 'అగ్రిస్టాక్',
      'description': 'Digital Agriculture Platform for Farmers',
      'descriptionInTelugu': 'రైతుల కోసం డిజిటల్ వ్యవసాయ వేదిక',
      'officialUrl': 'https://agristack.gov.in',
      'iconPath': 'assets/icons/agristack.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert Kisan Rail portal
    await db.insert('portals', {
      'id': 'kisanrail',
      'name': 'Kisan Rail',
      'nameInTelugu': 'కిసాన్ రైల్',
      'description': 'Special Train Service for Agricultural Products',
      'descriptionInTelugu': 'వ్యవసాయ ఉత్పత్తుల కోసం ప్రత్యేక రైలు సేవ',
      'officialUrl':
          'https://www.indianrailways.gov.in/railwayboard/view_section.jsp?lang=0&id=0,1,304,366,537,1778',
      'iconPath': 'assets/icons/kisan_rail.png',
      'category': 'transport',
      'isActive': 1,
    });

    // Insert eNAM portal
    await db.insert('portals', {
      'id': 'enam',
      'name': 'eNAM',
      'nameInTelugu': 'ఈనామ్',
      'description': 'National Agriculture Market for Online Trading',
      'descriptionInTelugu': 'ఆన్‌లైన్ వాణిజ్యం కోసం జాతీయ వ్యవసాయ మార్కెట్',
      'officialUrl': 'https://enam.gov.in',
      'iconPath': 'assets/icons/enam.png',
      'category': 'market',
      'isActive': 1,
    });

    // Insert Kisan Credit Card portal
    await db.insert('portals', {
      'id': 'kcc',
      'name': 'Kisan Credit Card',
      'nameInTelugu': 'కిసాన్ క్రెడిట్ కార్డ్',
      'description': 'Credit Facility for Agricultural Needs',
      'descriptionInTelugu': 'వ్యవసాయ అవసరాల కోసం రుణ సౌకర్యం',
      'officialUrl': 'https://pmkisan.gov.in/KccApplication.aspx',
      'iconPath': 'assets/icons/kcc.png',
      'category': 'finance',
      'isActive': 1,
    });

    // Insert Soil Health Card portal
    await db.insert('portals', {
      'id': 'soilhealth',
      'name': 'Soil Health Card',
      'nameInTelugu': 'మట్టి ఆరోగ్య కార్డ్',
      'description': 'Soil Testing and Health Monitoring',
      'descriptionInTelugu': 'మట్టి పరీక్ష మరియు ఆరోగ్య పర్యవేక్షణ',
      'officialUrl': 'https://soilhealth.dac.gov.in',
      'iconPath': 'assets/icons/soil_health.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert MKISAN portal
    await db.insert('portals', {
      'id': 'mkisan',
      'name': 'mKISAN',
      'nameInTelugu': 'ఎంకిసాన్',
      'description': 'Mobile-based Information Service for Farmers',
      'descriptionInTelugu': 'రైతుల కోసం మొబైల్ ఆధారిత సమాచార సేవ',
      'officialUrl': 'https://mkisan.gov.in',
      'iconPath': 'assets/icons/mkisan.png',
      'category': 'information',
      'isActive': 1,
    });

    // Insert Rythu Bandhu portal (Telangana specific)
    await db.insert('portals', {
      'id': 'rythubandhu',
      'name': 'Rythu Bandhu',
      'nameInTelugu': 'రైతు బంధు',
      'description': 'Investment Support for Farmers (Telangana)',
      'descriptionInTelugu': 'రైతులకు పెట్టుబడి మద్దతు (తెలంగాణ)',
      'officialUrl': 'https://rythubandhu.telangana.gov.in',
      'iconPath': 'assets/icons/rythu_bandhu.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert MGNREGA portal
    await db.insert('portals', {
      'id': 'mgnrega',
      'name': 'MGNREGA',
      'nameInTelugu': 'మగ్నెర్గా',
      'description':
          'Mahatma Gandhi National Rural Employment Guarantee Scheme',
      'descriptionInTelugu': 'మహాత్మా గాంధీ జాతీయ గ్రామీణ ఉపాధి హామీ పథకం',
      'officialUrl': 'https://nrega.nic.in',
      'iconPath': 'assets/icons/mgnrega.png',
      'category': 'employment',
      'isActive': 1,
    });

    // Insert Aadhaar portal
    await db.insert('portals', {
      'id': 'aadhaar',
      'name': 'Aadhaar',
      'nameInTelugu': 'ఆధార్',
      'description': 'Unique Identification Authority of India',
      'descriptionInTelugu': 'భారత ప్రత్యేక గుర్తింపు అథారిటీ',
      'officialUrl': 'https://uidai.gov.in',
      'iconPath': 'assets/icons/aadhaar.png',
      'category': 'identity',
      'isActive': 1,
    });

    // Insert Jan Aushadhi portal
    await db.insert('portals', {
      'id': 'janaushadhi',
      'name': 'Jan Aushadhi',
      'nameInTelugu': 'జన్ ఔషధి',
      'description': 'Affordable Generic Medicine Scheme',
      'descriptionInTelugu': 'సరసమైన జెనరిక్ ఔషధ పథకం',
      'officialUrl': 'https://janaushadhi.gov.in',
      'iconPath': 'assets/icons/jan_aushadhi.png',
      'category': 'healthcare',
      'isActive': 1,
    });

    // Insert Ayushman Bharat portal
    await db.insert('portals', {
      'id': 'ayushmanbharat',
      'name': 'Ayushman Bharat',
      'nameInTelugu': 'ఆయుష్మాన్ భారత్',
      'description': 'National Health Protection Scheme',
      'descriptionInTelugu': 'జాతీయ ఆరోగ్య రక్షణ పథకం',
      'officialUrl': 'https://pmjay.gov.in',
      'iconPath': 'assets/icons/ayushman_bharat.png',
      'category': 'healthcare',
      'isActive': 1,
    });

    // Insert Pradhan Mantri Awas Yojana portal
    await db.insert('portals', {
      'id': 'pmay',
      'name': 'PM Awas Yojana',
      'nameInTelugu': 'పిఎం ఆవాస్ యోజన',
      'description': 'Housing for All Scheme',
      'descriptionInTelugu': 'అందరికీ గృహాల పథకం',
      'officialUrl': 'https://pmaymis.gov.in',
      'iconPath': 'assets/icons/pm_awas.png',
      'category': 'housing',
      'isActive': 1,
    });

    // Insert Pradhan Mantri Ujjwala Yojana portal
    await db.insert('portals', {
      'id': 'pmuy',
      'name': 'PM Ujjwala Yojana',
      'nameInTelugu': 'పిఎం ఉజ్జ్వల యోజన',
      'description': 'Free LPG Connection for Women',
      'descriptionInTelugu': 'మహిళలకు ఉచిత ఎల్‌పిజి కనెక్షన్',
      'officialUrl': 'https://www.pmujjwalayojana.com',
      'iconPath': 'assets/icons/pm_ujjwala.png',
      'category': 'welfare',
      'isActive': 1,
    });

    // Insert Digital India portal
    await db.insert('portals', {
      'id': 'digitalindia',
      'name': 'Digital India',
      'nameInTelugu': 'డిజిటల్ ఇండియా',
      'description': 'Digital Infrastructure and Services',
      'descriptionInTelugu': 'డిజిటల్ మౌలిక వసతులు మరియు సేవలు',
      'officialUrl': 'https://digitalindia.gov.in',
      'iconPath': 'assets/icons/digital_india.png',
      'category': 'digital_services',
      'isActive': 1,
    });

    // Insert Swachh Bharat portal
    await db.insert('portals', {
      'id': 'swachhbharat',
      'name': 'Swachh Bharat',
      'nameInTelugu': 'స్వచ్ఛ భారత్',
      'description': 'Clean India Mission',
      'descriptionInTelugu': 'స్వచ్ఛ భారత్ మిషన్',
      'officialUrl': 'https://swachhbharatmission.gov.in',
      'iconPath': 'assets/icons/swachh_bharat.png',
      'category': 'sanitation',
      'isActive': 1,
    });

    // Insert Pradhan Mantri Jan Dhan Yojana portal
    await db.insert('portals', {
      'id': 'pmjdy',
      'name': 'PM Jan Dhan Yojana',
      'nameInTelugu': 'పిఎం జన్‌ధన్ యోజన',
      'description': 'Financial Inclusion Programme',
      'descriptionInTelugu': 'ఆర్థిక చేరిక కార్యక్రమం',
      'officialUrl': 'https://pmjdy.gov.in',
      'iconPath': 'assets/icons/pm_jan_dhan.png',
      'category': 'banking',
      'isActive': 1,
    });

    // Insert Beti Bachao Beti Padhao portal
    await db.insert('portals', {
      'id': 'betibachao',
      'name': 'Beti Bachao Beti Padhao',
      'nameInTelugu': 'బేటీ బచావో బేటీ పఢావో',
      'description': 'Save and Educate Girl Child',
      'descriptionInTelugu': 'బాలికలను కాపాడండి మరియు చదివించండి',
      'officialUrl': 'https://wcd.nic.in/bbbp-scheme',
      'iconPath': 'assets/icons/beti_bachao.png',
      'category': 'women_child',
      'isActive': 1,
    });

    // Insert Skill India portal
    await db.insert('portals', {
      'id': 'skillindia',
      'name': 'Skill India',
      'nameInTelugu': 'స్కిల్ ఇండియా',
      'description': 'Skill Development and Training Programs',
      'descriptionInTelugu': 'నైపుణ్య అభివృద్ధి మరియు శిక్షణ కార్యక్రమాలు',
      'officialUrl': 'https://skillindia.gov.in',
      'iconPath': 'assets/icons/skill_india.png',
      'category': 'education_training',
      'isActive': 1,
    });

    // Insert MyGov portal
    await db.insert('portals', {
      'id': 'mygov',
      'name': 'MyGov',
      'nameInTelugu': 'మైగవ్',
      'description': 'Citizen Engagement Platform',
      'descriptionInTelugu': 'పౌర సహకార వేదిక',
      'officialUrl': 'https://mygov.in',
      'iconPath': 'assets/icons/mygov.png',
      'category': 'governance',
      'isActive': 1,
    });

    // Insert Passport Seva portal
    await db.insert('portals', {
      'id': 'passportseva',
      'name': 'Passport Seva',
      'nameInTelugu': 'పాస్‌పోర్ట్ సేవ',
      'description': 'Passport Related Services',
      'descriptionInTelugu': 'పాస్‌పోర్ట్ సంబంధిత సేవలు',
      'officialUrl': 'https://passportindia.gov.in',
      'iconPath': 'assets/icons/passport_seva.png',
      'category': 'documentation',
      'isActive': 1,
    });

    // Insert UMANG portal
    await db.insert('portals', {
      'id': 'umang',
      'name': 'UMANG',
      'nameInTelugu': 'ఉమంగ్',
      'description': 'Unified Mobile Application for New-age Governance',
      'descriptionInTelugu': 'కొత్త తరం పాలన కోసం ఏకీకృత మొబైల్ అప్లికేషన్',
      'officialUrl': 'https://umang.gov.in',
      'iconPath': 'assets/icons/umang.png',
      'category': 'mobile_services',
      'isActive': 1,
    });

    // Insert AP Land Records portal
    await db.insert('portals', {
      'id': 'aplandrecords',
      'name': 'AP Land Records',
      'nameInTelugu': 'ఏపి భూ రికార్డులు',
      'description': 'Andhra Pradesh Land Records and Ownership Certificates',
      'descriptionInTelugu':
          'ఆంధ్రప్రదేశ్ భూ రికార్డులు మరియు యాజమాన్య ధృవపత్రాలు',
      'officialUrl': 'https://apland.ap.gov.in',
      'iconPath': 'assets/icons/ap_land_records.png',
      'category': 'land_records',
      'isActive': 1,
    });

    // Insert AP Registration & Stamps portal
    await db.insert('portals', {
      'id': 'apregistration',
      'name': 'AP Registration & Stamps',
      'nameInTelugu': 'ఏపి రిజిస్ట్రేషన్ & స్టాంపులు',
      'description': 'Property Registration and Stamp Duty Services',
      'descriptionInTelugu': 'ఆస్తి రిజిస్ట్రేషన్ మరియు స్టాంప్ డ్యూటీ సేవలు',
      'officialUrl': 'https://registration.ap.gov.in',
      'iconPath': 'assets/icons/ap_registration.png',
      'category': 'registration',
      'isActive': 1,
    });

    // Insert Dharani portal (Telangana)
    await db.insert('portals', {
      'id': 'dharani',
      'name': 'Dharani',
      'nameInTelugu': 'ధరణి',
      'description': 'Telangana Land Records and Revenue Services',
      'descriptionInTelugu': 'తెలంగాణ భూ రికార్డులు మరియు రెవెన్యూ సేవలు',
      'officialUrl': 'https://dharani.telangana.gov.in',
      'iconPath': 'assets/icons/dharani.png',
      'category': 'land_records',
      'isActive': 1,
    });

    // Insert Telangana Registration & Stamps portal
    await db.insert('portals', {
      'id': 'tsregistration',
      'name': 'TS Registration & Stamps',
      'nameInTelugu': 'తెలంగాణ రిజిస్ట్రేషన్ & స్టాంపులు',
      'description': 'Telangana Property Registration and Stamp Duty Services',
      'descriptionInTelugu':
          'తెలంగాణ ఆస్తి రిజిస్ట్రేషన్ మరియు స్టాంప్ డ్యూటీ సేవలు',
      'officialUrl': 'https://registration.telangana.gov.in',
      'iconPath': 'assets/icons/ts_registration.png',
      'category': 'registration',
      'isActive': 1,
    });

    // Insert APAIMS portal
    await db.insert('portals', {
      'id': 'apaims',
      'name': 'APAIMS',
      'nameInTelugu': 'ఎపిఐఎంఎస్',
      'description':
          'AP Agriculture Information & Management System - Complete crop and farmer management portal for Andhra Pradesh',
      'descriptionInTelugu':
          'ఎపి వ్యవసాయ సమాచార & నిర్వహణ వ్యవస్థ - ఆంధ్రప్రదేశ్ కోసం సంపూర్ణ పంట మరియు రైతు నిర్వహణ పోర్టల్',
      'officialUrl': 'https://apaims.ap.gov.in',
      'iconPath': 'assets/icons/apaims.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert PM-KUSUM portal
    await db.insert('portals', {
      'id': 'pmkusum',
      'name': 'PM-KUSUM',
      'nameInTelugu': 'పిఎం-కుసుమ్',
      'description':
          'Pradhan Mantri Kisan Urja Suraksha Evam Utthaan Mahabhiyan for solar pumps and decentralized solar power for farmers',
      'descriptionInTelugu':
          'రైతుల కోసం సోలార్ పంపులు మరియు వికేంద్రీకృత సౌర విద్యుత్ అందించే ప్రధాన్ మంత్రి కిసాన్ ఊర్జా సురక్షా పథకం',
      'officialUrl': 'https://pmkusum.mnre.gov.in',
      'iconPath': 'assets/icons/pmkusum.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert NFSM portal
    await db.insert('portals', {
      'id': 'nfsm',
      'name': 'NFSM',
      'nameInTelugu': 'ఎన్‌ఎఫ్‌ఎస్‌ఎం',
      'description':
          'National Food Security Mission for increasing production of rice, wheat, pulses, coarse cereals and nutri-cereals',
      'descriptionInTelugu':
          'బియ్యం, గోధుమ, పప్పులు, తృణధాన్యాల ఉత్పత్తి పెంపు కోసం జాతీయ ఆహార భద్రతా మిషన్',
      'officialUrl': 'https://nfsm.gov.in',
      'iconPath': 'assets/icons/nfsm.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert MIDH portal
    await db.insert('portals', {
      'id': 'midh',
      'name': 'MIDH',
      'nameInTelugu': 'ఎంఐడిహెచ్',
      'description':
          'Mission for Integrated Development of Horticulture for subsidy support in horticulture crops and protected cultivation',
      'descriptionInTelugu':
          'హార్టికల్చర్ పంటలు మరియు రక్షిత సాగుకు సబ్సిడీ మద్దతు అందించే సమగ్ర హార్టికల్చర్ అభివృద్ధి మిషన్',
      'officialUrl': 'https://midh.gov.in',
      'iconPath': 'assets/icons/midh.png',
      'category': 'agriculture',
      'isActive': 1,
    });

    // Insert Agmarknet portal
    await db.insert('portals', {
      'id': 'agmarknet',
      'name': 'Agmarknet',
      'nameInTelugu': 'అగ్‌మార్క్‌నెట్',
      'description':
          'Official market intelligence portal for mandi prices, arrivals, and commodity trends',
      'descriptionInTelugu':
          'మండి ధరలు, మార్కెట్ రాకలు మరియు సరుకు ధోరణుల కోసం అధికారిక మార్కెట్ ఇంటెలిజెన్స్ పోర్టల్',
      'officialUrl': 'https://agmarknet.gov.in',
      'iconPath': 'assets/icons/agmarknet.png',
      'category': 'market',
      'isActive': 1,
    });

    // Insert AP Agrisnet portal
    await db.insert('portals', {
      'id': 'apagrisnet',
      'name': 'AP Agrisnet',
      'nameInTelugu': 'ఏపీ అగ్రిస్నెట్',
      'description':
          'Andhra Pradesh agriculture information portal for advisories, schemes and departmental services',
      'descriptionInTelugu':
          'వ్యవసాయ సలహాలు, పథకాలు మరియు శాఖ సేవల కోసం ఆంధ్రప్రదేశ్ వ్యవసాయ సమాచార పోర్టల్',
      'officialUrl': 'https://apagrisnet.gov.in',
      'iconPath': 'assets/icons/apagrisnet.png',
      'category': 'agriculture',
      'isActive': 1,
    });
    await _insertMeebhoomiServices(db);
    await _insertPMKisanServices(db);
    await _insertPMFBYServices(db);
    await _insertAgriStackServices(db);
    await _insertENAMServices(db);
    await _insertKCCServices(db);
    await _insertSoilHealthServices(db);
    await _insertMKISANServices(db);
    await _insertRythuBandhuServices(db);
    await _insertMGNREGAServices(db);
    await _insertAadhaarServices(db);
    await _insertJanAushadhiServices(db);
    await _insertAyushmanBharatServices(db);
    await _insertPMAYServices(db);
    await _insertPMUYServices(db);
    await _insertDigitalIndiaServices(db);
    await _insertSwachhBharatServices(db);
    await _insertPMJDYServices(db);
    await _insertBetiBachaoServices(db);
    await _insertSkillIndiaServices(db);
    await _insertMyGovServices(db);
    await _insertPassportSevaServices(db);
    await _insertUMANGServices(db);
    await _insertAPLandRecordsServices(db);
    await _insertAPRegistrationServices(db);
    await _insertDharaniServices(db);
    await _insertTSRegistrationServices(db);
    await _insertAPAIMSServices(db);
    await _insertPMKUSUMServices(db);
    await _insertNFSMSchemes(db);
    await _insertMIDHServices(db);
    await _insertAgmarknetServices(db);
    await _insertAPAgrisnetServices(db);
  }

  Future<void> _insertMeebhoomiServices(Database db) async {
    // Li Adangal service
    await db.insert('services', {
      'id': 'meebhoomi_li_adangal',
      'portalId': 'meebhoomi',
      'name': 'Li Adangal',
      'nameInTelugu': 'లీ అదంగాల్',
      'description':
          'Village-wise land record register showing details of land ownership',
      'descriptionInTelugu':
          'భూమి యాజమాన్య వివరాలను చూపించే గ్రామ వారీ భూమి రికార్డు రిజిస్టర్',
      'requiredDocuments': '["Survey Number", "Village Name", "District Name"]',
      'requiredDocumentsInTelugu':
          '["సర్వే నంబర్", "గ్రామ పేరు", "జిల్లా పేరు"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    // ROR-1B service
    await db.insert('services', {
      'id': 'meebhoomi_ror_1b',
      'portalId': 'meebhoomi',
      'name': 'ROR-1B (Record of Rights)',
      'nameInTelugu': 'ఆర్‌ఒআর్-1బి (హక్కుల రికార్డు)',
      'description':
          'Land ownership document showing legal rights over the land',
      'descriptionInTelugu':
          'భూమిపై చట్టపరమైన హక్కులను చూపించే భూమి యాజమాన్య పత్రం',
      'requiredDocuments': '["Survey Number", "Sub Division", "Village Code"]',
      'requiredDocumentsInTelugu': '["సర్వే నంబర్", "ఉప విభాగం", "గ్రామ కోడ్"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertPMKisanServices(Database db) async {
    // Kisan Registration
    await db.insert('services', {
      'id': 'pmkisan_registration',
      'portalId': 'pmkisan',
      'name': 'Kisan Registration',
      'nameInTelugu': 'కిసాన్ రిజిస్ట్రేషన్',
      'description':
          'Register as a farmer to receive financial assistance under PM Kisan scheme',
      'descriptionInTelugu':
          'పిఎం కిసాన్ పథకం కింద ఆర్థిక సహాయం పొందడానికి రైతుగా నమోదు చేసుకోండి',
      'requiredDocuments':
          '["Aadhaar Card", "Bank Account Details", "Land Ownership Documents"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "బ్యాంకు ఖాతా వివరాలు", "భూమి యాజమాన్య పత్రాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 30,
      'isOnlineOnly': 1,
    });

    // Beneficiary Status
    await db.insert('services', {
      'id': 'pmkisan_status',
      'portalId': 'pmkisan',
      'name': 'Beneficiary Status Check',
      'nameInTelugu': 'లబ్ధిదారుల స్థితి తనిఖీ',
      'description':
          'Check the status of your PM Kisan application and payment history',
      'descriptionInTelugu':
          'మీ పిఎం కిసాన్ దరఖాస్తు మరియు చెల్లింపు చరిత్ర స్థితిని తనిఖీ చేయండి',
      'requiredDocuments':
          '["Aadhaar Number", "Mobile Number", "Bank Account Number"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ నంబర్", "మొబైల్ నంబర్", "బ్యాంకు ఖాతా నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertPMFBYServices(Database db) async {
    // Crop Insurance Registration
    await db.insert('services', {
      'id': 'pmfby_insurance',
      'portalId': 'pmfby',
      'name': 'Crop Insurance Registration',
      'nameInTelugu': 'పంట బీమా రిజిస్ట్రేషన్',
      'description':
          'Register for crop insurance to protect against crop losses',
      'descriptionInTelugu':
          'పంట నష్టాల నుండి రక్షణ కోసం పంట బీమా కోసం నమోదు చేసుకోండి',
      'requiredDocuments':
          '["Aadhaar Card", "Land Documents", "Bank Account Details", "Crop Details"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "భూమి పత్రాలు", "బ్యాంకు ఖాతా వివరాలు", "పంట వివరాలు"]',
      'difficulty': 'hard',
      'estimatedTime': 45,
      'isOnlineOnly': 1,
    });

    // Claim Process
    await db.insert('services', {
      'id': 'pmfby_claim',
      'portalId': 'pmfby',
      'name': 'Insurance Claim Process',
      'nameInTelugu': 'బీమా క్లెయిమ్ ప్రక్రియ',
      'description':
          'File a claim for crop insurance compensation due to crop damage',
      'descriptionInTelugu':
          'పంట నష్టం వల్ల పంట బీమా పరిహారం కోసం క్లెయిమ్ దాఖలు చేయండి',
      'requiredDocuments':
          '["Policy Number", "Crop Damage Photos", "Village Revenue Officer Certificate"]',
      'requiredDocumentsInTelugu':
          '["పాలసీ నంబర్", "పంట నష్ట ఫోటోలు", "గ్రామ రెవెన్యూ అధికారి సర్టిఫికేట్"]',
      'difficulty': 'hard',
      'estimatedTime': 60,
      'isOnlineOnly': 0,
    });
  }

  // CRUD operations for portals
  Future<List<Portal>> getAllPortals() async {
    if (kIsWeb) {
      // Return mock data for web platform
      return WebDataService.getMockPortals();
    }

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps =
        await db.query('portals', where: 'isActive = 1');

    List<Portal> portals = [];
    for (var map in maps) {
      final services = await getServicesByPortalId(map['id']);
      portals.add(Portal(
        id: map['id'],
        name: map['name'],
        nameInTelugu: map['nameInTelugu'],
        description: map['description'],
        descriptionInTelugu: map['descriptionInTelugu'],
        officialUrl: map['officialUrl'],
        services: services,
        iconPath: map['iconPath'],
        category: map['category'],
        isActive: map['isActive'] == 1,
      ));
    }

    return portals;
  }

  Future<List<Service>> getServicesByPortalId(String portalId) async {
    if (kIsWeb) return []; // Return empty list for web platform

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query(
      'services',
      where: 'portalId = ?',
      whereArgs: [portalId],
    );

    List<Service> services = [];
    for (var map in maps) {
      final processSteps = await getProcessStepsByServiceId(map['id']);

      // Parse requiredDocuments - stored as JSON arrays in DB
      List<String> reqDocs = [];
      List<String> reqDocsTelugu = [];
      try {
        final docsStr = map['requiredDocuments'] as String? ?? '[]';
        final docsTelStr = map['requiredDocumentsInTelugu'] as String? ?? '[]';
        if (docsStr.startsWith('[')) {
          reqDocs = List<String>.from(jsonDecode(docsStr));
        } else {
          reqDocs = docsStr.split(',').map((e) => e.trim()).toList();
        }
        if (docsTelStr.startsWith('[')) {
          reqDocsTelugu = List<String>.from(jsonDecode(docsTelStr));
        } else {
          reqDocsTelugu = docsTelStr.split(',').map((e) => e.trim()).toList();
        }
      } catch (e) {
        reqDocs = (map['requiredDocuments'] as String? ?? '')
            .split(',')
            .map((e) => e.trim())
            .toList();
        reqDocsTelugu = (map['requiredDocumentsInTelugu'] as String? ?? '')
            .split(',')
            .map((e) => e.trim())
            .toList();
      }

      services.add(Service(
        id: map['id'],
        name: map['name'],
        nameInTelugu: map['nameInTelugu'],
        description: map['description'],
        descriptionInTelugu: map['descriptionInTelugu'],
        requiredDocuments: reqDocs,
        requiredDocumentsInTelugu: reqDocsTelugu,
        process: processSteps,
        difficulty: map['difficulty'],
        estimatedTime: map['estimatedTime'],
        isOnlineOnly: map['isOnlineOnly'] == 1,
      ));
    }

    return services;
  }

  Future<List<ProcessStep>> getProcessStepsByServiceId(String serviceId) async {
    if (kIsWeb) return []; // Return empty list for web platform

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query(
      'process_steps',
      where: 'serviceId = ?',
      whereArgs: [serviceId],
      orderBy: 'stepNumber ASC',
    );

    return List.generate(maps.length, (i) {
      return ProcessStep(
        stepNumber: maps[i]['stepNumber'],
        title: maps[i]['title'],
        titleInTelugu: maps[i]['titleInTelugu'],
        description: maps[i]['description'],
        descriptionInTelugu: maps[i]['descriptionInTelugu'],
        imageUrl: maps[i]['imageUrl'],
        tips: List<String>.from(maps[i]['tips'].split(',')),
        tipsInTelugu: List<String>.from(maps[i]['tipsInTelugu'].split(',')),
      );
    });
  }

  // User interactions
  Future<int> insertUserInteraction(UserInteraction interaction) async {
    if (kIsWeb) return 0; // Return 0 for web platform

    final db = await database;
    if (db == null) return 0;

    return await db.insert('user_interactions', interaction.toJson());
  }

  Future<List<UserInteraction>> getUserInteractions(String userId) async {
    if (kIsWeb) return []; // Return empty list for web platform

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query(
      'user_interactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );

    return List.generate(maps.length, (i) {
      return UserInteraction.fromJson(maps[i]);
    });
  }

  // Bookmarks
  Future<int> addBookmark(
      String userId, String portalId, String serviceId) async {
    if (kIsWeb) return 0; // Return 0 for web platform

    final db = await database;
    if (db == null) return 0;

    return await db.insert('bookmarks', {
      'userId': userId,
      'portalId': portalId,
      'serviceId': serviceId,
    });
  }

  Future<void> removeBookmark(
      String userId, String portalId, String serviceId) async {
    if (kIsWeb) return; // Return early for web platform

    final db = await database;
    if (db == null) return;

    await db.delete(
      'bookmarks',
      where: 'userId = ? AND portalId = ? AND serviceId = ?',
      whereArgs: [userId, portalId, serviceId],
    );
  }

  Future<bool> isBookmarked(
      String userId, String portalId, String serviceId) async {
    if (kIsWeb) return false; // Return false for web platform

    final db = await database;
    if (db == null) return false;

    final List<Map<String, dynamic>> maps = await db.query(
      'bookmarks',
      where: 'userId = ? AND portalId = ? AND serviceId = ?',
      whereArgs: [userId, portalId, serviceId],
    );

    return maps.isNotEmpty;
  }

  Future<void> close() async {
    if (kIsWeb) return; // Return early for web platform

    final db = await database;
    if (db == null) return;

    await db.close();
  }

  // AgriStack Services
  Future<void> _insertAgriStackServices(Database db) async {
    await db.insert('services', {
      'id': 'agristack_farmer_registry',
      'portalId': 'agristack',
      'name': 'Farmer Registry',
      'nameInTelugu': 'రైతు రిజిస్ట్రి',
      'description': 'Register as a farmer in the digital agriculture platform',
      'descriptionInTelugu': 'డిజిటల్ వ్యవసాయ వేదికలో రైతుగా నమోదు చేసుకోండి',
      'requiredDocuments': '["Aadhaar Card", "Land Documents", "Phone Number"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్", "భూమి పత్రాలు", "ఫోన్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'agristack_crop_advisory',
      'portalId': 'agristack',
      'name': 'Crop Advisory',
      'nameInTelugu': 'పంట సలహా',
      'description': 'Get personalized crop cultivation advice',
      'descriptionInTelugu': 'వ్యక్తిగతీకరించిన పంట సాగు సలహా పొందండి',
      'requiredDocuments': '["Farmer ID", "Land Survey Number"]',
      'requiredDocumentsInTelugu': '["రైతు ఐడి", "భూమి సర్వే నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });
  }

  // eNAM Services
  Future<void> _insertENAMServices(Database db) async {
    await db.insert('services', {
      'id': 'enam_registration',
      'portalId': 'enam',
      'name': 'Farmer Registration',
      'nameInTelugu': 'రైతు నమోదు',
      'description': 'Register to sell crops online in national market',
      'descriptionInTelugu':
          'జాతీయ మార్కెట్‌లో ఆన్‌లైన్‌లో పంటలను అమ్మడానికి నమోదు చేసుకోండి',
      'requiredDocuments':
          '["Aadhaar Card", "Bank Account Details", "Land Documents"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్", "బ్యాంక్ ఖాతా వివరాలు", "భూమి పత్రాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'enam_price_discovery',
      'portalId': 'enam',
      'name': 'Price Discovery',
      'nameInTelugu': 'ధర కనుగొనడం',
      'description': 'Check real-time market prices for crops',
      'descriptionInTelugu': 'పంటలకు నిజ సమయ మార్కెట్ ధరలను తనిఖీ చేయండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // Kisan Credit Card Services
  Future<void> _insertKCCServices(Database db) async {
    await db.insert('services', {
      'id': 'kcc_application',
      'portalId': 'kcc',
      'name': 'KCC Application',
      'nameInTelugu': 'కెసిసి దరఖాస్తు',
      'description': 'Apply for Kisan Credit Card for agricultural loans',
      'descriptionInTelugu':
          'వ్యవసాయ రుణాల కోసం కిసాన్ క్రెడిట్ కార్డ్ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Aadhaar Card", "PAN Card", "Land Documents", "Bank Account"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్", "పాన్ కార్డ్", "భూమి పత్రాలు", "బ్యాంక్ ఖాతా"]',
      'difficulty': 'hard',
      'estimatedTime': 30,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'kcc_status',
      'portalId': 'kcc',
      'name': 'Application Status',
      'nameInTelugu': 'దరఖాస్తు స్థితి',
      'description': 'Check KCC application status',
      'descriptionInTelugu': 'కెసిసి దరఖాస్తు స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Application Number", "Mobile Number"]',
      'requiredDocumentsInTelugu': '["దరఖాస్తు నంబర్", "మొబైల్ నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // Soil Health Card Services
  Future<void> _insertSoilHealthServices(Database db) async {
    await db.insert('services', {
      'id': 'soil_test_booking',
      'portalId': 'soilhealth',
      'name': 'Book Soil Test',
      'nameInTelugu': 'మట్టి పరీక్ష బుక్ చేయండి',
      'description': 'Book appointment for soil testing',
      'descriptionInTelugu': 'మట్టి పరీక్ష కోసం అపాయింట్‌మెంట్ బుక్ చేయండి',
      'requiredDocuments':
          '["Farmer ID", "Land Survey Number", "Village Details"]',
      'requiredDocumentsInTelugu':
          '["రైతు ఐడి", "భూమి సర్వే నంబర్", "గ్రామ వివరాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'soil_health_card',
      'portalId': 'soilhealth',
      'name': 'Download Soil Health Card',
      'nameInTelugu': 'మట్టి ఆరోగ్య కార్డ్ డౌన్‌లోడ్ చేయండి',
      'description': 'Download your soil health card with recommendations',
      'descriptionInTelugu':
          'సిఫార్సులతో మీ మట్టి ఆరోగ్య కార్డ్‌ను డౌన్‌లోడ్ చేయండి',
      'requiredDocuments': '["Farmer ID", "Sample ID"]',
      'requiredDocumentsInTelugu': '["రైతు ఐడి", "నమూనా ఐడి"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });
  }

  // mKISAN Services
  Future<void> _insertMKISANServices(Database db) async {
    await db.insert('services', {
      'id': 'mkisan_registration',
      'portalId': 'mkisan',
      'name': 'SMS Registration',
      'nameInTelugu': 'ఎస్‌ఎంఎస్ నమోదు',
      'description': 'Register for agricultural SMS alerts and advisories',
      'descriptionInTelugu':
          'వ్యవసాయ ఎస్‌ఎంఎస్ అలర్ట్‌లు మరియు సలహాల కోసం నమోదు చేసుకోండి',
      'requiredDocuments': '["Mobile Number", "Farmer ID", "Crop Details"]',
      'requiredDocumentsInTelugu':
          '["మొబైల్ నంబర్", "రైతు ఐడి", "పంట వివరాలు"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'mkisan_advisory',
      'portalId': 'mkisan',
      'name': 'Weather Advisory',
      'nameInTelugu': 'వాతావరణ సలహా',
      'description': 'Get weather-based farming advisories',
      'descriptionInTelugu': 'వాతావరణ ఆధారిత వ్యవసాయ సలహాలను పొందండి',
      'requiredDocuments': '["Location", "Crop Type"]',
      'requiredDocumentsInTelugu': '["ప్రాంతం", "పంట రకం"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // Rythu Bandhu Services
  Future<void> _insertRythuBandhuServices(Database db) async {
    await db.insert('services', {
      'id': 'rythu_bandhu_application',
      'portalId': 'rythubandhu',
      'name': 'Investment Support Application',
      'nameInTelugu': 'పెట్టుబడి మద్దతు దరఖాస్తు',
      'description': 'Apply for Rythu Bandhu investment support',
      'descriptionInTelugu': 'రైతు బంధు పెట్టుబడి మద్దతు కోసం దరఖాస్తు చేయండి',
      'requiredDocuments': '["Aadhaar Card", "Land Passbook", "Bank Account"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్", "భూమి పాస్‌బుక్", "బ్యాంక్ ఖాతా"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'rythu_bandhu_status',
      'portalId': 'rythubandhu',
      'name': 'Payment Status',
      'nameInTelugu': 'చెల్లింపు స్థితి',
      'description': 'Check Rythu Bandhu payment status',
      'descriptionInTelugu': 'రైతు బంధు చెల్లింపు స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Farmer ID", "Survey Number"]',
      'requiredDocumentsInTelugu': '["రైతు ఐడి", "సర్వే నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // MGNREGA Services
  Future<void> _insertMGNREGAServices(Database db) async {
    await db.insert('services', {
      'id': 'mgnrega_job_card',
      'portalId': 'mgnrega',
      'name': 'Job Card Application',
      'nameInTelugu': 'జాబ్ కార్డ్ దరఖాస్తు',
      'description': 'Apply for MGNREGA Job Card',
      'descriptionInTelugu': 'మగ్నెర్గా జాబ్ కార్డ్ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Aadhaar Card", "Bank Account Details", "Address Proof"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్", "బ్యాంక్ ఖాతా వివరాలు", "చిరునామా రుజువు"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'mgnrega_work_demand',
      'portalId': 'mgnrega',
      'name': 'Work Demand Registration',
      'nameInTelugu': 'పని డిమాండ్ రిజిస్ట్రేషన్',
      'description': 'Register demand for work under MGNREGA',
      'descriptionInTelugu': 'మగ్నెర్గా కింద పనికి డిమాండ్ నమోదు చేయండి',
      'requiredDocuments': '["Job Card Number", "Work Type Preference"]',
      'requiredDocumentsInTelugu':
          '["జాబ్ కార్డ్ నంబర్", "పని రకం ప్రాధాన్యత"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'mgnrega_wage_status',
      'portalId': 'mgnrega',
      'name': 'Wage Payment Status',
      'nameInTelugu': 'వేతన చెల్లింపు స్థితి',
      'description': 'Check wage payment status',
      'descriptionInTelugu': 'వేతన చెల్లింపు స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Job Card Number", "Work Period"]',
      'requiredDocumentsInTelugu': '["జాబ్ కార్డ్ నంబర్", "పని వ్యవధి"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // Aadhaar Services
  Future<void> _insertAadhaarServices(Database db) async {
    await db.insert('services', {
      'id': 'aadhaar_enrollment',
      'portalId': 'aadhaar',
      'name': 'New Aadhaar Enrollment',
      'nameInTelugu': 'కొత్త ఆధార్ నమోదు',
      'description': 'Apply for new Aadhaar card',
      'descriptionInTelugu': 'కొత్త ఆధార్ కార్డ్ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Proof of Identity", "Proof of Address", "Date of Birth Certificate"]',
      'requiredDocumentsInTelugu':
          '["గుర్తింపు రుజువు", "చిరునామా రుజువు", "పుట్టిన తేదీ ధృవపత్రం"]',
      'difficulty': 'medium',
      'estimatedTime': 30,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'aadhaar_update',
      'portalId': 'aadhaar',
      'name': 'Aadhaar Update/Correction',
      'nameInTelugu': 'ఆధార్ అప్‌డేట్/దిద్దుబాటు',
      'description': 'Update or correct Aadhaar details',
      'descriptionInTelugu': 'ఆధార్ వివరాలను అప్‌డేట్ చేయండి లేదా సరిదిద్దండి',
      'requiredDocuments':
          '["Existing Aadhaar", "Supporting Documents for Changes"]',
      'requiredDocumentsInTelugu':
          '["ప్రస్తుత ఆధార్", "మార్పుల కోసం సహాయక పత్రాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 25,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'aadhaar_download',
      'portalId': 'aadhaar',
      'name': 'Download Aadhaar',
      'nameInTelugu': 'ఆధార్ డౌన్‌లోడ్',
      'description': 'Download Aadhaar card online',
      'descriptionInTelugu': 'ఆధార్ కార్డ్‌ను ఆన్‌లైన్‌లో డౌన్‌లోడ్ చేయండి',
      'requiredDocuments': '["Aadhaar Number", "Registered Mobile Number"]',
      'requiredDocumentsInTelugu': '["ఆధార్ నంబర్", "నమోదిత మొబైల్ నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // Jan Aushadhi Services
  Future<void> _insertJanAushadhiServices(Database db) async {
    await db.insert('services', {
      'id': 'jan_aushadhi_locator',
      'portalId': 'janaushadhi',
      'name': 'Store Locator',
      'nameInTelugu': 'స్టోర్ లొకేటర్',
      'description': 'Find nearest Jan Aushadhi store',
      'descriptionInTelugu': 'సమీప జన్ ఔషధి దుకాణాన్ని కనుగొనండి',
      'requiredDocuments': '["Location/Pincode"]',
      'requiredDocumentsInTelugu': '["ప్రాంతం/పిన్‌కోడ్"]',
      'difficulty': 'easy',
      'estimatedTime': 3,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'jan_aushadhi_availability',
      'portalId': 'janaushadhi',
      'name': 'Medicine Availability Check',
      'nameInTelugu': 'మందుల లభ్యత తనిఖీ',
      'description': 'Check medicine availability at stores',
      'descriptionInTelugu': 'దుకాణాలలో మందుల లభ్యతను తనిఖీ చేయండి',
      'requiredDocuments': '["Medicine Name", "Store Location"]',
      'requiredDocumentsInTelugu': '["మందు పేరు", "దుకాణం ప్రాంతం"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'jan_aushadhi_franchise',
      'portalId': 'janaushadhi',
      'name': 'Franchise Application',
      'nameInTelugu': 'ఫ్రాంచైజ్ దరఖాస్తు',
      'description': 'Apply for Jan Aushadhi franchise',
      'descriptionInTelugu': 'జన్ ఔషధి ఫ్రాంచైజ్ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Business License", "Pharmacist Certificate", "Space Documents"]',
      'requiredDocumentsInTelugu':
          '["వ్యాపార లైసెన్స్", "ఫార్మసిస్ట్ సర్టిఫికేట్", "స్థల పత్రాలు"]',
      'difficulty': 'hard',
      'estimatedTime': 60,
      'isOnlineOnly': 0,
    });
  }

  // Ayushman Bharat Services
  Future<void> _insertAyushmanBharatServices(Database db) async {
    await db.insert('services', {
      'id': 'ayushman_eligibility',
      'portalId': 'ayushmanbharat',
      'name': 'Eligibility Check',
      'nameInTelugu': 'అర్హత తనిఖీ',
      'description': 'Check eligibility for Ayushman Bharat scheme',
      'descriptionInTelugu': 'ఆయుష్మాన్ భారత్ పథకానికి అర్హతను తనిఖీ చేయండి',
      'requiredDocuments': '["Aadhaar Number", "Family Details"]',
      'requiredDocumentsInTelugu': '["ఆధార్ నంబర్", "కుటుంబ వివరాలు"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ayushman_golden_card',
      'portalId': 'ayushmanbharat',
      'name': 'Golden Card Download',
      'nameInTelugu': 'గోల్డెన్ కార్డ్ డౌన్‌లోడ్',
      'description': 'Download Ayushman Bharat Golden Card',
      'descriptionInTelugu':
          'ఆయుష్మాన్ భారత్ గోల్డెన్ కార్డ్‌ను డౌన్‌లోడ్ చేయండి',
      'requiredDocuments': '["Beneficiary ID", "OTP Verification"]',
      'requiredDocumentsInTelugu': '["లబ్ధిదారుడి ఐడి", "ఓటిపి వెరిఫికేషన్"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ayushman_hospital_search',
      'portalId': 'ayushmanbharat',
      'name': 'Empaneled Hospital Search',
      'nameInTelugu': 'ఎంపానెల్డ్ హాస్పిటల్ శోధన',
      'description': 'Find empaneled hospitals near you',
      'descriptionInTelugu': 'మీ దగ్గరున్న ఎంపానెల్డ్ ఆసుపత్రులను కనుగొనండి',
      'requiredDocuments': '["Location/Pincode"]',
      'requiredDocumentsInTelugu': '["ప్రాంతం/పిన్‌కోడ్"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // PM Awas Yojana Services
  Future<void> _insertPMAYServices(Database db) async {
    await db.insert('services', {
      'id': 'pmay_application',
      'portalId': 'pmay',
      'name': 'New Housing Application',
      'nameInTelugu': 'కొత్త గృహ దరఖాస్తు',
      'description': 'Apply for house under PM Awas Yojana',
      'descriptionInTelugu': 'పిఎం ఆవాస్ యోజన కింద ఇల్లు కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Income Certificate", "Aadhaar Card", "Bank Account", "Land Documents"]',
      'requiredDocumentsInTelugu':
          '["ఆదాయ ధృవపత్రం", "ఆధార్ కార్డ్", "బ్యాంక్ ఖాతా", "భూమి పత్రాలు"]',
      'difficulty': 'hard',
      'estimatedTime': 45,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'pmay_status',
      'portalId': 'pmay',
      'name': 'Application Status',
      'nameInTelugu': 'దరఖాస్తు స్థితి',
      'description': 'Check PM Awas Yojana application status',
      'descriptionInTelugu': 'పిఎం ఆవాస్ యోజన దరఖాస్తు స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Application Number", "Aadhaar Number"]',
      'requiredDocumentsInTelugu': '["దరఖాస్తు నంబర్", "ఆధార్ నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'pmay_subsidy_calc',
      'portalId': 'pmay',
      'name': 'Subsidy Calculator',
      'nameInTelugu': 'సబ్సిడీ లెక్కింపు',
      'description': 'Calculate eligible subsidy amount',
      'descriptionInTelugu': 'అర్హ సబ్సిడీ మొత్తాన్ని లెక్కించండి',
      'requiredDocuments': '["Income Details", "Property Cost"]',
      'requiredDocumentsInTelugu': '["ఆదాయ వివరాలు", "ఆస్తి ఖర్చు"]',
      'difficulty': 'medium',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });
  }

  // PM Ujjwala Yojana Services
  Future<void> _insertPMUYServices(Database db) async {
    await db.insert('services', {
      'id': 'pmuy_new_connection',
      'portalId': 'pmuy',
      'name': 'New LPG Connection',
      'nameInTelugu': 'కొత్త ఎల్‌పిజి కనెక్షన్',
      'description': 'Apply for free LPG connection',
      'descriptionInTelugu': 'ఉచిత ఎల్‌పిజి కనెక్షన్ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["BPL Certificate", "Aadhaar Card", "Bank Account", "Address Proof"]',
      'requiredDocumentsInTelugu':
          '["బిపిఎల్ సర్టిఫికేట్", "ఆధార్ కార్డ్", "బ్యాంక్ ఖాతా", "చిరునామా రుజువు"]',
      'difficulty': 'medium',
      'estimatedTime': 30,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'pmuy_eligibility',
      'portalId': 'pmuy',
      'name': 'Eligibility Check',
      'nameInTelugu': 'అర్హత తనిఖీ',
      'description': 'Check eligibility for PM Ujjwala Yojana',
      'descriptionInTelugu': 'పిఎం ఉజ్జ్వల యోజనకు అర్హతను తనిఖీ చేయండి',
      'requiredDocuments': '["Aadhaar Number", "Family Income Details"]',
      'requiredDocumentsInTelugu': '["ఆధార్ నంబర్", "కుటుంబ ఆదాయ వివరాలు"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });
  }

  // Digital India Services
  Future<void> _insertDigitalIndiaServices(Database db) async {
    await db.insert('services', {
      'id': 'digital_locker',
      'portalId': 'digitalindia',
      'name': 'Digital Locker (DigiLocker)',
      'nameInTelugu': 'డిజిటల్ లాకర్ (డిజిలాకర్)',
      'description': 'Store and access digital documents',
      'descriptionInTelugu':
          'డిజిటల్ పత్రాలను నిల్వ చేయండి మరియు యాక్సెస్ చేయండి',
      'requiredDocuments': '["Aadhaar Number", "Mobile Number"]',
      'requiredDocumentsInTelugu': '["ఆధార్ నంబర్", "మొబైల్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'digital_esign',
      'portalId': 'digitalindia',
      'name': 'e-Sign Service',
      'nameInTelugu': 'ఇ-సైన్ సేవ',
      'description': 'Digitally sign documents online',
      'descriptionInTelugu': 'పత్రాలను ఆన్‌లైన్‌లో డిజిటల్‌గా సంతకం చేయండి',
      'requiredDocuments': '["Aadhaar Number", "Document to Sign"]',
      'requiredDocumentsInTelugu': '["ఆధార్ నంబర్", "సంతకం చేయవలసిన పత్రం"]',
      'difficulty': 'medium',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'digital_scholarship',
      'portalId': 'digitalindia',
      'name': 'e-Scholarship',
      'nameInTelugu': 'ఇ-స్కాలర్‌షిప్',
      'description': 'Apply for scholarships online',
      'descriptionInTelugu': 'స్కాలర్‌షిప్‌ల కోసం ఆన్‌లైన్‌లో దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Educational Certificates", "Income Certificate", "Caste Certificate"]',
      'requiredDocumentsInTelugu':
          '["విద్యా సర్టిఫికేట్లు", "ఆదాయ ధృవపత్రం", "కుల ధృవపత్రం"]',
      'difficulty': 'medium',
      'estimatedTime': 30,
      'isOnlineOnly': 1,
    });
  }

  // Swachh Bharat Services
  Future<void> _insertSwachhBharatServices(Database db) async {
    await db.insert('services', {
      'id': 'swachh_toilet_subsidy',
      'portalId': 'swachhbharat',
      'name': 'Toilet Construction Subsidy',
      'nameInTelugu': 'టాయిలెట్ నిర్మాణ సబ్సిడీ',
      'description': 'Apply for toilet construction subsidy',
      'descriptionInTelugu': 'టాయిలెట్ నిర్మాణ సబ్సిడీ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Aadhaar Card", "BPL Certificate", "House Ownership Proof"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్", "బిపిఎల్ సర్టిఫికేట్", "ఇల్లు యాజమాన్య రుజువు"]',
      'difficulty': 'medium',
      'estimatedTime': 25,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'swachh_odf_status',
      'portalId': 'swachhbharat',
      'name': 'ODF Status Check',
      'nameInTelugu': 'ఓడిఎఫ్ స్థితి తనిఖీ',
      'description': 'Check Open Defecation Free status of area',
      'descriptionInTelugu':
          'ప్రాంతం యొక్క బహిరంగ మలవిసర్జన రహిత స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Village/City Name", "State"]',
      'requiredDocumentsInTelugu': '["గ్రామం/నగర పేరు", "రాష్ట్రం"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // PM Jan Dhan Yojana Services
  Future<void> _insertPMJDYServices(Database db) async {
    await db.insert('services', {
      'id': 'pmjdy_account_opening',
      'portalId': 'pmjdy',
      'name': 'Bank Account Opening',
      'nameInTelugu': 'బ్యాంక్ ఖాతా తెరవడం',
      'description': 'Open Jan Dhan bank account',
      'descriptionInTelugu': 'జన్‌ధన్ బ్యాంక్ ఖాతా తెరవండి',
      'requiredDocuments': '["Aadhaar Card or Valid ID", "Address Proof"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డ్ లేదా చెల్లుబాటు అయ్యే ఐడి", "చిరునామా రుజువు"]',
      'difficulty': 'easy',
      'estimatedTime': 20,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'pmjdy_rupay_card',
      'portalId': 'pmjdy',
      'name': 'RuPay Debit Card',
      'nameInTelugu': 'రూపే డెబిట్ కార్డ్',
      'description': 'Get RuPay debit card with accident insurance',
      'descriptionInTelugu': 'ప్రమాద బీమాతో రూపే డెబిట్ కార్డ్ పొందండి',
      'requiredDocuments': '["Jan Dhan Account Number", "Identity Proof"]',
      'requiredDocumentsInTelugu': '["జన్‌ధన్ ఖాతా నంబర్", "గుర్తింపు రుజువు"]',
      'difficulty': 'easy',
      'estimatedTime': 15,
      'isOnlineOnly': 0,
    });
  }

  // Beti Bachao Beti Padhao Services
  Future<void> _insertBetiBachaoServices(Database db) async {
    await db.insert('services', {
      'id': 'beti_sukanya_account',
      'portalId': 'betibachao',
      'name': 'Sukanya Samriddhi Account',
      'nameInTelugu': 'సుకన్య సమృద్ధి ఖాతా',
      'description': 'Open Sukanya Samriddhi Account for girl child',
      'descriptionInTelugu': 'బాలిక కోసం సుకన్య సమృద్ధి ఖాతా తెరవండి',
      'requiredDocuments':
          '["Girl Child Birth Certificate", "Parent ID", "Address Proof"]',
      'requiredDocumentsInTelugu':
          '["బాలిక జన్మ ధృవపత్రం", "తల్లిదండ్రుల ఐడి", "చిరునామా రుజువు"]',
      'difficulty': 'medium',
      'estimatedTime': 25,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'beti_education_support',
      'portalId': 'betibachao',
      'name': 'Girl Child Education Support',
      'nameInTelugu': 'బాలిక విద్య మద్దతు',
      'description': 'Financial support for girl child education',
      'descriptionInTelugu': 'బాలిక విద్య కోసం ఆర్థిక మద్దతు',
      'requiredDocuments':
          '["School Enrollment Certificate", "Income Certificate", "Girl Child ID"]',
      'requiredDocumentsInTelugu':
          '["పాఠశాల నమోదు ధృవపత్రం", "ఆదాయ ధృవపత్రం", "బాలిక ఐడి"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 0,
    });
  }

  // Skill India Services
  Future<void> _insertSkillIndiaServices(Database db) async {
    await db.insert('services', {
      'id': 'skill_training_registration',
      'portalId': 'skillindia',
      'name': 'Skill Training Registration',
      'nameInTelugu': 'నైపుణ్య శిక్షణ నమోదు',
      'description': 'Register for skill development training programs',
      'descriptionInTelugu':
          'నైపుణ్య అభివృద్ధి శిక్షణా కార్యక్రమాల కోసం నమోదు చేసుకోండి',
      'requiredDocuments':
          '["Educational Certificates", "Aadhaar Card", "Age Proof"]',
      'requiredDocumentsInTelugu':
          '["విద్యా సర్టిఫికేట్లు", "ఆధార్ కార్డ్", "వయస్సు రుజువు"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'skill_certification',
      'portalId': 'skillindia',
      'name': 'Skill Certification',
      'nameInTelugu': 'నైపుణ్య సర్టిఫికేషన్',
      'description': 'Get certified for your skills',
      'descriptionInTelugu': 'మీ నైపుణ్యాలకు సర్టిఫికేషన్ పొందండి',
      'requiredDocuments':
          '["Training Completion Certificate", "Assessment Results"]',
      'requiredDocumentsInTelugu':
          '["శిక్షణ పూర్తి ధృవపత్రం", "అంచనా ఫలితాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'skill_job_placement',
      'portalId': 'skillindia',
      'name': 'Job Placement Assistance',
      'nameInTelugu': 'ఉద్యోగ ప్లేస్‌మెంట్ సహాయం',
      'description': 'Get assistance for job placement after training',
      'descriptionInTelugu':
          'శిక్షణ తర్వాత ఉద్యోగ ప్లేస్‌మెంట్ కోసం సహాయం పొందండి',
      'requiredDocuments':
          '["Skill Certificate", "Training Completion Certificate", "Resume"]',
      'requiredDocumentsInTelugu':
          '["నైపుణ్య సర్టిఫికేట్", "శిక్షణ పూర్తి ధృవపత్రం", "రెజ్యూమ్"]',
      'difficulty': 'medium',
      'estimatedTime': 30,
      'isOnlineOnly': 0,
    });
  }

  // MyGov Services
  Future<void> _insertMyGovServices(Database db) async {
    await db.insert('services', {
      'id': 'mygov_feedback',
      'portalId': 'mygov',
      'name': 'Citizen Feedback',
      'nameInTelugu': 'పౌర అభిప్రాయం',
      'description': 'Provide feedback on government policies and programs',
      'descriptionInTelugu':
          'ప్రభుత్వ విధానాలు మరియు కార్యక్రమాలపై అభిప్రాయం తెలియజేయండి',
      'requiredDocuments': '["Valid Email ID", "Mobile Number"]',
      'requiredDocumentsInTelugu':
          '["చెల్లుబాటు అయ్యే ఇమెయిల్ ఐడి", "మొబైల్ నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'mygov_consultation',
      'portalId': 'mygov',
      'name': 'Policy Consultation',
      'nameInTelugu': 'విధాన సంప్రదింపులు',
      'description': 'Participate in policy consultation processes',
      'descriptionInTelugu': 'విధాన సంప్రదింపు ప్రక్రియలలో పాల్గొనండి',
      'requiredDocuments':
          '["MyGov Registration", "Relevant Expertise/Interest"]',
      'requiredDocumentsInTelugu': '["మైగవ్ నమోదు", "సంబంధిత నైపుణ్యం/ఆసక్తి"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'mygov_contests',
      'portalId': 'mygov',
      'name': 'Contest Participation',
      'nameInTelugu': 'పోటీ పాల్గొనడం',
      'description': 'Participate in government contests and competitions',
      'descriptionInTelugu': 'ప్రభుత్వ పోటీలు మరియు పోటీలలో పాల్గొనండి',
      'requiredDocuments': '["MyGov Account", "Contest Specific Requirements"]',
      'requiredDocumentsInTelugu': '["మైగవ్ ఖాతా", "పోటీ నిర్దిష్ట అవసరాలు"]',
      'difficulty': 'easy',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });
  }

  // Passport Seva Services
  Future<void> _insertPassportSevaServices(Database db) async {
    await db.insert('services', {
      'id': 'passport_new_application',
      'portalId': 'passportseva',
      'name': 'New Passport Application',
      'nameInTelugu': 'కొత్త పాస్‌పోర్ట్ దరఖాస్తు',
      'description': 'Apply for new passport',
      'descriptionInTelugu': 'కొత్త పాస్‌పోర్ట్ కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Birth Certificate", "Address Proof", "Identity Proof", "Photos"]',
      'requiredDocumentsInTelugu':
          '["జన్మ ధృవపత్రం", "చిరునామా రుజువు", "గుర్తింపు రుజువు", "ఫోటోలు"]',
      'difficulty': 'hard',
      'estimatedTime': 60,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'passport_renewal',
      'portalId': 'passportseva',
      'name': 'Passport Renewal',
      'nameInTelugu': 'పాస్‌పోర్ట్ పునరుద్ధరణ',
      'description': 'Renew existing passport',
      'descriptionInTelugu': 'ప్రస్తుత పాస్‌పోర్ట్‌ను పునరుద్ధరించండి',
      'requiredDocuments':
          '["Existing Passport", "Updated Documents if any", "Photos"]',
      'requiredDocumentsInTelugu':
          '["ప్రస్తుత పాస్‌పోర్ట్", "ఏవైనా అప్‌డేట్ చేసిన పత్రాలు", "ఫోటోలు"]',
      'difficulty': 'medium',
      'estimatedTime': 45,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'passport_appointment',
      'portalId': 'passportseva',
      'name': 'Appointment Booking',
      'nameInTelugu': 'అపాయింట్‌మెంట్ బుకింగ్',
      'description': 'Book appointment at Passport Seva Kendra',
      'descriptionInTelugu':
          'పాస్‌పోర్ట్ సేవా కేంద్రంలో అపాయింట్‌మెంట్ బుక్ చేసుకోండి',
      'requiredDocuments': '["Application Number", "Payment Receipt"]',
      'requiredDocumentsInTelugu': '["దరఖాస్తు నంబర్", "చెల్లింపు రసీదు"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'passport_status_tracking',
      'portalId': 'passportseva',
      'name': 'Application Status Tracking',
      'nameInTelugu': 'దరఖాస్తు స్థితి ట్రాకింగ్',
      'description': 'Track passport application status',
      'descriptionInTelugu': 'పాస్‌పోర్ట్ దరఖాస్తు స్థితిని ట్రాక్ చేయండి',
      'requiredDocuments': '["Application Number", "Date of Birth"]',
      'requiredDocumentsInTelugu': '["దరఖాస్తు నంబర్", "పుట్టిన తేదీ"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });
  }

  // UMANG Services
  Future<void> _insertUMANGServices(Database db) async {
    await db.insert('services', {
      'id': 'umang_multi_services',
      'portalId': 'umang',
      'name': 'Multiple Government Services',
      'nameInTelugu': 'అనేక ప్రభుత్వ సేవలు',
      'description': 'Access 200+ government services in one app',
      'descriptionInTelugu': 'ఒకే యాప్‌లో 200+ ప్రభుత్వ సేవలను యాక్సెస్ చేయండి',
      'requiredDocuments': '["Mobile Number", "OTP Verification"]',
      'requiredDocumentsInTelugu': '["మొబైల్ నంబర్", "ఓటిపి వెరిఫికేషన్"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'umang_bill_payments',
      'portalId': 'umang',
      'name': 'Utility Bill Payments',
      'nameInTelugu': 'యుటిలిటీ బిల్ చెల్లింపులు',
      'description': 'Pay electricity, water, gas bills through UMANG',
      'descriptionInTelugu':
          'ఉమంగ్ ద్వారా విద్యుత్, నీరు, గ్యాస్ బిల్లులు చెల్లించండి',
      'requiredDocuments':
          '["Bill Number", "Consumer Details", "Payment Method"]',
      'requiredDocumentsInTelugu':
          '["బిల్ నంబర్", "వినియోగదారు వివరాలు", "చెల్లింపు పద్ధతి"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'umang_document_services',
      'portalId': 'umang',
      'name': 'Document Services',
      'nameInTelugu': 'డాక్యుమెంట్ సేవలు',
      'description': 'Apply for various certificates and documents',
      'descriptionInTelugu':
          'వివిధ సర్టిఫికేట్లు మరియు పత్రాల కోసం దరఖాస్తు చేయండి',
      'requiredDocuments':
          '["Relevant Identity/Address Proofs", "Application Specific Documents"]',
      'requiredDocumentsInTelugu':
          '["సంబంధిత గుర్తింపు/చిరునామా రుజువులు", "దరఖాస్తు నిర్దిష్ట పత్రాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'umang_pension_services',
      'portalId': 'umang',
      'name': 'Pension Services',
      'nameInTelugu': 'పెన్షన్ సేవలు',
      'description': 'Access pension-related services and information',
      'descriptionInTelugu':
          'పెన్షన్ సంబంధిత సేవలు మరియు సమాచారాన్ని యాక్సెస్ చేయండి',
      'requiredDocuments':
          '["Pension Number", "Identity Proof", "Bank Details"]',
      'requiredDocumentsInTelugu':
          '["పెన్షన్ నంబర్", "గుర్తింపు రుజువు", "బ్యాంక్ వివరాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });
  }

  // AP Land Records Services
  Future<void> _insertAPLandRecordsServices(Database db) async {
    await db.insert('services', {
      'id': 'ap_land_search',
      'portalId': 'aplandrecords',
      'name': 'Search Land Records',
      'nameInTelugu': 'భూ రికార్డుల శోధన',
      'description': 'Search land records by survey number or owner name',
      'descriptionInTelugu': 'సర్వే నంబర్ లేదా యజమాని పేరుతో భూ రికార్డుల శోధన',
      'requiredDocuments': '["Survey Number", "Village Name", "District"]',
      'requiredDocumentsInTelugu': '["సర్వే నంబర్", "గ్రామ పేరు", "జిల్లా"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ap_ownership_certificate',
      'portalId': 'aplandrecords',
      'name': 'Download Ownership Certificate',
      'nameInTelugu': 'యాజమాన్య ధృవపత్రం డౌన్‌లోడ్',
      'description': 'Download official ownership certificate for your land',
      'descriptionInTelugu':
          'మీ భూమికి అధికారిక యాజమాన్య ధృవపత్రం డౌన్‌లోడ్ చేయండి',
      'requiredDocuments': '["Survey Number", "Aadhaar Card", "Mobile Number"]',
      'requiredDocumentsInTelugu':
          '["సర్వే నంబర్", "ఆధార్ కార్డ్", "మొబైల్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ap_mutation_status',
      'portalId': 'aplandrecords',
      'name': 'Check Mutation Status',
      'nameInTelugu': 'మ్యుటేషన్ స్థితి తనిఖీ',
      'description': 'Check the status of land ownership change application',
      'descriptionInTelugu':
          'భూమి యాజమాన్య మార్పు దరఖాస్తు స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Application Number", "Mobile Number"]',
      'requiredDocumentsInTelugu': '["దరఖాస్తు నంబర్", "మొబైల్ నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 3,
      'isOnlineOnly': 1,
    });
  }

  // AP Registration Services
  Future<void> _insertAPRegistrationServices(Database db) async {
    await db.insert('services', {
      'id': 'ap_stamp_duty_calc',
      'portalId': 'apregistration',
      'name': 'Calculate Stamp Duty',
      'nameInTelugu': 'స్టాంప్ డ్యూటీ లెక్కింపు',
      'description': 'Calculate stamp duty for property registration',
      'descriptionInTelugu':
          'ఆస్తి రిజిస్ట్రేషన్ కోసం స్టాంప్ డ్యూటీ లెక్కించండి',
      'requiredDocuments': '["Property Value", "Property Type", "Location"]',
      'requiredDocumentsInTelugu': '["ఆస్తి విలువ", "ఆస్తి రకం", "ప్రాంతం"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ap_registration_status',
      'portalId': 'apregistration',
      'name': 'Check Registration Status',
      'nameInTelugu': 'రిజిస్ట్రేషన్ స్థితి తనిఖీ',
      'description': 'Check the status of property registration',
      'descriptionInTelugu': 'ఆస్తి రిజిస్ట్రేషన్ స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Registration Number", "Date of Registration"]',
      'requiredDocumentsInTelugu':
          '["రిజిస్ట్రేషన్ నంబర్", "రిజిస్ట్రేషన్ తేదీ"]',
      'difficulty': 'easy',
      'estimatedTime': 3,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ap_document_download',
      'portalId': 'apregistration',
      'name': 'Download Registered Documents',
      'nameInTelugu': 'రిజిస్టర్డ్ డాక్యుమెంట్లు డౌన్‌లోడ్',
      'description': 'Download your registered property documents',
      'descriptionInTelugu': 'మీ రిజిస్టర్డ్ ఆస్తి పత్రాలను డౌన్‌లోడ్ చేయండి',
      'requiredDocuments':
          '["Registration Number", "Party Name", "Mobile Number"]',
      'requiredDocumentsInTelugu':
          '["రిజిస్ట్రేషన్ నంబర్", "పార్టీ పేరు", "మొబైల్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });
  }

  // Dharani Services (Telangana)
  Future<void> _insertDharaniServices(Database db) async {
    await db.insert('services', {
      'id': 'dharani_pahani',
      'portalId': 'dharani',
      'name': 'View Pahani (Land Records)',
      'nameInTelugu': 'పహాణి (భూ రికార్డులు) చూడండి',
      'description':
          'View detailed land records including ownership and cultivation details',
      'descriptionInTelugu':
          'యాజమాన్యం మరియు సాగు వివరాలతో సహా వివరణాత్మక భూ రికార్డులను చూడండి',
      'requiredDocuments': '["Survey Number", "Sub Division", "Village"]',
      'requiredDocumentsInTelugu': '["సర్వే నంబర్", "ఉప విభాగం", "గ్రామం"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'dharani_ror1b',
      'portalId': 'dharani',
      'name': 'Download ROR 1B',
      'nameInTelugu': 'ఆర్‌ఒఆర్ 1బి డౌన్‌లోడ్',
      'description': 'Download Record of Rights (ownership document)',
      'descriptionInTelugu':
          'హక్కుల రికార్డు (యాజమాన్య పత్రం) డౌన్‌లోడ్ చేయండి',
      'requiredDocuments': '["Survey Number", "Owner Name", "Aadhaar"]',
      'requiredDocumentsInTelugu': '["సర్వే నంబర్", "యజమాని పేరు", "ఆధార్"]',
      'difficulty': 'medium',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'dharani_mutation',
      'portalId': 'dharani',
      'name': 'Apply for Mutation',
      'nameInTelugu': 'మ్యుటేషన్ కోసం దరఖాస్తు',
      'description': 'Apply for land ownership change (mutation)',
      'descriptionInTelugu':
          'భూమి యాజమాన్య మార్పు (మ్యుటేషన్) కోసం దరఖాస్తు చేయండి',
      'requiredDocuments': '["Sale Deed", "Aadhaar Cards", "NOC", "Affidavit"]',
      'requiredDocumentsInTelugu':
          '["అమ్మకపత్రం", "ఆధార్ కార్డులు", "ఎన్‌ఓసి", "అఫిడవిట్"]',
      'difficulty': 'hard',
      'estimatedTime': 30,
      'isOnlineOnly': 0,
    });

    await db.insert('services', {
      'id': 'dharani_encumbrance',
      'portalId': 'dharani',
      'name': 'Check Encumbrance',
      'nameInTelugu': 'ఎన్‌కంబరెన్స్ తనిఖీ',
      'description': 'Check legal status and transaction history of land',
      'descriptionInTelugu':
          'భూమి యొక్క చట్టపరమైన స్థితి మరియు లావాదేవీ చరిత్రను తనిఖీ చేయండి',
      'requiredDocuments': '["Survey Number", "Village", "Year Range"]',
      'requiredDocumentsInTelugu': '["సర్వే నంబర్", "గ్రామం", "సంవత్సర పరిధి"]',
      'difficulty': 'medium',
      'estimatedTime': 8,
      'isOnlineOnly': 1,
    });
  }

  // Telangana Registration Services
  Future<void> _insertTSRegistrationServices(Database db) async {
    await db.insert('services', {
      'id': 'ts_stamp_duty_calc',
      'portalId': 'tsregistration',
      'name': 'Calculate Stamp Duty',
      'nameInTelugu': 'స్టాంప్ డ్యూటీ లెక్కింపు',
      'description': 'Calculate stamp duty and registration fees for property',
      'descriptionInTelugu':
          'ఆస్తి కోసం స్టాంప్ డ్యూటీ మరియు రిజిస్ట్రేషన్ రుసుము లెక్కించండి',
      'requiredDocuments':
          '["Property Value", "Property Type", "Buyer Details"]',
      'requiredDocumentsInTelugu':
          '["ఆస్తి విలువ", "ఆస్తి రకం", "కొనుగోలుదారు వివరాలు"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ts_registration_status',
      'portalId': 'tsregistration',
      'name': 'Check Registration Status',
      'nameInTelugu': 'రిజిస్ట్రేషన్ స్థితి తనిఖీ',
      'description':
          'Track the status of your property registration application',
      'descriptionInTelugu':
          'మీ ఆస్తి రిజిస్ట్రేషన్ దరఖాస్తు స్థితిని ట్రాక్ చేయండి',
      'requiredDocuments': '["Application Number", "Mobile Number"]',
      'requiredDocumentsInTelugu': '["దరఖాస్తు నంబర్", "మొబైల్ నంబర్"]',
      'difficulty': 'easy',
      'estimatedTime': 3,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ts_document_download',
      'portalId': 'tsregistration',
      'name': 'Download Registered Documents',
      'nameInTelugu': 'రిజిస్టర్డ్ డాక్యుమెంట్లు డౌన్‌లోడ్',
      'description': 'Download digitally signed registered documents',
      'descriptionInTelugu':
          'డిజిటల్‌గా సంతకం చేసిన రిజిస్టర్డ్ పత్రాలను డౌన్‌లోడ్ చేయండి',
      'requiredDocuments':
          '["Registration Number", "Document Number", "Party Name"]',
      'requiredDocumentsInTelugu':
          '["రిజిస్ట్రేషన్ నంబర్", "డాక్యుమెంట్ నంబర్", "పార్టీ పేరు"]',
      'difficulty': 'medium',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'ts_appointment_booking',
      'portalId': 'tsregistration',
      'name': 'Book Registration Appointment',
      'nameInTelugu': 'రిజిస్ట్రేషన్ అపాయింట్‌మెంట్ బుకింగ్',
      'description':
          'Book appointment for property registration at sub-registrar office',
      'descriptionInTelugu':
          'సబ్ రిజిస్ట్రార్ కార్యాలయంలో ఆస్తి రిజిస్ట్రేషన్ కోసం అపాయింట్‌మెంట్ బుక్ చేసుకోండి',
      'requiredDocuments':
          '["Property Details", "Party Details", "Preferred Date"]',
      'requiredDocumentsInTelugu':
          '["ఆస్తి వివరాలు", "పార్టీ వివరాలు", "ప్రాధాన్య తేదీ"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertAPAIMSServices(Database db) async {
    // Crop Booking / E-Crop Registration
    await db.insert('services', {
      'id': 'apaims_ecrop',
      'portalId': 'apaims',
      'name': 'E-Crop Registration',
      'nameInTelugu': 'ఈ-క్రాప్ నమోదు',
      'description':
          'Online crop booking and registration for farmers to record sown crops in each season',
      'descriptionInTelugu':
          'ప్రతి సీజన్‌లో విత్తిన పంటలను నమోదు చేయడానికి రైతుల కోసం ఆన్‌లైన్ పంట బుకింగ్ మరియు రిజిస్ట్రేషన్',
      'requiredDocuments':
          '["Aadhaar Card", "Land Passbook", "Survey Number", "Mobile Number"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "భూమి పాస్‌బుక్", "సర్వే నంబర్", "మొబైల్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 0,
    });

    // Crop Insurance Status
    await db.insert('services', {
      'id': 'apaims_crop_insurance',
      'portalId': 'apaims',
      'name': 'Crop Insurance Status',
      'nameInTelugu': 'పంట బీమా స్థితి',
      'description':
          'Check crop insurance enrollment and claim status through APAIMS portal',
      'descriptionInTelugu':
          'APAIMS పోర్టల్ ద్వారా పంట బీమా నమోదు మరియు క్లెయిమ్ స్థితిని తనిఖీ చేయండి',
      'requiredDocuments': '["Aadhaar Number", "E-Crop ID", "Season Details"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ నంబర్", "ఈ-క్రాప్ ఐడి", "సీజన్ వివరాలు"]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    // Input Subsidy Status
    await db.insert('services', {
      'id': 'apaims_input_subsidy',
      'portalId': 'apaims',
      'name': 'Input Subsidy Status',
      'nameInTelugu': 'ఇన్‌పుట్ సబ్సిడీ స్థితి',
      'description':
          'Track the status of agricultural input subsidy applications such as seeds, fertilizers, and pesticides',
      'descriptionInTelugu':
          'విత్తనాలు, ఎరువులు మరియు పురుగుమందులు వంటి వ్యవసాయ ఇన్‌పుట్ సబ్సిడీ దరఖాస్తుల స్థితిని ట్రాక్ చేయండి',
      'requiredDocuments':
          '["Aadhaar Card", "Application Number", "Bank Account"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "దరఖాస్తు నంబర్", "బ్యాంకు ఖాతా"]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    // Farmer Registration & Verification
    await db.insert('services', {
      'id': 'apaims_farmer_reg',
      'portalId': 'apaims',
      'name': 'Farmer Registration',
      'nameInTelugu': 'రైతు నమోదు',
      'description':
          'Register as a farmer in APAIMS and get verified for all agricultural schemes and subsidies in AP',
      'descriptionInTelugu':
          'APAIMS లో రైతుగా నమోదు చేసుకోండి మరియు AP లో అన్ని వ్యవసాయ పథకాలు మరియు సబ్సిడీల కోసం ధృవీకరించుకోండి',
      'requiredDocuments':
          '["Aadhaar Card", "Land Records", "Bank Passbook", "Photo", "Mobile Number"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "భూమి రికార్డులు", "బ్యాంకు పాస్‌బుక్", "ఫోటో", "మొబైల్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 30,
      'isOnlineOnly': 0,
    });
  }

  Future<void> _insertPMKUSUMServices(Database db) async {
    await db.insert('services', {
      'id': 'pmkusum_scheme_overview',
      'portalId': 'pmkusum',
      'name': 'PM-KUSUM Scheme Details',
      'nameInTelugu': 'పిఎం-కుసుమ్ పథకం వివరాలు',
      'description':
          'View component-wise details for solar pumps and decentralized solar plants under PM-KUSUM',
      'descriptionInTelugu':
          'పిఎం-కుసుమ్ కింద సోలార్ పంపులు మరియు వికేంద్రీకృత సోలార్ ప్లాంట్ల వివరాలు చూడండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 8,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'pmkusum_application_support',
      'portalId': 'pmkusum',
      'name': 'Application & Beneficiary Guidelines',
      'nameInTelugu': 'దరఖాస్తు & లబ్ధిదారుల మార్గదర్శకాలు',
      'description':
          'Check beneficiary eligibility, subsidy pattern and application steps for PM-KUSUM support',
      'descriptionInTelugu':
          'లబ్ధిదారుల అర్హత, సబ్సిడీ నమూనా మరియు దరఖాస్తు దశలను తనిఖీ చేయండి',
      'requiredDocuments':
          '["Aadhaar Card", "Land Details", "Bank Account", "Mobile Number"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "భూమి వివరాలు", "బ్యాంకు ఖాతా", "మొబైల్ నంబర్"]',
      'difficulty': 'medium',
      'estimatedTime': 20,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertNFSMSchemes(Database db) async {
    await db.insert('services', {
      'id': 'nfsm_crop_components',
      'portalId': 'nfsm',
      'name': 'Crop Components & Assistance',
      'nameInTelugu': 'పంట భాగాలు & ఆర్థిక సహాయం',
      'description':
          'Explore NFSM components for rice, pulses, coarse cereals and millet assistance',
      'descriptionInTelugu':
          'ఎన్‌ఎఫ్‌ఎస్‌ఎం కింద బియ్యం, పప్పులు, మిల్లెట్ల పథక భాగాలు మరియు సహాయం చూడండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 10,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'nfsm_farmer_benefits',
      'portalId': 'nfsm',
      'name': 'Farmer Benefits & Pattern of Assistance',
      'nameInTelugu': 'రైతు ప్రయోజనాలు & సహాయం విధానం',
      'description':
          'Understand beneficiary support, subsidy norms, and implementation guidelines under NFSM',
      'descriptionInTelugu':
          'ఎన్‌ఎఫ్‌ఎస్‌ఎం కింద లబ్ధిదారుల మద్దతు, సబ్సిడీ నిబంధనలు మరియు అమలు మార్గదర్శకాలు తెలుసుకోండి',
      'requiredDocuments':
          '["Aadhaar Card", "Land Documents", "Farmer Registration Details"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "భూమి పత్రాలు", "రైతు రిజిస్ట్రేషన్ వివరాలు"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertMIDHServices(Database db) async {
    await db.insert('services', {
      'id': 'midh_subsidy_components',
      'portalId': 'midh',
      'name': 'Horticulture Subsidy Components',
      'nameInTelugu': 'హార్టికల్చర్ సబ్సిడీ భాగాలు',
      'description':
          'View subsidy components for fruits, vegetables, nursery, and protected cultivation',
      'descriptionInTelugu':
          'పండ్లు, కూరగాయలు, నర్సరీ మరియు రక్షిత సాగు కోసం సబ్సిడీ భాగాలు చూడండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 8,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'midh_guidelines',
      'portalId': 'midh',
      'name': 'Scheme Guidelines & Beneficiary Eligibility',
      'nameInTelugu': 'పథకం మార్గదర్శకాలు & అర్హత',
      'description':
          'Access MIDH operational guidelines and beneficiary eligibility details for horticulture support',
      'descriptionInTelugu':
          'హార్టికల్చర్ మద్దతు కోసం ఎంఐడిహెచ్ ఆపరేషనల్ మార్గదర్శకాలు మరియు అర్హత వివరాలు చూడండి',
      'requiredDocuments':
          '["Aadhaar Card", "Land Details", "Bank Account", "Farmer ID"]',
      'requiredDocumentsInTelugu':
          '["ఆధార్ కార్డు", "భూమి వివరాలు", "బ్యాంకు ఖాతా", "రైతు ఐడి"]',
      'difficulty': 'medium',
      'estimatedTime': 15,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertAgmarknetServices(Database db) async {
    await db.insert('services', {
      'id': 'agmarknet_daily_prices',
      'portalId': 'agmarknet',
      'name': 'Daily Mandi Prices',
      'nameInTelugu': 'రోజువారీ మండి ధరలు',
      'description':
          'Check daily commodity prices by market, district and state for better sale decisions',
      'descriptionInTelugu':
          'మంచి అమ్మక ధర నిర్ణయాలకు మార్కెట్, జిల్లా, రాష్ట్రం వారీగా రోజువారీ ధరలు చూడండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 5,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'agmarknet_arrivals_trends',
      'portalId': 'agmarknet',
      'name': 'Market Arrivals & Price Trends',
      'nameInTelugu': 'మార్కెట్ రాకలు & ధర ధోరణులు',
      'description':
          'Track arrivals and historical price trends to plan crop sale timing effectively',
      'descriptionInTelugu':
          'పంట అమ్మకాల సమయాన్ని మెరుగుగా ప్లాన్ చేయడానికి మార్కెట్ రాకలు మరియు గత ధర ధోరణులు ట్రాక్ చేయండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 7,
      'isOnlineOnly': 1,
    });
  }

  Future<void> _insertAPAgrisnetServices(Database db) async {
    await db.insert('services', {
      'id': 'apagrisnet_advisories',
      'portalId': 'apagrisnet',
      'name': 'Crop Advisories & Best Practices',
      'nameInTelugu': 'పంట సలహాలు & ఉత్తమ పద్ధతులు',
      'description':
          'Access crop-wise advisories, package of practices and seasonal recommendations for AP farmers',
      'descriptionInTelugu':
          'ఏపీ రైతుల కోసం పంట వారీ సలహాలు, ఉత్తమ సాగు పద్ధతులు మరియు సీజనల్ సూచనలు పొందండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 8,
      'isOnlineOnly': 1,
    });

    await db.insert('services', {
      'id': 'apagrisnet_scheme_links',
      'portalId': 'apagrisnet',
      'name': 'AP Agriculture Scheme Links',
      'nameInTelugu': 'ఏపీ వ్యవసాయ పథకాల లింకులు',
      'description':
          'Navigate scheme links, department services and useful agriculture resources in Andhra Pradesh',
      'descriptionInTelugu':
          'ఆంధ్రప్రదేశ్‌లో వ్యవసాయ పథక లింకులు, శాఖ సేవలు మరియు ఉపయోగకర వనరులు చూడండి',
      'requiredDocuments': '[]',
      'requiredDocumentsInTelugu': '[]',
      'difficulty': 'easy',
      'estimatedTime': 6,
      'isOnlineOnly': 1,
    });
  }
}
