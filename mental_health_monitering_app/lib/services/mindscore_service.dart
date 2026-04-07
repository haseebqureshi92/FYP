import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MindScoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Calculate AI MindScore (0-100) based on various factors
  Future<int> calculateMindScore() async {
    final user = _auth.currentUser;
    if (user == null) return 50;

    try {
      // Get mood entries from last 30 days
      final moodEntries = await _getMoodEntries(days: 30);
      
      // Get journal entries from last 30 days
      final journalEntries = await _getJournalEntries(days: 30);
      
      // Get goals completion rate
      final goalsCompletionRate = await _getGoalsCompletionRate();
      
      // Get sleep tracking data
      final sleepQuality = await _getSleepQuality(days: 7);
      
      // Get activity consistency (streak)
      final consistencyScore = await _getConsistencyScore();

      // Calculate weighted score
      double moodScore = _calculateMoodScore(moodEntries);
      double journalScore = journalEntries.length >= 10 ? 20.0 : (journalEntries.length * 2.0);
      double goalsScore = goalsCompletionRate * 15.0;
      double sleepScore = sleepQuality * 15.0;
      double consistencyBonus = consistencyScore * 10.0;

      double totalScore = moodScore + journalScore + goalsScore + sleepScore + consistencyBonus;
      
      // Ensure score is between 0-100
      int finalScore = totalScore.round().clamp(0, 100);
      
      // Store the score in Firestore
      await _storeMindScore(finalScore);
      
      return finalScore;
    } catch (e) {
      return 50; // Default score if calculation fails
    }
  }

  /// Get mood entries from last N days
  Future<List<Map<String, dynamic>>> _getMoodEntries({required int days}) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoffDate))
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'mood': data['mood'] ?? 3,
          'timestamp': data['timestamp'],
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Calculate mood score (40% of total)
  double _calculateMoodScore(List<Map<String, dynamic>> entries) {
    if (entries.isEmpty) return 20.0; // Neutral default

    // Calculate average mood (1-5 scale)
    double avgMood = entries.fold<double>(
      0.0,
      (total, entry) {
        // Safely convert mood value to double
        final moodValue = entry['mood'];
        double moodDouble;
        if (moodValue is int) {
          moodDouble = moodValue.toDouble();
        } else if (moodValue is String) {
          // Convert string mood to number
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
              // Try to parse as a number if it's a numeric string
              final parsed = double.tryParse(normalized);
              moodDouble = parsed ?? 3.0; // Default to neutral
          }
        } else if (moodValue is num) {
          moodDouble = moodValue.toDouble();
        } else {
          moodDouble = 3.0; // Default to neutral
        }
        return total + moodDouble;
      },
    ) / entries.length;

    // Convert to 0-40 scale
    return ((avgMood - 1) / 4) * 40;
  }

  /// Get journal entries count
  Future<List<Map<String, dynamic>>> _getJournalEntries({required int days}) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journal')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoffDate))
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get goals completion rate (0-1)
  Future<double> _getGoalsCompletionRate() async {
    final user = _auth.currentUser;
    if (user == null) return 0.5;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('goals')
          .get();

      if (snapshot.docs.isEmpty) return 0.5;

      int completedGoals = snapshot.docs
          .where((doc) => doc.data()['completed'] == true)
          .length;

      return completedGoals / snapshot.docs.length;
    } catch (e) {
      return 0.5;
    }
  }

  /// Get average sleep quality (0-1)
  Future<double> _getSleepQuality({required int days}) async {
    final user = _auth.currentUser;
    if (user == null) return 0.5;

    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('sleep')
          .where('date', isGreaterThan: Timestamp.fromDate(cutoffDate))
          .get();

      if (snapshot.docs.isEmpty) return 0.5;

      // Calculate average quality (assuming 1-5 scale)
      double avgQuality = snapshot.docs.fold<double>(
        0.0,
        (total, doc) => total + ((doc.data()['quality'] ?? 3) as int).toDouble(),
      ) / snapshot.docs.length;

      return (avgQuality - 1) / 4; // Convert to 0-1 scale
    } catch (e) {
      return 0.5;
    }
  }

  /// Calculate consistency score based on activity streak
  Future<double> _getConsistencyScore() async {
    final user = _auth.currentUser;
    if (user == null) return 0.0;

    try {
      // Check last 7 days for any activity (mood, journal, or goals)
      int activeDays = 0;
      for (int i = 0; i < 7; i++) {
        final date = DateTime.now().subtract(Duration(days: i));
        final startOfDay = DateTime(date.year, date.month, date.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));

        final moodSnapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('moodEntries')
            .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
            .limit(1)
            .get();

        if (moodSnapshot.docs.isNotEmpty) {
          activeDays++;
        }
      }

      return activeDays / 7; // 0-1 scale
    } catch (e) {
      return 0.0;
    }
  }

  /// Store MindScore in Firestore
  Future<void> _storeMindScore(int score) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('mindScores')
          .add({
        'score': score,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Also update user document with latest score
      await _firestore.collection('users').doc(user.uid).update({
        'latestMindScore': score,
        'lastMindScoreUpdate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Ignore errors
    }
  }

  /// Get latest MindScore
  Future<int?> getLatestMindScore() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data()?['latestMindScore'] != null) {
        return doc.data()!['latestMindScore'] as int;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get MindScore trend (last 7 scores)
  Future<List<int>> getMindScoreTrend() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('mindScores')
          .orderBy('timestamp', descending: true)
          .limit(7)
          .get();

      return snapshot.docs
          .map((doc) => doc.data()['score'] as int)
          .toList()
          .reversed
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get MindScore category and message
  Map<String, dynamic> getMindScoreInfo(int score) {
    if (score >= 80) {
      return {
        'category': 'Excellent',
        'message': 'You\'re doing amazing! Keep up the great work.',
        'color': const Color(0xFF4CAF50),
        'icon': '🌟',
      };
    } else if (score >= 60) {
      return {
        'category': 'Good',
        'message': 'You\'re on the right track. Stay consistent!',
        'color': const Color(0xFF8BC34A),
        'icon': '😊',
      };
    } else if (score >= 40) {
      return {
        'category': 'Fair',
        'message': 'Room for improvement. Try our wellness activities!',
        'color': const Color(0xFFFF9800),
        'icon': '🙂',
      };
    } else if (score >= 20) {
      return {
        'category': 'Needs Attention',
        'message': 'Let\'s work together to improve your wellness.',
        'color': const Color(0xFFFF5722),
        'icon': '😟',
      };
    } else {
      return {
        'category': 'Critical',
        'message': 'Please consider seeking professional help.',
        'color': const Color(0xFFF44336),
        'icon': '😢',
      };
    }
  }
}
