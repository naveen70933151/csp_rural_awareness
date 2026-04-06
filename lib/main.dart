import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart';
import 'services/database_service.dart';
import 'services/enhanced_language_service.dart';
import 'services/auth_service.dart';
import 'services/activity_tracker_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/simple_login_screen.dart';
import 'utils/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database only for mobile platforms (not web)
  if (!kIsWeb) {
    await DatabaseService.instance.database;
  }

  // Initialize activity tracker
  await ActivityTrackerService.instance.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageService()),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const RuralPortalApp(),
    ), // MultiProvider
  );
}

class RuralPortalApp extends StatelessWidget {
  const RuralPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return MaterialApp(
          title: languageService.currentLanguageCode == 'en'
              ? 'Rural Portal Awareness'
              : 'గ్రామీణ పోర్టల్ అవగాహన',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.green,
            fontFamily: GoogleFonts.notoSans().fontFamily,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            appBarTheme: AppBarTheme(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              titleTextStyle: GoogleFonts.notoSans(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          home: const AuthWrapper(),
          builder: (context, child) {
            return child ?? const SizedBox.shrink();
          },
          routes: {
            '/home': (context) => const HomeScreen(),
            '/login': (context) => const SimpleLoginScreen(),
          },
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (!authService.isInitialized) {
          return const SplashScreen();
        }

        if (authService.isLoggedIn) {
          return const HomeScreen();
        } else {
          return const SimpleLoginScreen();
        }
      },
    );
  }
}
