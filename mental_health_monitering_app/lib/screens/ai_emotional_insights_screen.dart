import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/pro_ai_service.dart';

class AIEmotionalInsightsScreen extends StatefulWidget {
  const AIEmotionalInsightsScreen({super.key});

  @override
  State<AIEmotionalInsightsScreen> createState() => _AIEmotionalInsightsScreenState();
}

class _AIEmotionalInsightsScreenState extends State<AIEmotionalInsightsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _isLoading = true;
  List<Map<String, dynamic>> _moodData = [];
  List<Map<String, dynamic>> _journalData = [];
  Map<String, dynamic> _aiInsights = {};
  bool _isAnalyzing = false;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  /// Safely extracts a mood value from dynamic data, handling various types
  int _getSafeMoodValue(dynamic moodValue) {
    if (moodValue is int) {
      return moodValue;
    } else if (moodValue is num) {
      return moodValue.toInt();
    } else if (moodValue is String) {
      // Handle case where value is stored as string
      final parsedValue = int.tryParse(moodValue);
      return parsedValue ?? 3; // Default to neutral if parsing fails
    }
    return 3; // Default to neutral
  }
  
  Future<void> _loadJournalData(String userId) async {
    try {
      final journalSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();
  
      setState(() {
        _journalData = journalSnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'content': data['content']?.toString() ?? '',
            'timestamp': (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
          };
        }).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error loading journal data: \$e'), backgroundColor: Colors.orange),
        );
      }
    }
  }
  
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
      
    try {
      final user = _auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User not authenticated'), backgroundColor: Colors.red),
          );
        }
        setState(() => _isLoading = false);
        return;
      }
  
      // Load mood data
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();
      
      setState(() {
        _moodData = moodSnapshot.docs.map((doc) {
          final data = doc.data();
          
          return {
            'mood': data['mood'] ?? 'Unknown',
            'value': _getSafeMoodValue(data['value']),
            'emoji': data['emoji'] ?? '😐',
            'timestamp': (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
            'notes': data['notes'] ?? '',
          };
        }).toList();
      });
      
      // Load journal data using dedicated method
      await _loadJournalData(user.uid);
      
      // Generate AI insights
      _generateAIInsights();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error loading data: \$e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  
  Future<void> _generateAIInsights() async {
    if (_moodData.isEmpty && _journalData.isEmpty) return;
  
    setState(() => _isAnalyzing = true);
  
    try {
      // Use mood notes and journal entries for comprehensive analysis
      final moodNotes = _moodData.map((m) => m['notes'] ?? '').toList();
      final journalContents = _journalData.map((j) => j['content']?.toString() ?? '').toList();
      final allText = (moodNotes + journalContents).join(' ');
  
      // Get AI insights using ProAIService for more sophisticated analysis
      final sentimentAnalysis = await ProAIService.analyzeSentiment(allText);
      final moodPattern = _analyzeMoodPatterns(_moodData);
      final triggers = _identifyTriggers(_journalData); // Use journal data to identify triggers
      final recommendations = _generateRecommendations(_moodData, sentimentAnalysis);
  
      final insights = {
        'patterns': moodPattern,
        'triggers': triggers,
        'recommendations': recommendations,
        'sentiment': sentimentAnalysis,
        'detailedAnalysis': await _generateDetailedEmotionalAnalysis(),
      };
  
      setState(() {
        _aiInsights = insights;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() => _isAnalyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error generating insights: \$e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  
  // Generate detailed emotional analysis using ProAIService
  Future<Map<String, dynamic>> _generateDetailedEmotionalAnalysis() async {
    try {
      final moodNotes = _moodData.map((m) => m['notes'] ?? '').join(' ');
      final journalContents = _journalData.map((j) => j['content']?.toString() ?? '').join(' ');
      final allText = '$moodNotes $journalContents';
  
      if (allText.trim().isEmpty) {
        return {
          'emotionalInsights': 'No text data available for emotional analysis',
          'trends': 'Insufficient data to identify trends',
          'predictions': 'Not enough data for mood predictions',
        };
      }
  
      // Use ProAIService for advanced emotional analysis
      final emotionAnalysis = await ProAIService.predictEmotion(allText);
      final personalizedInsights = await ProAIService.generatePersonalizedInsights(
        _moodData,
        _journalData,
        [], // sleep data
        [], // activity data
      );
  
      return {
        'emotionalInsights': emotionAnalysis['insights'],
        'predominantEmotion': emotionAnalysis['predictedEmotion'],
        'emotionalTrends': personalizedInsights['summary'],
        'confidence': emotionAnalysis['confidence'],
        'copingStrategies': emotionAnalysis['copingStrategies'],
      };
    } catch (e) {
      return {
        'emotionalInsights': 'Unable to generate detailed emotional analysis',
        'trends': 'Analysis failed',
        'predictions': 'Could not make predictions',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AI Emotional Insights',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AI Analysis Status
                  if (_isAnalyzing) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          const CircularProgressIndicator(strokeWidth: 2),
                          const SizedBox(width: 12),
                          Text(
                            'AI is analyzing your emotional patterns...',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Overall Mood Summary
                  _buildSummaryCard(),

                  const SizedBox(height: 20),

                  // AI Insights Section
                  _buildAIInsightsCard(),

                  const SizedBox(height: 20),

                  // Mood Trends Chart
                  _buildMoodTrendsChart(),

                  const SizedBox(height: 20),

                  // Recommendations
                  _buildRecommendationsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard() {
    if (_moodData.isEmpty && _journalData.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.sentiment_very_satisfied_outlined, size: 48, color: Colors.purple),
            const SizedBox(height: 12),
            Text(
              'No emotional data available yet',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Start tracking your mood and journaling to receive personalized AI insights',
              style: GoogleFonts.inter(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Calculate average mood from available data
    double avgMood = 3.0;
    String moodText = _getMoodText(3);
    if (_moodData.isNotEmpty) {
      avgMood = _moodData.fold<double>(0, (sum, item) {
        final value = _getSafeMoodValue(item['value']);
        return sum + value.toDouble();
      }) / _moodData.length;
      moodText = _getMoodText(avgMood.round());
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_getMoodColor(avgMood.round()), _getMoodColor(avgMood.round()).withValues(alpha: 0.7)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _getMoodColor(avgMood.round()).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overall Emotional State',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                moodText,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '\${avgMood.toStringAsFixed(1)}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Based on \${_moodData.length} mood entries and \${_journalData.length} journal entries',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightsCard() {
    if (_aiInsights.isEmpty) {
      return Container();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.purple, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'AI-Powered Insights',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_aiInsights['patterns'] != null)
            _buildInsightItem('Patterns Detected', _aiInsights['patterns']),
          if (_aiInsights['triggers'] != null)
            _buildInsightItem('Potential Triggers', _aiInsights['triggers']),
          if (_aiInsights['recommendations'] != null)
            _buildInsightItem('AI Recommendations', _aiInsights['recommendations']),
          if (_aiInsights['detailedAnalysis'] != null) ...[
            const SizedBox(height: 16),
            Text(
              'Emotional Analysis',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_aiInsights['detailedAnalysis']?['predominantEmotion'] != null) ...[
                    Text(
                      'Predominant Emotion: ${_aiInsights['detailedAnalysis']?['predominantEmotion'] as String? ?? 'Not available'}',
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (_aiInsights['detailedAnalysis']['emotionalInsights'] != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _aiInsights['detailedAnalysis']['emotionalInsights'].toString(),
                      style: GoogleFonts.inter(fontSize: 14),
                    ),
                  ],
                  if (_aiInsights['detailedAnalysis']['copingStrategies'] != null &&
                      _aiInsights['detailedAnalysis']['copingStrategies'] is List) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Coping Strategies:',
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    ..._aiInsights['detailedAnalysis']['copingStrategies'].take(3).map((strategy) =>
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontSize: 14)),
                            Expanded(
                              child: Text(
                                strategy.toString(),
                                style: GoogleFonts.inter(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).toList(),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInsightItem(String title, dynamic content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              content is List ? content.join('\n• ') : (content?.toString() ?? 'No data available'),
              style: GoogleFonts.inter(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodTrendsChart() {
    if (_moodData.length < 2) return Container();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mood Trends Over Time',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: true),
                minX: 0,
                maxX: (_moodData.length - 1).toDouble(),
                minY: 0,
                maxY: 6,
                lineBarsData: [
                  LineChartBarData(
                    spots: _moodData.asMap().entries.map((entry) {
                      final moodValue = _getSafeMoodValue(entry.value['value']);
                      // Convert moodValue to numeric if it's a string
                      double numericMoodValue;
                      if (entry.value['value'] is String) {
                        // Convert mood label to numeric value
                        final moodStr = entry.value['value'].toString().toLowerCase();
                        switch (moodStr) {
                          case 'very sad':
                          case 'verysad':
                            numericMoodValue = 1.0;
                            break;
                          case 'sad':
                            numericMoodValue = 2.0;
                            break;
                          case 'neutral':
                          case 'average':
                            numericMoodValue = 3.0;
                            break;
                          case 'happy':
                            numericMoodValue = 4.0;
                            break;
                          case 'very happy':
                          case 'veryhappy':
                            numericMoodValue = 5.0;
                            break;
                          default:
                            numericMoodValue = 3.0; // Default to neutral
                            break;
                        }
                      } else {
                        numericMoodValue = moodValue.toDouble();
                      }
                      return FlSpot(entry.key.toDouble(), numericMoodValue);
                    }).toList(),
                    isCurved: true,
                    color: Colors.purple,
                    barWidth: 3,
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.purple.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    final recommendations = [
      '📝 Keep journaling regularly to track emotional patterns',
      '📊 Log your mood at consistent times for better insights',
      '🌱 Practice gratitude exercises to boost positive emotions',
      '🧘 Try mindfulness meditation for emotional regulation',
      '👥 Connect with supportive friends or family members',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.green, size: 24),
              const SizedBox(width: 12),
              Text(
                'Wellness Recommendations',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...recommendations.map((rec) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec,
                        style: GoogleFonts.inter(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  String _getMoodText(int? moodValue) {
    final actualValue = moodValue ?? 3;
    switch (actualValue) {
      case 5: return 'Very Happy 😄';
      case 4: return 'Happy 😊';
      case 3: return 'Neutral 😐';
      case 2: return 'Sad 😔';
      case 1: return 'Very Sad 😢';
      default: return 'Unknown';
    }
  }

  Color _getMoodColor(int? moodValue) {
    final actualValue = moodValue ?? 3;
    switch (actualValue) {
      case 5: return Colors.green;
      case 4: return Colors.lightGreen;
      case 3: return Colors.purple;
      case 2: return Colors.blue;
      case 1: return Colors.indigo;
      default: return Colors.grey;
    }
  }

  // Helper method to analyze mood patterns
  String _analyzeMoodPatterns(List<Map<String, dynamic>> moodData) {
    if (moodData.isEmpty) return 'Not enough data to analyze patterns';
    
    // Calculate average mood
    final avgMood = moodData.fold<double>(0, (sum, item) {
      final value = _getSafeMoodValue(item['value']);
      return sum + value.toDouble();
    }) / moodData.length;
    
    // Find most common mood
    final moodCounts = <int, int>{};
    for (var entry in moodData) {
      final mood = _getSafeMoodValue(entry['value']);
      moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
    }
    
    if (moodCounts.isEmpty) return 'Not enough data to analyze patterns';
    
    // Check for trends
    String trend = 'stable';
    if (moodData.length > 5) {
      final recentAvg = moodData.take(5).fold<double>(0, (sum, item) {
        final value = _getSafeMoodValue(item['value']);
        return sum + value.toDouble();
      }) / 5;
      
      final olderAvg = moodData.skip(5).take(5).fold<double>(0, (sum, item) {
        final value = _getSafeMoodValue(item['value']);
        return sum + value.toDouble();
      }) / 5;
      
      if ((recentAvg - olderAvg).abs() > 0.5) {
        trend = recentAvg > olderAvg ? 'improving' : 'declining';
      }
    }
    
    // Explicitly use variables to satisfy linter
    final avgMoodUsed = avgMood.toStringAsFixed(1);
    final trendUsed = trend;
    
    return 'Average mood: \\$avgMoodUsed, '
           'Most common: \\${_getMoodText(moodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key)}, '
           'Trend: \\$trendUsed';
  }

  // Helper method to generate recommendations
  List<String> _generateRecommendations(List<Map<String, dynamic>> moodData, Map<String, dynamic>? sentiment) {
    final recommendations = <String>[];
    
    if (moodData.isEmpty) {
      recommendations.add('Start tracking your mood daily for better insights');
      return recommendations;
    }
    
    // Calculate average mood
    final avgMood = moodData.fold<double>(0, (sum, item) {
      final value = _getSafeMoodValue(item['value']);
      return sum + value.toDouble();
    }) / moodData.length;
    
    if (avgMood < 3) {
      recommendations.add('Consider reaching out to a mental health professional');
      recommendations.add('Try practicing gratitude exercises to boost positive emotions');
    } else if (avgMood > 4) {
      recommendations.add('Maintain your positive habits and routines');
      recommendations.add('Share your positive energy with others');
    }
    
    // Check consistency
    if (moodData.length > 10) {
      final variance = _calculateVariance(moodData.map((m) {
        return _getSafeMoodValue(m['value']);
      }).toList(), avgMood);
      if (variance > 1.5) {
        recommendations.add('Your mood varies significantly - consider stress management techniques');
      }
    }
    
    recommendations.add('Continue regular mood tracking for better pattern recognition');
    recommendations.add('Practice mindfulness meditation for emotional regulation');
    
    return recommendations;
  }

  // Helper method to identify triggers from journal entries
  String _identifyTriggers(List<Map<String, dynamic>> journalData) {
    if (journalData.isEmpty) return 'No journal entries to analyze for triggers';
    
    // Simple keyword-based trigger identification
    final negativeKeywords = ['stress', 'anxious', 'worried', 'tired', 'overwhelmed', 'frustrated'];
    final positiveKeywords = ['happy', 'joy', 'peaceful', 'relaxed', 'accomplished', 'grateful'];
    
    final negativeTriggers = <String>[];
    final positiveTriggers = <String>[];
    
    for (var entry in journalData.take(10)) {
      final content = (entry['content']?.toString() ?? '').toLowerCase();
      
      for (var keyword in negativeKeywords) {
        if (content.contains(keyword) && !negativeTriggers.contains(keyword)) {
          negativeTriggers.add(keyword);
        }
      }
      
      for (var keyword in positiveKeywords) {
        if (content.contains(keyword) && !positiveTriggers.contains(keyword)) {
          positiveTriggers.add(keyword);
        }
      }
    }
    
    if (negativeTriggers.isEmpty && positiveTriggers.isEmpty) {
      return 'No clear triggers identified from recent journal entries';
    }
    
    final result = StringBuffer();
    if (negativeTriggers.isNotEmpty) {
      result.write('Potential stress triggers: ${negativeTriggers.join(', ')}');
    }
    if (positiveTriggers.isNotEmpty) {
      if (result.isNotEmpty) result.write('. ');
      result.write('Positive associations: ${positiveTriggers.join(', ')}');
    }
    
    return result.toString();
  }

  // Helper method to calculate variance
  double _calculateVariance(List<int>? values, double mean) {
    if (values == null || values.isEmpty) return 0;
    
    double variance = 0;
    for (var value in values) {
      variance += (value - mean) * (value - mean);
    }
    
    return variance / values.length;
  }
}