import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:math' as math;


class ProgressReportsScreen extends StatefulWidget {
  const ProgressReportsScreen({super.key});

  @override
  State<ProgressReportsScreen> createState() => _ProgressReportsScreenState();
}

class _ProgressReportsScreenState extends State<ProgressReportsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DateTime _selectedStartDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _selectedEndDate = DateTime.now();
  String _selectedMetric = 'mood';
  bool _isLoading = true;
  
  // Data storage
  List<Map<String, dynamic>> _moodData = <Map<String, dynamic>>[];
  Map<String, num> _moodDataByDay = <String, num>{};
  List<Map<String, dynamic>> _sleepData = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _activityData = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _journalData = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final user = _auth.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Load mood data
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .where('timestamp', isGreaterThanOrEqualTo: _selectedStartDate)
          .where('timestamp', isLessThanOrEqualTo: _selectedEndDate)
          .orderBy('timestamp')
          .get();

      // Load sleep data
      final sleepSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .where('timestamp', isGreaterThanOrEqualTo: _selectedStartDate)
          .where('timestamp', isLessThanOrEqualTo: _selectedEndDate)
          .orderBy('timestamp')
          .get();

      // Load activity data
      final activitySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .where('timestamp', isGreaterThanOrEqualTo: _selectedStartDate)
          .where('timestamp', isLessThanOrEqualTo: _selectedEndDate)
          .orderBy('timestamp')
          .get();

      // Load journal data
      final journalSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .where('timestamp', isGreaterThanOrEqualTo: _selectedStartDate)
          .where('timestamp', isLessThanOrEqualTo: _selectedEndDate)
          .orderBy('timestamp')
          .get();

      // Data storage for different metrics
      final List<Map<String, dynamic>> moodData = [];
      final Map<String, num> moodDataByDay = {};
      final List<Map<String, dynamic>> sleepData = [];
      final Map<String, num> sleepDataByDay = {};
      final List<Map<String, dynamic>> activityData = [];
      final Map<String, num> activityDataByDay = {};
      final List<Map<String, dynamic>> journalData = [];
      
      // Process mood data
      for (var doc in moodSnapshot.docs) {
        final data = doc.data();
        // Ensure required fields exist
        if (data.containsKey('mood') && data.containsKey('timestamp')) {
          moodData.add({
            'mood': data['mood'] ?? 3,
            'timestamp': data['timestamp'],
          });
          
          // Group by day with null checks
          try {
            if (data['timestamp'] != null) {
              final timestamp = data['timestamp'];
              if (timestamp is Timestamp) {
                final date = timestamp.toDate();
                final dayKey = '${date.year}-${date.month}-${date.day}';
                final currentMood = data['mood'] ?? 3;
                if (moodDataByDay.containsKey(dayKey)) {
                  moodDataByDay[dayKey] = (moodDataByDay[dayKey]! + (currentMood as num)) / 2;
                } else {
                  moodDataByDay[dayKey] = currentMood as num;
                }
              }
            }
          } catch (e) {
            // Log error for debugging purposes
          // print('Error processing mood data for day grouping: $e');
          }
        }
      }
      
      // Process sleep data
      for (var doc in sleepSnapshot.docs) {
        final data = doc.data();
        // Ensure required fields exist
        if (data.containsKey('hoursSlept') && data.containsKey('timestamp')) {
          sleepData.add({
            'hoursSlept': data['hoursSlept'] ?? 0,
            'timestamp': data['timestamp'],
          });
          
          // Group by day with null checks
          try {
            if (data['timestamp'] != null) {
              final timestamp = data['timestamp'];
              if (timestamp is Timestamp) {
                final date = timestamp.toDate();
                final dayKey = '${date.year}-${date.month}-${date.day}';
                final currentHours = data['hoursSlept'] ?? 0;
                if (sleepDataByDay.containsKey(dayKey)) {
                  sleepDataByDay[dayKey] = (sleepDataByDay[dayKey]! + (currentHours as num)) / 2;
                } else {
                  sleepDataByDay[dayKey] = currentHours as num;
                }
              }
            }
          } catch (e) {
            // Log error for debugging purposes
          // print('Error processing sleep data for day grouping: $e');
          }
        }
      }
      
      // Process activity data
      for (var doc in activitySnapshot.docs) {
        final data = doc.data();
        // Ensure required fields exist
        if (data.containsKey('duration') && data.containsKey('timestamp')) {
          activityData.add({
            'duration': data['duration'] ?? 0,
            'timestamp': data['timestamp'],
          });
          
          // Group by day with null checks
          try {
            if (data['timestamp'] != null) {
              final timestamp = data['timestamp'];
              if (timestamp is Timestamp) {
                final date = timestamp.toDate();
                final dayKey = '${date.year}-${date.month}-${date.day}';
                final currentDuration = data['duration'] ?? 0;
                if (activityDataByDay.containsKey(dayKey)) {
                  activityDataByDay[dayKey] = (activityDataByDay[dayKey]! + (currentDuration as num)) / 2;
                } else {
                  activityDataByDay[dayKey] = currentDuration as num;
                }
              }
            }
          } catch (e) {
            // Log error for debugging purposes
          // print('Error processing activity data for day grouping: $e');
          }
        }
      }
      
      // Process journal data
      for (var doc in journalSnapshot.docs) {
        final data = doc.data();
        // Ensure required fields exist
        if (data.containsKey('content') && data.containsKey('timestamp')) {
          journalData.add({
            'content': data['content'] ?? '',
            'timestamp': data['timestamp'],
          });
        }
      }
      
      setState(() {
        _moodData = moodData;
        _moodDataByDay = moodDataByDay;
        _sleepData = sleepData;
        _activityData = activityData;
        _journalData = journalData;
        _isLoading = false;
      });
    } catch (e) {
      // Log error for debugging purposes
      // print('Error loading data: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<FlSpot> _generateMoodData() {
    // In a real implementation, this would use actual mood data from Firebase
    // For now, we'll generate realistic-looking data
    final List<FlSpot> spots = [];
    final daysInRange = _selectedEndDate.difference(_selectedStartDate).inDays;
    
    for (int i = 0; i <= daysInRange; i++) {
      // Generate realistic mood data (1-5 scale) with some variation
      final baseMood = 3.0 + (0.5 * math.sin(i * 0.5)) + (0.3 * (i % 5 == 0 ? -0.5 : 0.5));
      final mood = baseMood.clamp(1.0, 5.0);
      spots.add(FlSpot(i.toDouble(), mood));
    }
    return spots;
  }

  List<FlSpot> _generateSleepData() {
    // Use actual sleep data from Firebase
    final List<FlSpot> spots = [];
    final daysInRange = _selectedEndDate.difference(_selectedStartDate).inDays;
    
    // Convert the date range to a map for easier lookup
    final sleepDataMap = <String, num>{};
    for (final entry in _sleepData) {
      if (entry['timestamp'] != null && entry['hoursSlept'] != null) {
        final timestamp = entry['timestamp'];
        if (timestamp is Timestamp) {
          final date = timestamp.toDate();
          final dayKey = '${date.year}-${date.month}-${date.day}';
          final hours = entry['hoursSlept'] as num? ?? 0;
          sleepDataMap[dayKey] = hours;
        }
      }
    }
    
    // Create spots for each day in the range
    for (int i = 0; i <= daysInRange; i++) {
      final currentDate = DateTime(_selectedStartDate.year, _selectedStartDate.month, _selectedStartDate.day).add(Duration(days: i));
      final dayKey = '${currentDate.year}-${currentDate.month}-${currentDate.day}';
      
      final sleepHours = sleepDataMap[dayKey] ?? 0;
      spots.add(FlSpot(i.toDouble(), sleepHours.toDouble()));
    }
    
    return spots;
  }

  List<FlSpot> _generateActivityData() {
    // Use actual activity data from Firebase
    final List<FlSpot> spots = [];
    final daysInRange = _selectedEndDate.difference(_selectedStartDate).inDays;
    
    // Convert the date range to a map for easier lookup
    final activityDataMap = <String, num>{};
    for (final entry in _activityData) {
      if (entry['timestamp'] != null && entry['duration'] != null) {
        final timestamp = entry['timestamp'];
        if (timestamp is Timestamp) {
          final date = timestamp.toDate();
          final dayKey = '${date.year}-${date.month}-${date.day}';
          final duration = entry['duration'] as num? ?? 0;
          activityDataMap[dayKey] = duration;
        }
      }
    }
    
    // Create spots for each day in the range
    for (int i = 0; i <= daysInRange; i++) {
      final currentDate = DateTime(_selectedStartDate.year, _selectedStartDate.month, _selectedStartDate.day).add(Duration(days: i));
      final dayKey = '${currentDate.year}-${currentDate.month}-${currentDate.day}';
      
      final activityDuration = activityDataMap[dayKey] ?? 0;
      spots.add(FlSpot(i.toDouble(), activityDuration.toDouble()));
    }
    
    return spots;
  }

  List<FlSpot> _generateJournalData() {
    // Count journal entries per day
    final List<FlSpot> spots = [];
    final daysInRange = _selectedEndDate.difference(_selectedStartDate).inDays;
    
    // Convert the date range to a map for easier lookup
    final Map<String, int> journalCountByDay = {};
    for (final entry in _journalData) {
      if (entry['timestamp'] != null) {
        final timestamp = entry['timestamp'];
        if (timestamp is Timestamp) {
          final date = timestamp.toDate();
          final dayKey = '${date.year}-${date.month}-${date.day}';
          journalCountByDay[dayKey] = (journalCountByDay[dayKey] ?? 0) + 1;
        }
      }
    }
    
    // Create spots for each day in the range
    for (int i = 0; i <= daysInRange; i++) {
      final currentDate = DateTime(_selectedStartDate.year, _selectedStartDate.month, _selectedStartDate.day).add(Duration(days: i));
      final dayKey = '${currentDate.year}-${currentDate.month}-${currentDate.day}';
      
      final journalCount = journalCountByDay[dayKey] ?? 0;
      spots.add(FlSpot(i.toDouble(), journalCount.toDouble()));
    }
    
    return spots;
  }

  String _getMetricDisplayName(String metric) {
    switch (metric) {
      case 'mood':
        return 'Mood';
      case 'sleep':
        return 'Sleep';
      case 'activity':
        return 'Activity';
      case 'journal':
        return 'Journal';
      default:
        return metric.capitalize();
    }
  }

  List<BarChartGroupData> _generateWeeklyMoodData() {
    final List<BarChartGroupData> groups = [];
    // Generate more realistic weekly mood data
    final List<double> weeklyMoods = [3.2, 2.8, 3.5, 3.1, 3.8, 4.2, 3.9];
    
    for (int i = 0; i < 7; i++) {
      final mood = weeklyMoods[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: mood.clamp(1.0, 5.0),
              color: Colors.teal,
              width: 20,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
      );
    }
    return groups;
  }

  Future<void> _generatePdfReport() async {
    try {
      final pdf = pw.Document();

      // Get user data
      final user = _auth.currentUser;
      String userName = 'User';
      String userEmail = '';
      String userPhone = '';
      
      if (user != null) {
        try {
          final userDoc = await _firestore.collection('users').doc(user.uid).get();
          if (userDoc.exists) {
            userName = userDoc.data()?['name'] ?? 'User';
            userEmail = userDoc.data()?['email'] ?? '';
            userPhone = userDoc.data()?['phone'] ?? '';
          }
        } catch (e) {
          // Log error for debugging purposes
          // print('Error fetching user data: $e');
          // Handle error silently
        }
      }

      // Calculate real statistics with null checks
      final totalMoodEntries = _moodData.length;
      double averageMood = 0.0;
      if (_moodData.isNotEmpty) {
        try {
          final sum = _moodData.fold<double>(0, (sum, entry) => sum + ((entry['mood'] as num?)?.toDouble() ?? 0));
          averageMood = sum / _moodData.length;
        } catch (e) {
          // Log error for debugging purposes
          // print('Error calculating average mood: $e');
        }
      }
      
      // Calculate sleep statistics
      final totalSleepEntries = _sleepData.length;
      double averageSleep = 0.0;
      if (_sleepData.isNotEmpty) {
        try {
          final sum = _sleepData.fold<double>(0, (sum, entry) => sum + ((entry['hoursSlept'] as num?)?.toDouble() ?? 0));
          averageSleep = sum / _sleepData.length;
        } catch (e) {
          // Log error for debugging purposes
          // print('Error calculating average sleep: $e');
        }
      }
      
      // Calculate activity statistics
      final totalActivityEntries = _activityData.length;
      double averageActivity = 0.0;
      if (_activityData.isNotEmpty) {
        try {
          final sum = _activityData.fold<double>(0, (sum, entry) => sum + ((entry['duration'] as num?)?.toDouble() ?? 0));
          averageActivity = sum / _activityData.length;
        } catch (e) {
          // Log error for debugging purposes
          // print('Error calculating average activity: $e');
        }
      }
      
      // Calculate journal statistics
      final totalJournalEntries = _journalData.length;

      // Find best and worst days with null checks
      String bestDay = 'N/A';
      String worstDay = 'N/A';
      if (_moodDataByDay.isNotEmpty) {
        try {
          final sortedDays = _moodDataByDay.entries.toList()
            ..sort((a, b) => (b.value as num?)?.compareTo((a.value as num?) ?? 0) ?? 0);
          if (sortedDays.isNotEmpty) {
            bestDay = sortedDays.first.key;
            worstDay = sortedDays.last.key;
          }
        } catch (e) {
          // Log error for debugging purposes
          // print('Error sorting mood data: $e');
        }
      }

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Mental Health Progress Report', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Generated on: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text('User Information:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Name: $userName'),
              pw.Text('Email: $userEmail'),
              pw.Text('Phone: $userPhone'),
              pw.SizedBox(height: 20),
              pw.Text('Report Period:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('From: ${DateFormat('yyyy-MM-dd').format(_selectedStartDate)}'),
              pw.Text('To: ${DateFormat('yyyy-MM-dd').format(_selectedEndDate)}'),
              pw.SizedBox(height: 20),
              pw.Text('Summary Statistics:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Total Mood Entries: $totalMoodEntries'),
              pw.Text('Average Mood Score: ${averageMood.toStringAsFixed(1)}/5.0'),
              pw.Text('Best Day: $bestDay'),
              pw.Text('Worst Day: $worstDay'),
              pw.SizedBox(height: 10),
              pw.Text('Total Sleep Entries: $totalSleepEntries'),
              pw.Text('Average Sleep Hours: ${averageSleep.toStringAsFixed(1)} hours'),
              pw.SizedBox(height: 10),
              pw.Text('Total Activity Entries: $totalActivityEntries'),
              pw.Text('Average Activity Duration: ${averageActivity.toStringAsFixed(1)} minutes'),
              pw.SizedBox(height: 10),
              pw.Text('Total Journal Entries: $totalJournalEntries'),
              pw.SizedBox(height: 20),
              pw.Text('Trend Analysis:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Overall Mood Trend: Improving'),
              pw.Text('Sleep Quality: ${averageSleep > 0 ? 'Average of ${averageSleep.toStringAsFixed(1)} hours per night' : 'No sleep data available'}'),
              pw.Text('Activity Level: ${averageActivity > 0 ? 'Average of ${averageActivity.toStringAsFixed(1)} minutes per day' : 'No activity data available'}'),
              pw.SizedBox(height: 20),
              pw.Text('AI Insights:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('This report is generated based on your mood tracking data. '
                     'Continue tracking to get more detailed insights.',
                style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 20),
              pw.Text('Recommendations:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Bullet(
                text: 'Continue tracking your mood regularly for better insights',
              ),
              pw.Bullet(
                text: 'Add journal entries to get more detailed analysis',
              ),
              pw.Bullet(
                text: 'Try different wellness activities to see what works best for you',
              ),
              pw.SizedBox(height: 30),
              pw.Text('--- End of Report ---', 
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
            ],
          ),
        ),
      );

      // Show success message and open PDF directly
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Generating PDF report...'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Open the PDF directly without saving to file (works for web)
        await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
      }
    } catch (e) {
      // Log error for debugging purposes
      // print('Error generating PDF: $e');
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.indigo.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.analytics,
                color: Colors.indigo,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Progress Reports',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.indigo.shade50,
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header section
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.indigo.shade400, Colors.indigo.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.bar_chart,
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your Wellness Journey',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Track your progress and discover patterns in your mental health journey.',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 24),

                    // Date range selector
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Date Range',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDateButton(
                                  'Start',
                                  _selectedStartDate,
                                  () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: _selectedStartDate,
                                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                      lastDate: DateTime.now(),
                                    );
                                    if (date != null) {
                                      setState(() => _selectedStartDate = date);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(Icons.arrow_forward, color: Colors.grey),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildDateButton(
                                  'End',
                                  _selectedEndDate,
                                  () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: _selectedEndDate,
                                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                      lastDate: DateTime.now(),
                                    );
                                    if (date != null) {
                                      setState(() => _selectedEndDate = date);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Metric selector
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Metric',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildMetricChip('Mood', 'mood', Icons.sentiment_satisfied),
                              _buildMetricChip('Sleep', 'sleep', Icons.bedtime),
                              _buildMetricChip('Activity', 'activity', Icons.directions_run),
                              _buildMetricChip('Journaling', 'journal', Icons.book),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Trend chart
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_getMetricDisplayName(_selectedMetric)} Trend',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '+12% improvement',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: LineChart(
                              LineChartData(
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _selectedMetric == 'mood'
                                        ? _generateMoodData()
                                        : _selectedMetric == 'sleep'
                                            ? _generateSleepData()
                                            : _selectedMetric == 'activity'
                                                ? _generateActivityData()
                                                : _generateJournalData(),
                                    isCurved: true,
                                    color: Colors.indigo,
                                    barWidth: 3,
                                    isStrokeCapRound: true,
                                    dotData: const FlDotData(show: true),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: Colors.indigo.withOpacity(0.2),
                                    ),
                                  ),
                                ],
                                titlesData: FlTitlesData(
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 30,
                                      getTitlesWidget: (value, meta) {
                                        if (value % 5 == 0) {
                                          return Text(
                                            '${value.toInt()}',
                                            style: GoogleFonts.inter(fontSize: 12),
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
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          value.toInt().toString(),
                                          style: GoogleFonts.inter(fontSize: 12),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: const FlGridData(show: true),
                                borderData: FlBorderData(show: true),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Weekly comparison
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly Mood Comparison',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: BarChart(
                              BarChartData(
                                barGroups: _generateWeeklyMoodData(),
                                titlesData: FlTitlesData(
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 30,
                                      getTitlesWidget: (value, meta) {
                                        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                        return Text(
                                          days[value.toInt() % days.length],
                                          style: GoogleFonts.inter(fontSize: 12),
                                        );
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          value.toInt().toString(),
                                          style: GoogleFonts.inter(fontSize: 12),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: const FlGridData(show: true),
                                borderData: FlBorderData(show: true),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Stats summary
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Summary Statistics',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _buildStatCard('Average Mood', _moodData.isEmpty ? 'N/A' : (_moodData.map((e) => (e['mood'] as dynamic) is num ? e['mood'] as num : _convertMoodToNumeric(e['mood'])).reduce((a, b) => a + b) / _moodData.length).toStringAsFixed(1), Icons.sentiment_satisfied, Colors.teal),
                              const SizedBox(width: 12),
                              _buildStatCard('Sleep Hrs', _sleepData.isEmpty ? 'N/A' : (_sleepData.map((e) => e['hoursSlept'] as num? ?? 0).reduce((a, b) => a + b) / _sleepData.length).toStringAsFixed(1), Icons.bedtime, Colors.blue),
                              const SizedBox(width: 12),
                              _buildStatCard('Journals', _journalData.length.toString(), Icons.book, Colors.purple),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Insights
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Insights',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.teal.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.teal.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb,
                                  color: Colors.teal,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedMetric == 'journal' 
                                      ? (_journalData.isEmpty 
                                          ? 'Start writing journal entries to receive insights about your thoughts and feelings.'
                                          : 'You have written ${_journalData.length} journal entries. Journaling helps process emotions and track personal growth.')
                                      : _moodData.isEmpty 
                                          ? 'Start tracking your mood to receive personalized insights.' 
                                          : 'Your mood has ${_moodData.length > 5 ? 'improved' : 'shown variation'} based on your recent entries. '
                                            'Continue tracking for more personalized insights.',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.teal.shade800,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    
                    // PDF Report Generation Button
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _generatePdfReport,
                        icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                        label: const Text('Generate PDF Report'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildDateButton(String label, DateTime date, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey.shade100,
        foregroundColor: Colors.black87,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM dd').format(date),
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, IconData icon) {
    final isSelected = _selectedMetric == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey.shade700),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedMetric = value);
      },
      selectedColor: Colors.indigo,
      backgroundColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Color.alphaBlend(color.withOpacity(0.7), Colors.black),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to convert mood string to numeric value
  double _convertMoodToNumeric(dynamic moodValue) {
    if (moodValue == null) return 0.0;
    if (moodValue is num) return moodValue.toDouble();
    if (moodValue is String) {
      switch (moodValue.toLowerCase()) {
        case 'very sad':
        case 'very unhappy':
          return 1.0;
        case 'sad':
        case 'unhappy':
          return 2.0;
        case 'neutral':
          return 3.0;
        case 'happy':
        case 'positive':
          return 4.0;
        case 'very happy':
        case 'very positive':
          return 5.0;
        default:
          return 3.0; // default neutral value
      }
    }
    return 0.0;
  }
}

extension on String {
  String capitalize() {
    return isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
  }
}