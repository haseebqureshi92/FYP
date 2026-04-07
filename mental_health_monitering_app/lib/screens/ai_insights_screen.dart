import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../services/advanced_ai_service.dart';

class AIInsightsScreen extends StatefulWidget {
  const AIInsightsScreen({super.key});

  @override
  State<AIInsightsScreen> createState() => _AIInsightsScreenState();
}

class _AIInsightsScreenState extends State<AIInsightsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Map<String, dynamic>> _userData = [];
  Map<String, dynamic>? _predictions;
  Map<String, dynamic>? _patterns;
  Map<String, dynamic>? _riskAssessment;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      return;
    }

    try {
      // Load mood entries
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      // Load sleep data
      final sleepSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      // Load journal entries
      final journalSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      // Combine all data
      final List<Map<String, dynamic>> combinedData = [];
      
      // Add mood data
      for (var doc in moodSnapshot.docs) {
        combinedData.add({
          'type': 'mood',
          'timestamp': doc['timestamp'],
          'mood': doc['mood'],
          ...doc.data(),
        });
      }
      
      // Add sleep data
      for (var doc in sleepSnapshot.docs) {
        combinedData.add({
          'type': 'sleep',
          'timestamp': doc['timestamp'],
          'sleepHours': doc['hours'],
          ...doc.data(),
        });
      }
      
      // Add journal data
      for (var doc in journalSnapshot.docs) {
        combinedData.add({
          'type': 'journal',
          'timestamp': doc['timestamp'],
          'journalEntry': doc['content'],
          ...doc.data(),
        });
      }
      
      // Sort by timestamp
      combinedData.sort((a, b) => 
          (b['timestamp'] as Timestamp).compareTo(a['timestamp'] as Timestamp));
      
      setState(() {
        _userData = combinedData;
        _isLoading = false;
      });
      
      // Generate AI insights
      _generateAIInsights();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _generateAIInsights() {
    if (_userData.isEmpty) return;
    
    // Generate predictions
    _predictions = AdvancedAIService.predictMentalHealthTrends(_userData);
    
    // Analyze patterns
    _patterns = AdvancedAIService.analyzeMentalHealthPatterns(_userData);
    
    // Assess risk
    _riskAssessment = AdvancedAIService.assessCrisisRisk(_userData.take(10).toList());
    
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.indigo.shade900 : Colors.indigo.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_graph,
                color: Colors.indigo,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Insights',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadUserData,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [Colors.indigo.shade900, Colors.grey.shade900]
                : [Colors.indigo.shade50, Colors.white],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _hasError
                ? _buildErrorState()
                : _userData.isEmpty
                    ? _buildEmptyState()
                    : _buildInsightsContent(),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 60,
            color: Colors.red.shade300,
          ),
          const SizedBox(height: 20),
          Text(
            'Error loading data',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Please check your connection and try again',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadUserData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.insights_outlined,
            size: 60,
            color: Colors.indigo.shade300,
          ),
          const SizedBox(height: 20),
          Text(
            'No data available',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Start tracking your mood, sleep, and journal entries\nto receive AI-powered insights',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wellness Score Card
          if (_predictions != null)
            _buildWellnessScoreCard()
                .animate()
                .fadeIn(delay: 100.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 20),

          // Risk Assessment Card
          if (_riskAssessment != null)
            _buildRiskAssessmentCard()
                .animate()
                .fadeIn(delay: 200.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 20),

          // Predictions Card
          if (_predictions != null)
            _buildPredictionsCard()
                .animate()
                .fadeIn(delay: 300.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 20),

          // Patterns Card
          if (_patterns != null)
            _buildPatternsCard()
                .animate()
                .fadeIn(delay: 400.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 20),

          // Recommendations Card
          if (_predictions != null)
            _buildRecommendationsCard()
                .animate()
                .fadeIn(delay: 500.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildWellnessScoreCard() {
    final wellnessScore = _predictions!['wellnessScore'] as double;
    final riskLevel = _predictions!['riskLevel'] as String;
    
    Color getRiskColor(String risk) {
      switch (risk) {
        case 'low': return Colors.green;
        case 'moderate': return Colors.orange;
        case 'high': return Colors.red;
        case 'critical': return Colors.red.shade900;
        default: return Colors.grey;
      }
    }
    
    String getRiskLabel(String risk) {
      switch (risk) {
        case 'low': return 'Healthy';
        case 'moderate': return 'Needs Attention';
        case 'high': return 'At Risk';
        case 'critical': return 'Critical';
        default: return 'Unknown';
      }
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.grey.shade800 
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: getRiskColor(riskLevel).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.monitor_heart_outlined,
                    color: getRiskColor(riskLevel),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Wellness Score',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: CircularPercentIndicator(
                radius: 80,
                lineWidth: 12,
                percent: wellnessScore / 100,
                center: Text(
                  '${wellnessScore.round()}',
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                circularStrokeCap: CircularStrokeCap.round,
                progressColor: getRiskColor(riskLevel),
                backgroundColor: Colors.grey.shade300,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text(
                    getRiskLabel(riskLevel),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: getRiskColor(riskLevel),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AI-Powered Assessment',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade600,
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

  Widget _buildRiskAssessmentCard() {
    final riskLevel = _riskAssessment!['riskLevel'] as String;
    final riskScore = _riskAssessment!['riskScore'] as double;
    final indicators = List<String>.from(_riskAssessment!['indicators'] ?? []);
    
    Color getRiskColor(String risk) {
      switch (risk) {
        case 'low': return Colors.green;
        case 'moderate': return Colors.orange;
        case 'high': return Colors.red;
        case 'critical': return Colors.red.shade900;
        default: return Colors.grey;
      }
    }
    
    String getRiskLabel(String risk) {
      switch (risk) {
        case 'low': return 'Low Risk';
        case 'moderate': return 'Moderate Risk';
        case 'high': return 'High Risk';
        case 'critical': return 'Critical Risk';
        default: return 'Unknown Risk';
      }
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.grey.shade800 
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: getRiskColor(riskLevel).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    riskScore > 50 ? Icons.warning_amber : Icons.check_circle_outline,
                    color: getRiskColor(riskLevel),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Risk Assessment',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LinearPercentIndicator(
              percent: riskScore / 100,
              lineHeight: 12,
              barRadius: const Radius.circular(6),
              progressColor: getRiskColor(riskLevel),
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Risk Level',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  '${riskScore.round()}%',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: getRiskColor(riskLevel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              getRiskLabel(riskLevel),
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: getRiskColor(riskLevel),
              ),
            ),
            if (indicators.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text(
                'Risk Indicators:',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...indicators.map((indicator) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: getRiskColor(riskLevel),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        indicator,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionsCard() {
    final prediction = _predictions!['prediction'] as String;
    final confidence = _predictions!['confidence'] as double;
    final metrics = _predictions!['metrics'] as Map<String, dynamic>;
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.grey.shade800 
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.trending_up,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI Predictions',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
              ),
              child: Text(
                prediction,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Text(
                  'Confidence:',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(confidence * 100).round()}%',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              'Recent Metrics:',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildMetricRow('Mood', metrics['mood'] as double, Colors.green),
            const SizedBox(height: 8),
            _buildMetricRow('Sleep', metrics['sleep'] as double, Colors.purple),
            const SizedBox(height: 8),
            _buildMetricRow('Stress', metrics['stress'] as double, Colors.orange),
            const SizedBox(height: 8),
            _buildMetricRow('Activity', metrics['activity'] as double, Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        Expanded(
          child: LinearPercentIndicator(
            percent: value / 5,
            lineHeight: 8,
            barRadius: const Radius.circular(4),
            progressColor: color,
            backgroundColor: Colors.grey.shade300,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 40,
          child: Text(
            value.toStringAsFixed(1),
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildPatternsCard() {
    final patterns = List<String>.from(_patterns!['patterns'] ?? []);
    final insights = List<String>.from(_patterns!['insights'] ?? []);
    final bestDay = _patterns!['bestDay'] as String?;
    final worstDay = _patterns!['worstDay'] as String?;
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.grey.shade800 
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.pattern_outlined,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Patterns & Insights',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (bestDay != null || worstDay != null) ...[
              if (bestDay != null) ...[
                _buildPatternItem('Best Day', bestDay, Icons.calendar_today, Colors.green),
                const SizedBox(height: 10),
              ],
              if (worstDay != null) ...[
                _buildPatternItem('Challenging Day', worstDay, Icons.calendar_today, Colors.orange),
                const SizedBox(height: 10),
              ],
              const Divider(),
            ],
            if (patterns.isNotEmpty) ...[
              Text(
                'Identified Patterns:',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...patterns.map((pattern) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.trending_flat,
                      size: 16,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pattern,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
            if (insights.isNotEmpty) ...[
              const SizedBox(height: 15),
              Text(
                'Key Insights:',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        insight,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPatternItem(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white70
                      : Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsCard() {
    final recommendations = List<String>.from(_predictions!['recommendations'] ?? []);
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.grey.shade800 
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.recommend,
                    color: Colors.teal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Personalized Recommendations',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (recommendations.isEmpty)
              Text(
                'No specific recommendations at this time.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              )
            else
              ...recommendations.asMap().entries.map((entry) {
                final index = entry.key;
                final recommendation = entry.value;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal.withOpacity(0.1)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.teal.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            recommendation,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}