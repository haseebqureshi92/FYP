import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'minimal_login_screen.dart';
import 'minimal_dashboard_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MinimalMentalHealthApp());
}

class MinimalMentalHealthApp extends StatefulWidget {
  const MinimalMentalHealthApp({super.key});

  @override
  State<MinimalMentalHealthApp> createState() => _MinimalMentalHealthAppState();
}

class _MinimalMentalHealthAppState extends State<MinimalMentalHealthApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  void toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      SharedPreferences.getInstance().then((prefs) {
        prefs.setBool('dark_mode', _isDarkMode);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindMate - Mental Health Monitor',
      theme: _isDarkMode ? _buildDarkTheme() : _buildLightTheme(),
      debugShowCheckedModeBanner: false,
      home: MinimalInitialScreen(toggleTheme: toggleTheme, isDarkMode: _isDarkMode),
    );
  }

  ThemeData _buildLightTheme() {
    const primaryColor = Color(0xFF6A1B9A);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.interTextTheme(),
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
    );
  }

  ThemeData _buildDarkTheme() {
    const primaryColor = Color(0xFFBA68C8);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.interTextTheme(),
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: Colors.grey[950],
    );
  }
}

class MinimalInitialScreen extends StatelessWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const MinimalInitialScreen({super.key, this.toggleTheme, this.isDarkMode = false});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkOnboardingStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final hasCompletedOnboarding = snapshot.data ?? false;
        if (hasCompletedOnboarding) {
          return MinimalAuthWrapper(toggleTheme: toggleTheme, isDarkMode: isDarkMode);
        } else {
          return const SplashScreen(isUrdu: false);
        }
      },
    );
  }

  Future<bool> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_complete') ?? false;
  }
}

class MinimalAuthWrapper extends StatelessWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const MinimalAuthWrapper({super.key, this.toggleTheme, this.isDarkMode = false});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasData) {
          return MinimalDashboardScreen(toggleTheme: toggleTheme, isDarkMode: isDarkMode);
        } else {
          return const MinimalLoginScreen();
        }
      },
    );
  }
}