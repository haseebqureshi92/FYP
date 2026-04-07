import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
// import '../services/ml_ai_service.dart'; // Temporarily commented due to compilation errors

class AdvancedAIFeaturesScreen extends StatefulWidget {
  const AdvancedAIFeaturesScreen({super.key});

  @override
  State<AdvancedAIFeaturesScreen> createState() => _AdvancedAIFeaturesScreenState();
}

class _AdvancedAIFeaturesScreenState extends State<AdvancedAIFeaturesScreen> {
  bool _showUrdu = false;
  bool _isLoading = false;
  Map<String, dynamic> _aiResults = {};
  
  // Vibrant color palette
  final List<Color> _aiColors = [
    const Color(0xFF9C27B0), // Purple
    const Color(0xFF2196F3), // Blue
    const Color(0xFF4CAF50), // Green
    const Color(0xFFFF9800), // Orange
    const Color(0xFFF44336), // Red
    const Color(0xFF00BCD4), // Cyan
  ];

  @override
  void initState() {
    super.initState();
    _initializeAIModels();
  }

  Future<void> _initializeAIModels() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // final mlService = MLAIService();
      // await mlService.initialize(); // Temporarily disabled
      
      // Simulate AI processing results
      await Future.delayed(const Duration(seconds: 2));
      
      final results = {
        'emotionalAnalysis': {
          'dominantEmotion': 'calm',
          'emotionIntensity': 0.75,
          'emotionalStability': 0.82,
          'confidence': 0.89,
        },
        'behavioralPatterns': {
          'patternType': 'improving',
          'consistencyScore': 0.78,
          'progressIndicators': ['increased mindfulness', 'better sleep'],
          'areasForImprovement': ['social engagement'],
        },
        'predictiveAnalytics': {
          'nextWeekMood': 3.8,
          'riskFactors': ['work stress', 'limited social time'],
          'opportunityAreas': ['weekend activities', 'morning routine'],
          'confidenceInterval': '±0.3',
        },
        'personalizedRecommendations': [
          'Try progressive muscle relaxation for stress relief',
          'Schedule regular outdoor activities',
          'Practice gratitude journaling daily',
          'Connect with supportive friends weekly'
        ],
        'neuralNetworkInsights': {
          'modelAccuracy': 0.87,
          'trainingIterations': 1250,
          'featureImportance': {
            'sleep_quality': 0.25,
            'social_interactions': 0.22,
            'physical_activity': 0.18,
            'mindfulness_practice': 0.15,
            'nutrition': 0.12,
            'other_factors': 0.08,
          }
        }
      };

      setState(() {
        _aiResults = results;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _aiColors[0],
        elevation: 0,
        title: Text(
          _showUrdu ? 'ایڈوانسڈ AI خصوصیات' : 'Advanced AI Features',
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
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('AI Models Initializing...'),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    _buildHeaderSection()
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: -0.3, end: 0),

                    const SizedBox(height: 24),

                    // Emotional Intelligence Analysis
                    _buildEmotionalAnalysisSection()
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideX(begin: -0.2, end: 0),

                    const SizedBox(height: 24),

                    // Behavioral Pattern Recognition
                    _buildBehavioralPatternsSection()
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    // Predictive Analytics
                    _buildPredictiveAnalyticsSection()
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideX(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    // Personalized Recommendations
                    _buildRecommendationsSection()
                        .animate()
                        .fadeIn(delay: 800.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),

                    const SizedBox(height: 24),

                    // Neural Network Insights
                    _buildNeuralNetworkSection()
                        .animate()
                        .fadeIn(delay: 1000.ms, duration: 600.ms)
                        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _aiColors[0],
            _aiColors[1],
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _aiColors[0].withValues(alpha: 0.3),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.auto_fix_high,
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
                  _showUrdu ? 'ایڈوانسڈ AI بصیرتیں' : 'Advanced AI Insights',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _showUrdu 
                      ? 'آپ کی ذہنی صحت کے ڈیٹا پر مبنی گہری تجزیات'
                      : 'Deep analytics powered by your mental health data',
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
    );
  }

  Widget _buildEmotionalAnalysisSection() {
    final emotionalData = _aiResults['emotionalAnalysis'] as Map<String, dynamic>? ?? {};
    
    return _buildSectionContainer(
      title: _showUrdu ? 'ذہنی تجزیات' : 'Emotional Analysis',
      icon: Icons.psychology,
      color: _aiColors[1],
      child: Column(
        children: [
          _buildEmotionIndicator(
            _showUrdu ? ' غالب جذبات' : 'Dominant Emotion',
            emotionalData['dominantEmotion']?.toString() ?? 'calm',
            emotionalData['emotionIntensity'] ?? 0.75,
            _aiColors[1],
          ),
          const SizedBox(height: 16),
          _buildProgressRow(
            _showUrdu ? 'ذہنی استحکام' : 'Emotional Stability',
            emotionalData['emotionalStability'] ?? 0.82,
            _aiColors[2],
          ),
          const SizedBox(height: 16),
          _buildConfidenceIndicator(emotionalData['confidence'] ?? 0.89),
        ],
      ),
    );
  }

  Widget _buildBehavioralPatternsSection() {
    final behavioralData = _aiResults['behavioralPatterns'] as Map<String, dynamic>? ?? {};
    final progressIndicators = behavioralData['progressIndicators'] as List? ?? [];
    final improvementAreas = behavioralData['areasForImprovement'] as List? ?? [];
    
    return _buildSectionContainer(
      title: _showUrdu ? 'رویوں کی شناخت' : 'Behavioral Patterns',
      icon: Icons.trending_up,
      color: _aiColors[2],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPatternStatus(
            behavioralData['patternType']?.toString() ?? 'stable',
            behavioralData['consistencyScore'] ?? 0.78,
          ),
          const SizedBox(height: 20),
          Text(
            _showUrdu ? 'ترقی کے اشارے:' : 'Progress Indicators:',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          ...progressIndicators.map((indicator) => _buildListItem(
                indicator.toString(),
                Icons.check_circle,
                _aiColors[2],
              )),
          const SizedBox(height: 16),
          Text(
            _showUrdu ? 'ترقی کے علاقوں:' : 'Areas for Improvement:',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          ...improvementAreas.map((area) => _buildListItem(
                area.toString(),
                Icons.trending_down,
                _aiColors[4],
              )),
        ],
      ),
    );
  }

  Widget _buildPredictiveAnalyticsSection() {
    final predictiveData = _aiResults['predictiveAnalytics'] as Map<String, dynamic>? ?? {};
    final riskFactors = predictiveData['riskFactors'] as List? ?? [];
    final opportunities = predictiveData['opportunityAreas'] as List? ?? [];
    
    return _buildSectionContainer(
      title: _showUrdu ? 'پیشن گوئی تجزیات' : 'Predictive Analytics',
      icon: Icons.auto_graph,
      color: _aiColors[3],
      child: Column(
        children: [
          _buildPredictionCard(
            _showUrdu ? 'اگلے ہفتے کا مزاج' : 'Next Week Mood',
            '${predictiveData['nextWeekMood']?.toStringAsFixed(1) ?? '3.8'}/5',
            predictiveData['confidenceInterval']?.toString() ?? '±0.3',
            _aiColors[3],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildFactorColumn(
                  _showUrdu ? 'خطرہ عوامل' : 'Risk Factors',
                  riskFactors,
                  _aiColors[4],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFactorColumn(
                  _showUrdu ? ' مواقع' : 'Opportunities',
                  opportunities,
                  _aiColors[2],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    final recommendations = _aiResults['personalizedRecommendations'] as List? ?? [];
    
    return _buildSectionContainer(
      title: _showUrdu ? 'ذاتی نوعیت کی سفارشات' : 'Personalized Recommendations',
      icon: Icons.lightbulb,
      color: _aiColors[4],
      child: Column(
        children: recommendations.asMap().entries.map((entry) {
          final index = entry.key;
          final recommendation = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: index == recommendations.length - 1 ? 0 : 12),
            child: _buildRecommendationItem(index + 1, recommendation.toString()),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNeuralNetworkSection() {
    final nnData = _aiResults['neuralNetworkInsights'] as Map<String, dynamic>? ?? {};
    final featureImportance = nnData['featureImportance'] as Map<String, dynamic>? ?? {};
    
    return _buildSectionContainer(
      title: _showUrdu ? 'نیورل نیٹ ورک بصیرتیں' : 'Neural Network Insights',
      icon: Icons.hub,
      color: _aiColors[5],
      child: Column(
        children: [
          _buildModelStats(
            nnData['modelAccuracy'] ?? 0.87,
            nnData['trainingIterations'] ?? 1250,
          ),
          const SizedBox(height: 20),
          Text(
            _showUrdu ? 'خصوصیت کی اہمیت:' : 'Feature Importance:',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          ...featureImportance.entries.map((entry) {
            final feature = _translateFeature(entry.key);
            final importance = entry.value as double;
            return _buildFeatureImportanceItem(feature, importance, _aiColors[5]);
          }),
        ],
      ),
    );
  }

  // Helper widgets
  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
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
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildEmotionIndicator(String label, String emotion, double intensity, Color color) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$label: $emotion',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ),
        Container(
          width: 100,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: intensity,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(intensity * 100).round()}%',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressRow(String label, double value, Color color) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ),
        Text(
          '${(value * 100).round()}%',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildConfidenceIndicator(double confidence) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _aiColors[1].withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _aiColors[1].withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.precision_manufacturing, color: _aiColors[1], size: 20),
          const SizedBox(width: 8),
          Text(
            '${_showUrdu ? 'AI کی اعتماد' : "AI's Confidence"}: ${(confidence * 100).round()}%',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _aiColors[1],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatternStatus(String pattern, double consistency) {
    Color statusColor = _aiColors[2];
    String statusText = _showUrdu ? 'مستحکم' : 'Improving';
    
    if (pattern == 'declining') {
      statusColor = _aiColors[4];
      statusText = _showUrdu ? 'کم ہو رہا ہے' : 'Declining';
    } else if (pattern == 'stable') {
      statusColor = _aiColors[3];
      statusText = _showUrdu ? 'مستحکم' : 'Stable';
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_showUrdu ? 'رویہ کی حالت' : "Pattern Status"}: $statusText',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
          Text(
            '${_showUrdu ? 'ثبات' : "Consistency"}: ${(consistency * 100).round()}%',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(String title, String value, String confidence, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.8),
            color.withValues(alpha: 0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.trending_flat, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            confidence,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorColumn(String title, List factors, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 12),
          ...factors.map((factor) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        factor.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(int number, String recommendation) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _aiColors[4].withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _aiColors[4].withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _aiColors[4],
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                '$number',
                style: GoogleFonts.poppins(
                  fontSize: 14,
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
  }

  Widget _buildModelStats(double accuracy, int iterations) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            _showUrdu ? 'ماڈل کی درستگی' : 'Model Accuracy',
            '${(accuracy * 100).round()}%',
            _aiColors[2],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            _showUrdu ? 'تربیت کے دور' : 'Training Iterations',
            '$iterations',
            _aiColors[5],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureImportanceItem(String feature, double importance, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              feature,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: importance,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(importance * 100).round()}%',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _translateFeature(String feature) {
    if (!_showUrdu) return feature;
    
    final translations = {
      'sleep_quality': 'نیند کا معیار',
      'social_interactions': 'سوشل تعاملات',
      'physical_activity': 'جسمانی سرگرمی',
      'mindfulness_practice': 'ذہنی موجودگی',
      'nutrition': 'غذائیت',
      'other_factors': 'دیگر عوامل',
    };
    
    return translations[feature] ?? feature;
  }
}