import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MoodCalendarScreen extends StatefulWidget {
  const MoodCalendarScreen({super.key});

  @override
  State<MoodCalendarScreen> createState() => _MoodCalendarScreenState();
}

class _MoodCalendarScreenState extends State<MoodCalendarScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, int> _moodData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadMoodData();
  }

  Future<void> _loadMoodData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .get();

      final Map<DateTime, int> moodMap = {};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final timestamp = (data['timestamp'] as Timestamp).toDate();
        final dateOnly = DateTime(timestamp.year, timestamp.month, timestamp.day);
        
        // Safely extract mood value with type checking
        int moodInt = 3; // Default value
        final moodValue = data['value'];
        if (moodValue is int) {
          moodInt = moodValue;
        } else if (moodValue is num) {
          moodInt = moodValue.toInt();
        } else if (moodValue is String) {
          // Try to parse string to integer
          final parsedValue = int.tryParse(moodValue);
          moodInt = parsedValue ?? 3; // Default to 3 if parsing fails
        }

        
        // If multiple moods on same day, use average
        if (moodMap.containsKey(dateOnly)) {
          moodMap[dateOnly] = ((moodMap[dateOnly]! + moodInt) / 2).round();
        } else {
          moodMap[dateOnly] = moodInt;
        }
      }

      setState(() {
        _moodData = moodMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getMoodColor(int mood) {
    switch (mood) {
      case 5:
        return Colors.green.shade400;
      case 4:
        return Colors.lightGreen.shade300;
      case 3:
        return Colors.amber.shade300;
      case 2:
        return Colors.orange.shade400;
      case 1:
        return Colors.red.shade400;
      default:
        return Colors.grey.shade300;
    }
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 5:
        return '😄';
      case 4:
        return '😊';
      case 3:
        return '😐';
      case 2:
        return '😕';
      case 1:
        return '😢';
      default:
        return '❓';
    }
  }

  String _getMoodLabel(int mood) {
    switch (mood) {
      case 5:
        return 'Amazing';
      case 4:
        return 'Good';
      case 3:
        return 'Okay';
      case 2:
        return 'Not Good';
      case 1:
        return 'Struggling';
      default:
        return 'No Data';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mood Calendar',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.teal.shade400,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Legend
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.teal.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mood Legend',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _buildLegendItem(5),
                            _buildLegendItem(4),
                            _buildLegendItem(3),
                            _buildLegendItem(2),
                            _buildLegendItem(1),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
                  
                  const SizedBox(height: 24),
                  
                  // Calendar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TableCalendar(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      calendarFormat: _calendarFormat,
                      selectedDayPredicate: (day) {
                        return isSameDay(_selectedDay, day);
                      },
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      onFormatChanged: (format) {
                        setState(() {
                          _calendarFormat = format;
                        });
                      },
                      onPageChanged: (focusedDay) {
                        _focusedDay = focusedDay;
                      },
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Colors.teal.shade200,
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: Colors.teal.shade400,
                          shape: BoxShape.circle,
                        ),
                        markerDecoration: BoxDecoration(
                          color: Colors.teal.shade600,
                          shape: BoxShape.circle,
                        ),
                      ),
                      headerStyle: HeaderStyle(
                        formatButtonVisible: true,
                        titleCentered: true,
                        formatButtonShowsNext: false,
                        formatButtonDecoration: BoxDecoration(
                          color: Colors.teal.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        titleTextStyle: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          return _buildCalendarDay(day);
                        },
                        todayBuilder: (context, day, focusedDay) {
                          return _buildCalendarDay(day, isToday: true);
                        },
                        selectedBuilder: (context, day, focusedDay) {
                          return _buildCalendarDay(day, isSelected: true);
                        },
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideY(begin: 0.1, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Selected Day Info
                  if (_selectedDay != null)
                    _buildSelectedDayInfo()
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 400.ms)
                        .slideY(begin: 0.1, end: 0),
                ],
              ),
            ),
    );
  }

  Widget _buildCalendarDay(DateTime day, {bool isToday = false, bool isSelected = false}) {
    final dateOnly = DateTime(day.year, day.month, day.day);
    final mood = _moodData[dateOnly];
    
    Color backgroundColor = Colors.transparent;
    Color borderColor = Colors.transparent;
    
    if (mood != null) {
      backgroundColor = _getMoodColor(mood).withOpacity(0.7);
    }
    
    if (isToday) {
      borderColor = Colors.teal.shade400;
    } else if (isSelected) {
      borderColor = Colors.teal.shade600;
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor,
          width: isSelected ? 3 : (isToday ? 2 : 0),
        ),
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: mood != null ? Colors.white : Colors.black87,
            fontWeight: (isToday || isSelected) ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(int mood) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: _getMoodColor(mood),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${_getMoodEmoji(mood)} ${_getMoodLabel(mood)}',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSelectedDayInfo() {
    final dateOnly = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);
    final mood = _moodData[dateOnly];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: mood != null
              ? [_getMoodColor(mood).withOpacity(0.7), _getMoodColor(mood)]
              : [Colors.grey.shade300, Colors.grey.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '${_selectedDay!.day} ${_getMonthName(_selectedDay!.month)} ${_selectedDay!.year}',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          if (mood != null) ...[
            Text(
              _getMoodEmoji(mood),
              style: const TextStyle(fontSize: 60),
            ),
            const SizedBox(height: 8),
            Text(
              _getMoodLabel(mood),
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ] else ...[
            const Icon(
              Icons.mood_bad_outlined,
              size: 60,
              color: Colors.white,
            ),
            const SizedBox(height: 8),
            Text(
              'No mood recorded',
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}
