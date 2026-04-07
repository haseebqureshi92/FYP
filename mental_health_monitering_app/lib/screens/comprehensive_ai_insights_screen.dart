import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/model_training_service.dart';
import 'package:fl_chart/fl_chart.dart';

class ComprehensiveAIInsightsScreen extends StatefulWidget {
  const ComprehensiveAIInsightsScreen({super.key});

  @override
  State<ComprehensiveAIInsightsScreen> createState() => _ComprehensiveAIInsightsScreenState();
}

class _ComprehensiveAIInsightsScreenState extends State<ComprehensiveAIInsightsScreen> {
  final ModelTrainingService _modelService = ModelTrainingService();
  bool _isLoading = true;
  Map<String, dynamic>? _insightsData;
  List<Map<String, dynamic>> _moodHistory = [];
  List<Map<String, dynamic>> _sentimentHistory = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Load mood history
        final moodSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('moodEntries')
            .orderBy('timestamp', descending: true)
            .limit(30)
            .get();

        final moodData = moodSnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'mood': data['mood']?.toDouble() ?? 3.0,
            'context': data['context'] ?? [],
            'timestamp': data['timestamp'],
          };
        }).toList();

        final sentimentData = <Map<String, dynamic>>[]; // Empty list since journal feature is removed

        setState(() {
          _moodHistory = moodData.reversed.toList();
          _sentimentHistory = sentimentData.reversed.toList();
          _isLoading = false;
        });

        // Generate AI insights using trained models
        await _generateAIInsights();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error loading data: $e');
    }
  }

  Future<void> _generateAIInsights() async {
    try {
      // Calculate mood statistics
      double avgMood = 0;
      if (_moodHistory.isNotEmpty) {
        avgMood = _moodHistory.map((entry) => entry['mood'] as double).reduce((a, b) => a + b) / _moodHistory.length;
      }

      // Calculate mood trend
      String moodTrend = 'stable';
      if (_moodHistory.length >= 2) {
        final recentMood = _moodHistory.last['mood'] as double;
        final previousMood = _moodHistory[_moodHistory.length - 2]['mood'] as double;
        if (recentMood > previousMood + 0.2) {
          moodTrend = 'improving';
        } else if (recentMood < previousMood - 0.2) {
          moodTrend = 'declining';
        }
      }

      // Calculate sentiment statistics
      double positiveCount = 0;
      double negativeCount = 0;
      for (var entry in _sentimentHistory) {
        final content = entry['content'] as String;
        // Use the ModelTrainingService to analyze sentiment
        final sentimentResult = await _modelService.predictSentiment(content);
        if (sentimentResult['sentiment'] == 'positive') {
          positiveCount++;
        } else if (sentimentResult['sentiment'] == 'negative') {
          negativeCount++;
        }
      }

      double sentimentScore = 0.5; // neutral by default
      if (_sentimentHistory.isNotEmpty) {
        sentimentScore = positiveCount / _sentimentHistory.length;
      }

      setState(() {
        _insightsData = {
          'averageMood': avgMood,
          'moodTrend': moodTrend,
          'sentimentScore': sentimentScore,
          'positiveEntries': positiveCount,
          'negativeEntries': negativeCount,
          'totalEntries': _sentimentHistory.length,
          'insightsGenerated': DateTime.now().toString(),
        };
      });
    } catch (e) {
      debugPrint('Error generating AI insights: $e');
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
                color: isDarkMode ? Colors.purple.shade900 : Colors.purple.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.purple,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Comprehensive AI Insights',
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
                ? [Colors.purple.shade900, Colors.grey.shade900]
                : [Colors.purple.shade50, Colors.white],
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
                      // AI Insights Summary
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
                                    Icons.insights,
                                    color: Colors.purple,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'AI Insights Summary',
                                    style: GoogleFonts.inter(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (_insightsData != null) ...[
                                // Average Mood
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.shade50.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.purple,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Positive Entries',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            // Using a temporary variable to avoid template literal issues
                                            _insightsData!['positiveEntries'] is num 
                                              ? (_insightsData!['positiveEntries'] as num).toInt().toString()
                                              : (_insightsData!['positiveEntries'] is String)
                                                  ? (int.tryParse(_insightsData!['positiveEntries']) ?? 0).toString()
                                                  : '0',
                                            style: GoogleFonts.inter(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: _getMoodTrendColor(_insightsData!['moodTrend']).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _getMoodTrendColor(_insightsData!['moodTrend']),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              _getMoodTrendIcon(_insightsData!['moodTrend']),
                                              color: _getMoodTrendColor(_insightsData!['moodTrend']),
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _formatMoodTrend(_insightsData!['moodTrend']),
                                              style: GoogleFonts.inter(
                                                fontSize: 12,
                                                color: _getMoodTrendColor(_insightsData!['moodTrend']),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Sentiment Analysis
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.green,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Sentiment Score',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.green,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            (_insightsData!['sentimentScore'] * 100).toStringAsFixed(0) + '%',
                                            style: GoogleFonts.inter(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        'Positive Entries: ${_getSafeIntValue(_insightsData!['positiveEntries'])}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Mood Trend Chart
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
                                    Icons.show_chart,
                                    color: Colors.blue,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Mood Trend',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 200,
                                child: LineChart(
                                  LineChartData(
                                    gridData: const FlGridData(show: true),
                                    titlesData: FlTitlesData(
                                      show: true,
                                      bottomTitles: AxisTitles(
                                        sideTitles: _bottomTitles,
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, _) {
                                            return Text(
                                              (_getSafeIntValue(value)).toString(),
                                              style: GoogleFonts.inter(
                                                fontSize: 10,
                                                color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                      topTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                    ),
                                    borderData: FlBorderData(
                                      show: true,
                                      border: Border.all(
                                        color: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300,
                                      ),
                                    ),
                                    minX: 0,
                                    maxX: _moodHistory.length.toDouble() - 1,
                                    minY: 1,
                                    maxY: 5,
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: List.generate(
                                          _moodHistory.length,
                                          (index) => FlSpot(
                                            index.toDouble(),
                                            _moodHistory[index]['mood']?.toDouble() ?? 3.0,
                                          ),
                                        ),
                                        isCurved: true,
                                        color: Colors.blue,
                                        barWidth: 3,
                                        isStrokeCapRound: true,
                                        dotData: const FlDotData(show: false),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          color: Colors.blue.withValues(alpha: 0.1),
                                        ),
                                      ),
                                    ],
                                  ),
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
                              const SizedBox(height: 16),
                              ..._generateRecommendations().map((rec) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50.withOpacity(0.3),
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
                                            rec,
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
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Refresh Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loadData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Refresh AI Insights',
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


  Color _getMoodTrendColor(String trend) {
    switch (trend) {
      case 'improving':
        return Colors.green;
      case 'declining':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getMoodTrendIcon(String trend) {
    switch (trend) {
      case 'improving':
        return Icons.trending_up;
      case 'declining':
        return Icons.trending_down;
      default:
        return Icons.trending_flat;
    }
  }

  String _formatMoodTrend(String trend) {
    switch (trend) {
      case 'improving':
        return 'Improving';
      case 'declining':
        return 'Declining';
      default:
        return 'Stable';
    }
  }

  /// Safely extracts an integer value from dynamic data, handling various types
  int _getSafeIntValue(dynamic value, {int defaultValue = 0}) {
    if (value is int) {
      return value;
    } else if (value is num) {
      return value.toInt();
    } else if (value is String) {
      // Try to parse string to integer
      final parsedValue = int.tryParse(value);
      return parsedValue ?? defaultValue; // Return default if parsing fails
    }
    return defaultValue; // Return default value
  }

  List<String> _generateRecommendations() {
    final recommendations = <String>[];

    if (_insightsData != null) {
      final avgMood = _insightsData!['averageMood'];
      final moodTrend = _insightsData!['moodTrend'];
      final sentimentScore = _insightsData!['sentimentScore'];

      if (avgMood < 3.0) {
        recommendations.add('Your average mood is low. Consider reaching out to a mental health professional.');
      } else if (avgMood > 4.0) {
        recommendations.add('Great! Your mood is consistently positive. Keep up the good habits.');
      }

      if (moodTrend == 'declining') {
        recommendations.add('Your mood trend is declining. Consider tracking potential triggers in your journal.');
      }

      if (sentimentScore < 0.5) {
        recommendations.add('Your journal entries show more negative sentiment. Practice gratitude exercises.');
      } else {
        recommendations.add('Your journal entries show positive sentiment. Keep expressing your thoughts.');
      }

      recommendations.add('Continue using the mood tracker to maintain awareness of your emotional patterns.');
      recommendations.add('Regular journaling helps AI models provide better insights over time.');
    }

    return recommendations.isEmpty 
        ? ['Keep tracking your mood and journaling for better AI insights.'] 
        : recommendations;
  }

  SideTitles get _bottomTitles => SideTitles(
        showTitles: true,
        reservedSize: 30,
        interval: 5,
        getTitlesWidget: (value, _) {
          if (_moodHistory.isEmpty) return const Text('');
          
          final index = _getSafeIntValue(value);
          if (index >= 0 && index < _moodHistory.length) {
            final timestamp = _moodHistory[index]['timestamp'] as Timestamp?;
            final date = timestamp != null ? timestamp.toDate() : DateTime.now();
            return Text(
              '${date.day}/${date.month}',
              style: GoogleFonts.inter(
                fontSize: 9,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.white70 
                    : Colors.grey.shade600,
              ),
            );
          }
          return const Text('');
        },
      );
}