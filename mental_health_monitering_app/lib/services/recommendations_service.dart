// Personalized Recommendations Service for Mental Health Monitoring
// This service provides personalized recommendations based on user data and patterns

import 'package:flutter/foundation.dart';

class RecommendationsService {
  // Generate personalized recommendations based on user data
  static List<Map<String, dynamic>> generateRecommendations({
    required List<Map<String, dynamic>> moodHistory,
    required List<Map<String, dynamic>> journalEntries,
    required List<Map<String, dynamic>> activityHistory,
    required Map<String, dynamic> userProfile,
  }) {
    final recommendations = <Map<String, dynamic>>[];

    try {
      // Analyze mood patterns
      if (moodHistory.isNotEmpty) {
        final moodAnalysis = _analyzeMoodPatterns(moodHistory);
        recommendations.addAll(moodAnalysis);
      }

      // Analyze journal content
      if (journalEntries.isNotEmpty) {
        final journalAnalysis = _analyzeJournalPatterns(journalEntries);
        recommendations.addAll(journalAnalysis);
      }

      // Analyze activity patterns
      if (activityHistory.isNotEmpty) {
        final activityAnalysis = _analyzeActivityPatterns(activityHistory);
        recommendations.addAll(activityAnalysis);
      }

      // Add general wellness recommendations
      recommendations.addAll(_generateGeneralRecommendations(userProfile));
    } catch (e) {
      debugPrint('Error generating recommendations: \$e');
      // Add fallback recommendations
      recommendations.addAll(getFallbackRecommendations());
    }

    // If still no recommendations after all processing, add fallbacks
    if (recommendations.isEmpty) {
      recommendations.addAll(getFallbackRecommendations());
    }

    // Remove duplicates and limit to 5 recommendations
    return _removeDuplicates(recommendations).take(5).toList();
  }

  // Analyze mood patterns and generate recommendations
  static double _convertMoodStringToDouble(String moodString) {
    switch (moodString.toLowerCase()) {
      case 'very sad':
        return 1.0;
      case 'sad':
        return 2.0;
      case 'neutral':
        return 3.0;
      case 'happy':
        return 4.0;
      case 'very happy':
        return 5.0;
      default:
        return 3.0; // Default to neutral
    }
  }

  static List<Map<String, dynamic>> _analyzeMoodPatterns(List<Map<String, dynamic>> moodHistory) {
    final recommendations = <Map<String, dynamic>>[];
    
    try {
      // Calculate average mood
      double avgMood = 0;
      if (moodHistory.isNotEmpty) {
        final sum = moodHistory.fold<double>(0, (sum, entry) {
          final moodValue = entry['mood'];
          double moodNum;
          if (moodValue is int) {
            moodNum = moodValue.toDouble();
          } else if (moodValue is String) {
            moodNum = _convertMoodStringToDouble(moodValue);
          } else if (moodValue is num) {
            moodNum = moodValue.toDouble();
          } else {
            moodNum = 3.0; // Default to neutral
          }
          return sum + moodNum;
        });
        avgMood = sum / moodHistory.length;
      }

      // Check for declining trend
      if (moodHistory.length >= 7) {
        final recentMoods = moodHistory.take(7).map((e) {
          final moodValue = e['mood'];
          if (moodValue is int) return moodValue.toDouble();
          if (moodValue is String) return _convertMoodStringToDouble(moodValue);
          if (moodValue is num) return moodValue.toDouble();
          return 3.0; // Default to neutral
        }).toList();
        final olderMoods = moodHistory.skip(7).take(7).map((e) {
          final moodValue = e['mood'];
          if (moodValue is int) return moodValue.toDouble();
          if (moodValue is String) return _convertMoodStringToDouble(moodValue);
          if (moodValue is num) return moodValue.toDouble();
          return 3.0; // Default to neutral
        }).toList();
        
        if (recentMoods.isNotEmpty && olderMoods.isNotEmpty) {
          final recentAvg = recentMoods.reduce((a, b) => a + b) / recentMoods.length;
          final olderAvg = olderMoods.reduce((a, b) => a + b) / olderMoods.length;
          
          if (recentAvg < olderAvg - 0.5) {
            recommendations.add({
              'title': 'Mood Decline Detected',
              'description': 'Your mood has been declining over the past week. Consider trying relaxation techniques or reaching out for support.',
              'category': 'mood',
              'priority': 'high',
              'action': 'breathing_exercise',
            });
          }
        }
      }

      // Check for consistently low mood
      if (avgMood < 2.5) {
        recommendations.add({
          'title': 'Consistently Low Mood',
          'description': 'Your average mood has been low. Consider speaking with a mental health professional or trying mood-boosting activities.',
          'category': 'mood',
          'priority': 'high',
          'action': 'professional_help',
        });
      } else if (avgMood < 3.0) {
        recommendations.add({
          'title': 'Room for Improvement',
          'description': 'Your mood could use a boost. Try engaging in activities you enjoy or connecting with supportive friends.',
          'category': 'mood',
          'priority': 'medium',
          'action': 'social_activity',
        });
      } else if (avgMood > 4.0) {
        recommendations.add({
          'title': 'Maintain Positive Momentum',
          'description': 'You\'re doing great! Keep up the positive habits that are working for you.',
          'category': 'mood',
          'priority': 'low',
          'action': 'journaling',
        });
      }
    } catch (e) {
      debugPrint('Error analyzing mood patterns: \$e');
    }

    return recommendations;
  }

  // Analyze journal patterns and generate recommendations
  static List<Map<String, dynamic>> _analyzeJournalPatterns(List<Map<String, dynamic>> journalEntries) {
    final recommendations = <Map<String, dynamic>>[];
    
    try {
      // Get recent entries
      final recentEntries = journalEntries.take(5).toList();
      
      // Check for negative sentiment patterns
      int negativeEntries = 0;
      for (var entry in recentEntries) {
        final content = entry['content'] as String? ?? '';
        if (_hasNegativeSentiment(content)) {
          negativeEntries++;
        }
      }
      
      if (negativeEntries >= 3) {
        recommendations.add({
          'title': 'Frequent Negative Thoughts',
          'description': 'Your recent journal entries show recurring negative thoughts. Consider cognitive behavioral techniques or speaking with a counselor.',
          'category': 'journal',
          'priority': 'medium',
          'action': 'cbt_exercise',
        });
      }

      // Check for lack of journaling
      if (journalEntries.length < 3) {
        recommendations.add({
          'title': 'Start Journaling',
          'description': 'Journaling can help process emotions and identify patterns. Try writing for 5 minutes each day.',
          'category': 'journal',
          'priority': 'low',
          'action': 'journaling',
        });
      }
    } catch (e) {
      debugPrint('Error analyzing journal patterns: \$e');
    }

    return recommendations;
  }

  // Analyze activity patterns and generate recommendations
  static List<Map<String, dynamic>> _analyzeActivityPatterns(List<Map<String, dynamic>> activityHistory) {
    final recommendations = <Map<String, dynamic>>[];
    
    try {
      // Check for lack of physical activity
      final exerciseActivities = activityHistory.where((activity) {
        final name = activity['name'] as String? ?? '';
        return name.toLowerCase().contains('exercise') || 
               name.toLowerCase().contains('walk') || 
               name.toLowerCase().contains('run') ||
               name.toLowerCase().contains('yoga');
      }).toList();
      
      if (exerciseActivities.length < 2) {
        recommendations.add({
          'title': 'Increase Physical Activity',
          'description': 'Regular physical activity can boost mood and reduce stress. Try a 10-minute walk daily.',
          'category': 'activity',
          'priority': 'medium',
          'action': 'exercise',
        });
      }

      // Check for consistent sleep tracking
      final sleepActivities = activityHistory.where((activity) {
        final name = activity['name'] as String? ?? '';
        return name.toLowerCase().contains('sleep');
      }).toList();
      
      if (sleepActivities.isEmpty) {
        recommendations.add({
          'title': 'Track Your Sleep',
          'description': 'Sleep quality affects mental health. Try tracking your sleep patterns to identify improvements.',
          'category': 'activity',
          'priority': 'low',
          'action': 'sleep_tracking',
        });
      }
    } catch (e) {
      debugPrint('Error analyzing activity patterns: \$e');
    }

    return recommendations;
  }

  // Generate general wellness recommendations
  static List<Map<String, dynamic>> _generateGeneralRecommendations(Map<String, dynamic> userProfile) {
    final recommendations = <Map<String, dynamic>>[];
    
    try {
      // Add mindfulness recommendation
      recommendations.add({
        'title': 'Practice Mindfulness',
        'description': 'Mindfulness can reduce stress and improve emotional regulation. Try 5 minutes of meditation daily.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'meditation',
      });
      
      // Add social connection recommendation
      recommendations.add({
        'title': 'Connect with Others',
        'description': 'Social connections are important for mental health. Reach out to a friend or family member today.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'social_activity',
      });
      
      // Add gratitude recommendation
      recommendations.add({
        'title': 'Practice Gratitude',
        'description': 'Focusing on gratitude can improve mood and outlook. Write down three things you\'re grateful for.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'gratitude',
      });
    } catch (e) {
      debugPrint('Error generating general recommendations: \$e');
    }

    return recommendations;
  }

  // Check if text has negative sentiment
  static bool _hasNegativeSentiment(String text) {
    try {
      final lowerText = text.toLowerCase();
      final negativeKeywords = [
        'sad', 'depressed', 'anxious', 'worried', 'stressed', 'frustrated',
        'angry', 'upset', 'disappointed', 'hurt', 'pain', 'suffering',
        'hopeless', 'helpless', 'miserable', 'terrible', 'awful', 'horrible'
      ];
      
      for (var keyword in negativeKeywords) {
        if (lowerText.contains(keyword)) {
          return true;
        }
      }
    } catch (e) {
      debugPrint('Error checking negative sentiment: \$e');
    }
    
    return false;
  }

  // Remove duplicate recommendations
  static List<Map<String, dynamic>> _removeDuplicates(List<Map<String, dynamic>> recommendations) {
    final seenTitles = <String>{};
    final uniqueRecommendations = <Map<String, dynamic>>[];
    
    for (var recommendation in recommendations) {
      final title = recommendation['title'] as String;
      if (!seenTitles.contains(title)) {
        seenTitles.add(title);
        uniqueRecommendations.add(recommendation);
      }
    }
    
    return uniqueRecommendations;
  }

  // Get action details for recommendation
  static Map<String, dynamic> getActionDetails(String action) {
    switch (action) {
      case 'breathing_exercise':
        return {
          'title': 'Breathing Exercise',
          'description': 'Try our guided breathing exercise to reduce stress and anxiety.',
          'icon': '🧘',
          'screen': 'breathing_exercise',
        };
      case 'professional_help':
        return {
          'title': 'Professional Help',
          'description': 'Connect with mental health professionals for personalized support.',
          'icon': '👨‍⚕️',
          'screen': 'professional_help',
        };
      case 'social_activity':
        return {
          'title': 'Social Connection',
          'description': 'Reach out to friends or family for support and connection.',
          'icon': '👥',
          'screen': null,
        };
      case 'cbt_exercise':
        return {
          'title': 'CBT Exercise',
          'description': 'Try cognitive behavioral techniques to challenge negative thoughts.',
          'icon': '🧠',
          'screen': 'journal',
        };
      case 'journaling':
        return {
          'title': 'Journaling',
          'description': 'Write down your thoughts and feelings to process emotions.',
          'icon': '📝',
          'screen': 'journal',
        };
      case 'exercise':
        return {
          'title': 'Physical Activity',
          'description': 'Engage in physical activity to boost mood and energy.',
          'icon': '🏃',
          'screen': null,
        };
      case 'sleep_tracking':
        return {
          'title': 'Sleep Tracking',
          'description': 'Monitor your sleep patterns to improve rest and mood.',
          'icon': '😴',
          'screen': 'sleep_tracker',
        };
      case 'meditation':
        return {
          'title': 'Meditation',
          'description': 'Practice mindfulness through guided meditation sessions.',
          'icon': '🧘',
          'screen': 'meditation',
        };
      case 'gratitude':
        return {
          'title': 'Gratitude Practice',
          'description': 'Focus on positive aspects of your life through gratitude exercises.',
          'icon': '🙏',
          'screen': 'journal',
        };
      default:
        return {
          'title': 'Wellness Activity',
          'description': 'Engage in activities that support your mental wellness.',
          'icon': '🌟',
          'screen': null,
        };
    }
  }

  // Fallback recommendations when data analysis fails
  static List<Map<String, dynamic>> getFallbackRecommendations() {
    return [
      {
        'title': 'Start Small',
        'description': 'Begin with small, manageable goals to build positive habits gradually.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'meditation',
      },
      {
        'title': 'Track Your Progress',
        'description': 'Keep a simple log of your mood and activities to identify patterns over time.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'mood_tracking',
      },
      {
        'title': 'Stay Consistent',
        'description': 'Consistency matters more than intensity. Small daily efforts lead to lasting change.',
        'category': 'wellness',
        'priority': 'medium',
        'action': 'habit_tracker',
      },
      {
        'title': 'Connect with Community',
        'description': 'Join our community forum to share experiences and get support from others.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'community',
      },
      {
        'title': 'Celebrate Wins',
        'description': 'Acknowledge and celebrate your progress, no matter how small.',
        'category': 'wellness',
        'priority': 'low',
        'action': 'journaling',
      },
    ];
  }
}