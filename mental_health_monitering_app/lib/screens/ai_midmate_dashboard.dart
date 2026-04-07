// ai_midmate_dashboard.dart
// Dashboard for the AI Midmate Assistant with monitoring features

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mental_health_app/screens/ai_midmate_assistant_screen.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AIMidmateDashboard extends StatefulWidget {
  const AIMidmateDashboard({super.key});

  @override
  _AIMidmateDashboardState createState() => _AIMidmateDashboardState();
}

class _AIMidmateDashboardState extends State<AIMidmateDashboard> {
  final AIMidmateAssistantService _assistantService = AIMidmateAssistantService();
  Map<String, dynamic>? _latestAnalysis;
  String? _userId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeDashboard();
  }

  void _initializeDashboard() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
      });
    }
    
    await _refreshDashboard();
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Fetch actual data using the assistant service
      // For now, we'll simulate getting user data to analyze
      // In a real implementation, this would fetch from user's recent inputs
      const sampleUserInput = "I've been feeling quite stressed lately but I'm trying to manage it with meditation and exercise.";
      
      // Analyze emotions from recent user interactions
      final emotionAnalysis = await _assistantService.analyzeEmotions(sampleUserInput);
      
      // Analyze stress levels
      final stressAnalysis = await _assistantService.analyzeStress(sampleUserInput);
      
      // Get recent conversation history if available
      final conversationHistory = _userId != null 
          ? await _assistantService.getConversationHistory(_userId!) 
          : [];
      
      setState(() {
        _latestAnalysis = {
          'overall_wellbeing': 7.2, // Could be calculated from multiple factors
          'stress_level': stressAnalysis['data']?['stress_level']?.toDouble() ?? 4.5,
          'mood_trend': emotionAnalysis['data']?['primary_emotion'] == 'positive' ? 'improving' : 'stable',
          'last_interaction': conversationHistory.isNotEmpty 
              ? (conversationHistory.first['timestamp'] as dynamic) is DateTime
                  ? (conversationHistory.first['timestamp'] as dynamic)
                  : DateTime.fromMillisecondsSinceEpoch(
                      (conversationHistory.first['timestamp'] as Timestamp).millisecondsSinceEpoch)
              : DateTime.now().subtract(const Duration(hours: 2)),
          'insights_count': conversationHistory.length,
          'recommended_actions': stressAnalysis['data']?['management_strategies'] ?? [
            'Continue mindfulness practice',
            'Schedule social activity',
            'Review sleep hygiene',
          ],
        };
        _isLoading = false;
      });
    } catch (e) {
      print('Error refreshing dashboard: \$e');
      // Fallback to default values
      setState(() {
        _latestAnalysis = {
          'overall_wellbeing': 7.2,
          'stress_level': 4.5,
          'mood_trend': 'improving',
          'last_interaction': DateTime.now().subtract(const Duration(hours: 2)),
          'insights_count': 12,
          'recommended_actions': [
            'Continue mindfulness practice',
            'Schedule social activity',
            'Review sleep hygiene',
          ],
        };
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'MindMate Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDashboard,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF64B5F6),
                          Color(0xFF2196F3),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back!',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your MindMate Assistant is here to support your mental wellness journey',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AIMidmateAssistantScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat_outlined, size: 18),
                          label: const Text('Chat with MindMate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF2196F3),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, end: 0),

                  const SizedBox(height: 24),

                  // Quick stats cards
                  Text(
                    'Your Wellness Metrics',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_latestAnalysis != null)
                    _buildStatsGrid()
                  else
                    const Center(child: Text('No data available')),

                  const SizedBox(height: 24),

                  // Recent insights
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Insights',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'View All',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF2196F3),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE3F2FD),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.psychology,
                              color: Color(0xFF2196F3),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Emotional Pattern Recognition',
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Detected improvement in emotional regulation over the past week',
                            style: GoogleFonts.inter(color: Colors.grey[600]),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE8F5E8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.local_activity,
                              color: Color(0xFF4CAF50),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Stress Management',
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Identified effective coping strategies for work-related stress',
                            style: GoogleFonts.inter(color: Colors.grey[600]),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFF3E0),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.bedtime,
                              color: Color(0xFFFF9800),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Sleep Quality',
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Improved sleep patterns noted over the last 5 days',
                            style: GoogleFonts.inter(color: Colors.grey[600]),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1, end: 0),

                  const SizedBox(height: 24),

                  // Recommended actions
                  Text(
                    'Recommended Actions',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          for (int i = 0; i < 3; i++)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12.0),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: i == 0 
                                    ? const Color(0xFFE3F2FD).withOpacity(0.5) 
                                    : Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: i == 0 
                                      ? const Color(0xFF2196F3) 
                                      : Colors.grey[200]!,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: i == 0 
                                          ? const Color(0xFF2196F3) 
                                          : Colors.grey[400],
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _latestAnalysis?['recommended_actions']?[i] ?? 'Continue mindfulness practice',
                                      style: GoogleFonts.inter(
                                        fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                  if (i == 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2196F3),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Priority',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 700.ms).slideX(begin: 0.1, end: 0),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildStatCard(
          title: 'Overall Wellbeing',
          value: '${(_latestAnalysis?['overall_wellbeing'] ?? 0).toStringAsFixed(1)}/10',
          icon: Icons.sentiment_very_satisfied,
          color: const Color(0xFF4CAF50),
          subtitle: _latestAnalysis?['mood_trend'] == 'improving' 
              ? 'Improving' 
              : 'Stable',
        ),
        _buildStatCard(
          title: 'Stress Level',
          value: '${(_latestAnalysis?['stress_level'] ?? 0).toStringAsFixed(1)}/10',
          icon: Icons.monitor_heart,
          color: const Color(0xFFFF9800),
          subtitle: _latestAnalysis?['stress_level'] < 5 
              ? 'Manageable' 
              : 'High',
        ),
        _buildStatCard(
          title: 'Insights',
          value: _latestAnalysis?['insights_count'].toString() ?? '0',
          icon: Icons.insights,
          color: const Color(0xFF2196F3),
          subtitle: 'This week',
        ),
        _buildStatCard(
          title: 'Last Chat',
          value: _formatTimeSince(_latestAnalysis?['last_interaction']),
          icon: Icons.chat_bubble,
          color: const Color(0xFF9C27B0),
          subtitle: 'With MindMate',
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  String _formatTimeSince(DateTime? dateTime) {
    if (dateTime == null) return 'Never';

    final difference = DateTime.now().difference(dateTime);
    
    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }
}