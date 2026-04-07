import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/wellness_screen.dart';
import '../screens/ai_chatbot_screen.dart';
import '../screens/gratitude_journal_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/mood_tracking_screen.dart';

import '../screens/ai_insights_screen.dart';

import '../screens/sleep_tracker_screen.dart';

import '../screens/ai_crisis_assessment_screen.dart';

import '../screens/quranic_verses_screen.dart';

import '../screens/personality_test_screen.dart';
import '../screens/ai_wellness_recommendations_screen.dart';
import '../screens/custom_ai_insights_dashboard_screen.dart';
import '../screens/emotion_trend_prediction_screen.dart';
import '../screens/advanced_ai_emotion_analysis_screen.dart';
import '../screens/ai_mood_prediction_screen.dart';
import '../screens/comprehensive_ai_insights_screen.dart';
import '../screens/ai_personality_assessment_screen.dart';
import '../theme/app_theme.dart';

class EnhancedDashboardScreen extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const EnhancedDashboardScreen({super.key, this.toggleTheme, this.isDarkMode = false});

  @override
  State<EnhancedDashboardScreen> createState() => _EnhancedDashboardScreenState();
}

class _EnhancedDashboardScreenState extends State<EnhancedDashboardScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  int _currentIndex = 0;
  bool _showUrdu = false;
  
  // Dashboard variables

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

  Widget _buildAIAnalysisSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.vibrantPurple.withOpacity(0.9),
            AppTheme.vibrantGreen.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.vibrantPurple.withOpacity(0.4),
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
              const Icon(
                Icons.auto_graph,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Text(
                _showUrdu ? 'AI تجزیات اور سفارشات' : 'AI Analysis & Recommendations',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _showUrdu
                ? 'آپ کے ڈیٹا کی بنیاد پر AI تجزیات اور ذاتی سفارشات'
                : 'AI-powered insights and recommendations based on your data',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),
          // AI Analysis features grid
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildAIInsightCard(
                context,
                Icons.analytics,
                _showUrdu ? 'AI تجزیات' : 'AI Analysis',
                AppTheme.vibrantPurple,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CustomAIInsightsDashboardScreen(),
                    ),
                  );
                },
              ),
              _buildAIInsightCard(
                context,
                Icons.recommend,
                _showUrdu ? 'ذاتی سفارشات' : 'Personalized Recommendations',
                AppTheme.vibrantGreen,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AIWellnessRecommendationsScreen(),
                    ),
                  );
                },
              ),
              _buildAIInsightCard(
                context,
                Icons.trending_up,
                _showUrdu ? 'رجحان تجزیات' : 'Trend Analysis',
                AppTheme.vibrantBlue,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EmotionTrendPredictionScreen(),
                    ),
                  );
                },
              ),
              _buildAIInsightCard(
                context,
                Icons.dataset,
                _showUrdu ? 'جامع ڈیٹا سیٹ تربیت' : 'Comprehensive Dataset Training',
                AppTheme.vibrantPurple,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ComprehensiveAIInsightsScreen(),
                    ),
                  );
                },
              ),
              _buildAIInsightCard(
                context,
                Icons.sentiment_satisfied_alt,
                _showUrdu ? 'AI جذبات کا تجزیہ' : 'AI Emotion Analysis',
                AppTheme.vibrantIndigo,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdvancedAIEmotionAnalysisScreen(isUrdu: false),
                    ),
                  );
                },
              ),
              _buildAIInsightCard(
                context,
                Icons.model_training,
                _showUrdu ? 'AI تربیت' : 'AI Training',
                AppTheme.vibrantPurple,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ComprehensiveAIInsightsScreen(),
                    ),
                  );
                },
              ),
              _buildAIInsightCard(
                context,
                Icons.crisis_alert,
                _showUrdu ? 'AI بحران کا جائزہ' : 'AI Crisis Assessment',
                AppTheme.errorColor,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AICrisisAssessmentScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildAIInsightCard(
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
              color.withOpacity(0.7),
              color.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).scale(delay: 300.ms, duration: 400.ms);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'مائنڈ میٹ بہتر ڈیش بورڈ' : 'MindMate Enhanced Dashboard',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: _toggleLanguage,
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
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
              // Welcome message with enhanced styling
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantPurple.withOpacity(0.9),
                      AppTheme.vibrantPink.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantPurple.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _showUrdu ? 'AI فعال' : 'AI Active',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ).animate().scaleXY(begin: 1, end: 1.5, duration: 2000.ms, curve: Curves.easeInOut).then().scaleXY(begin: 1.5, end: 1, duration: 2000.ms, curve: Curves.easeInOut),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showUrdu
                          ? '${user?.displayName ?? "صارف"}! میں خوش آمدید'
                          : 'Welcome, ${user?.displayName ?? "User"}!',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showUrdu
                          ? 'آج آپ کیسے محسوس کر رہے ہیں؟'
                          : 'How are you feeling today?',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 24),

              // AI Analysis & Recommendations Section - Prominently featured at the top
              _buildAIAnalysisSection(),
              const SizedBox(height: 24),

              // AI Insights Section - Prominently featured at the top
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantPurple.withOpacity(0.9),
                      AppTheme.vibrantGreen.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantPurple.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'AI بصیرتیں' : 'AI Insights & Analysis',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'ذاتی تجزیات اور بصیرتیں حاصل کریں'
                          : 'Personalized insights and analytics powered by custom AI models',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // AI features grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildWellnessFeatureCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'کسٹم AI بصیرتیں' : 'Custom AI Insights',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CustomAIInsightsDashboardScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.chat,
                          _showUrdu ? 'AI چیٹ بوٹ' : 'AI Chatbot',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIChatbotScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.analytics,
                          _showUrdu ? 'شخصیت کا تجزیہ' : 'Personality Test',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const PersonalityTestScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.trending_up,
                          _showUrdu ? 'رجحان پیشن گوئی' : 'Trend Prediction',
                          AppTheme.vibrantIndigo,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EmotionTrendPredictionScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Dataset Training & AI Model Section - Prominently featured
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantOrange.withOpacity(0.9),
                      AppTheme.vibrantPurple.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantOrange.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.dataset,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'AI ماڈل تربیت' : 'AI Model Training',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'اپنے ڈیٹا سیٹ کے ساتھ AI ماڈل کو تربیت دیں'
                          : 'Train AI models with your own datasets for personalized insights',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // AI Training features grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildWellnessFeatureCard(
                          context,
                          Icons.model_training,
                          _showUrdu ? 'AI تربیت' : 'AI Training',
                          AppTheme.vibrantOrange,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.dataset,
                          _showUrdu ? 'ڈیٹا سیٹ تربیت' : 'Dataset Training',
                          AppTheme.vibrantOrange,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen()
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.auto_awesome,
                          _showUrdu ? 'کسٹم AI' : 'Custom AI',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CustomAIInsightsDashboardScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.psychology_alt,
                          _showUrdu ? 'شخصیت کا تجزیہ' : 'Personality AI',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const PersonalityTestScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'AI شخصیت کا جائزہ' : 'AI Personality Assessment',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIPersonalityAssessmentScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.dataset,
                          _showUrdu ? 'جامع ڈیٹا سیٹ تربیت' : 'Comprehensive Dataset Training',
                          AppTheme.vibrantOrange,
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
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Personality Test Section - Prominently featured
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantPink.withOpacity(0.9),
                      AppTheme.vibrantPurple.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantPink.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.psychology_alt,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'شخصیت کا جائزہ' : 'Personality Assessment',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'اپنی شخصیت کو سمجھنے کے لیے ہمارا جامع ٹیسٹ لیں'
                          : 'Take our comprehensive personality assessment to understand yourself better',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Personality features grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildWellnessFeatureCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'شخصیت کا ٹیسٹ' : 'Big 5 Test',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const PersonalityTestScreen(),
                              ),
                            );
                          },
                        ),
                        _buildWellnessFeatureCard(
                          context,
                          Icons.insights,
                          _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CustomAIInsightsDashboardScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Quick Access Section - Now with better styling
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantCyan.withOpacity(0.8),
                      Colors.teal.shade700.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantCyan.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.dashboard,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'فوری رسائی' : 'Quick Access',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Quick access grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildQuickAccessCard(
                          context,
                          Icons.mood,
                          _showUrdu ? 'مزاج ٹریکر' : 'Mood Tracker',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MoodTrackingScreen()
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.book,
                          _showUrdu ? 'ڈائری' : 'Journal',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const GratitudeJournalScreen()
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.bedtime,
                          _showUrdu ? 'نیند ٹریکر' : 'Sleep Tracker',
                          Colors.cyan,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SleepTrackerScreen(isUrdu: false),
                              ),
                            );
                          },
                        ),
                        _buildQuickAccessCard(
                          context,
                          Icons.local_hospital,
                          _showUrdu ? 'ذہنی صحت' : 'Mental Health',
                          AppTheme.vibrantCyan,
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
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Islamic Guidance Section - Improved styling
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantPurple.withOpacity(0.9),
                      AppTheme.vibrantPink.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantPurple.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.menu_book,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'روزانہ کی اسلامی رہنمائی' : 'Daily Islamic Guidance',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Daily Hadith/Verse Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.amiriQuran(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _showUrdu
                                ? 'اور جو اللہ سے ڈرے گا تو اللہ اس کے لیے نکلنے کا راستہ بنائے گا'
                                : 'And whoever fears Allah, He will make for him a way out',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Surah At-Talaq 65:2',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => QuranicVersesScreen(
                                    isDarkMode: widget.isDarkMode,
                                    showUrdu: _showUrdu,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.book, color: Colors.white),
                            label: Text(
                              _showUrdu ? 'قرآن و احادیث' : 'Quran & Hadith',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AIWellnessRecommendationsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.auto_awesome, color: Colors.white),
                            label: Text(
                              _showUrdu ? 'AI رہنمائی' : 'AI Guidance',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Mood tracker section - Enhanced
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantPurple.withOpacity(0.8),
                      Colors.purple.shade700.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantPurple.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.mood,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'مزاج کی ٹریکنگ' : 'Mood Tracker',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMoodOption(Icons.sentiment_very_dissatisfied, 'Very Sad', 1, Colors.red),
                        _buildMoodOption(Icons.sentiment_dissatisfied, 'Sad', 2, Colors.orange),
                        _buildMoodOption(Icons.sentiment_neutral, 'Neutral', 3, Colors.yellow),
                        _buildMoodOption(Icons.sentiment_satisfied, 'Happy', 4, Colors.lightGreen),
                        _buildMoodOption(Icons.sentiment_very_satisfied, 'Very Happy', 5, Colors.green),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Mental Health Metrics section - Enhanced
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantIndigo.withOpacity(0.8),
                      Colors.cyan.shade700.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantIndigo.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.bar_chart,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'ذہنی صحت کے میٹرکس' : 'Mental Health Metrics',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Mental health metrics cards
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.3,
                      children: [
                        _buildMetricCard(
                          Icons.mood,
                          _showUrdu ? 'اوسط مزاج' : 'Avg. Mood',
                          '4.2/5',
                          AppTheme.vibrantPurple,
                        ),
                        _buildMetricCard(
                          Icons.psychology,
                          _showUrdu ? 'جذباتی رجحان' : 'Emotional Trend',
                          _showUrdu ? 'بہتر' : 'Better',
                          Colors.green,
                        ),
                        _buildMetricCard(
                          Icons.book,
                          _showUrdu ? 'ڈائری اندراجات' : 'Journal Entries',
                          '24',
                          AppTheme.vibrantPurple,
                        ),
                        _buildMetricCard(
                          Icons.sentiment_satisfied,
                          _showUrdu ? 'مثبت جذبات' : 'Positive Emotions',
                          '68%',
                          AppTheme.vibrantPink,
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // AI Wellness Insights Section - Prominently featured
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantCyan.withOpacity(0.8),
                      AppTheme.vibrantPurple.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantCyan.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.health_and_safety,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'AI صحت کی بصیرتیں' : 'AI Wellness Insights',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'AI کے ذریعے حاصل کردہ صحت کی بصیرتیں اور تجزیات'
                          : 'AI-powered wellness insights and analytics',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // AI Wellness features grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.psychology_alt,
                          _showUrdu ? 'AI شخصیت کا تجزیہ' : 'AI Personality Analysis',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const PersonalityTestScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'AI شخصیت کا جائزہ' : 'AI Personality Assessment',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIPersonalityAssessmentScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.trending_up,
                          _showUrdu ? 'AI رجحان پیشن گوئی' : 'AI Trend Prediction',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EmotionTrendPredictionScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'AI مزاج پیشن گوئی' : 'AI Mood Prediction',
                          AppTheme.vibrantGreen,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIMoodPredictionScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.insights,
                          _showUrdu ? 'AI بصیرتیں' : 'AI Insights Dashboard',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIInsightsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.auto_awesome,
                          _showUrdu ? 'AI جامع بصیرتیں' : 'AI Comprehensive Insights',
                          AppTheme.vibrantPurple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.sentiment_satisfied_alt,
                          _showUrdu ? 'AI جذبات کا تجزیہ' : 'AI Emotion Analysis',
                          AppTheme.vibrantIndigo,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdvancedAIEmotionAnalysisScreen(isUrdu: false),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.auto_awesome,
                          _showUrdu ? 'AI خودکار تجزیات' : 'AI Automated Analysis',
                          AppTheme.vibrantCyan,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CustomAIInsightsDashboardScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Advanced AI Features Section - Prominently featured
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.vibrantIndigo.withOpacity(0.8),
                      AppTheme.vibrantPurple.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.vibrantIndigo.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.rocket_launch,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _showUrdu ? 'اعلیٰ AI خصوصیات' : 'Advanced AI Features',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'اعلیٰ کارکردگی والے AI تجزیات اور تجزیہ کاری'
                          : 'Advanced AI analytics and insights powered by custom-trained models',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Advanced AI features grid
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.psychology,
                          _showUrdu ? 'AI شخصیت کا جائزہ' : 'AI Personality Assessment',
                          AppTheme.vibrantPink,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIPersonalityAssessmentScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.dataset,
                          _showUrdu ? 'جامع ڈیٹا سیٹ تربیت' : 'Comprehensive Dataset Training',
                          AppTheme.vibrantOrange,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen()
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.model_training,
                          _showUrdu ? 'AI تربیت' : 'AI Training',
                          AppTheme.vibrantIndigo,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ComprehensiveAIInsightsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.crisis_alert,
                          _showUrdu ? 'AI بحران کا جائزہ' : 'AI Crisis Assessment',
                          AppTheme.errorColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AICrisisAssessmentScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdvancedAIFeatureCard(
                          context,
                          Icons.bar_chart,
                          _showUrdu ? 'AI ڈیٹا تجزیات' : 'AI Data Analytics',
                          AppTheme.vibrantIndigo,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const StatsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: _showUrdu ? 'ڈیش بورڈ' : 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.psychology),
            label: _showUrdu ? 'ذہنی صحت' : 'Wellness',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat),
            label: _showUrdu ? 'چیٹ' : 'Chat',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: _showUrdu ? 'پروفائل' : 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildMoodOption(IconData icon, String label, int value, Color color) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: color, size: 32),
          onPressed: () {
            _saveMoodEntry(value, label);
          },
        ),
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
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ],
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'مزاج کی قسم $moodLabel محفوظ ہو گئی!'
              : 'Mood type $moodLabel saved!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'مزاج کی قسم محفوظ کرنے میں خرابی ہو گئی!'
              : 'Failed to save mood entry!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildWellnessFeatureCard(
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
              color.withOpacity(0.7),
              color.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).scale(delay: 300.ms, duration: 400.ms);
  }

  Widget _buildAdvancedAIFeatureCard(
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
              color.withOpacity(0.7),
              color.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms).scale(delay: 300.ms, duration: 400.ms);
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.7),
              color.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms).scale(delay: 400.ms, duration: 400.ms);
  }

  Widget _buildMetricCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 400.ms).scale(delay: 500.ms, duration: 400.ms);
  }
}