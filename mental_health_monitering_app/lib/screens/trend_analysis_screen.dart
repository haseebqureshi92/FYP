import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class TrendAnalysisScreen extends StatefulWidget {
  final bool isUrdu;

  const TrendAnalysisScreen({super.key, this.isUrdu = false});

  @override
  State<TrendAnalysisScreen> createState() => _TrendAnalysisScreenState();
}

class _TrendAnalysisScreenState extends State<TrendAnalysisScreen> {
  final List<Map<String, dynamic>> _moodData = [];
  final List<Map<String, dynamic>> _activityData = [];
  final List<String> _timeRanges = ['week', 'month', 'year'];
  final List<Map<String, dynamic>> _journalData = [];
  String _selectedTimeRange = 'week';
  bool _isLoading = true;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadTrendData();
  }

  Future<void> _loadTrendData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Fetch mood data
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('mood_entries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final moodDataList = <Map<String, dynamic>>[];
      for (final doc in moodSnapshot.docs) {
        final data = doc.data();
        moodDataList.add({
          'timestamp': (data['timestamp'] as Timestamp).toDate(),
          'value': (data['mood_rating'] as num?)?.toDouble() ?? 0,
          'context': data['context'] as String? ?? '',
        });
      }
      moodDataList.sort((a, b) => a['timestamp'].compareTo(b['timestamp']));

      // Fetch journal data
      final journalSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journal_entries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final journalDataList = <Map<String, dynamic>>[];
      for (final doc in journalSnapshot.docs) {
        final data = doc.data();
        journalDataList.add({
          'timestamp': (data['timestamp'] as Timestamp).toDate(),
          'entry': data['content'] as String? ?? '',
          'sentiment': data['sentiment'] as String? ?? 'neutral',
          'sentimentScore': _getSentimentScore(data['sentiment'] as String? ?? 'neutral'),
        });
      }
      journalDataList.sort((a, b) => a['timestamp'].compareTo(b['timestamp']));

      // Fetch activity data
      final activitySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final activityDataList = <Map<String, dynamic>>[];
      for (final doc in activitySnapshot.docs) {
        final data = doc.data();
        activityDataList.add({
          'timestamp': (data['timestamp'] as Timestamp).toDate(),
          'activity': data['type'] as String? ?? 'general',
          'duration': (data['duration'] as num?)?.toInt() ?? 0,
        });
      }
      activityDataList.sort((a, b) => a['timestamp'].compareTo(b['timestamp']));

      setState(() {
        _moodData.clear();
        _moodData.addAll(moodDataList);
        _journalData.clear();
        _journalData.addAll(journalDataList);
        _activityData.clear();
        _activityData.addAll(activityDataList);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading trend data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onTimeRangeChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedTimeRange = value;
        _isLoading = true;
      });
      _loadTrendData();
    }
  }

  // Mood trend line chart
  Widget _buildMoodTrendChart() {
    final filteredMoodData = _filterDataByTimeRange(_moodData);
    
    if (filteredMoodData.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Text(
            'No mood data available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            verticalInterval: 1,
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
                getTitlesWidget: (value, meta) {
                  if (filteredMoodData.length > value.toInt()) {
                    final index = value.toInt();
                    if (index >= 0 && index < filteredMoodData.length) {
                      final date = filteredMoodData[index]['timestamp'];
                      String label = DateFormat('MM/dd').format(date);
                      // Show only every nth label to avoid crowding
                      if (index % (filteredMoodData.length ~/ 5 + 1) == 0) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            label,
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        );
                      }
                    }
                  }
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: const Text(''),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      value.toInt().toString(),
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  );
                },
                interval: 1,
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey.shade300),
          ),
          minX: 0,
          maxX: filteredMoodData.length.toDouble() - 1,
          minY: 0,
          maxY: 5,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                filteredMoodData.length,
                (index) => FlSpot(
                  index.toDouble(),
                  filteredMoodData[index]['value'].toDouble(),
                ),
              ),
              isCurved: true,
              color: Colors.purple,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(
                show: true,
              ),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.purple.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sentiment trend chart
  Widget _buildSentimentTrendChart() {
    final filteredJournalData = _filterDataByTimeRange(_journalData);
    
    if (filteredJournalData.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Text(
            'No journal data available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 0.5,
            verticalInterval: 0.2,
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
                getTitlesWidget: (value, meta) {
                  if (filteredJournalData.length > value.toInt()) {
                    final index = value.toInt();
                    if (index >= 0 && index < filteredJournalData.length) {
                      final date = filteredJournalData[index]['timestamp'];
                      String label = DateFormat('MM/dd').format(date);
                      // Show only every nth label to avoid crowding
                      if (index % (filteredJournalData.length ~/ 5 + 1) == 0) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            label,
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        );
                      }
                    }
                  }
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: const Text(''),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      '${(value * 100).round()}%',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  );
                },
                interval: 0.2,
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey.shade300),
          ),
          minX: 0,
          maxX: filteredJournalData.length.toDouble() - 1,
          minY: 0,
          maxY: 1,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                filteredJournalData.length,
                (index) => FlSpot(
                  index.toDouble(),
                  filteredJournalData[index]['sentimentScore'].toDouble(),
                ),
              ),
              isCurved: true,
              color: Colors.blue,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(
                show: true,
              ),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mood distribution pie chart
  Widget _buildMoodDistributionChart() {
    final filteredMoodData = _filterDataByTimeRange(_moodData);
    
    if (filteredMoodData.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Text(
            'No mood data available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // Count mood values
    Map<int, int> moodCounts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (var mood in filteredMoodData) {
      int value = mood['value'];
      moodCounts[value] = (moodCounts[value] ?? 0) + 1;
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: moodCounts[1]?.toDouble() ?? 0,
              color: Colors.red.shade400,
              title: '1',
              radius: 50,
              titleStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: moodCounts[2]?.toDouble() ?? 0,
              color: Colors.orange.shade400,
              title: '2',
              radius: 50,
              titleStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: moodCounts[3]?.toDouble() ?? 0,
              color: Colors.yellow.shade600,
              title: '3',
              radius: 50,
              titleStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: moodCounts[4]?.toDouble() ?? 0,
              color: Colors.lightGreen.shade400,
              title: '4',
              radius: 50,
              titleStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              value: moodCounts[5]?.toDouble() ?? 0,
              color: Colors.green.shade400,
              title: '5',
              radius: 50,
              titleStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
          centerSpaceRadius: 20,
          sectionsSpace: 2,
        ),
      ),
    );
  }

  // Statistics summary
  Widget _buildStatsSummary() {
    final filteredMoodData = _filterDataByTimeRange(_moodData);
    
    if (filteredMoodData.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Text(
          'No data available for statistics',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Calculate statistics
    double avgMood = 0;
    int positiveCount = 0;
    int negativeCount = 0;
    int totalCount = filteredMoodData.length;

    for (var mood in filteredMoodData) {
      avgMood += mood['value'];
      if (mood['value'] >= 4) positiveCount++;
      if (mood['value'] <= 2) negativeCount++;
    }
    avgMood /= totalCount;

    double positivePercentage = (positiveCount / totalCount) * 100;
    double negativePercentage = (negativeCount / totalCount) * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistics Summary',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard('Avg. Mood', avgMood.toStringAsFixed(1), Colors.purple),
              _buildStatCard('Positive', '${positivePercentage.toStringAsFixed(1)}%', Colors.green),
              _buildStatCard('Negative', '${negativePercentage.toStringAsFixed(1)}%', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return SizedBox(
      width: 80,
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Trend Analysis',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: DropdownButton<String>(
              value: _selectedTimeRange,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.purple),
              elevation: 16,
              style: GoogleFonts.inter(color: Colors.black87),
              underline: Container(height: 0),
              onChanged: _onTimeRangeChanged,
              items: _timeRanges.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () async {
                  _loadTrendData();
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stats summary
                      _buildStatsSummary(),
                      const SizedBox(height: 24),

                      // Mood trend chart
                      Text(
                        'Mood Trend',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildMoodTrendChart(),
                      const SizedBox(height: 24),

                      // Sentiment trend chart
                      Text(
                        'Sentiment Trend',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildSentimentTrendChart(),
                      const SizedBox(height: 24),

                      // Mood distribution
                      Text(
                        'Mood Distribution',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildMoodDistributionChart(),
                      const SizedBox(height: 24),

                      // Insights section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Insights',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _generateInsights(),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  String _generateInsights() {
    if (_moodData.isEmpty) {
      return 'No data available to generate insights. Start tracking your mood to see trends.';
    }

    double avgMood = 0;
    for (var mood in _moodData) {
      avgMood += mood['value'];
    }
    avgMood /= _moodData.length;

    String insight = '';
    if (avgMood >= 4) {
      insight = 'Your overall mood has been positive recently. Keep up the good work!';
    } else if (avgMood >= 3) {
      insight = 'Your mood has been relatively balanced. Consider activities that bring you joy.';
    } else {
      insight = 'Your mood has been on the lower side recently. Consider reaching out for support or engaging in self-care activities.';
    }

    // Check for trends
    if (_moodData.length >= 2) {
      double firstMood = _moodData[0]['value'].toDouble();
      double lastMood = _moodData[_moodData.length - 1]['value'].toDouble();
      
      if (lastMood > firstMood) {
        insight += ' There appears to be an improving trend in your mood.';
      } else if (lastMood < firstMood) {
        insight += ' There appears to be a declining trend in your mood.';
      } else {
        insight += ' Your mood has remained relatively stable.';
      }
    }

    return insight;
  }

  double _getSentimentScore(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return 0.8;
      case 'negative':
        return 0.2;
      case 'neutral':
      default:
        return 0.5;
    }
  }

  List<Map<String, dynamic>> _filterDataByTimeRange(List<Map<String, dynamic>> data) {
    final now = DateTime.now();
    final filteredData = <Map<String, dynamic>>[];

    for (final item in data) {
      final timestamp = item['timestamp'] as DateTime;
      bool includeItem = false;

      switch (_selectedTimeRange) {
        case 'week':
          includeItem = timestamp.isAfter(now.subtract(const Duration(days: 7)));
          break;
        case 'month':
          includeItem = timestamp.isAfter(now.subtract(const Duration(days: 30)));
          break;
        case 'year':
          includeItem = timestamp.isAfter(now.subtract(const Duration(days: 365)));
          break;
      }

      if (includeItem) {
        filteredData.add(item);
      }
    }

    return filteredData;
  }
}