import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final TextEditingController _habitController = TextEditingController();
  List<Map<String, dynamic>> _habits = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _habits = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'name': data['name'] ?? '',
            'completedDates': List<String>.from(data['completedDates'] ?? []),
            'createdAt': data['createdAt'] ?? Timestamp.now(),
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading habits: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addHabit() async {
    final user = _auth.currentUser;
    if (user == null) return;

    if (_habitController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a habit name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .add({
        'name': _habitController.text.trim(),
        'completedDates': [],
        'createdAt': Timestamp.now(),
      });

      _habitController.clear();
      await _loadHabits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding habit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleHabitCompletion(String habitId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final habitDoc = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .doc(habitId);

      final habitSnapshot = await habitDoc.get();
      if (!habitSnapshot.exists) return;

      final data = habitSnapshot.data()!;
      final completedDates = List<String>.from(data['completedDates'] ?? []);
      final today = DateTime.now().toIso8601String().split('T')[0];

      if (completedDates.contains(today)) {
        completedDates.remove(today);
      } else {
        completedDates.add(today);
      }

      await habitDoc.update({'completedDates': completedDates});
      await _loadHabits();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating habit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteHabit(String habitId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .doc(habitId)
          .delete();

      await _loadHabits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting habit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int _getStreak(List<String> completedDates) {
    if (completedDates.isEmpty) return 0;

    final sortedDates = completedDates.map((date) => DateTime.parse(date)).toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 1;
    DateTime currentDate = DateTime.now();

    for (int i = 0; i < sortedDates.length; i++) {
      final habitDate = sortedDates[i];
      
      // Check if it's today or yesterday
      final isToday = habitDate.year == currentDate.year &&
          habitDate.month == currentDate.month &&
          habitDate.day == currentDate.day;
      
      final isYesterday = habitDate.year == currentDate.year &&
          habitDate.month == currentDate.month &&
          habitDate.day == currentDate.day - 1;

      if (isToday || isYesterday) {
        if (i > 0) {
          final previousDate = sortedDates[i - 1];
          final difference = previousDate.difference(habitDate).inDays;
          
          if (difference == 1) {
            streak++;
          } else if (difference > 1) {
            break;
          }
        }
      } else {
        break;
      }
    }

    return streak;
  }

  double _getCompletionRate(List<String> completedDates) {
    if (completedDates.isEmpty) return 0.0;
    
    // Calculate completion rate for the last 7 days
    final now = DateTime.now();
    int completedInWeek = 0;
    
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final dateString = date.toIso8601String().split('T')[0];
      if (completedDates.contains(dateString)) {
        completedInWeek++;
      }
    }
    
    return completedInWeek / 7;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Habit Tracker 📈',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal.shade50,
              Colors.cyan.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Stats Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.shade400, Colors.cyan.shade400],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Your Habits',
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard(
                        '${_habits.length}',
                        'Total Habits',
                        Icons.checklist,
                        Colors.white,
                      ),
                      _buildStatCard(
                        '${_habits.fold<int>(0, (sum, habit) => sum + _getStreak(List<String>.from(habit['completedDates'])))}',
                        'Total Streak',
                        Icons.local_fire_department,
                        Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 100.ms, duration: 600.ms)
                .slideY(begin: -0.2, end: 0),
            
            const SizedBox(height: 20),
            
            // Add Habit Form
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _habitController,
                      decoration: InputDecoration(
                        hintText: 'Add a new habit...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                      onSubmitted: (_) => _addHabit(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _addHabit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Icon(Icons.add, size: 24),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 600.ms),
            
            const SizedBox(height: 20),
            
            // Habits List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _habits.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _habits.length,
                          itemBuilder: (context, index) {
                            final habit = _habits[index];
                            final completedDates = List<String>.from(habit['completedDates']);
                            final streak = _getStreak(completedDates);
                            final completionRate = _getCompletionRate(completedDates);
                            final today = DateTime.now().toIso8601String().split('T')[0];
                            final isCompletedToday = completedDates.contains(today);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: GestureDetector(
                                  onTap: () => _toggleHabitCompletion(habit['id']),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isCompletedToday 
                                          ? Colors.green 
                                          : Colors.grey.shade200,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isCompletedToday ? Icons.check : Icons.radio_button_unchecked,
                                      color: isCompletedToday ? Colors.white : Colors.grey,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  habit['name'],
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                    decoration: isCompletedToday 
                                        ? TextDecoration.lineThrough 
                                        : TextDecoration.none,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    LinearPercentIndicator(
                                      percent: completionRate.clamp(0.0, 1.0).toDouble(),
                                      lineHeight: 8.0,
                                      progressColor: Colors.teal,
                                      backgroundColor: Colors.grey.shade200,
                                      barRadius: const Radius.circular(4),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '$streak day streak',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        Text(
                                          '${(completionRate * 100).round()}% this week',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteHabit(habit['id']),
                                ),
                              ),
                            )
                                .animate()
                                .fadeIn(delay: (300 + index * 100).ms, duration: 400.ms)
                                .slideX(begin: 0.2, end: 0);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checklist,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          Text(
            'No habits yet',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Add your first habit to start building positive routines',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}