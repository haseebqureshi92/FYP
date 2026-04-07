import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

// import '../services/ml_ai_service.dart'; // Temporarily commented due to compilation errors

import 'ai_chatbot_screen.dart';
import 'mood_tracking_screen.dart';
import 'ai_emotional_insights_screen.dart';
import 'ai_islamic_guidance_screen.dart';
import '../theme/app_theme.dart';

class MindMateEnhancedDashboard extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const MindMateEnhancedDashboard({
    super.key,
    this.toggleTheme,
    this.isDarkMode = false,
  });

  @override
  State<MindMateEnhancedDashboard> createState() => _MindMateEnhancedDashboardState();
}

class _MindMateEnhancedDashboardState extends State<MindMateEnhancedDashboard> {
  final User? user = FirebaseAuth.instance.currentUser;
  int _currentIndex = 0;
  bool _showUrdu = false;
  bool _isLoading = true;
  Map<String, dynamic> _aiInsights = {};
  

  @override
  void initState() {
    super.initState();
    _loadAIInsights();
  }

  Future<void> _loadAIInsights() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Initialize ML AI Service (temporarily disabled due to compilation errors)
      // final mlService = MLAIService();
      // await mlService.initialize();
      
      // Mock AI insights data (would be replaced with real ML predictions)
      final insights = {
        'moodPrediction': {
          'predictedMood': 3.7,
          'confidence': 0.85,
          'trend': 'improving'
        },
        'wellnessScore': 78,
        'stressLevel': 'moderate',
        'recommendations': [
          'Take a 10-minute meditation break',
          'Go for a walk in nature',
          'Connect with a friend today'
        ],
        'upcomingEvents': [
          {
            'title': 'Weekly Reflection Session',
            'time': 'Tomorrow 7:00 PM',
            'importance': 'high'
          },
          {
            'title': 'Mindfulness Workshop',
            'time': 'Friday 3:00 PM',
            'importance': 'medium'
          }
        ]
      };

      setState(() {
        _aiInsights = insights;
        _isLoading = false;
      });
    } catch (e) {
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
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        title: Text(
          _showUrdu ? 'مائنڈ میٹ انہانسڈ ڈیش بورڈ' : 'MindMate Enhanced Dashboard',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _showUrdu ? Icons.language : Icons.translate,
              color: Colors.white,
            ),
            onPressed: _toggleLanguage,
          ),
          IconButton(
            icon: const Icon(
              Icons.brightness_6,
              color: Colors.white,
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
                    // Welcome Banner with Gradient
                    _buildWelcomeBanner()
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: -0.3, end: 0),

                    const SizedBox(height: 24),

                    // AI Insights Cards
                    _buildAIInsightsSection()
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideX(begin: -0.2, end: 0),

                    const SizedBox(height: 24),

                    // Quick Access Grid
                    _buildQuickAccessGrid()
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    // Wellness Metrics
                    _buildWellnessMetrics()
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideX(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    // Recommendations
                    _buildRecommendations()
                        .animate()
                        .fadeIn(delay: 800.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.secondaryColor,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            selectedItemColor: AppTheme.primaryColor,
            unselectedItemColor: Colors.grey[600],
            selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            unselectedLabelStyle: GoogleFonts.poppins(),
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _currentIndex == 0 ? Colors.white24 : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.home),
                ),
                label: _showUrdu ? 'ہوم' : 'Home',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _currentIndex == 1 ? Colors.white24 : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.psychology),
                ),
                label: _showUrdu ? 'ذہنی صحت' : 'Wellness',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _currentIndex == 2 ? Colors.white24 : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.chat),
                ),
                label: _showUrdu ? 'чат' : 'Chat',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _currentIndex == 3 ? Colors.white24 : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.insights),
                ),
                label: _showUrdu ? 'بصیرتیں' : 'Insights',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.vibrantPurple, AppTheme.vibrantCyan],
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.auto_awesome,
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
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _showUrdu 
                        ? '${user?.displayName ?? "صارف"}! آج آپ کی ذہنی صحت کی حالت کیسی ہے؟'
                        : 'Hello, ${user?.displayName ?? "User"}! How is your mental health today?',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildInsightCard(
              Icons.mood,
              _showUrdu ? 'مزاج کی پیشن گوئی' : 'Mood Prediction',
              '${_aiInsights['moodPrediction']?['predictedMood']?.toStringAsFixed(1) ?? '3.7'}/5',
              AppTheme.vibrantCyan,
              '${(_aiInsights['moodPrediction']?['confidence'] ?? 0.85) * 100}% ${_showUrdu ? 'اعتماد' : 'Confidence'}',
            ),
            const SizedBox(width: 16),
            _buildInsightCard(
              Icons.favorite,
              _showUrdu ? 'خیریت کا اسکور' : 'Wellness Score',
              '${_aiInsights['wellnessScore'] ?? '78'}%',
              AppTheme.vibrantGreen,
              _showUrdu ? 'بہترین حالت' : 'Excellent Condition',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsightCard(IconData icon, String title, String value, Color color, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.8),
              color.withOpacity(0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid() {
    final quickAccessItems = [
      {
        'icon': Icons.mood,
        'title': _showUrdu ? 'مزاج ٹریکر' : 'Mood Tracker',
        'color': AppTheme.vibrantCyan,
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MoodTrackingScreen()),
            ),
      },
      {
        'icon': Icons.psychology,
        'title': _showUrdu ? 'AI چیٹ بوٹ' : 'AI Chatbot',
        'color': AppTheme.primaryColor,
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AIChatbotScreen()),
            ),
      },
      {
        'icon': Icons.mosque,
        'title': _showUrdu ? 'اسلامی رہنمائی' : 'Islamic Guidance',
        'color': AppTheme.warningColor,
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AIIslamicGuidanceScreen()),
            ),
      },
      {
        'icon': Icons.insights,
        'title': _showUrdu ? 'ذہنی بصیرتیں' : 'Emotional Insights',
        'color': AppTheme.accentColor,
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AIEmotionalInsightsScreen()),
            ),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _showUrdu ? 'فوری رسائی' : 'Quick Access',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.2,
          children: quickAccessItems.map((item) {
            return _buildQuickAccessCard(
              item['icon'] as IconData,
              item['title'] as String,
              item['color'] as Color,
              item['onTap'] as VoidCallback,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuickAccessCard(IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.8),
              color.withOpacity(0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().scale(delay: 100.ms, duration: 300.ms);
  }

  Widget _buildWellnessMetrics() {
    final metrics = [
      {
        'icon': Icons.air,
        'title': _showUrdu ? 'ذہنی توانائی' : 'Mental Energy',
        'value': '85%',
        'color': AppTheme.vibrantCyan,
      },
      {
        'icon': Icons.nightlight_round,
        'title': _showUrdu ? 'نیند کا معیار' : 'Sleep Quality',
        'value': '78%',
        'color': AppTheme.vibrantBlue,
      },
      {
        'icon': Icons.monitor_heart,
        'title': _showUrdu ? 'ذہنی دباؤ' : 'Stress Level',
        'value': _showUrdu ? 'درمیانہ' : 'Moderate',
        'color': AppTheme.accentColor,
      },
      {
        'icon': Icons.group,
        'title': _showUrdu ? 'سوشل کنیکشن' : 'Social Connection',
        'value': 'Good',
        'color': AppTheme.vibrantGreen,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _showUrdu ? 'خیریت کے میٹرکس' : 'Wellness Metrics',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.8,
          children: metrics.map((metric) {
            return _buildMetricCard(
              metric['icon'] as IconData,
              metric['title'] as String,
              metric['value'] as String,
              metric['color'] as Color,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMetricCard(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations() {
    final recommendations = _aiInsights['recommendations'] as List<String>? ?? [
      _showUrdu ? '10 منٹ کی مدھیانہ کریں' : 'Take a 10-minute meditation',
      _showUrdu ? 'طبیعت کے ساتھ پیدل چلیں' : 'Go for a nature walk',
      _showUrdu ? 'آج کسی دوست سے رابطہ کریں' : 'Connect with a friend today',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _showUrdu ? 'ذہنی صحت کی سفارشات' : 'Wellness Recommendations',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.1),
                AppTheme.secondaryColor.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: recommendations.asMap().entries.map((entry) {
              final index = entry.key;
              final recommendation = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: index == recommendations.length - 1 ? 0 : 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        recommendation,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}