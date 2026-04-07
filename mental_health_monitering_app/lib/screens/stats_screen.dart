import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  
  String _selectedPeriod = 'Weekly'; // Daily, Weekly, Monthly
  List<Map<String, dynamic>> _moodData = [];
  List<Map<String, dynamic>> _journalData = [];
  List<Map<String, dynamic>> _activityData = [];
  List<Map<String, dynamic>> _goalData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMoodData();
  }

  Future<void> _loadMoodData() async {
    setState(() => _isLoading = true);
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      DateTime startDate;
      final now = DateTime.now();

      switch (_selectedPeriod) {
        case 'Daily':
          startDate = DateTime(now.year, now.month, now.day);
          break;
        case 'Weekly':
          startDate = now.subtract(Duration(days: now.weekday - 1));
          startDate = DateTime(startDate.year, startDate.month, startDate.day);
          break;
        case 'Monthly':
          startDate = DateTime(now.year, now.month, 1);
          break;
        default:
          startDate = DateTime(now.year, now.month, now.day);
      }

      // Load mood data
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .orderBy('timestamp', descending: false)
          .get();

      final moodData = moodSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'date': (data['timestamp'] as Timestamp).toDate(),
          'mood': data['mood'] ?? 2,
          'notes': data['notes'] ?? '',
        };
      }).toList();

      // Load journal data
      final journalSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .orderBy('timestamp', descending: false)
          .get();

      final journalData = journalSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'date': (data['timestamp'] as Timestamp).toDate(),
          'content': data['content'] ?? '',
          'sentiment': data['sentiment'] ?? 'neutral',
        };
      }).toList();

      // Load activity data
      final activitySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .orderBy('timestamp', descending: false)
          .get();

      final activityData = activitySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'date': (data['timestamp'] as Timestamp).toDate(),
          'type': data['type'] ?? 'general',
          'duration': data['duration'] ?? 0,
        };
      }).toList();

      // Load goal data
      final goalSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('goals')
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .orderBy('createdAt', descending: false)
          .get();

      final goalData = goalSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'date': (data['createdAt'] as Timestamp).toDate(),
          'title': data['title'] ?? '',
          'progress': data['progress'] ?? 0,
          'completed': data['isCompleted'] ?? false,
        };
      }).toList();

      if (mounted) {
        setState(() {
          _moodData = moodData;
          _journalData = journalData;
          _activityData = activityData;
          _goalData = goalData;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading stats: $e');
      if (mounted) {
        setState(() {
          _moodData = [];
          _journalData = [];
          _activityData = [];
          _goalData = [];
          _isLoading = false;
        });
      }
    }
  }

  // Sample data generation preserved for future use
  // List<Map<String, dynamic>> _generateSampleData(DateTime start, DateTime end) {
  //   final List<Map<String, dynamic>> sampleData = [];
  //   final random = DateTime.now().millisecondsSinceEpoch % 100;
  //   
  //   int days = end.difference(start).inDays;
  //   if (days == 0) days = 1;
  //   if (days > 30) days = 30; // Limit for monthly view
  //
  //   for (int i = 0; i < days; i++) {
  //     final date = start.add(Duration(days: i));
  //     sampleData.add({
  //       'date': date,
  //       'mood': 2 + (random + i) % 3 - 1, // Mood values between 1-4
  //       'notes': 'Sample mood entry',
  //     });
  //   }
  //   return sampleData;
  // }

  void _changePeriod(String period) {
    setState(() {
      _selectedPeriod = period;
    });
    _loadMoodData();
  }

  List<FlSpot> _getChartSpots() {
    if (_moodData.isEmpty) return [];

    final spots = <FlSpot>[];
    for (int i = 0; i < _moodData.length; i++) {
      final moodValue = _moodData[i]['mood'];
      double moodDouble;
      if (moodValue is int) {
        moodDouble = moodValue.toDouble();
      } else if (moodValue is num) {
        moodDouble = moodValue.toDouble();
      } else if (moodValue is String) {
        // Convert mood string to numeric value
        final normalized = moodValue.toLowerCase().trim();
        switch (normalized) {
          case 'very sad':
          case 'verysad':
            moodDouble = 1.0;
            break;
          case 'sad':
            moodDouble = 2.0;
            break;
          case 'neutral':
          case 'average':
            moodDouble = 3.0;
            break;
          case 'happy':
            moodDouble = 4.0;
            break;
          case 'very happy':
          case 'veryhappy':
            moodDouble = 5.0;
            break;
          default:
            moodDouble = 3.0; // Default to neutral
        }
      } else {
        moodDouble = 3.0; // Default to neutral
      }
      spots.add(FlSpot(i.toDouble(), moodDouble));
    }
    return spots;
  }

  String _getXAxisLabel(int index) {
    if (index >= _moodData.length) return '';
    final date = _moodData[index]['date'] as DateTime;
    
    switch (_selectedPeriod) {
      case 'Daily':
        return DateFormat('HH:mm').format(date);
      case 'Weekly':
        return DateFormat('EEE').format(date);
      case 'Monthly':
        return DateFormat('d/M').format(date);
      default:
        return DateFormat('d/M').format(date);
    }
  }

  double _getAverageMood() {
    if (_moodData.isEmpty) return 0;
    final sum = _moodData.fold<double>(0, (sum, entry) {
      final moodValue = entry['mood'];
      if (moodValue is int) {
        return sum + moodValue.toDouble();
      } else if (moodValue is num) {
        return sum + moodValue.toDouble();
      } else if (moodValue is String) {
        // Convert mood string to numeric value
        final normalized = moodValue.toLowerCase().trim();
        switch (normalized) {
          case 'very sad':
          case 'verysad':
            return sum + 1.0;
          case 'sad':
            return sum + 2.0;
          case 'neutral':
          case 'average':
            return sum + 3.0;
          case 'happy':
            return sum + 4.0;
          case 'very happy':
          case 'veryhappy':
            return sum + 5.0;
          default:
            return sum + 3.0; // Default to neutral
        }
      } else {
        return sum + 3.0; // Default to neutral
      }
    });
    return sum / _moodData.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wellness Statistics'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Period Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ['Daily', 'Weekly', 'Monthly'].map((period) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton(
                            onPressed: () => _changePeriod(period),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedPeriod == period
                                  ? Colors.teal
                                  : Colors.grey.shade300,
                              foregroundColor: _selectedPeriod == period
                                  ? Colors.white
                                  : Colors.black87,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(period),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Stats Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Mood',
                          _getAverageMood().toStringAsFixed(1),
                          Icons.sentiment_satisfied,
                          Colors.teal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Journals',
                          _journalData.length.toString(),
                          Icons.book,
                          Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Activities',
                          _activityData.length.toString(),
                          Icons.directions_run,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Goals',
                          _getCompletedGoalsCount().toString(),
                          Icons.flag,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Mood Trend Chart
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_selectedPeriod Mood Trend',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 250,
                            child: _moodData.isEmpty
                                ? const Center(
                                    child: Text('No mood data available'),
                                  )
                                : LineChart(
                                    LineChartData(
                                      gridData: FlGridData(
                                        show: true,
                                        drawVerticalLine: false,
                                        horizontalInterval: 1,
                                        getDrawingHorizontalLine: (value) {
                                          return FlLine(
                                            color: Colors.grey.shade200,
                                            strokeWidth: 1,
                                          );
                                        },
                                      ),
                                      titlesData: FlTitlesData(
                                        show: true,
                                        rightTitles: const AxisTitles(
                                          sideTitles: SideTitles(showTitles: false),
                                        ),
                                        topTitles: const AxisTitles(
                                          sideTitles: SideTitles(showTitles: false),
                                        ),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 30,
                                            interval: (_moodData.length / 5).ceil().toDouble(),
                                            getTitlesWidget: (value, meta) {
                                              final index = value.toInt();
                                              if (index >= 0 && index < _moodData.length) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(top: 8),
                                                  child: Text(
                                                    _getXAxisLabel(index),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.grey.shade600,
                                                    ),
                                                  ),
                                                );
                                              }
                                              return const Text('');
                                            },
                                          ),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 40,
                                            interval: 1,
                                            getTitlesWidget: (value, meta) {
                                              return Text(
                                                value.toInt().toString(),
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey.shade600,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      borderData: FlBorderData(
                                        show: true,
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                          width: 1,
                                        ),
                                      ),
                                      minY: 0,
                                      maxY: 5,
                                      lineBarsData: [
                                        LineChartBarData(
                                          spots: _getChartSpots(),
                                          isCurved: true,
                                          color: Colors.teal,
                                          barWidth: 3,
                                          isStrokeCapRound: true,
                                          dotData: const FlDotData(show: true),
                                          belowBarData: BarAreaData(
                                            show: true,
                                            color: Colors.teal.withOpacity(0.1),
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
                  const SizedBox(height: 24),

                  // Additional Stats
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Activity Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildActivitySummary(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _getCompletedGoalsCount() {
    return _goalData.where((goal) => goal['completed'] == true).length;
  }

  Widget _buildActivitySummary() {
    if (_activityData.isEmpty) {
      return const Text('No activity data available');
    }

    // Calculate total duration
    int totalDuration = 0;
    Map<String, int> activityTypes = {};
    
    for (var activity in _activityData) {
      final type = activity['type'] as String;
      final duration = activity['duration'] as int;
      totalDuration += duration;
      
      activityTypes[type] = (activityTypes[type] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Total Activities: ${_activityData.length}',
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          'Total Duration: ${totalDuration}min',
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 8),
        const Text(
          'Activity Types:',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...activityTypes.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${entry.key}: ${entry.value} times',
              style: const TextStyle(fontSize: 12),
            ),
          );
        }),
      ],
    );
  }

  // Mood indicator widget preserved for future use
  // Widget _buildMoodIndicator(double mood) {
  //   final moodEmoji = mood < 1.5
  //       ? '😢'
  //       : mood < 2.5
  //           ? '🙁'
  //           : mood < 3.5
  //               ? '😐'
  //               : mood < 4.5
  //                   ? '🙂'
  //                   : '😄';
  //   return Text(
  //     moodEmoji,
  //     style: const TextStyle(fontSize: 32),
  //   );
  // }

  // Mood legend item widget preserved for future use
  // Widget _buildMoodLegendItem(int value, String label, String emoji) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 4),
  //     child: Row(
  //       children: [
  //         Text(emoji, style: const TextStyle(fontSize: 24)),
  //         const SizedBox(width: 12),
  //         Text(
  //           '$value - $label',
  //           style: const TextStyle(fontSize: 14),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}




