import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/model_training_service.dart';

class AICrisisAssessmentScreen extends StatefulWidget {
  const AICrisisAssessmentScreen({super.key});

  @override
  State<AICrisisAssessmentScreen> createState() => _AICrisisAssessmentScreenState();
}

class _AICrisisAssessmentScreenState extends State<AICrisisAssessmentScreen> {
  final ModelTrainingService _modelService = ModelTrainingService();
  bool _isLoading = true;
  Map<String, dynamic>? _assessmentResult;
  List<Map<String, dynamic>> _userHistory = [];

  // Helper method to safely convert dynamic values to double
  double? _safeToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) {
      // Try to convert mood string to numeric value
      final normalized = value.toLowerCase().trim();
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
          return double.tryParse(normalized);
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadUserHistory();
  }

  Future<void> _loadUserHistory() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Load user's mood entries
        final moodSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('moodEntries')
            .orderBy('timestamp', descending: true)
            .limit(50)
            .get();

        final moodData = moodSnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'mood': _safeToDouble(data['mood']) ?? 3.0,
            'context': data['context'] ?? [],
            'sleep_hours': _safeToDouble(data['sleep_hours']) ?? 7.0,
            'activity_level': _safeToDouble(data['activity_level']) ?? 3.0,
            'social_interaction': _safeToDouble(data['social_interaction']) ?? 3.0,
            'stress_level': _safeToDouble(data['stress_level']) ?? 3.0,
            'timestamp': data['timestamp'],
          };
        }).toList();

        // Just use mood data since journal is removed
        final combinedData = moodData;
        combinedData.sort((a, b) {
          final timestampA = a['timestamp'] as Timestamp?;
          final timestampB = b['timestamp'] as Timestamp?;
          if (timestampA == null) return 1;
          if (timestampB == null) return -1;
          return timestampB.compareTo(timestampA);
        });

        setState(() {
          _userHistory = combinedData.take(50).toList();
          _isLoading = false;
        });

        // Perform AI assessment using trained models
        await _performAIAssessment();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error loading user history: $e');
    }
  }

  Future<void> _performAIAssessment() async {
    try {
      // Use the ModelTrainingService to perform crisis risk assessment
      final result = await _modelService.assessCrisisRiskCustom(_userHistory);
      
      setState(() {
        _assessmentResult = result;
      });
    } catch (e) {
      debugPrint('Error performing AI assessment: $e');
      setState(() {
        _assessmentResult = {
          'risk_score': 0,
          'risk_level': 'low',
          'risk_factors': ['error_in_assessment'],
          'recommendations': ['Please consult with a mental health professional'],
          'confidence': 0.5,
        };
      });
    }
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
                color: isDarkMode ? Colors.red.shade900 : Colors.red.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.crisis_alert,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Crisis Assessment',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [Colors.red.shade900, Colors.grey.shade900]
                : [Colors.red.shade50, Colors.white],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Assessment Summary
                    Container(
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withValues(alpha: 0.3)
                                : Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.analytics,
                                  color: _getRiskColor(_assessmentResult?['risk_level'] ?? 'low'),
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'AI Crisis Assessment',
                                  style: GoogleFonts.inter(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Risk Level Display
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _getRiskBackgroundColor(_assessmentResult?['risk_level'] ?? 'low').withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _getRiskColor(_assessmentResult?['risk_level'] ?? 'low'),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Risk Level',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _getRiskColor(_assessmentResult?['risk_level'] ?? 'low'),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _formatRiskLevel(_assessmentResult?['risk_level'] ?? 'low'),
                                    style: GoogleFonts.inter(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: _getRiskColor(_assessmentResult?['risk_level'] ?? 'low'),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Score: ${(_assessmentResult?['risk_score'] ?? 0).toStringAsFixed(1)}/100',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Confidence Indicator
                            Row(
                              children: [
                                const Icon(
                                  Icons.psychology,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'AI Confidence: ${( (_assessmentResult?['confidence'] ?? 0.5) * 100 ).toStringAsFixed(1)}%',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Risk Factors
                    Container(
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withValues(alpha: 0.3)
                                : Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: _getRiskColor(_assessmentResult?['risk_level'] ?? 'low'),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Risk Factors',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_assessmentResult?['risk_factors'] != null)
                              ...(_assessmentResult!['risk_factors'] as List).map((factor) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: _getRiskColor(_assessmentResult?['risk_level'] ?? 'low'),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _formatRiskFactor(factor.toString()),
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              })
                            else
                              Text(
                                'No risk factors identified',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // AI Recommendations
                    Container(
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withValues(alpha: 0.3)
                                : Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.recommend,
                                  color: Colors.green,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'AI Recommendations',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_assessmentResult?['recommendations'] != null)
                              ...(_assessmentResult!['recommendations'] as List).map((rec) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            rec.toString(),
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              })
                            else
                              Text(
                                'No recommendations available',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Refresh Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _performAIAssessment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Refresh AI Assessment',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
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

  Color _getRiskBackgroundColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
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

  String _formatRiskLevel(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'critical':
        return 'Critical';
      case 'high':
        return 'High';
      case 'moderate':
        return 'Moderate';
      default:
        return 'Low';
    }
  }

  String _formatRiskFactor(String factor) {
    switch (factor) {
      case 'low_mood':
        return 'Low mood patterns detected';
      case 'poor_sleep':
        return 'Poor sleep patterns detected';
      case 'low_activity':
        return 'Low physical activity detected';
      case 'low_social':
        return 'Low social interaction detected';
      case 'error_in_assessment':
        return 'Error in assessment - please try again';
      default:
        return factor.split('_').map((word) => '${word[0].toUpperCase()}${word.substring(1)}').join(' ');
    }
  }
}