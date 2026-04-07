import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/ai_service.dart';
import '../screens/wellness_screen.dart';
import '../screens/ai_chatbot_screen.dart';
import '../screens/gratitude_journal_screen.dart';

import '../screens/personality_test_screen.dart';
import '../screens/emotion_trend_prediction_screen.dart';
import '../screens/advanced_ai_emotion_analysis_screen.dart';
import '../screens/ai_personality_assessment_screen.dart';
import '../screens/stress_management_screen.dart';
import '../screens/sleep_quality_analyzer_screen.dart';
import '../screens/activity_impact_analyzer_screen.dart';
import '../screens/social_connection_analyzer_screen.dart';
import '../screens/comprehensive_ai_insights_screen.dart';
import '../theme/app_theme.dart';

class CompleteDashboardScreen extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const CompleteDashboardScreen({super.key, this.toggleTheme, this.isDarkMode = false});

  @override
  State<CompleteDashboardScreen> createState() => _CompleteDashboardScreenState();
}

class _CompleteDashboardScreenState extends State<CompleteDashboardScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  int _currentIndex = 0;
  bool _showUrdu = false;
  Map<String, dynamic> _aiInsights = {};
  bool _isLoadingAI = true;
  
  // Using AppTheme colors for consistency
  Color get _primaryColor => AppTheme.primaryColor;
  Color get _secondaryColor => AppTheme.secondaryColor;
  Color get _accentColor => AppTheme.accentColor;
  Color get _tertiaryColor => AppTheme.vibrantGreen;
  Color get _quaternaryColor => AppTheme.vibrantBlue;
  Color get _successColor => AppTheme.successColor;
  Color get _warningColor => AppTheme.warningColor;
  Color get _infoColor => AppTheme.infoColor;
  Color get _dangerColor => AppTheme.errorColor;

  @override
  void initState() {
    super.initState();
    _initializeAI();
  }

  Future<void> _initializeAI() async {
    try {
      final aiService = AIService();
      await aiService.initialize();
      // Auto-train models with user data
      await aiService.autoTrainModels();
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
      final aiService = AIService();
      final moodPatterns = await aiService.analyzeMoodPatterns();
      final emotionCorrelations = await aiService.analyzeEmotionCorrelations();
      final wellnessPrediction = await aiService.predictWellness();
      final moodTriggers = await aiService.detectMoodTriggers();
      final stressLevel = await aiService.predictStressLevel();
      final sleepQuality = await aiService.analyzeSleepQuality();
      final activityImpact = await aiService.analyzeActivityImpact();
      final socialConnections = await aiService.analyzeSocialConnections();
      final personalityAssessment = await aiService.assessPersonality();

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
          _showUrdu ? 'مائنڈ میٹ کمپلیٹ ڈیش بورڈ' : 'MindMate Complete Dashboard',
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
                    Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Text(
                      _showUrdu ? 'لاگ آؤٹ' : 'Logout',
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Enhanced Welcome message with modern styling
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color: _primaryColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _showUrdu ? 'ذاتی رہنمائی' : 'Personal Guidance',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: _successColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _showUrdu ? 'AI فعال' : 'AI Active',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? '${user?.displayName ?? "صارف"}! میں خوش آمدید'
                          : 'Welcome, ${user?.displayName ?? "User"}!',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.headlineSmall?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showUrdu
                          ? 'آج آپ کیسے محسوس کر رہے ہیں؟'
                          : 'How are you feeling today?',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Personality Assessment Section - New feature
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _tertiaryColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _tertiaryColor.withValues(alpha: 0.1),  // Dynamic value, can't be const
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.psychology_alt,
                            color: _tertiaryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'شخصیت کا جائزہ' : 'Personality Assessment',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'AI ماڈل کے ذریعے آپ کی شخصیت کا جائزہ'
                          : 'AI-powered personality assessment based on your data',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_aiInsights.isNotEmpty && _aiInsights['personalityAssessment'] != null)
                      _buildAIFeatureCard(
                        Icons.emoji_people,
                        _showUrdu ? 'آپ کی شخصیت' : 'Your Personality',
                        _aiInsights['personalityAssessment']?['personalityType'] ?? _showUrdu ? 'تجزیہ جاری ہے' : 'Assessment in Progress',
                        _tertiaryColor,
                      )
                    else
                      _buildAIFeatureCard(
                        Icons.emoji_people,
                        _showUrdu ? 'شخصیت کا جائزہ' : 'Personality Assessment',
                        _showUrdu ? 'تجزیہ دستیاب نہیں' : 'Assessment Not Available',
                        _tertiaryColor,
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PersonalityTestScreen(),
                                ),
                              );
                            },
                            icon: Icon(Icons.assignment, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(
                              _showUrdu ? 'AI ٹیسٹ' : 'AI Test',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _tertiaryColor,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AIPersonalityAssessmentScreen(),
                                ),
                              );
                            },
                            icon: Icon(Icons.psychology, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(
                              _showUrdu ? 'AI تجزیہ' : 'AI Analysis',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // AI Insights Section - New feature
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _infoColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _infoColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.psychology,
                            color: _infoColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isLoadingAI)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_aiInsights.isNotEmpty)
                      Column(
                        children: [
                          // Wellness Score
                          if (_aiInsights['wellnessPrediction']?['wellnessScore'] != null)
                            _buildAIFeatureCard(
                              Icons.favorite,
                              _showUrdu ? 'ذہنی صحت اسکور' : 'Mental Wellness Score',
                              '${_aiInsights['wellnessPrediction']?['wellnessScore']}%',
                              _successColor,
                            ),
                          
                          const SizedBox(height: 16),
                          
                          // Mood Pattern Analysis
                          if (_aiInsights['moodPatterns']?['averageMood'] != null)
                            _buildAIFeatureCard(
                              Icons.show_chart,
                              _showUrdu ? 'مood رجحان' : 'Mood Trend',
                              _showUrdu 
                                ? (_aiInsights['moodPatterns']?['trend'] == 'improving' ? 'بہتر ہو رہا ہے' : 
                                   _aiInsights['moodPatterns']?['trend'] == 'declining' ? 'گرتا ہوا' : 'مستحکم')
                                : _aiInsights['moodPatterns']?['trend'],
                              _aiInsights['moodPatterns']?['trend'] == 'improving' ? _successColor : 
                              _aiInsights['moodPatterns']?['trend'] == 'declining' ? _accentColor : _infoColor,
                            ),
                          
                          const SizedBox(height: 16),
                          
                          // Mood Triggers
                          if (_aiInsights['moodTriggers']?['positiveTriggers'] != null && 
                              _aiInsights['moodTriggers']?['negativeTriggers'] != null)
                            _buildAIFeatureCard(
                              Icons.lightbulb,
                              _showUrdu ? 'مood محرکات' : 'Mood Triggers',
                              _showUrdu 
                                ? 'مثبت: ${(_aiInsights['moodTriggers']?['positiveTriggers'] as List?)?.length ?? 0}, منفی: ${(_aiInsights['moodTriggers']?['negativeTriggers'] as List?)?.length ?? 0}'
                                : 'Positive: ${(_aiInsights['moodTriggers']?['positiveTriggers'] as List?)?.length ?? 0}, Negative: ${(_aiInsights['moodTriggers']?['negativeTriggers'] as List?)?.length ?? 0}',
                              _primaryColor,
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
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Advanced AI Features section
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color: _primaryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'اعلیٰ AI خصوصیات' : 'Advanced AI Features',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'AI ماڈل کے ذریعے حاصل کردہ پیشرفہ بصیرتیں'
                          : 'Advanced AI-powered insights from trained models',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.1,
                      children: [
                        _buildQuickAccessCard(
                          context,
                          Icons.psychology_alt,
                          _showUrdu ? 'AI شخصیت کا جائزہ' : 'AI Personality Assessment',
                          _tertiaryColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIPersonalityAssessmentScreen(),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.trending_up,
                          _showUrdu ? 'AI رجحان پیشن گوئی' : 'AI Trend Prediction',
                          _infoColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EmotionTrendPredictionScreen(),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.insights,
                          _showUrdu ? 'AI بصیرتیں' : 'AI Insights Dashboard',
                          _successColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'AI جذبات کا تجزیہ' : 'AI Emotion Analysis',
                          _secondaryColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AdvancedAIEmotionAnalysisScreen(isUrdu: _showUrdu),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.auto_awesome,
                          _showUrdu ? 'AI خود تربیت' : 'Self-Training AI',
                          _primaryColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // New AI Features: Stress Level and Sleep Quality
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _warningColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _warningColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.monitor_heart,
                            color: _warningColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'AI ذہنی دباؤ اور نیند کا تجزیہ' : 'AI Stress & Sleep Analysis',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'AI ماڈل کے ذریعے دباؤ اور نیند کا تجزیہ'
                          : 'AI-powered stress level and sleep quality analysis from trained models',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_aiInsights.isNotEmpty)
                      Column(
                        children: [
                          // Stress Level
                          if (_aiInsights['stressLevel']?['stressLevel'] != null)
                            _buildAIFeatureCard(
                              Icons.sentiment_dissatisfied,
                              _showUrdu ? 'ذہنی دباؤ کی سطح' : 'Stress Level',
                              '${_aiInsights['stressLevel']?['stressLevel']}% - ${_aiInsights['stressLevel']?['stressCategory'] ?? 'Unknown'}',
                              _aiInsights['stressLevel']?['stressLevel'] != null && _aiInsights['stressLevel']?['stressLevel'] > 60 
                                ? _dangerColor 
                                : _aiInsights['stressLevel']?['stressLevel'] > 30 
                                  ? _warningColor 
                                  : _successColor,
                            ),
                          
                          const SizedBox(height: 16),
                          
                          // Sleep Quality
                          if (_aiInsights['sleepQuality']?['averageSleepDuration'] != null)
                            _buildAIFeatureCard(
                              Icons.bedtime,
                              _showUrdu ? 'نیند کی معیار' : 'Sleep Quality',
                              _showUrdu 
                                ? '${(_aiInsights['sleepQuality']?['averageSleepDuration'] as double?)?.toStringAsFixed(1) ?? 'N/A'} گھنٹے'
                                : '${(_aiInsights['sleepQuality']?['averageSleepDuration'] as double?)?.toStringAsFixed(1) ?? 'N/A'} hrs',
                              _infoColor,
                            ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _showUrdu ? 'AI تجزیات دستیاب نہیں' : 'AI Analytics Not Available',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const StressManagementScreen(),
                                ),
                              );
                            },
                            icon: Icon(Icons.monitor_heart, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(
                              _showUrdu ? 'دباؤ انتظام' : 'Stress Mgmt',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _warningColor,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SleepQualityAnalyzerScreen(),
                                ),
                              );
                            },
                            icon: Icon(Icons.bedtime, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(
                              _showUrdu ? 'نیند تجزیہ' : 'Sleep Analysis',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _infoColor,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // New AI Features: Activity Impact and Social Connections
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _successColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _successColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.analytics,
                            color: _successColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'AI سرگرمی اور معاشرتی تجزیات' : 'AI Activity & Social Analytics',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'AI ماڈل کے ذریعے سرگرمیوں اور معاشرتی روابط کا تجزیہ'
                          : 'AI-powered activity impact and social connection analysis from trained models',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_aiInsights.isNotEmpty)
                      Column(
                        children: [
                          // Activity Impact
                          if (_aiInsights['activityImpact']?['topActivities'] != null)
                            _buildAIFeatureCard(
                              Icons.sports,
                              _showUrdu ? 'سرگرمی کا اثر' : 'Activity Impact',
                              _showUrdu 
                                ? '${(_aiInsights['activityImpact']?['topActivities'] as List?)?.length ?? 0} سرگرمیاں'
                                : '${(_aiInsights['activityImpact']?['topActivities'] as List?)?.length ?? 0} activities',
                              _successColor,
                            ),
                          
                          const SizedBox(height: 16),
                          
                          // Social Connections
                          if (_aiInsights['socialConnections']?['socialHealth'] != null)
                            _buildAIFeatureCard(
                              Icons.people,
                              _showUrdu ? 'معاشرتی روابط' : 'Social Connections',
                              _aiInsights['socialConnections']?['socialHealth'] ?? 'Unknown',
                              _aiInsights['socialConnections']?['socialHealth'] == 'Excellent' 
                                ? _successColor 
                                : _aiInsights['socialConnections']?['socialHealth'] == 'Good' 
                                  ? _infoColor 
                                  : _warningColor,
                            ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _showUrdu ? 'AI تجزیات دستیاب نہیں' : 'AI Analytics Not Available',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ActivityImpactAnalyzerScreen(),
                                ),
                              );
                            },
                            icon: Icon(Icons.sports, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(
                              _showUrdu ? 'سرگرمی تجزیہ' : 'Activity Impact',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _successColor,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SocialConnectionAnalyzerScreen(),
                                ),
                              );
                            },
                            icon: Icon(Icons.people, color: Theme.of(context).colorScheme.onPrimary),
                            label: Text(
                              _showUrdu ? 'معاشرتی تجزیہ' : 'Social Analysis',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _infoColor,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Mood tracker section with modern styling
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _accentColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.mood,
                            color: _accentColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'مزاج کی ٹریکنگ' : 'Mood Tracker',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'اپنے آج کے جذبات درج کریں تاکہ ہم آپ کی ذہنی صحت کی نگرانی کر سکیں'
                          : 'Log your emotions today to help us monitor your mental wellbeing',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildEnhancedMoodOption(Icons.sentiment_very_dissatisfied, 'Very Sad', 1, _accentColor),
                        _buildEnhancedMoodOption(Icons.sentiment_dissatisfied, 'Sad', 2, _warningColor),
                        _buildEnhancedMoodOption(Icons.sentiment_neutral, 'Neutral', 3, _infoColor),
                        _buildEnhancedMoodOption(Icons.sentiment_satisfied, 'Happy', 4, _successColor),
                        _buildEnhancedMoodOption(Icons.sentiment_very_satisfied, 'Very Happy', 5, _secondaryColor),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Mental Health Metrics section with modern colors
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _tertiaryColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _tertiaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.bar_chart,
                            color: _tertiaryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'ذہنی صحت کے میٹرکس' : 'Mental Health Metrics',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Mental health metrics cards in a row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMetricCard(
                          Icons.mood,
                          _showUrdu ? 'اوسط مزاج' : 'Avg. Mood',
                          '4.2/5',
                          _successColor,
                        ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2, end: 0),
                        const SizedBox(width: 12),
                        _buildMetricCard(
                          Icons.trending_up,
                          _showUrdu ? 'رجحان' : 'Trend',
                          _showUrdu ? 'بہتر' : 'Better',
                          _successColor,
                        ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.2, end: 0),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMetricCard(
                          Icons.book,
                          _showUrdu ? 'ڈائری' : 'Journal',
                          '24',
                          _infoColor,
                        ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2, end: 0),
                        const SizedBox(width: 12),
                        _buildMetricCard(
                          Icons.sentiment_satisfied,
                          _showUrdu ? 'مثبت' : 'Positive',
                          '68%',
                          _secondaryColor,
                        ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.2, end: 0),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 700.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Quick Access section with modern layout
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _quaternaryColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _quaternaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.dashboard,
                            color: _quaternaryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'فوری رسائی' : 'Quick Access',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'اہم خصوصیات تک فوری رسائی'
                          : 'Quick access to important features',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Quick access grid with modern colors
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.1,
                      children: [
                        _buildQuickAccessCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'AI چیٹ بوٹ' : 'AI Chatbot',
                          _primaryColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIChatbotScreen(),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.book,
                          _showUrdu ? 'ڈائری' : 'Journal',
                          _infoColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const GratitudeJournalScreen(),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.mood,
                          _showUrdu ? 'مزاج ٹریکر' : 'Mood Tracker',
                          _successColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WellnessScreen(isDarkMode: false, showUrdu: false),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.local_hospital,
                          _showUrdu ? 'ذہنی صحت' : 'Mental Health',
                          _secondaryColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WellnessScreen(
                                  isDarkMode: widget.isDarkMode,
                                  showUrdu: _showUrdu,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),

              const SizedBox(height: 24),

              // Islamic Guidance Section
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _secondaryColor.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _secondaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.menu_book,
                            color: _secondaryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _showUrdu ? 'روزانہ کی اسلامی رہنمائی' : 'Daily Islamic Guidance',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'روزانہ کی قرآنی آیت اور احادیث سے رہنمائی حاصل کریں'
                          : 'Daily Quranic verse and Hadith for guidance and mental wellness',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Daily Hadith/Verse Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _secondaryColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _secondaryColor.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'وَلَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.amiriQuran(
                              fontSize: 22,
                              color: _secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _showUrdu
                                ? 'اور غم نہ کرو بے شک اللہ ہمارے ساتھ ہے'
                                : 'And do not grieve; indeed, Allah is with us',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Surah At-Tawbah 9:46',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: SizedBox(
                        width: 180,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WellnessScreen(
                                  isDarkMode: widget.isDarkMode,
                                  showUrdu: _showUrdu,
                                ),
                              ),
                            );
                          },
                          icon: Icon(Icons.book, color: Theme.of(context).colorScheme.onPrimary),
                          label: Text(
                            _showUrdu ? 'مزید دیکھیں' : 'View All',
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _secondaryColor,
                            foregroundColor: Theme.of(context).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 900.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).navigationBarTheme.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            selectedItemColor: _primaryColor,
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
            unselectedLabelStyle: GoogleFonts.inter(),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard, color: _primaryColor),
                label: _showUrdu ? 'ڈیش بورڈ' : 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.psychology_outlined),
                activeIcon: Icon(Icons.psychology, color: _primaryColor),
                label: _showUrdu ? 'ذہنی صحت' : 'Wellness',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.chat_outlined),
                activeIcon: Icon(Icons.chat, color: _primaryColor),
                label: _showUrdu ? 'چیٹ' : 'Chat',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person, color: _primaryColor),
                label: _showUrdu ? 'پروفائل' : 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedMoodOption(IconData icon, String label, int value, Color color) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: 32),
            onPressed: () {
              _saveMoodEntry(value, label);
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _showUrdu
              ? (label == 'Very Sad'
                  ? 'بہت اداس'
                  : label == 'Sad'
                      ? 'اداس'
                      : label == 'Neutral'
                          ? 'غیر جانبدار'
                          : label == 'Happy'
                              ? 'خوش'
                              : 'بہت خوش')
              : label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Theme.of(context).textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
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

  Widget _buildQuickAccessCard(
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
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveMoodEntry(int moodValue, String moodLabel) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .add({
        'mood': moodValue,
        'moodLabel': moodLabel,
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': DateTime.now(),
      });

      // Refresh AI insights after mood entry
      _loadAIInsights();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'مزاج کی قسم $moodLabel محفوظ ہو گئی!'
              : 'Mood type $moodLabel saved!'),
          backgroundColor: _successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'مزاج کی قسم محفوظ کرنے میں خرابی ہو گئی!'
              : 'Failed to save mood entry!'),
          backgroundColor: _accentColor,
        ),
      );
    }
  }
}