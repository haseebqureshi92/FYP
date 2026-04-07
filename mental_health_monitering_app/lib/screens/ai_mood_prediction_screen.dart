import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/model_training_service.dart';
import 'package:fl_chart/fl_chart.dart';

class AIMoodPredictionScreen extends StatefulWidget {
  const AIMoodPredictionScreen({super.key});

  @override
  State<AIMoodPredictionScreen> createState() => _AIMoodPredictionScreenState();
}

class _AIMoodPredictionScreenState extends State<AIMoodPredictionScreen> {
  final ModelTrainingService _modelService = ModelTrainingService();
  bool _isLoading = true;
  double _predictedMood = 3.0;
  String _predictionStatus = 'Calculating prediction...';
  List<Map<String, dynamic>> _moodHistory = [];
  List<Map<String, dynamic>> _predictions = [];

  @override
  void initState() {
    super.initState();
    _loadMoodHistory();
  }

  Future<void> _loadMoodHistory() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('moodEntries')
            .orderBy('timestamp', descending: true)
            .limit(30)
            .get();

        final moodData = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'mood': data['mood']?.toDouble() ?? 3.0,
            'context': data['context'] ?? [],
            'timestamp': data['timestamp'],
            'notes': data['notes'] ?? '',
          };
        }).toList();

        setState(() {
          _moodHistory = moodData.reversed.toList();
          _isLoading = false;
        });

        await _predictMood();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _predictionStatus = 'Error loading data: $e';
      });
      debugPrint('Error loading mood history: $e');
    }
  }

  Future<void> _predictMood() async {
    if (_moodHistory.isEmpty) return;

    try {
      // Use the ModelTrainingService to predict mood using trained models
      final result = await _modelService.predictMoodCustom(_moodHistory);
      
      setState(() {
        _predictedMood = result['predicted_mood'] ?? 3.0;
        _predictionStatus = result['trend'] ?? 'calculated';
      });

      // Generate future predictions
      _generatePredictions();
    } catch (e) {
      setState(() {
        _predictedMood = 3.0;
        _predictionStatus = 'Prediction error: $e';
      });
      debugPrint('Error predicting mood: $e');
    }
  }

  void _generatePredictions() {
    final predictions = <Map<String, dynamic>>[];
    final now = DateTime.now();
    
    // Generate next 7 days of predictions based on trend
    for (int i = 1; i <= 7; i++) {
      final futureDate = now.add(Duration(days: i));
      final predictionValue = _predictedMood + (i * 0.1); // Simple trend simulation
      
      predictions.add({
        'date': futureDate,
        'mood': predictionValue.clamp(1.0, 5.0),
      });
    }

    setState(() {
      _predictions = predictions;
    });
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
                color: isDarkMode ? Colors.blue.shade900 : Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology,
                color: Colors.blue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Mood Prediction',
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
                ? [Colors.blue.shade900, Colors.grey.shade900]
                : [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : SingleChildScrollView(  // Added SingleChildScrollView to prevent overflow
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Prediction Summary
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
                                    Icons.auto_graph,
                                    color: Colors.blue,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'AI Mood Prediction',
                                    style: GoogleFonts.inter(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Predicted Mood Display
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.blue,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'Predicted Mood',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _predictedMood.toStringAsFixed(1),
                                      style: GoogleFonts.inter(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: _getMoodColor(_predictedMood),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _getMoodLabel(_predictedMood),
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Prediction Status
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.info,
                                      color: Colors.blue,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _predictionStatus,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
                                    color: Colors.green,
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
                                              value.toInt().toString(),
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
                                    maxX: _moodHistory.isNotEmpty ? _moodHistory.length.toDouble() - 1 : 0,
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

                      // Future Predictions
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
                                    Icons.calendar_month,
                                    color: Colors.purple,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Future Predictions',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (_predictions.isNotEmpty)
                                ..._predictions.map((prediction) {
                                  final date = prediction['date'] as DateTime;
                                  final mood = prediction['mood'] as double;
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: _getMoodColor(mood),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${date.day}/${date.month}',
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            mood.toStringAsFixed(1),
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: _getMoodColor(mood),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _getMoodLabel(mood),
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: isDarkMode ? Colors.white60 : Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                })
                              else
                                Text(
                                  'No predictions available',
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
                          onPressed: _predictMood,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Refresh AI Prediction',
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

  Color _getMoodColor(double mood) {
    if (mood >= 4.0) {
      return Colors.green;
    } else if (mood >= 3.0) {
      return Colors.blue;
    } else if (mood >= 2.0) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String _getMoodLabel(double mood) {
    if (mood >= 4.0) {
      return 'Positive';
    } else if (mood >= 3.0) {
      return 'Neutral';
    } else if (mood >= 2.0) {
      return 'Low';
    } else {
      return 'Very Low';
    }
  }

  SideTitles get _bottomTitles => SideTitles(
        showTitles: true,
        reservedSize: 30,
        interval: 5,
        getTitlesWidget: (value, _) {
          if (_moodHistory.isEmpty) return const Text('');
          
          final index = value.toInt();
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