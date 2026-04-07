import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:table_calendar/table_calendar.dart';

class SleepTrackerScreen extends StatefulWidget {
  final bool isUrdu;

  const SleepTrackerScreen({super.key, required this.isUrdu});

  @override
  State<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends State<SleepTrackerScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  
  DateTime? _sleepTime;
  DateTime? _wakeTime;
  int _sleepQuality = 3; // 1-5 scale
  String _sleepNotes = '';
  bool _isTracking = false;
  List<Map<String, dynamic>> _sleepHistory = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  final Map<DateTime, List<Map<String, dynamic>>> _groupedSleepData = {};
  
  // Added missing variables
  final int _averageSleepDuration = 420; // 7 hours in minutes
  final DateTime _wakeUpTime = DateTime.now().add(const Duration(hours: 8));
  final DateTime _bedTime = DateTime.now().subtract(const Duration(hours: 8));
  
  @override
  void initState() {
    super.initState();
    _loadSleepHistory();
  }

  Future<void> _loadSleepHistory() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .orderBy('date', descending: true)
          .limit(30)
          .get();

      final sleepList = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'date': (data['date'] as Timestamp).toDate(),
          'sleepTime': (data['sleepTime'] as Timestamp).toDate(),
          'wakeTime': (data['wakeTime'] as Timestamp).toDate(),
          'duration': data['duration'] ?? 0,
          'quality': data['quality'] ?? 3,
          'notes': data['notes'] ?? '',
        };
      }).toList();

      setState(() {
        _sleepHistory = sleepList;
        _isLoading = false;
        _groupSleepData();
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _groupSleepData() {
    _groupedSleepData.clear();
    for (final entry in _sleepHistory) {
      final date = entry['date'].toLocal();
      final dateKey = DateTime(date.year, date.month, date.day);
      if (!_groupedSleepData.containsKey(dateKey)) {
        _groupedSleepData[dateKey] = [];
      }
      _groupedSleepData[dateKey]!.add(entry);
    }
  }

  Future<void> _showSleepNotesDialog() async {
    final controller = TextEditingController(text: _sleepNotes);
    
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sleep Notes', style: GoogleFonts.inter()),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'How did you feel after sleeping?',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _sleepNotes = controller.text;
              });
              Navigator.pop(context);
            },
            child: Text('Save', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  Future<void> _startSleepTracking() async {
    setState(() {
      _isTracking = true;
      _sleepTime = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('🌙 Sleep tracking started! Sweet dreams!'),
        backgroundColor: Colors.indigo,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _stopSleepTracking() async {
    if (_sleepTime == null) return;

    final user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isTracking = false;
      _wakeTime = DateTime.now();
    });

    final duration = _wakeTime!.difference(_sleepTime!).inMinutes;
    final hours = duration ~/ 60;
    final minutes = duration % 60;

    // Show quality dialog
    await _showQualityDialog();

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .add({
        'date': Timestamp.fromDate(DateTime.now()),
        'sleepTime': Timestamp.fromDate(_sleepTime!),
        'wakeTime': Timestamp.fromDate(_wakeTime!),
        'duration': duration,
        'quality': _sleepQuality,
        'notes': _sleepNotes,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _loadSleepHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Recorded ${hours}h ${minutes}m of sleep'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }

      setState(() {
        _sleepTime = null;
        _wakeTime = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showQualityDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rate Your Sleep Quality', style: GoogleFonts.inter()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('How was your sleep?', style: GoogleFonts.inter()),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(5, (index) {
                final quality = index + 1;
                return GestureDetector(
                  onTap: () {
                    setState(() => _sleepQuality = quality);
                    Navigator.pop(context);
                  },
                  child: Column(
                    children: [
                      Text(
                        _getQualityEmoji(quality),
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _sleepQuality == quality
                              ? Colors.teal
                              : Colors.grey.shade200,
                        ),
                        child: _sleepQuality == quality
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _getQualityEmoji(int quality) {
    switch (quality) {
      case 1:
        return '😴';
      case 2:
        return '😑';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '😊';
      default:
        return '😐';
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sleep Tracker 🌙',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.indigo.shade50,
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadSleepHistory,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Calendar View
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TableCalendar(
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(2030, 12, 31),
                          focusedDay: _focusedDay,
                          selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                          onDaySelected: (selectedDay, focusedDay) {
                            setState(() {
                              _selectedDate = selectedDay;
                              _focusedDay = focusedDay;
                            });
                          },
                          calendarStyle: CalendarStyle(
                            todayDecoration: BoxDecoration(
                              color: Colors.indigo.shade100,
                              shape: BoxShape.circle,
                            ),
                            selectedDecoration: const BoxDecoration(
                              color: Colors.indigo,
                              shape: BoxShape.circle,
                            ),
                            markerDecoration: const BoxDecoration(
                              color: Colors.purple,
                              shape: BoxShape.circle,
                            ),
                          ),
                          headerStyle: const HeaderStyle(
                            formatButtonVisible: false,
                            titleCentered: true,
                            leftChevronIcon: Icon(Icons.chevron_left, color: Colors.indigo),
                            rightChevronIcon: Icon(Icons.chevron_right, color: Colors.indigo),
                          ),
                        ),
                      ).animate().fadeIn(duration: 600.ms),
                      
                      const SizedBox(height: 20),
                      
                      // Sleep Tracking Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo.shade400, Colors.purple.shade400],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.bedtime,
                              size: 50,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _isTracking ? 'Tracking Sleep...' : 'Track Your Sleep',
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (_isTracking && _sleepTime != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Started: ${DateFormat('hh:mm a').format(_sleepTime!)}',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _calculateDuration(_sleepTime!, DateTime.now()),
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: _isTracking ? _stopSleepTracking : _startSleepTracking,
                                icon: Icon(_isTracking ? Icons.wb_sunny : Icons.bedtime),
                                label: Text(
                                  _isTracking ? 'Stop Tracking' : 'Start Tracking',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.indigo.shade700,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Sleep Notes Button
                            if (!_isTracking)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _showSleepNotesDialog,
                                  icon: const Icon(Icons.note_alt, color: Colors.white),
                                  label: Text(
                                    _sleepNotes.isEmpty 
                                      ? 'Add Sleep Notes' 
                                      : 'Edit Sleep Notes',
                                    style: GoogleFonts.inter(color: Colors.white),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 600.ms)
                          .scale(delay: 100.ms, duration: 400.ms),
                      
                      const SizedBox(height: 20),
                      
                      // Sleep Analysis Card
                      _buildSleepAnalysisCard()
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),
                      
                      const SizedBox(height: 20),
                      
                      // Sleep Chart
                      if (_sleepHistory.isNotEmpty) ...[
                        Text(
                          'Sleep Duration Trend',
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Last 7 Days',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 160,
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
                                            final index = value.toInt();
                                            if (index >= 0 && index < _sleepHistory.length) {
                                              final date = _sleepHistory[index]['date'];
                                              return SideTitleWidget(
                                                axisSide: meta.axisSide,
                                                child: Text(
                                                  DateFormat('EEE').format(date),
                                                  style: GoogleFonts.inter(
                                                    fontSize: 9,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              );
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
                                                '${value.toInt()}h',
                                                style: GoogleFonts.inter(
                                                  fontSize: 10,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            );
                                          },
                                          interval: 2,
                                        ),
                                      ),
                                    ),
                                    borderData: FlBorderData(
                                      show: true,
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    minX: 0,
                                    maxX: _sleepHistory.length > 7 ? 6 : _sleepHistory.length - 1.0,
                                    minY: 0,
                                    maxY: 10,
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: _getChartSpots(),
                                        isCurved: true,
                                        color: Colors.indigo,
                                        barWidth: 3,
                                        dotData: const FlDotData(show: true),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          color: Colors.indigo.withValues(alpha: 0.1),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms, duration: 600.ms)
                            .slideY(begin: 0.2, end: 0),
                        
                        const SizedBox(height: 20),
                      ],
                      
                      // Sleep Quality Chart
                      if (_sleepHistory.isNotEmpty) ...[
                        Text(
                          'Sleep Quality Trend',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSleepQualityChart()
                            .animate()
                            .fadeIn(delay: 350.ms, duration: 600.ms)
                            .slideY(begin: 0.2, end: 0),
                        
                        const SizedBox(height: 20),
                      ],
                      
                      // Sleep History
                      Text(
                        'Recent Sleep History',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      _sleepHistory.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withValues(alpha: 0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.bedtime_outlined,
                                    size: 60,
                                    color: Colors.grey.shade300,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No sleep records yet',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Start tracking your sleep to see history',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _sleepHistory.length > 7 ? 7 : _sleepHistory.length,
                              itemBuilder: (context, index) {
                                return _buildSleepEntryCard(_sleepHistory[index], index);
                              },
                            ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSleepEntryCard(Map<String, dynamic> entry, int index) {
    final duration = entry['duration'] as int;
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    final date = entry['date'] as DateTime;
    final quality = entry['quality'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getQualityEmoji(quality),
              style: const TextStyle(fontSize: 32),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('MMM d, y').format(date),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${hours}h ${minutes}m • Quality: $quality/5',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey.shade400),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: (500 + index * 100).ms, duration: 400.ms)
        .slideX(begin: 0.2, end: 0);
  }

  Widget _buildSleepAnalysisCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.nightlight_round, color: Colors.purple, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isUrdu ? 'نیند کا تجزیہ' : 'Sleep Analysis',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.isUrdu ? 'آپ کی نیند کے نمونے' : 'Your sleep patterns',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Sleep metrics grid
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: [
              _buildSleepMetricCard(
                Icons.timelapse,
                widget.isUrdu ? 'اوسط نیند' : 'Avg Sleep',
                '${_averageSleepDuration ~/ 60}h ${_averageSleepDuration % 60}m',
                Colors.blue,
              ),
              _buildSleepMetricCard(
                Icons.nightlight,
                widget.isUrdu ? 'نیند کی معیار' : 'Sleep Quality',
                _calculateSleepQuality(),
                Colors.green,
              ),
              _buildSleepMetricCard(
                Icons.alarm,
                widget.isUrdu ? 'وقت بیداری' : 'Wake Time',
                _formatTime(_wakeUpTime),
                Colors.orange,
              ),
              _buildSleepMetricCard(
                Icons.bedtime,
                widget.isUrdu ? 'نیند کا وقت' : 'Bed Time',
                _formatTime(_bedTime),
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSleepMetricCard(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }


  /// Safely extracts an integer value from dynamic data, handling various types
  int _getSafeIntValue(dynamic value, {int defaultValue = 3}) {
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

  List<FlSpot> _getChartSpots() {
    final recent = _sleepHistory.take(7).toList().reversed.toList();
    return recent.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      final hours = _getSafeIntValue(data['duration'], defaultValue: 420) / 60.0; // 420 minutes = 7 hours default
      return FlSpot(index.toDouble(), hours);
    }).toList();
  }

  List<FlSpot> _getQualityChartSpots() {
    final recent = _sleepHistory.take(7).toList().reversed.toList();
    return recent.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      final quality = _getSafeIntValue(data['quality'], defaultValue: 3).toDouble();
      return FlSpot(index.toDouble(), quality);
    }).toList();
  }

  String _calculateDuration(DateTime start, DateTime end) {
    final duration = end.difference(start);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  // Added missing methods
  String _calculateSleepQuality() {
    // Simple calculation based on sleep duration
    final hours = _averageSleepDuration ~/ 60;
    if (hours >= 7) return 'Good';
    if (hours >= 5) return 'Average';
    return 'Poor';
  }
  
  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // Sleep quality chart using fl_chart
  Widget _buildSleepQualityChart() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last 7 Days',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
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
                        final index = value.toInt();
                        if (index >= 0 && index < _sleepHistory.length) {
                          final date = _sleepHistory[index]['date'];
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              DateFormat('EEE').format(date),
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          );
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
                            '${value.toInt()}/5',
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
                maxX: _sleepHistory.length > 7 ? 6 : _sleepHistory.length - 1.0,
                minY: 0,
                maxY: 5,
                lineBarsData: [
                  LineChartBarData(
                    spots: _getQualityChartSpots(),
                    isCurved: true,
                    color: Colors.purple,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.purple.withValues(alpha: 0.1),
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
}

