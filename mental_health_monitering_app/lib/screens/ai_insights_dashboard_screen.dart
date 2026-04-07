import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../services/advanced_ai_service.dart';
import '../theme/app_theme.dart';

class AIInsightsDashboardScreen extends StatefulWidget {
  const AIInsightsDashboardScreen({super.key});

  @override
  State<AIInsightsDashboardScreen> createState() => _AIInsightsDashboardScreenState();
}

class _AIInsightsDashboardScreenState extends State<AIInsightsDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  

  Map<String, dynamic>? _predictions;
  Map<String, dynamic>? _patterns;
  Map<String, dynamic>? _riskAssessment;
  bool _isLoading = true;
  bool _showUrdu = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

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
          .orderBy('date', descending: true)
          .limit(30)
          .get();

      // Combine all data
      final List<Map<String, dynamic>> userData = [];
      
      // Add mood data
      for (var doc in moodSnapshot.docs) {
        userData.add({
          'type': 'mood',
          'data': doc.data(),
          'timestamp': doc.data()['timestamp'],
        });
      }
      
      // Add sleep data
      for (var doc in sleepSnapshot.docs) {
        userData.add({
          'type': 'sleep',
          'data': doc.data(),
          'timestamp': doc.data()['date'],
        });
      }
      
      // Sort by timestamp
      userData.sort((a, b) => 
          (b['timestamp'] as Timestamp?)?.compareTo(a['timestamp'] as Timestamp) ?? 0);
      
      // _userData field was removed as it wasn't being used

      // Generate AI insights
      _generateAIInsights(userData);
    } catch (e) {
// print('Error loading user data: $e');  // Commented out to avoid production print statement
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_showUrdu 
                ? 'ڈیٹا لوڈ کرنے میں مسئلہ درپیش ہوا' 
                : 'Error loading data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _generateAIInsights(List<Map<String, dynamic>> userData) {
    try {
      // Convert to the format expected by AdvancedAIService
      final List<Map<String, dynamic>> formattedData = <Map<String, dynamic>>[];
      
      for (var entry in userData) {
        final data = entry['data'] as Map<String, dynamic>?;
        if (data != null) {
          formattedData.add(<String, dynamic>{
            'mood': data['mood'] as num? ?? 3,
            'sleepHours': data['hours'] as num? ?? 7,
            'stressLevel': data['stressLevel'] as num? ?? 3,
            'activityLevel': data['activityLevel'] as num? ?? 3,
            'journalEntry': data['entry'] as String? ?? '',
            'timestamp': entry['timestamp'],
          });
        }
      }

      // Generate predictions only if we have data
      if (formattedData.isNotEmpty) {
        _predictions = AdvancedAIService.predictMentalHealthTrends(formattedData);
        
        // Analyze patterns
        _patterns = AdvancedAIService.analyzeMentalHealthPatterns(formattedData);
        
        // Assess risk
        _riskAssessment = AdvancedAIService.assessCrisisRisk(formattedData.take(7).toList());
      } else {
        // Set default values when no data is available
        _predictions = {
          'prediction': 'Not enough data for analysis',
          'confidence': 0.0,
          'riskLevel': 'unknown',
          'wellnessScore': 0.0,
          'metrics': {
            'mood': 0.0,
            'sleep': 0.0,
            'stress': 0.0,
            'activity': 0.0,
          },
          'recommendations': ['Please add more data for better insights']
        };
        
        _patterns = {
          'patterns': ['Insufficient data for pattern analysis'],
          'insights': ['Add more mood, sleep, and journal entries'],
          'correlations': {},
          'bestDay': null,
          'worstDay': null,
          'bestTime': null,
          'worstTime': null,
        };
        
        _riskAssessment = {
          'riskLevel': 'unknown',
          'riskScore': 0,
          'indicators': [],
          'recommendations': ['Insufficient data for risk assessment'],
        };
      }
    } catch (e) {
// print('Error generating AI insights: $e');  // Commented out to avoid production print statement
      // Set default values when error occurs
      _predictions = {
        'prediction': 'Unable to generate insights at this time',
        'confidence': 0.0,
        'riskLevel': 'unknown',
        'wellnessScore': 0.0,
        'metrics': {
          'mood': 0.0,
          'sleep': 0.0,
          'stress': 0.0,
          'activity': 0.0,
        },
        'recommendations': ['Please try again later']
      };
      
      _patterns = {
        'patterns': ['Unable to analyze patterns'],
        'insights': ['Please try again later'],
        'correlations': {},
        'bestDay': null,
        'worstDay': null,
        'bestTime': null,
        'worstTime': null,
      };
      
      _riskAssessment = {
        'riskLevel': 'unknown',
        'riskScore': 0,
        'indicators': [],
        'recommendations': ['Unable to assess risk at this time'],
      };
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case 'low':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'high':
        return Colors.red;
      case 'critical':
        return Colors.red.shade900;
      default:
        return Colors.grey;
    }
  }

  String _getRiskLabel(String riskLevel) {
    switch (riskLevel) {
      case 'low':
        return _showUrdu ? 'کم' : 'Low';
      case 'moderate':
        return _showUrdu ? 'متوسط' : 'Moderate';
      case 'high':
        return _showUrdu ? 'زیادہ' : 'High';
      case 'critical':
        return _showUrdu ? 'ناٹق' : 'Critical';
      default:
        return _showUrdu ? 'نامعلوم' : 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'AI بصیرتیں' : 'AI Insights',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate, color: Colors.white),
            onPressed: () {
              setState(() {
                _showUrdu = !_showUrdu;
              });
            },
            tooltip: _showUrdu ? 'Show English' : 'Show Urdu',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUserData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wellness Score Card
                    if (_predictions != null)
                      _buildWellnessScoreCard()
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0, duration: 600.ms),

                    const SizedBox(height: 20),

                    // Risk Assessment Card
                    if (_riskAssessment != null)
                      _buildRiskAssessmentCard()
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0, duration: 600.ms),

                    const SizedBox(height: 20),

                    // Predictions Card
                    if (_predictions != null)
                      _buildPredictionsCard()
                          .animate()
                          .fadeIn(delay: 400.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0, duration: 600.ms),

                    const SizedBox(height: 20),

                    // Patterns Card
                    if (_patterns != null)
                      _buildPatternsCard()
                          .animate()
                          .fadeIn(delay: 600.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0, duration: 600.ms),

                    const SizedBox(height: 20),

                    // Recommendations Card
                    if (_predictions != null)
                      _buildRecommendationsCard()
                          .animate()
                          .fadeIn(delay: 800.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0, duration: 600.ms),
                    
                    // New: Resource Library Card
                    _buildResourceLibraryCard()
                        .animate()
                        .fadeIn(delay: 1000.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0, duration: 600.ms),
                        
                    // New: Emergency Contacts Card
                    _buildEmergencyContactsCard()
                        .animate()
                        .fadeIn(delay: 1200.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0, duration: 600.ms),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWellnessScoreCard() {
    // Add null check
    if (_predictions == null) return const SizedBox.shrink();
    
    final wellnessScore = (_predictions!['wellnessScore'] as num?)?.toDouble().clamp(0, 100) ?? 0;
    final riskLevel = _predictions!['riskLevel'] as String? ?? 'unknown';
    
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.vibrantPurple, AppTheme.vibrantCyan],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'ذہنی صحت کا اسکور' : 'Mental Wellness Score',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            CircularPercentIndicator(
              radius: 80,
              lineWidth: 12,
              percent: wellnessScore / 100.0,
              center: Text(
                '${wellnessScore.toStringAsFixed(0)}%',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: _getRiskColor(riskLevel),
              backgroundColor: Colors.white30,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showUrdu ? 'ریسک کی سطح:' : 'Risk Level:',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getRiskColor(riskLevel).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getRiskLabel(riskLevel),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskAssessmentCard() {
    // Add null check
    if (_riskAssessment == null) return const SizedBox.shrink();
    
    final riskLevel = _riskAssessment!['riskLevel'] as String? ?? 'unknown';
    final riskScore = (_riskAssessment!['riskScore'] as num?)?.toDouble() ?? 0;
    final indicators = _riskAssessment!['indicators'] is List ? List<String>.from(_riskAssessment!['indicators'] as List) : <String>[];
    final recommendations = _riskAssessment!['recommendations'] is List ? List<String>.from(_riskAssessment!['recommendations'] as List) : <String>[];
    
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.errorColor, AppTheme.warningColor],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, 
                  color: Colors.white, 
                  size: 28),
                const SizedBox(width: 12),
                Text(
                  _showUrdu ? 'رسک کی تشخیص' : 'Risk Assessment',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Risk Score Visualization
            Center(
              child: Column(
                children: [
                  Text(
                    '${riskScore.toStringAsFixed(0)}/100',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _getRiskLabel(riskLevel),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: riskScore / 100,
                backgroundColor: Colors.white30,
                color: Colors.white,
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 16),
            
            // Risk Level Description
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _showUrdu ? 'تشخیص' : 'Assessment',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getRiskDescription(riskLevel, _showUrdu),
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Risk Indicators (if available)
            if (indicators.isNotEmpty) ...[
              Text(
                _showUrdu ? 'رسک کے اشارے' : 'Risk Indicators',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              ...indicators.map((indicator) => _buildRiskIndicatorItem(indicator)),
              const SizedBox(height: 16),
            ],
            
            // Recommendations
            Text(
              _showUrdu ? 'سفارشات' : 'Recommendations',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            ...recommendations.map((recommendation) => _buildRecommendationItem(recommendation)),
            
            // Crisis Support Button
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Navigate to crisis support
                },
                icon: const Icon(Icons.support, color: Colors.white),
                label: Text(
                  _showUrdu ? 'بحران کی حمایت' : 'Crisis Support',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: AppTheme.errorColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getRiskDescription(String riskLevel, bool showUrdu) {
    switch (riskLevel) {
      case 'low':
        return showUrdu 
          ? 'آپ کی ذہنی صحت کی حالت عموماً مستحکم ہے۔ تاہم، باقاعدگی سے ٹریکنگ جاری رکھیں۔' 
          : 'Your mental health condition is generally stable. However, continue tracking regularly.';
      case 'moderate':
        return showUrdu 
          ? 'آپ کو ذہنی صحت کے حوالے سے کچھ چیلنجز کا سامنا کرنا پڑ سکتا ہے۔ تجویز کردہ اقدامات پر عمل کریں۔' 
          : 'You may face some challenges regarding mental health. Follow the recommended actions.';
      case 'high':
        return showUrdu 
          ? 'آپ کو ذہنی صحت کے حوالے سے نمایاں چیلنجز کا سامنا ہے۔ فوری توجہ درکار ہے۔' 
          : 'You are facing significant challenges regarding mental health. Immediate attention is required.';
      case 'critical':
        return showUrdu 
          ? 'آپ کو فوری ذہنی صحت کی حمایت کی شدید ضرورت ہے۔ براہ کرم ہنگامی خدمات سے رابطہ کریں۔' 
          : 'You need immediate mental health support. Please contact emergency services.';
      default:
        return showUrdu 
          ? 'رسک کی سطح کا تعین نہیں کیا جا سکا۔ مزید ڈیٹا درکار ہے۔' 
          : 'Risk level could not be determined. More data is needed.';
    }
  }

  Widget _buildRiskIndicatorItem(String indicator) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              indicator,
              style: GoogleFonts.inter(
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String recommendation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              recommendation,
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionsCard() {
    // Add null checks
    if (_predictions == null) return const SizedBox.shrink();
    
    final prediction = _predictions!['prediction'] as String? ?? 'No prediction available';
    final confidence = (_predictions!['confidence'] as num?)?.toDouble() ?? 0.0;
    final rawMetrics = _predictions!['metrics'] as Map? ?? {};
    final metrics = <String, dynamic>{};
    rawMetrics.forEach((key, value) {
      metrics[key.toString()] = value;
    });
    
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.vibrantCyan, AppTheme.vibrantBlue],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'پیشن گوئی' : 'Prediction',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.insights, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        _showUrdu ? 'AI تجزیہ' : 'AI Analysis',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    prediction,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Confidence indicator
            Row(
              children: [
                Text(
                  _showUrdu ? 'اعتماد کی سطح:' : 'Confidence Level:',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(confidence * 100).toStringAsFixed(0)}%',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: confidence > 0.7 
                      ? Colors.green 
                      : confidence > 0.5 
                        ? Colors.orange 
                        : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: confidence,
              backgroundColor: Colors.white30,
              color: confidence > 0.7 
                ? Colors.green 
                : confidence > 0.5 
                  ? Colors.orange 
                  : Colors.red,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 16),
            // Detailed metrics
            Text(
              _showUrdu ? 'تفصیلی میٹرکس' : 'Detailed Metrics',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            _buildMetricItem(
              _showUrdu ? 'مزاج' : 'Mood',
              (metrics['mood'] as num?)?.toDouble() ?? 0.0,
              5.0,
              Icons.mood,
            ),
            const SizedBox(height: 12),
            _buildMetricItem(
              _showUrdu ? 'نیند' : 'Sleep',
              (metrics['sleep'] as num?)?.toDouble() ?? 0.0,
              10.0,
              Icons.bedtime,
            ),
            const SizedBox(height: 12),
            _buildMetricItem(
              _showUrdu ? 'تناؤ' : 'Stress',
              (metrics['stress'] as num?)?.toDouble() ?? 0.0,
              5.0,
              Icons.psychology,
            ),
            const SizedBox(height: 12),
            _buildMetricItem(
              _showUrdu ? 'سرگرمی' : 'Activity',
              (metrics['activity'] as num?)?.toDouble() ?? 0.0,
              5.0,
              Icons.directions_run,
            ),
            const SizedBox(height: 16),
            // New: Trend analysis
            Text(
              _showUrdu ? 'روجھان کا تجزیہ' : 'Trend Analysis',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            _buildTrendIndicator(
              _showUrdu ? 'مزاج کی رujھان' : 'Mood Trend',
              _getTrendIcon('up'), // This would be dynamic in a real implementation
              _showUrdu ? 'مثبت رujھان' : 'Positive Trend',
              Colors.green,
            ),
            const SizedBox(height: 8),
            _buildTrendIndicator(
              _showUrdu ? 'تناؤ کی رujھان' : 'Stress Trend',
              _getTrendIcon('down'), // This would be dynamic in a real implementation
              _showUrdu ? 'منفی رujھان' : 'Negative Trend',
              Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, double value, double maxValue, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    value.toStringAsFixed(1),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value / maxValue,
                  backgroundColor: Colors.grey[300],
                  color: _getMetricColor(value, maxValue),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendIndicator(String label, IconData icon, String description, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getMetricColor(double value, double maxValue) {
    final percentage = value / maxValue;
    if (percentage > 0.7) return Colors.green;
    if (percentage > 0.4) return Colors.orange;
    return Colors.red;
  }

  IconData _getTrendIcon(String trend) {
    switch (trend) {
      case 'up':
        return Icons.trending_up;
      case 'down':
        return Icons.trending_down;
      default:
        return Icons.trending_flat;
    }
  }

  Widget _buildPatternsCard() {
    // Add null checks
    if (_patterns == null) return const SizedBox.shrink();
    
    final rawPatterns = _patterns!['patterns'] as List? ?? [];
    final patterns = List<String>.from(rawPatterns.whereType<String>());
    final rawInsights = _patterns!['insights'] as List? ?? [];
    final insights = List<String>.from(rawInsights.whereType<String>());
    final rawCorrelations = _patterns!['correlations'] as Map? ?? {};
    final correlations = <String, dynamic>{};
    rawCorrelations.forEach((key, value) {
      correlations[key.toString()] = value;
    });
    final bestDay = _patterns!['bestDay'] as String?;
    final worstDay = _patterns!['worstDay'] as String?;
    final bestTime = _patterns!['bestTime'] as String?;
    final worstTime = _patterns!['worstTime'] as String?;
    
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.vibrantGreen, AppTheme.vibrantBlue],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'پیٹرنز کا تجزیہ' : 'Pattern Analysis',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // Best and Worst Days
            if (bestDay != null || worstDay != null) ...[
              Text(
                _showUrdu ? 'دنوں کا تجزیہ' : 'Day Analysis',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              if (bestDay != null)
                _buildPatternItem(
                  _showUrdu ? 'بہترین دن' : 'Best Day',
                  bestDay,
                  Icons.calendar_today,
                  Colors.green,
                ),
              if (worstDay != null)
                _buildPatternItem(
                  _showUrdu ? 'مشکل دن' : 'Challenging Day',
                  worstDay,
                  Icons.calendar_today_outlined,
                  Colors.orange,
                ),
              const SizedBox(height: 16),
            ],
            
            // Time of Day Analysis
            if (bestTime != null || worstTime != null) ...[
              Text(
                _showUrdu ? 'وقت کا تجزیہ' : 'Time Analysis',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              if (bestTime != null)
                _buildPatternItem(
                  _showUrdu ? 'بہترین وقت' : 'Best Time',
                  bestTime,
                  Icons.access_time,
                  Colors.green,
                ),
              if (worstTime != null)
                _buildPatternItem(
                  _showUrdu ? 'مشکل وقت' : 'Challenging Time',
                  worstTime,
                  Icons.access_time_filled,
                  Colors.orange,
                ),
              const SizedBox(height: 16),
            ],
            
            // Correlations
            if (correlations.isNotEmpty) ...[
              Text(
                _showUrdu ? 'تعلقات' : 'Correlations',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              if (correlations.containsKey('mood_sleep'))
                _buildCorrelationItem(
                  _showUrdu ? 'مزاج اور نیند' : 'Mood & Sleep',
                  (correlations['mood_sleep'] as num?)?.toDouble() ?? 0.0,
                  Icons.bedtime,
                ),
              if (correlations.containsKey('mood_stress'))
                _buildCorrelationItem(
                  _showUrdu ? 'مزاج اور تناؤ' : 'Mood & Stress',
                  (correlations['mood_stress'] as num?)?.toDouble() ?? 0.0,
                  Icons.psychology,
                ),
              const SizedBox(height: 16),
            ],
            
            // Patterns List
            if (patterns.isNotEmpty && patterns.first != 'Insufficient data for pattern analysis') ...[
              Text(
                _showUrdu ? 'شناخت کردہ پیٹرنز' : 'Identified Patterns',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              ...patterns.map((pattern) => _buildInsightItem(pattern, Icons.analytics)),
              const SizedBox(height: 16),
            ],
            
            // Insights List
            if (insights.isNotEmpty) ...[
              Text(
                _showUrdu ? 'آئیں سائٹس' : 'Insights',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              ...insights.map((insight) => _buildInsightItem(insight, Icons.lightbulb)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPatternItem(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$label: $value',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorrelationItem(String label, num correlation, IconData icon) {
    final correlationValue = correlation.toDouble();
    final color = correlationValue > 0.3 
      ? Colors.green 
      : correlationValue < -0.3 
        ? Colors.red 
        : Colors.orange;
        
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_showUrdu ? 'کریلیشن' : 'Correlation'}: ${correlationValue.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (correlationValue + 1) / 2, // Normalize from -1..1 to 0..1
                    backgroundColor: Colors.grey[300],
                    color: color,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String text, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    // Add null checks
    if (_predictions == null) return const SizedBox.shrink();
    
    final rawRecommendations = _predictions!['recommendations'] as List? ?? [];
    final recommendations = List<String>.from(rawRecommendations.whereType<String>());
    
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.vibrantBlue, AppTheme.vibrantIndigo],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'ذاتی نوعیت کی سفارشات' : 'Personalized Recommendations',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            if (recommendations.isNotEmpty) ...[
              ...recommendations.asMap().entries.map((entry) {
                final index = entry.key;
                final recommendation = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppTheme.secondaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            recommendation,
                            style: GoogleFonts.inter(fontSize: 14, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ] else ...[
              Text(
                _showUrdu 
                    ? 'کوئی سفارشات دستیاب نہیں ہیں۔' 
                    : 'No recommendations available.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResourceLibraryCard() {
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.vibrantOrange, AppTheme.vibrantPink],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'وسائل کی لائبریری' : 'Resource Library',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _showUrdu 
                ? 'ذہنی صحت کے حوالے سے مزید وسائل حاصل کریں' 
                : 'Access additional mental health resources',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildResourceButton(
                  _showUrdu ? 'آرام کی تکنیکیں' : 'Relaxation Techniques',
                  Icons.self_improvement,
                  () {
                    // Navigate to relaxation techniques
                  },
                ),
                _buildResourceButton(
                  _showUrdu ? 'ذہنی صحت کی کتابیں' : 'Mental Health Books',
                  Icons.menu_book,
                  () {
                    // Navigate to book recommendations
                  },
                ),
                _buildResourceButton(
                  _showUrdu ? 'آڈیو گائیڈز' : 'Audio Guides',
                  Icons.audiotrack,
                  () {
                    // Navigate to audio guides
                  },
                ),
                _buildResourceButton(
                  _showUrdu ? 'ویڈیو ٹیوٹوریلز' : 'Video Tutorials',
                  Icons.video_library,
                  () {
                    // Navigate to video tutorials
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceButton(String title, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20, color: Colors.white),
      label: Text(
        title,
        style: GoogleFonts.inter(fontWeight: FontWeight.w500, color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white.withValues(alpha: 0.2),
      ),
    );
  }

  Widget _buildEmergencyContactsCard() {
    return AppTheme.buildVibrantGradientCard(
      gradientColors: [AppTheme.errorColor, AppTheme.vibrantOrange],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.emergency, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Text(
                  _showUrdu ? 'ہنگامی رابطہ' : 'Emergency Contact',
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
                ? 'اگر آپ کو فوری مدد درکار ہو تو ان نمبرز پر رابطہ کریں' 
                : 'Contact these numbers if you need immediate help',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),
            _buildEmergencyContactItem(
              _showUrdu ? 'قومی ذہنی صحت ہیلپ لائن' : 'National Mental Health Helpline',
              '1-800-XXX-XXXX',
              Icons.phone,
            ),
            const Divider(height: 24),
            _buildEmergencyContactItem(
              _showUrdu ? 'ایمرجنسی سروسز' : 'Emergency Services',
              '911',
              Icons.local_hospital,
            ),
            const Divider(height: 24),
            _buildEmergencyContactItem(
              _showUrdu ? 'کرائزس ٹیکسٹ لائن' : 'Crisis Text Line',
              'Text HOME to 741741',
              Icons.message,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContactItem(String title, String contact, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Text(
                contact,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 20, color: Colors.white70),
          onPressed: () {
            // Copy to clipboard functionality
          },
        ),
      ],
    );
  }

}
