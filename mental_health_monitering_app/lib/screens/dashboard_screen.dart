import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../services/pro_ai_service.dart';
import '../services/ai_service.dart'; // Import the comprehensive AI service
import '../theme/app_theme.dart';
import 'wellness_screen.dart';
import 'ai_chatbot_screen.dart';
import 'mood_tracking_screen.dart';
import 'ai_insights_screen.dart';

import 'sleep_tracker_screen.dart';
import 'gratitude_journal_screen.dart';
import '../utils/error_handler.dart';

import 'goal_tracking_screen.dart';
import 'data_privacy_screen.dart';
import 'profile_management_screen.dart';
import 'recommendations_screen.dart';
import 'reminder_system_screen.dart';
import 'stats_screen.dart';
import 'trend_analysis_screen.dart';
import 'progress_reports_screen.dart';
import 'mental_health_resources_screen.dart';
import 'mood_calendar_screen.dart';
import 'ai_emotional_insights_screen.dart';
import 'ai_crisis_assessment_screen.dart';
import 'ai_mood_prediction_screen.dart';
import 'ai_stress_analyzer_screen.dart';
import 'advanced_ai_emotion_analysis_screen.dart';
import 'ai_personality_assessment_screen.dart';
import 'comprehensive_ai_insights_screen.dart';
import 'ai_midmate_assistant_screen.dart';

import 'stress_anxiety_assessment_screen.dart';
import 'ai_islamic_guidance_screen.dart';


class DashboardScreen extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const DashboardScreen({super.key, this.toggleTheme, this.isDarkMode = false});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _showUrdu = false;

  // Dashboard variables
  
  late Future<Map<String, dynamic>> _personalizedInsights;
  Map<String, dynamic> _aiInsights = {};
  bool _isLoadingAI = true;
  final AIService _aiService = AIService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _initializeAI();
    _personalizedInsights = _getPersonalizedInsights();
  }

  Future<void> _initializeAI() async {
    try {
      await _aiService.initialize();
      // Auto-train models with user data
      await _aiService.autoTrainModels();
      _loadAIInsights();
    } catch (e) {
      debugPrint('Error initializing AI: $e');
      _loadAIInsights();
    }
  }

  Future<void> _loadAIInsights() async {
    setState(() {
      _isLoadingAI = true;
    });

    try {
      final moodPatterns = await _aiService.analyzeMoodPatterns();
      final emotionCorrelations = await _aiService.analyzeEmotionCorrelations();
      final wellnessPrediction = await _aiService.predictWellness();
      final moodTriggers = await _aiService.detectMoodTriggers();
      final stressLevel = await _aiService.predictStressLevel();
      final sleepQuality = await _aiService.analyzeSleepQuality();
      final activityImpact = await _aiService.analyzeActivityImpact();
      final socialConnections = await _aiService.analyzeSocialConnections();
      final personalityAssessment = await _aiService.assessPersonality();

      setState(() {
        _aiInsights = {
          'moodPatterns': moodPatterns,
          'emotionCorrelations': emotionCorrelations,
          'wellnessPrediction': wellnessPrediction,
          'moodTriggers': moodTriggers,
          'stressLevel': stressLevel,
          'sleepQuality': sleepQuality,
          'activityImpact': activityImpact,
          'socialConnections': socialConnections,
          'personalityAssessment': personalityAssessment,
        };
        _isLoadingAI = false;
      });
    } catch (e) {
      debugPrint('Error loading AI insights: $e');
      setState(() {
        _isLoadingAI = false;
      });
    }
  }

  Future<Map<String, dynamic>> _getPersonalizedInsights() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return {
          'summary': 'Please log in to receive personalized insights',
          'recommendations': ['Sign in to track your mood, sleep, and activities for personalized insights'],
        };
      }

      // Load mood history
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final List<Map<String, dynamic>> moodHistory = moodSnapshot.docs.map((doc) {
        final data = doc.data();
        // Use the 'value' field which contains the numeric mood value (1-5 scale)
        // If 'value' doesn't exist, fallback to 'mood' field but ensure it's a number
        final moodValue = data['value'] ?? data['mood'];
        final numericMood = (moodValue is String) 
            ? _convertMoodStringToNumber(moodValue) 
            : (moodValue is num) ? moodValue.toDouble() : 3.0;
        
        // Ensure moodValue is always a number
        final finalMoodValue = numericMood.isNaN ? 3.0 : numericMood;

        return {
          'mood': finalMoodValue,
          'value': finalMoodValue,
          'timestamp': data['timestamp'] ?? DateTime.now(),
          'notes': data['notes'] ?? '',
          'emoji': data['emoji'] ?? '',
          'color': data['color'] ?? '',
          'id': doc.id,
        };
      }).toList();

      // Load journal entries - EMPTY LIST AS JOURNAL FEATURE IS REMOVED
      final List<Map<String, dynamic>> journalEntries = <Map<String, dynamic>>[]; // Empty list since journal feature is removed

      // Load sleep data
      final sleepSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final List<Map<String, dynamic>> sleepData = sleepSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'hours': data['hours'] ?? 0.0,
          'quality': data['quality'] ?? 3,
          'timestamp': data['timestamp'] ?? DateTime.now(),
          'id': doc.id,
        };
      }).toList();

      // Load activity data
      final activitySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final List<Map<String, dynamic>> activityData = activitySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'activity': data['activity'] ?? '',
          'duration': data['duration'] ?? 0,
          'timestamp': data['timestamp'] ?? DateTime.now(),
          'completed': data['completed'] ?? false,
          'id': doc.id,
        };
      }).toList();

      return await ProAIService.generatePersonalizedInsights(
        moodHistory,
        journalEntries,
        sleepData,
        activityData,
      );
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context, showSnackBar: false); // Don't show snackbar for background loading
      return {
        'summary': 'Continue tracking your data to receive personalized insights',
        'recommendations': ['Start tracking your mood, sleep, and activities for personalized insights'],
      };
    }
  }

  // Helper method to convert mood string to number if needed
  double _convertMoodStringToNumber(String moodString) {
    final normalized = moodString.toLowerCase().trim();
    switch (normalized) {
      case 'very sad':
      case 'verysad':
        return 1.0;
      case 'sad':
        return 2.0;
      case 'neutral':
      case 'average':
        return 3.0;
      case 'happy':
        return 4.0;
      case 'very happy':
      case 'veryhappy':
        return 5.0;
      default:
        // Try to parse as a number if it's a numeric string
        final parsed = double.tryParse(normalized);
        return parsed ?? 3.0; // Default to neutral
    }
  }

  // Helper method to get motivational quotes
  String _getMotivationalQuote() {
    const quotes = [
      "Every small step forward is still progress.",
      "You are stronger than you think.",
      "Progress, not perfection, is the goal.",
      "Believe in your ability to grow and heal.",
      "Today is a new opportunity to take care of yourself.",
      "Your mental health matters, prioritize it.",
      "You deserve peace, love, and happiness.",
      "Challenges are opportunities for growth.",
      "Small acts of self-care make a big difference.",
      "You have overcome difficulties before, you can do it again."
    ];
    
    final random = math.Random();
    return quotes[random.nextInt(quotes.length)];
  }

  // Show motivational resources dialog
  void _showMotivationalResources() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _showUrdu ? '激励 وسائل' : 'Motivational Resources',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _showUrdu ? 'یہ ذہنی صحت کے لئے مثبت تبدیلیاں لانے کے ذرائع ہیں:' : 'Resources for positive mental health changes:',
                style: GoogleFonts.inter(),
              ),
              const SizedBox(height: 16),
              Text(
                _showUrdu ? 'رہنمائی:' : 'Guided Resources:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...[
                _showUrdu ? 'میڈی ٹیشن ایپس' : 'Meditation Apps',
                _showUrdu ? 'ذہنی صحت کے ویڈیوز' : 'Mental Health Videos',
                _showUrdu ? 'مثبت تصدیقات' : 'Positive Affirmations',
                _showUrdu ? 'اچھا کتابیں' : 'Inspirational Books',
                _showUrdu ? 'اندراجی موسیقی' : 'Instrumental Music',
                _showUrdu ? ' قدرتی آوازیں' : 'Nature Sounds'
              ].map((resource) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Text(resource, style: GoogleFonts.inter()),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _showUrdu ? 'Tip: Regular engagement with positive resources can improve your mental wellbeing.' : 'Tip: Regular engagement with positive resources can improve your mental wellbeing.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.blue.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'بند کریں' : 'Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  // Helper method to get mindfulness tips
  String _getMindfulnessTip() {
    const tips = [
      "Focus on your breath for 1 minute.",
      "Notice five things you can see.",
      "Pay attention to the sensation of walking.",
      "Take a moment to appreciate something small.",
      "Observe your thoughts without judgment.",
      "Notice the feeling of your feet touching the ground.",
      "Listen to the sounds around you.",
      "Take three conscious breaths.",
      "Notice the temperature of the air on your skin.",
      "Appreciate the present moment."
    ];
    
    final random = math.Random();
    return tips[random.nextInt(tips.length)];
  }

  // Show mindfulness resources dialog
  void _showMindfulnessResources() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _showUrdu ? 'Mindfulness وسائل' : 'Mindfulness Resources',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _showUrdu ? 'یہ Mindfulness کے لئے مفید مشقیں ہیں:' : 'Helpful mindfulness practices:',
                style: GoogleFonts.inter(),
              ),
              const SizedBox(height: 16),
              Text(
                _showUrdu ? 'مشقیں:' : 'Practices:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...[
                _showUrdu ? 'S-STOP طریقہ' : 'STOP Technique (Stop, Take a breath, Observe, Proceed)',
                _showUrdu ? 'R-RAIN طریقہ' : 'RAIN Technique (Recognize, Allow, Investigate, Nurture)',
                _showUrdu ? '5-4-3-2-1 طریقہ' : '5-4-3-2-1 Grounding Technique',
                _showUrdu ? 'Mindful Breathing' : 'Mindful Breathing Exercises',
                _showUrdu ? 'Body Scan' : 'Body Scan Meditation',
                _showUrdu ? 'Mindful Walking' : 'Mindful Walking'
              ].map((practice) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Text(practice, style: GoogleFonts.inter()),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _showUrdu ? 'Tip: Regular mindfulness practice can reduce stress and improve focus.' : 'Tip: Regular mindfulness practice can reduce stress and improve focus.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.green.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'بند کریں' : 'Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

    Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        setState(() {
          _showUrdu = userData['language'] == 'urdu';
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context, showSnackBar: false); // Don't show snackbar for background loading
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleLanguage() {
    setState(() {
      _showUrdu = !_showUrdu;
    });
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        title: Text(
          _showUrdu ? 'مائنڈ میٹ ڈیش بورڈ' : 'MindMate Dashboard',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _showUrdu ? Icons.language : Icons.translate,
              color: Theme.of(context).appBarTheme.foregroundColor,
            ),
            onPressed: _toggleLanguage,
          ),
          IconButton(
            icon: Icon(
              Icons.brightness_6,
              color: Theme.of(context).appBarTheme.foregroundColor,
            ),
            onPressed: widget.toggleTheme,
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: _signOut,
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      _showUrdu ? 'لاگ آؤٹ' : 'Logout',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section with vibrant gradient
                    AppTheme.buildVibrantGradientCard(
                      gradientColors: [AppTheme.vibrantPurple, AppTheme.vibrantIndigo],
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.psychology,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _showUrdu ? 'خوش آمدید!' : 'Welcome Back!',
                                      style: GoogleFonts.inter(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _showUrdu 
                                          ? 'آج آپ کا موڈ کیسا ہے؟' 
                                          : 'How are you feeling today?',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Progress indicators
                          Row(
                            children: [
                              Expanded(
                                child: _buildProgressCard(
                                  _showUrdu ? 'مذاق' : 'Mood',
                                  75,
                                  Colors.white,
                                  Icons.mood,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildProgressCard(
                                  _showUrdu ? 'سکون' : 'Stress',
                                  60,
                                  Colors.white,
                                  Icons.sentiment_satisfied,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: -0.3, end: 0),

                    const SizedBox(height: 24),

                    // Motivation Feature
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.favorite, color: Colors.white),
                              const SizedBox(width: 12),
                              Text(
                                _showUrdu ? '激励' : 'Motivation',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _getMotivationalQuote(),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              // Navigate to motivation resources or inspirational content
                              _showMotivationalResources();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF6A1B9A),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              _showUrdu ? '激励 حاصل کریں' : 'Get Inspired',
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Mindfulness Feature
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.self_improvement, color: Colors.white),
                              const SizedBox(width: 12),
                              Text(
                                _showUrdu ? ' mindful' : 'Mindfulness',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _getMindfulnessTip(),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              // Navigate to mindfulness resources
                              _showMindfulnessResources();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF4CAF50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              _showUrdu ? 'Mindfulness سیکھیں' : 'Learn Mindfulness',
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // AI-Powered Insights Section with vibrant design
                    AppTheme.buildVibrantGradientCard(
                      gradientColors: [AppTheme.vibrantCyan, AppTheme.vibrantOrange],
                      padding: const EdgeInsets.all(20),
                      child: FutureBuilder<Map<String, dynamic>>(
                        future: _personalizedInsights,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.auto_awesome, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Text(
                                      _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const LinearProgressIndicator(
                                  backgroundColor: Colors.white24,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _showUrdu ? ' بصیرتیں تیار ہو رہی ہیں...' : 'Generating insights...',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            );
                          } else if (snapshot.hasError) {
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.error, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Text(
                                      _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Icon(Icons.error_outline, size: 48, color: Colors.white),
                                const SizedBox(height: 8),
                                Text(
                                  _showUrdu ? ' بصیرتیں حاصل کرنے میں خرابی' : 'Error loading insights',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            final insights = snapshot.data ?? <String, dynamic>{};
                            final summary = (insights['summary'] ?? 'No insights available').toString();
                            final recommendations = (insights['recommendations'] as List<dynamic>?)
                                ?.map((e) => e.toString()).toList() ?? ['Start tracking your mood for personalized insights'];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.auto_awesome, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Text(
                                      _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    summary,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _showUrdu ? 'تجاویز' : 'Recommendations',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...recommendations.take(3).map((rec) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          size: 12,
                                          color: AppTheme.vibrantCyan,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          rec,
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            color: Colors.white70
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                              ],
                            );
                          }
                        },
                      ),
                    ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // Comprehensive AI Insights Section with vibrant design
                    AppTheme.buildVibrantGradientCard(
                      gradientColors: [AppTheme.vibrantTeal, AppTheme.vibrantCyan],
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.psychology, color: Colors.white),
                              const SizedBox(width: 12),
                              Text(
                                _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_isLoadingAI)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                            )
                          else if (_aiInsights.isNotEmpty)
                            Column(
                              children: [
                                // Check if AI is still learning (insufficient data)
                                if (_aiInsights['moodPatterns']?['status'] == 'insufficient_data' || 
                                    _aiInsights['wellnessPrediction']?['status'] == 'insufficient_data')
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.school, color: Colors.white, size: 32),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _showUrdu ? 'AI سیکھ رہا ہے' : 'AI is Learning',
                                                style: GoogleFonts.inter(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                _showUrdu 
                                                  ? 'بہترین بصیرتیں حاصل کرنے کے لیے مزید موڈ اور سرگرمیاں ٹریک کریں۔' 
                                                  : 'Track more mood entries to unlock personalized insights.',
                                                style: GoogleFonts.inter(
                                                  fontSize: 13,
                                                  color: Colors.white.withValues(alpha: 0.9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // Detailed cards (Only show if we have data, otherwise show simple placeholders or nothing)
                                
                                // Wellness Score
                                if (_aiInsights['wellnessPrediction']?['wellnessScore'] != null && 
                                    _aiInsights['wellnessPrediction']?['status'] != 'insufficient_data')
                                  _buildAIFeatureCard(
                                    Icons.favorite,
                                    _showUrdu ? 'ذہنی صحت اسکور' : 'Mental Wellness Score',
                                    '${_aiInsights['wellnessPrediction']?['wellnessScore']}%',
                                    Colors.white,
                                  ),
                                
                                const SizedBox(height: 12),
                                
                                // Mood Pattern Analysis
                                if (_aiInsights['moodPatterns']?['averageMood'] != null && 
                                    _aiInsights['moodPatterns']?['status'] != 'insufficient_data')
                                  _buildAIFeatureCard(
                                    Icons.show_chart,
                                    _showUrdu ? 'مood رجحان' : 'Mood Trend',
                                    _showUrdu 
                                      ? (_aiInsights['moodPatterns']?['trend'] == 'improving' ? 'بہتر ہو رہا ہے' : 
                                         _aiInsights['moodPatterns']?['trend'] == 'declining' ? 'گرتا ہوا' : 'مستحکم')
                                      : _aiInsights['moodPatterns']?['trend'],
                                    _aiInsights['moodPatterns']?['trend'] == 'improving' ? Colors.green : 
                                    _aiInsights['moodPatterns']?['trend'] == 'declining' ? Colors.red : Colors.blue,
                                  ),
                                
                                const SizedBox(height: 12),
                                
                                // Mood Triggers
                                if (_aiInsights['moodTriggers']?['positiveTriggers'] != null && 
                                    _aiInsights['moodTriggers']?['negativeTriggers'] != null &&
                                    ((_aiInsights['moodTriggers']!['positiveTriggers'] as List).isNotEmpty || 
                                     (_aiInsights['moodTriggers']!['negativeTriggers'] as List).isNotEmpty))
                                  _buildAIFeatureCard(
                                    Icons.lightbulb,
                                    _showUrdu ? 'مood محرکات' : 'Mood Triggers',
                                    _showUrdu 
                                      ? 'مثبت: ${(_aiInsights['moodTriggers']?['positiveTriggers'] as List?)?.length ?? 0}, منفی: ${(_aiInsights['moodTriggers']?['negativeTriggers'] as List?)?.length ?? 0}'
                                      : 'Positive: ${(_aiInsights['moodTriggers']?['positiveTriggers'] as List?)?.length ?? 0}, Negative: ${(_aiInsights['moodTriggers']?['negativeTriggers'] as List?)?.length ?? 0}',
                                    Colors.orange,
                                  ),
                                
                                const SizedBox(height: 12),
                                
                                // Stress Level
                                if (_aiInsights['stressLevel']?['stressLevel'] != null &&
                                    _aiInsights['stressLevel']?['status'] != 'insufficient_data')
                                  _buildAIFeatureCard(
                                    Icons.sentiment_dissatisfied,
                                    _showUrdu ? 'ذہنی دباؤ کی سطح' : 'Stress Level',
                                    '${_aiInsights['stressLevel']?['stressLevel']}% - ${_aiInsights['stressLevel']?['stressCategory'] ?? 'Unknown'}',
                                    _aiInsights['stressLevel']?['stressLevel'] != null && _aiInsights['stressLevel']?['stressLevel'] > 60 
                                      ? Colors.red 
                                      : _aiInsights['stressLevel']?['stressLevel'] > 30 
                                        ? Colors.orange 
                                        : Colors.green,
                                  ),
                                
                                const SizedBox(height: 12),
                                
                                // Sleep Quality
                                if (_aiInsights['sleepQuality']?['averageSleepDuration'] != null &&
                                    _aiInsights['sleepQuality']?['status'] != 'insufficient_data')
                                  _buildAIFeatureCard(
                                    Icons.bedtime,
                                    _showUrdu ? 'نیند کی معیار' : 'Sleep Quality',
                                    _showUrdu 
                                      ? '${(_aiInsights['sleepQuality']?['averageSleepDuration'] as double?)?.toStringAsFixed(1) ?? 'N/A'} گھنٹے'
                                      : '${(_aiInsights['sleepQuality']?['averageSleepDuration'] as double?)?.toStringAsFixed(1) ?? 'N/A'} hrs',
                                    Colors.blue,
                                  ),
                              ],
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                _showUrdu ? 'AI بصیرتیں دستیاب نہیں' : 'No AI Insights Available',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 750.ms).slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 24),

                    // Quick Actions Grid
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _showUrdu ? 'فوری اعمال' : 'Quick Actions',
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            _showUrdu ? 'سب دیکھیں' : 'See All',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Scrollable grid of all features
                    GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        childAspectRatio: 1.1,
                        children: [
                          // Core Features
                          _buildVibrantActionCard(
                            context,
                            Icons.mood,
                            _showUrdu ? 'مزاج ٹریک کریں' : 'Track Mood',
                            const Color(0xFF6A1B9A),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const MoodTrackingScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.psychology,
                            _showUrdu ? 'ذہنی صحت' : 'Wellness',
                            const Color(0xFFE91E63),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const WellnessScreen(),
                                ),
                              );
                            },
                          ),
                          // AI Features
                          _buildVibrantActionCard(
                            context,
                            Icons.psychology,
                            _showUrdu ? 'MindMate Pro - Advanced Wellness' : 'MindMate Pro - Advanced Wellness',
                            const Color(0xFF00BCD4),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AIMidmateAssistantScreen(),
                                ),
                              );
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.chat,
                            _showUrdu ? 'AI چیٹ' : 'AI Chatbot',
                            const Color(0xFF00BCD4),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AIChatbotScreen(),
                                ),
                              );
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.auto_awesome,
                            _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                            const Color(0xFF9C27B0),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AIInsightsScreen()));
                            },
                          ),
                          // Wellness Features
                          _buildVibrantActionCard(
                            context,
                            Icons.book,
                            _showUrdu ? 'جرنل' : 'Journal',
                            const Color(0xFF4CAF50),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const GratitudeJournalScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.bed,
                            _showUrdu ? 'نیند ٹریکر' : 'Sleep Tracker',
                            const Color(0xFF3F51B5),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => SleepTrackerScreen(isUrdu: _showUrdu)));
                            },
                          ),
                          // Advanced AI Features
                          _buildVibrantActionCard(
                            context,
                            Icons.psychology,
                            _showUrdu ? 'ای آئی جذباتی بصیرتیں' : 'AI Emotional Insights',
                            const Color(0xFF7B1FA2),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AIEmotionalInsightsScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.warning_amber,
                            _showUrdu ? 'ای آئی بحران کا جائزہ' : 'AI Crisis Assessment',
                            const Color(0xFFD32F2F),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AICrisisAssessmentScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.trending_up,
                            _showUrdu ? 'ای آئی موڈ پیشن' : 'AI Mood Prediction',
                            const Color(0xFF1976D2),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AIMoodPredictionScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.monitor_heart,
                            _showUrdu ? 'ای آئی تناؤ تجزیہ' : 'AI Stress Analyzer',
                            const Color(0xFFFF9800),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AIStressAnalyzerScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.auto_awesome,
                            _showUrdu ? 'ای آئی جذباتی تجزیہ' : 'Advanced AI Emotion Analysis',
                            const Color(0xFFAB47BC),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => AdvancedAIEmotionAnalysisScreen(isUrdu: _showUrdu)));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.psychology_alt,
                            _showUrdu ? 'ای آئی شخصیت جائزہ' : 'AI Personality Assessment',
                            const Color(0xFF66BB6A),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AIPersonalityAssessmentScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.psychology,
                            _showUrdu ? 'تناؤ و چڑیالی کا جائزہ' : 'Stress & Anxiety Assessment',
                            const Color(0xFFFF9800),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const StressAnxietyAssessmentScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.insights,
                            _showUrdu ? 'جامع بصیرتیں' : 'Comprehensive AI Insights',
                            const Color(0xFF5C6BC0),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const ComprehensiveAIInsightsScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.mosque,
                            _showUrdu ? 'اسلامی رہنمائی' : 'Islamic Guidance',
                            const Color(0xFF4CAF50),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AIIslamicGuidanceScreen()));
                            },
                          ),

                          // Standard Features
                          _buildVibrantActionCard(
                            context,
                            Icons.dashboard,
                            _showUrdu ? 'اہداف کی پیشرفت' : 'Goal Tracking',
                            const Color(0xFF00BCD4),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const GoalTrackingScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.analytics,
                            _showUrdu ? 'رپورٹس' : 'Progress Reports',
                            const Color(0xFF9C27B0),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProgressReportsScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.trending_up,
                            _showUrdu ? 'ر倾向于 تجزیہ' : 'Trend Analysis',
                            const Color(0xFFF57C00),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const TrendAnalysisScreen()));
                            },
                          ),

                          _buildVibrantActionCard(
                            context,
                            Icons.privacy_tip,
                            _showUrdu ? 'ڈیٹا رازداری' : 'Data Privacy',
                            const Color(0xFF455A64),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const DataPrivacyScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.person,
                            _showUrdu ? 'پروفائل انتظام' : 'Profile Management',
                            const Color(0xFF6A1B9A),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileManagementScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.notifications,
                            _showUrdu ? 'یاد دہانی نظام' : 'Reminder System',
                            const Color(0xFFEF6C00),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const ReminderSystemScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.bar_chart,
                            _showUrdu ? 'اعدادوشمار' : 'Stats',
                            const Color(0xFFD84315),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const StatsScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.recommend,
                            _showUrdu ? 'تجاویز' : 'Recommendations',
                            const Color(0xFF009688),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const RecommendationsScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.calendar_today,
                            _showUrdu ? 'ماڈ یلendar' : 'Mood Calendar',
                            const Color(0xFF303F9F),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const MoodCalendarScreen()));
                            },
                          ),
                          _buildVibrantActionCard(
                            context,
                            Icons.health_and_safety,
                            _showUrdu ? 'ذہنی صحت وسائل' : 'Mental Health Resources',
                            const Color(0xFF4CAF50),
                            () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const MentalHealthResourcesScreen()));
                            },
                          ),


                        ],
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),

                    // Developer Credit
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6A1B9A), Color(0xFF9C27B0)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6A1B9A).withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          'Developed by: Haseeb Ahmad Qureshi',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    // Recent Activity Section with vibrant design
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showUrdu ? 'حالیہ سرگرمی' : 'Recent Activity',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).textTheme.titleLarge?.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 3,
                            itemBuilder: (context, index) {
                              final activities = [
                                {'title': _showUrdu ? 'مذاق ٹریک کیا' : 'Tracked Mood', 'time': '2h ago', 'icon': Icons.mood},
                                {'title': _showUrdu ? 'نیند ٹریک کی' : 'Tracked Sleep', 'time': '5h ago', 'icon': Icons.bed},
                                {'title': _showUrdu ? 'میڈی ٹیشن کی' : 'Meditation Done', 'time': '1d ago', 'icon': Icons.self_improvement},
                              ];
                              final activity = activities[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppTheme.vibrantPink.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(activity['icon'] as IconData?, color: AppTheme.vibrantPink, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            activity['title'].toString(),
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context).textTheme.bodyMedium?.color,
                                            ),
                                          ),
                                          Text(
                                            activity['time'].toString(),
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppTheme.vibrantPurple,
              AppTheme.vibrantIndigo,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.vibrantPurple.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            selectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
            unselectedLabelStyle: GoogleFonts.inter(),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home),
                label: _showUrdu ? 'ہوم' : 'Home',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.psychology_outlined),
                activeIcon: const Icon(Icons.psychology),
                label: _showUrdu ? 'ذہنی صحت' : 'Wellness',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.chat_outlined),
                activeIcon: const Icon(Icons.chat),
                label: _showUrdu ? 'چیٹ' : 'Chat',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outlined),
                activeIcon: const Icon(Icons.person),
                label: _showUrdu ? 'پروفائل' : 'Profile',
              ),
            ],
          ),
        ),
      ),
// Floating action buttons temporarily disabled due to hero tag conflict
// Will be re-enabled with proper unique tags
    );
  }

  Widget _buildVibrantActionCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color,
              color.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().scale(duration: 400.ms).fade().slideY(begin: 0.2, end: 0);
  }

  Widget _buildProgressCard(String title, double percentage, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(height: 8),
          CircularPercentIndicator(
            radius: 35.0,
            lineWidth: 4.0,
            animation: true,
            animationDuration: 1000,
            percent: percentage / 100,
            center: Text(
              "\${percentage.toInt()}%",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: AppTheme.primaryColor, // Use consistent primary color
            backgroundColor: Colors.white30,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIFeatureCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[700],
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