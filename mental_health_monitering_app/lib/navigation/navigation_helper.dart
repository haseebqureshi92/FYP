import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/wellness_screen.dart';
import '../screens/ai_chatbot_screen.dart';
import '../screens/profile_management_screen.dart';
import '../screens/mood_tracking_screen.dart';
import '../screens/ai_insights_screen.dart';
import '../screens/sleep_tracker_screen.dart';
import '../screens/gratitude_journal_screen.dart';
import '../screens/goal_tracking_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/trend_analysis_screen.dart';
import '../screens/progress_reports_screen.dart';
import '../screens/mental_health_resources_screen.dart';
import '../screens/assessment_screen.dart';
import '../screens/data_diagnostics_screen.dart';
import '../signup_screen.dart';
import '../screens/connection_test_screen.dart';
import '../screens/stress_anxiety_assessment_screen.dart';
import '../screens/system_diagnostics_screen.dart';
import '../screens/ai_islamic_guidance_screen.dart';

class NavigationHelper {
  static Map<String, WidgetBuilder> getRoutes({required VoidCallback? toggleTheme, required bool isDarkMode}) {
    return {
      '/dashboard': (context) => DashboardScreen(toggleTheme: toggleTheme, isDarkMode: isDarkMode),
      '/wellness': (context) => WellnessScreen(isDarkMode: isDarkMode, showUrdu: false),
      '/chat': (context) => const AIChatbotScreen(),
      '/profile': (context) => const ProfileManagementScreen(),
      '/mood-tracking': (context) => const MoodTrackingScreen(),
      '/ai-insights': (context) => const AIInsightsScreen(),
      '/sleep-tracker': (context) => const SleepTrackerScreen(isUrdu: false),
      '/journal': (context) => const GratitudeJournalScreen(),
      '/goals': (context) => const GoalTrackingScreen(),
      '/stats': (context) => const StatsScreen(),
      '/trends': (context) => const TrendAnalysisScreen(),
      '/reports': (context) => const ProgressReportsScreen(),
      '/resources': (context) => const MentalHealthResourcesScreen(),
      '/assessment': (context) => const AssessmentScreen(),
      '/diagnostics': (context) => const DataDiagnosticsScreen(),
      '/signup': (context) => const SignupScreen(),
      '/connection-test': (context) => const ConnectionTestScreen(),
      '/system-diagnostics': (context) => const SystemDiagnosticsScreen(),
      '/islamic-guidance': (context) => const AIIslamicGuidanceScreen(),
      '/stress-anxiety-assessment': (context) => const StressAnxietyAssessmentScreen(),
    };
  }

  static MaterialPageRoute getPageRoute({required WidgetBuilder builder, String? name}) {
    return MaterialPageRoute(
      builder: builder,
      settings: RouteSettings(name: name),
    );
  }
}