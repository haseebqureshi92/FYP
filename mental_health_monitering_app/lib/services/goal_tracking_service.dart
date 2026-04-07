// Goal Tracking Service for Mental Health Monitoring
// This service manages user goals, progress tracking, and reminders

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GoalTrackingService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a new goal
  static Future<String> createGoal({
    required String title,
    required String description,
    required DateTime targetDate,
    required String category,
    String? reminderTime,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final goalData = {
      'title': title,
      'description': description,
      'targetDate': targetDate,
      'category': category,
      'reminderTime': reminderTime,
      'progress': 0.0,
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final docRef = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .add(goalData);

    return docRef.id;
  }

  // Update goal progress
  static Future<void> updateGoalProgress(String goalId, double progress) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .doc(goalId)
        .update({
      'progress': progress,
      'completed': progress >= 1.0,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Mark goal as completed
  static Future<void> completeGoal(String goalId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .doc(goalId)
        .update({
      'progress': 1.0,
      'completed': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete a goal
  static Future<void> deleteGoal(String goalId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .doc(goalId)
        .delete();
  }

  // Get all goals for user
  static Stream<QuerySnapshot> getGoalsStream() {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Get active goals (not completed)
  static Stream<QuerySnapshot> getActiveGoalsStream() {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('completed', isEqualTo: false)
        .orderBy('targetDate')
        .snapshots();
  }

  // Get completed goals
  static Stream<QuerySnapshot> getCompletedGoalsStream() {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('completed', isEqualTo: true)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // Get goals by category
  static Stream<QuerySnapshot> getGoalsByCategory(String category) {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('category', isEqualTo: category)
        .orderBy('targetDate')
        .snapshots();
  }

  // Get goal statistics
  static Future<Map<String, dynamic>> getGoalStatistics() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final allGoalsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .get();

    final activeGoalsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('completed', isEqualTo: false)
        .get();

    final completedGoalsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('completed', isEqualTo: true)
        .get();

    // Calculate completion rate
    double completionRate = 0.0;
    if (allGoalsSnapshot.docs.isNotEmpty) {
      completionRate = completedGoalsSnapshot.docs.length / allGoalsSnapshot.docs.length;
    }

    // Calculate average progress
    double avgProgress = 0.0;
    if (activeGoalsSnapshot.docs.isNotEmpty) {
      double totalProgress = 0.0;
      for (var doc in activeGoalsSnapshot.docs) {
        totalProgress += (doc.data()['progress'] as num).toDouble();
      }
      avgProgress = totalProgress / activeGoalsSnapshot.docs.length;
    }

    return {
      'totalGoals': allGoalsSnapshot.docs.length,
      'activeGoals': activeGoalsSnapshot.docs.length,
      'completedGoals': completedGoalsSnapshot.docs.length,
      'completionRate': completionRate,
      'averageProgress': avgProgress,
    };
  }

  // Get goals expiring soon (within 7 days)
  static Stream<QuerySnapshot> getExpiringGoalsStream() {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final now = DateTime.now();
    final oneWeekFromNow = now.add(const Duration(days: 7));

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('completed', isEqualTo: false)
        .where('targetDate', isGreaterThanOrEqualTo: now)
        .where('targetDate', isLessThanOrEqualTo: oneWeekFromNow)
        .orderBy('targetDate')
        .snapshots();
  }

  // Get overdue goals
  static Stream<QuerySnapshot> getOverdueGoalsStream() {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final now = DateTime.now();

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('goals')
        .where('completed', isEqualTo: false)
        .where('targetDate', isLessThan: now)
        .orderBy('targetDate')
        .snapshots();
  }

  // Generate goal insights
  static Future<List<String>> generateGoalInsights() async {
    final insights = <String>[];
    
    try {
      final stats = await getGoalStatistics();
      
      if (stats['totalGoals'] == 0) {
        insights.add('Start by setting your first wellness goal!');
      } else {
        if (stats['completionRate'] > 0.7) {
          insights.add('Great job! You\'ve completed ${((stats['completionRate'] * 100).round())}% of your goals.');
        } else if (stats['completionRate'] < 0.3) {
          insights.add('Consider breaking down your goals into smaller, achievable steps.');
        }
        
        if (stats['activeGoals'] > 5) {
          insights.add('You have ${stats['activeGoals']} active goals. Focus on 2-3 at a time for better results.');
        }
        
        if (stats['averageProgress'] < 0.3) {
          insights.add('Your active goals need more attention. Try setting reminders to stay on track.');
        }
      }
    } catch (e) {
      // Silently handle errors to avoid disrupting the UI
    }
    
    return insights;
  }

  // Goal categories
  static List<Map<String, dynamic>> getGoalCategories() {
    return [
      {
        'id': 'mindfulness',
        'name': 'Mindfulness',
        'icon': '🧘',
        'color': 'teal',
      },
      {
        'id': 'physical',
        'name': 'Physical Health',
        'icon': '🏃',
        'color': 'orange',
      },
      {
        'id': 'social',
        'name': 'Social Connection',
        'icon': '👥',
        'color': 'purple',
      },
      {
        'id': 'sleep',
        'name': 'Sleep',
        'icon': '😴',
        'color': 'indigo',
      },
      {
        'id': 'nutrition',
        'name': 'Nutrition',
        'icon': '🥗',
        'color': 'green',
      },
      {
        'id': 'creativity',
        'name': 'Creativity',
        'icon': '🎨',
        'color': 'pink',
      },
      {
        'id': 'learning',
        'name': 'Learning',
        'icon': '📚',
        'color': 'blue',
      },
      {
        'id': 'other',
        'name': 'Other',
        'icon': '🌟',
        'color': 'grey',
      },
    ];
  }
}