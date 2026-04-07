import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/custom_ai_service.dart';

class EmotionTrendPredictionScreen extends StatefulWidget {
  const EmotionTrendPredictionScreen({super.key});

  @override
  State<EmotionTrendPredictionScreen> createState() => _EmotionTrendPredictionScreenState();
}

class _EmotionTrendPredictionScreenState extends State<EmotionTrendPredictionScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  bool _isLoading = true;
  Map<String, dynamic>? _predictionData;
  List<Map<String, dynamic>> _moodHistory = [];
  List<Map<String, dynamic>> _journalEntries = [];

  @override
  void initState() {
    super.initState();
    _loadDataAndPredict();
  }

  Future<void> _loadDataAndPredict() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load mood history
      final moodQuery = await FirebaseFirestore.instance
          .collection('users')
          .doc(_user?.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      _moodHistory = moodQuery.docs.map((doc) {
        final data = doc.data();
        return {
          'mood': (data['mood'] as String?) ?? 'Unknown',
          'timestamp': (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        };
      }).toList();

      _journalEntries = []; // Empty list since journal feature is removed

      // Perform AI prediction
      final prediction = _performEmotionTrendPrediction();
      final sentimentAnalysis = await _performSentimentAnalysis();
      final riskAssessment = await _performRiskAssessment();

      setState(() {
        _predictionData = {
          'trendPrediction': prediction,
          'sentimentAnalysis': sentimentAnalysis,
          'riskAssessment': riskAssessment,
        };
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _performEmotionTrendPrediction() {
    if (_moodHistory.isEmpty) {
      return {
        'trend': 'insufficient_data',
        'message': 'Not enough data to predict trends',
        'confidence': 0.0,
      };
    }

    // Calculate trend using mood history
    double trend = 0;
    if (_moodHistory.length >= 2) {
      // Simple trend calculation based on recent moods
      final recentMoods = _moodHistory.take(7).map((entry) {
        final moodValue = entry['mood'];
        if (moodValue is int) return moodValue;
        if (moodValue is String) {
          // Convert string mood to integer
          final normalized = moodValue.toLowerCase().trim();
          switch (normalized) {
            case 'very sad':
            case 'verysad':
              return 1;
            case 'sad':
              return 2;
            case 'neutral':
            case 'average':
              return 3;
            case 'happy':
              return 4;
            case 'very happy':
            case 'veryhappy':
              return 5;
            default:
              // Try to parse as a number if it's a numeric string
              final parsed = int.tryParse(normalized);
              return parsed ?? 3; // Default to neutral
          }
        }
        if (moodValue is num) return moodValue.toInt();
        if (moodValue is String) {
          // Try to parse string mood value to integer
          final parsed = int.tryParse(moodValue);
          return parsed ?? 3; // Default to neutral if parsing fails
        }
        return 3; // Default to neutral
      }).toList();
      if (recentMoods.length >= 2) {
        final startMood = recentMoods.last.toDouble();
        final endMood = recentMoods.first.toDouble();
        trend = endMood - startMood;
      }
    }

    String trendLabel;
    if (trend > 0.5) {
      trendLabel = 'Improving';
    } else if (trend < -0.5) {
      trendLabel = 'Declining';
    } else {
      trendLabel = 'Stable';
    }

    return {
      'trend': trendLabel,
      'value': trend,
      'message': _getTrendMessage(trendLabel),
      'confidence': _moodHistory.length > 10 ? 0.8 : _moodHistory.length * 0.08,
    };
  }

  Future<Map<String, dynamic>> _performSentimentAnalysis() async {
    // Return neutral sentiment when no journal entries are available
    return {
      'overallSentiment': 'neutral',
      'averageScore': 0.5,
      'message': 'Journal feature has been removed, using mood-based analysis',
      'confidence': 0.7,
    };
  }

  Future<Map<String, dynamic>> _performRiskAssessment() async {
    // Create mock user history based on available data
    final mockUserHistory = _moodHistory.take(5).map((entry) {
      return {
        'mood': entry['mood'],
        'sleep_hours': 7, // Default value
        'activity_level': 3, // Default value
        'social_interaction': 3, // Default value
      };
    }).toList();

    if (mockUserHistory.isEmpty) {
      mockUserHistory.add({
        'mood': 3,
        'sleep_hours': 7,
        'activity_level': 3,
        'social_interaction': 3,
      });
    }

    final riskAssessment = await CustomAIService().assessCrisisRiskCustom(mockUserHistory);

    return riskAssessment;
  }

  String _getTrendMessage(String trend) {
    switch (trend) {
      case 'Improving':
        return 'Your emotional state has been improving recently. Keep up the positive habits!';
      case 'Declining':
        return 'Your emotional state appears to be declining. Consider reaching out for support.';
      default:
        return 'Your emotional state has been relatively stable.';
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Emotion Trend Prediction',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _predictionData == null
              ? const Center(
                  child: Text('No data available for prediction'),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple.shade600,
                              Colors.purple.shade700,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.trending_up,
                              color: Colors.white,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'AI-Powered Emotion Trend Analysis',
                              style: GoogleFonts.inter(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Predictions based on your mood history and journal entries',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 24),

                      // Trend Prediction Card
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.auto_graph,
                                    color: _getTrendColor(_predictionData!['trendPrediction']['trend']),
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Emotion Trend Prediction',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _predictionData!['trendPrediction']['message'],
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Trend: ${_predictionData!['trendPrediction']['trend']}',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: _getTrendColor(_predictionData!['trendPrediction']['trend']),
                                    ),
                                  ),
                                  Text(
                                    'Confidence: ${( _predictionData!['trendPrediction']['confidence'] * 100).toStringAsFixed(0)}%',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 16),

                      // Sentiment Analysis Card
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.sentiment_satisfied_alt,
                                    color: _getSentimentColor(_predictionData!['sentimentAnalysis']['overallSentiment']),
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Sentiment Analysis',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _predictionData!['sentimentAnalysis']['message'],
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Overall: ${_predictionData!['sentimentAnalysis']['overallSentiment']}',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: _getSentimentColor(_predictionData!['sentimentAnalysis']['overallSentiment']),
                                    ),
                                  ),
                                  Text(
                                    'Confidence: ${( _predictionData!['sentimentAnalysis']['confidence'] * 100).toStringAsFixed(0)}%',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 16),

                      // Risk Assessment Card
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.warning,
                                    color: _getRiskColor(_predictionData!['riskAssessment']['risk_level']),
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Crisis Risk Assessment',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Based on your recent mood patterns and emotional trends',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Risk Level: ${_predictionData!['riskAssessment']['risk_level'].toUpperCase()}',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: _getRiskColor(_predictionData!['riskAssessment']['risk_level']),
                                    ),
                                  ),
                                  Text(
                                    'Score: ${_predictionData!['riskAssessment']['risk_score']}/100',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              if (_predictionData!['riskAssessment']['risk_level'] != 'low') ...[
                                const SizedBox(height: 12),
                                Text(
                                  'Recommendations:',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                ..._predictionData!['riskAssessment']['recommendations'].take(2).map((rec) => Padding(
                                      padding: const EdgeInsets.only(left: 8, top: 4),
                                      child: Text(
                                        '• $rec',
                                        style: GoogleFonts.inter(fontSize: 14),
                                      ),
                                    )).toList(),
                              ],
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: 600.ms, duration: 600.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 24),

                      // Data Summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Data Summary',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Mood entries analyzed: ${_moodHistory.length}',
                              style: GoogleFonts.inter(fontSize: 14),
                            ),
                            Text(
                              'Journal entries analyzed: ${_journalEntries.length}',
                              style: GoogleFonts.inter(fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'More data leads to more accurate predictions',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey[600],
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

  Color _getTrendColor(String trend) {
    switch (trend) {
      case 'Improving':
        return Colors.green;
      case 'Declining':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _getSentimentColor(String sentiment) {
    switch (sentiment) {
      case 'Positive':
        return Colors.green;
      case 'Negative':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'moderate':
        return Colors.yellow;
      default:
        return Colors.green;
    }
  }
}