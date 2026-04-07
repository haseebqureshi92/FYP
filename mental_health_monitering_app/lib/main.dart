import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'minimal_login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/splash_screen.dart';

import 'navigation/navigation_helper.dart';
import 'theme/app_theme.dart';
import 'services/real_ml_ai_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  try {
    print('Main: Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Main: Firebase initialized successfully');
  } catch (e) {
    print('Main: Firebase initialization failed: $e');
    // Don't crash the app, continue with limited functionality
    print('Main: Continuing without Firebase');
  }
  
  // Initialize the real ML service in the background
  print('Main: Initializing Real ML Service...');
  final realMLService = RealMLAIService();
  realMLService.initialize().then((_) {
    print('Main: Real ML Service initialized successfully');
  }).catchError((error) {
    print('Main: Real ML Service initialization failed: \$error');
  });
  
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
      theme: _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: MinimalInitialScreen(toggleTheme: toggleTheme, isDarkMode: _isDarkMode),
      routes: NavigationHelper.getRoutes(toggleTheme: toggleTheme, isDarkMode: _isDarkMode),
    );
  }


}

class MinimalInitialScreen extends StatelessWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const MinimalInitialScreen({super.key, this.toggleTheme, this.isDarkMode = false});

  @override
  Widget build(BuildContext context) {
    print('Initial Screen: Building initial screen');
    return FutureBuilder<bool>(
      future: _checkOnboardingStatus(),
      builder: (context, snapshot) {
        print('Initial Screen: Onboarding check status = ${snapshot.connectionState}');
        if (snapshot.connectionState == ConnectionState.waiting) {
          print('Initial Screen: Showing loading indicator');
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            ),
          );
        }
        
        final hasCompletedOnboarding = snapshot.data ?? false;
        print('Initial Screen: Onboarding completed = $hasCompletedOnboarding');
        
        if (hasCompletedOnboarding) {
          print('Initial Screen: Showing auth wrapper');
          return MinimalAuthWrapper(toggleTheme: toggleTheme, isDarkMode: isDarkMode);
        } else {
          print('Initial Screen: Showing splash screen');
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
    print('Auth Wrapper: Building auth state widget');
    
    // Check if Firebase is initialized
    try {
      final auth = FirebaseAuth.instance;
      print('Auth Wrapper: Firebase Auth instance available');
      
      return StreamBuilder<User?>(
        stream: auth.authStateChanges(),
        builder: (context, snapshot) {
          print('Auth Wrapper: Snapshot state = ${snapshot.connectionState}, hasData = ${snapshot.hasData}');
          if (snapshot.hasError) {
            print('Auth Wrapper: Error = ${snapshot.error}');
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    const Text('Authentication Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(snapshot.error.toString(), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => FirebaseAuth.instance.signOut(),
                      child: const Text('Reset Auth'),
                    ),
                  ],
                ),
              ),
            );
          }
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            print('Auth Wrapper: Showing loading indicator');
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Initializing authentication...'),
                  ],
                ),
              ),
            );
          } else if (snapshot.hasData) {
            print('Auth Wrapper: User authenticated, showing dashboard. User: ${snapshot.data?.email}');
            return DashboardScreen(toggleTheme: toggleTheme, isDarkMode: isDarkMode);
          } else {
            print('Auth Wrapper: No user, showing login screen');
            return const MinimalLoginScreen();
          }
        },
      );
    } catch (e) {
      print('Auth Wrapper: Firebase not initialized: $e');
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.orange, size: 48),
              const SizedBox(height: 16),
              const Text('Firebase Not Available', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Error: $e', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Try to re-initialize
                  Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
                },
                child: const Text('Retry Firebase'),
              ),
            ],
          ),
        ),
      );
    }
  }
}
