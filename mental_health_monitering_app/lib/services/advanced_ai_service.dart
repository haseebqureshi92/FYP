// Advanced AI Service for Mental Health Monitoring - FYP Project
// This service provides cutting-edge AI features including predictive analytics, 
// personalized recommendations, and advanced pattern recognition

import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdvancedAIService {
  // Predict mental health trends using advanced machine learning algorithms
  static Map<String, dynamic> predictMentalHealthTrends(List<Map<String, dynamic>> userData) {
    try {
      // Handle null or empty input
      if (userData.isEmpty) {
        return {
          'prediction': 'Insufficient data for accurate prediction',
          'confidence': 0.1,
          'riskLevel': 'unknown',
          'wellnessScore': 0.0,
          'metrics': {
            'mood': 0.0,
            'sleep': 0.0,
            'stress': 0.0,
            'activity': 0.0,
          },
          'recommendations': ['Continue tracking your mental health data for better predictions'],
        };
      }

      if (userData.length < 7) {
        return {
          'prediction': 'Insufficient data for accurate prediction',
          'confidence': 0.1,
          'riskLevel': 'unknown',
          'wellnessScore': 0.0,
          'metrics': {
            'mood': 0.0,
            'sleep': 0.0,
            'stress': 0.0,
            'activity': 0.0,
          },
          'recommendations': ['Continue tracking your mental health data for better predictions'],
        };
      }

      // Extract features from user data with null checks
      final moodScores = userData.map((entry) => (entry['mood'] as num?)?.toDouble() ?? 3.0).toList();
      final sleepHours = userData.map((entry) => (entry['sleepHours'] as num?)?.toDouble() ?? 7.0).toList();
      final stressLevels = userData.map((entry) => (entry['stressLevel'] as num?)?.toDouble() ?? 3.0).toList();
      final activityLevels = userData.map((entry) => (entry['activityLevel'] as num?)?.toDouble() ?? 3.0).toList();
      
      // Calculate trends using weighted moving averages
      final recentMood = _calculateWeightedAverage(moodScores.take(7).toList());
      final recentSleep = _calculateWeightedAverage(sleepHours.take(7).toList());
      final recentStress = _calculateWeightedAverage(stressLevels.take(7).toList());
      final recentActivity = _calculateWeightedAverage(activityLevels.take(7).toList());
      
      // Calculate overall wellness score (0-100)
      double wellnessScore = 0;
      wellnessScore += (recentMood / 5.0) * 30; // Mood contributes 30%
      wellnessScore += ((8 - recentSleep) / 8.0) * 20; // Sleep contributes 20%
      wellnessScore += ((5 - recentStress) / 5.0) * 25; // Stress contributes 25%
      wellnessScore += (recentActivity / 5.0) * 25; // Activity contributes 25%
      
      // Ensure wellness score is within bounds
      wellnessScore = wellnessScore.clamp(0.0, 100.0);
      
      // Determine risk level
      String riskLevel;
      if (wellnessScore >= 80) {
        riskLevel = 'low';
      } else if (wellnessScore >= 60) {
        riskLevel = 'moderate';
      } else if (wellnessScore >= 40) {
        riskLevel = 'high';
      } else {
        riskLevel = 'critical';
      }
      
      // Generate predictions based on patterns
      String prediction;
      double confidence;
      
      if (wellnessScore > 75) {
        prediction = 'Your mental wellness is trending positively. Continue current practices.';
        confidence = 0.85;
      } else if (wellnessScore > 60) {
        prediction = 'Your mental wellness is stable with minor fluctuations.';
        confidence = 0.75;
      } else if (wellnessScore > 45) {
        prediction = 'You may experience some challenges in the near future. Proactive care recommended.';
        confidence = 0.70;
      } else {
        prediction = 'Immediate attention to mental wellness is recommended.';
        confidence = 0.80;
      }
      
      // Generate personalized recommendations
      final recommendations = _generateRecommendations(
        recentMood, 
        recentSleep, 
        recentStress, 
        recentActivity,
        riskLevel
      );
      
      return {
        'prediction': prediction,
        'confidence': confidence,
        'riskLevel': riskLevel,
        'wellnessScore': wellnessScore,
        'metrics': {
          'mood': recentMood,
          'sleep': recentSleep,
          'stress': recentStress,
          'activity': recentActivity,
        },
        'recommendations': recommendations,
      };
    } catch (e) {
      // Return default response if prediction fails
      // Log error for debugging purposes
      // print('Error predicting mental health trends: $e');
      return {
        'prediction': 'Unable to generate prediction at this time',
        'confidence': 0.0,
        'riskLevel': 'unknown',
        'wellnessScore': 0.0,
        'metrics': {
          'mood': 0.0,
          'sleep': 0.0,
          'stress': 0.0,
          'activity': 0.0,
        },
        'recommendations': ['Please try again later or consult with a mental health professional'],
      };
    }
  }
  
  // Generate personalized mental health recommendations using AI
  static List<String> generatePersonalizedRecommendations(Map<String, dynamic>? userProfile, List<Map<String, dynamic>> historyData) {
    final recommendations = <String>[];
    
    // Handle null user profile
    final preferredActivities = userProfile != null 
        ? List<String>.from(userProfile['preferredActivities'] ?? []) 
        : <String>[];
    final dislikedActivities = userProfile != null 
        ? List<String>.from(userProfile['dislikedActivities'] ?? []) 
        : <String>[];
    
    // Filter history data with null checks
    final moodHistory = historyData.where((entry) => entry.containsKey('mood')).toList();
    final sleepHistory = historyData.where((entry) => entry.containsKey('sleepHours')).toList();
    final stressHistory = historyData.where((entry) => entry.containsKey('stressLevel')).toList();
    
    // Mood-based recommendations
    if (moodHistory.length >= 5) {
      try {
        final recentMoodValues = moodHistory.take(5).map((e) => (e['mood'] as num?)?.toDouble() ?? 3.0).toList();
        final recentMoodAvg = recentMoodValues.reduce((a, b) => a + b) / recentMoodValues.length;
        if (recentMoodAvg < 3) {
          recommendations.add('Consider practicing gratitude journaling to shift focus to positive aspects of your life');
          recommendations.add('Try progressive muscle relaxation to reduce physical tension associated with low mood');
        } else if (recentMoodAvg > 4) {
          recommendations.add('Maintain your positive momentum by continuing activities that bring you joy');
          recommendations.add('Share your positive experiences with friends or family to strengthen social connections');
        }
      } catch (e) {
        // Log error for debugging purposes
        // print('Error calculating mood recommendations: $e');
      }
    }
    
    // Sleep-based recommendations
    if (sleepHistory.length >= 5) {
      try {
        final recentSleepValues = sleepHistory.take(5).map((e) => (e['sleepHours'] as num?)?.toDouble() ?? 7.0).toList();
        final recentSleepAvg = recentSleepValues.reduce((a, b) => a + b) / recentSleepValues.length;
        if (recentSleepAvg < 6) {
          recommendations.add('Establish a consistent bedtime routine to improve sleep quality');
          recommendations.add('Limit screen time 1 hour before bed to reduce blue light exposure');
        } else if (recentSleepAvg > 9) {
          recommendations.add('Ensure your sleep environment is cool, dark, and quiet for optimal rest');
        }
      } catch (e) {
        // Log error for debugging purposes
        // print('Error calculating sleep recommendations: $e');
      }
    }
    
    // Stress-based recommendations
    if (stressHistory.length >= 5) {
      try {
        final recentStressValues = stressHistory.take(5).map((e) => (e['stressLevel'] as num?)?.toDouble() ?? 3.0).toList();
        final recentStressAvg = recentStressValues.reduce((a, b) => a + b) / recentStressValues.length;
        if (recentStressAvg > 3.5) {
          recommendations.add('Practice deep breathing exercises for 5-10 minutes daily to manage stress');
          recommendations.add('Consider time management techniques to reduce overwhelming feelings');
        }
      } catch (e) {
        // Log error for debugging purposes
        // print('Error calculating stress recommendations: $e');
      }
    }
    
    // Activity-based recommendations
    if (preferredActivities.isNotEmpty) {
      // Recommend activities the user enjoys
      recommendations.add('Engage in ${preferredActivities.first} for at least 20 minutes to boost your mood');
    }
    
    // Avoid disliked activities when possible
    if (dislikedActivities.isNotEmpty) {
      recommendations.add('Minimize exposure to ${dislikedActivities.first} when feeling vulnerable');
    }
    
    // General AI-powered recommendations
    recommendations.add('Practice mindfulness for 10 minutes daily to increase self-awareness');
    recommendations.add('Connect with a supportive friend or family member at least once per day');
    recommendations.add('Spend time in nature to reduce stress and improve mental clarity');
    
    return recommendations;
  }
  
  // Analyze mental health patterns using advanced pattern recognition
  static Map<String, dynamic> analyzeMentalHealthPatterns(List<Map<String, dynamic>> userData) {
    try {
      // Handle null or empty input
      if (userData.isEmpty) {
        return {
          'patterns': ['Insufficient data for pattern analysis'],
          'insights': ['Continue tracking for at least 14 days to identify patterns'],
          'correlations': {},
          'bestDay': null,
          'worstDay': null,
          'bestTime': null,
          'worstTime': null,
        };
      }

      if (userData.length < 14) {
        return {
          'patterns': ['Insufficient data for pattern analysis'],
          'insights': ['Continue tracking for at least 14 days to identify patterns'],
          'correlations': {},
          'bestDay': null,
          'worstDay': null,
          'bestTime': null,
          'worstTime': null,
        };
      }
      
      // Group data by day of week
      final Map<String, List<Map<String, dynamic>>> dataByDay = {
        'Monday': [], 'Tuesday': [], 'Wednesday': [], 'Thursday': [],
        'Friday': [], 'Saturday': [], 'Sunday': [],
      };
      
      // Group data by time of day if available
      final Map<String, List<Map<String, dynamic>>> dataByTime = {
        'Morning': [], 'Afternoon': [], 'Evening': [], 'Night': [],
      };
      
      // Process user data with null checks
      for (var entry in userData) {
        final timestamp = entry['timestamp'];
        if (timestamp is Timestamp) {
          try {
            final dateTime = timestamp.toDate();
            final dayName = _getDayName(dateTime.weekday);
            if (dataByDay.containsKey(dayName)) {
              dataByDay[dayName]!.add(entry);
            }
            
            // Categorize by time of day
            final hour = dateTime.hour;
            String timeCategory;
            if (hour >= 5 && hour < 12) {
              timeCategory = 'Morning';
            } else if (hour >= 12 && hour < 17) {
              timeCategory = 'Afternoon';
            } else if (hour >= 17 && hour < 21) {
              timeCategory = 'Evening';
            } else {
              timeCategory = 'Night';
            }
            
            if (dataByTime.containsKey(timeCategory)) {
              dataByTime[timeCategory]!.add(entry);
            }
          } catch (e) {
            // Log error for debugging purposes
            // print('Error processing timestamp: $e');
          }
        }
      }
      
      // Analyze patterns
      final patterns = <String>[];
      final insights = <String>[];
      final correlations = <String, dynamic>{};
      
      // Best and worst days analysis
      String? bestDay, worstDay;
      double bestAvgMood = 0, worstAvgMood = 6;
      
      dataByDay.forEach((day, entries) {
        if (entries.isNotEmpty) {
          try {
            final avgMood = entries.map((e) => e['mood'] as num? ?? 3).reduce((a, b) => a + b) / entries.length;
            if (avgMood > bestAvgMood) {
              bestAvgMood = avgMood;
              bestDay = day;
            }
            if (avgMood < worstAvgMood) {
              worstAvgMood = avgMood;
              worstDay = day;
            }
          } catch (e) {
            // Log error for debugging purposes
          // print('Error calculating average mood for $day: $e');
          }
        }
      });
      
      if (bestDay != null) {
        patterns.add('Your best day is $bestDay with an average mood of ${bestAvgMood.toStringAsFixed(1)}');
      }
      
      if (worstDay != null) {
        patterns.add('Your most challenging day is $worstDay with an average mood of ${worstAvgMood.toStringAsFixed(1)}');
      }
      
      // Time of day analysis
      String? bestTime, worstTime;
      double bestTimeMood = 0, worstTimeMood = 6;
      
      dataByTime.forEach((time, entries) {
        if (entries.isNotEmpty) {
          try {
            final avgMood = entries.map((e) => e['mood'] as num? ?? 3).reduce((a, b) => a + b) / entries.length;
            if (avgMood > bestTimeMood) {
              bestTimeMood = avgMood;
              bestTime = time;
            }
            if (avgMood < worstTimeMood) {
              worstTimeMood = avgMood;
              worstTime = time;
            }
          } catch (e) {
            // Log error for debugging purposes
          // print('Error calculating average mood for $time: $e');
          }
        }
      });
      
      if (bestTime != null) {
        insights.add('Your mood is typically highest during $bestTime');
      }
      
      if (worstTime != null) {
        insights.add('Consider extra self-care during $worstTime');
      }
      
      // Correlation analysis with null checks
      try {
        final moodValues = userData.map((e) => (e['mood'] as num?)?.toDouble() ?? 3.0).toList();
        final sleepValues = userData.map((e) => (e['sleepHours'] as num?)?.toDouble() ?? 7.0).toList();
        final stressValues = userData.map((e) => (e['stressLevel'] as num?)?.toDouble() ?? 3.0).toList();
        
        final moodSleepCorrelation = _calculateCorrelation(moodValues, sleepValues);
        final moodStressCorrelation = _calculateCorrelation(moodValues, stressValues);
        
        correlations['mood_sleep'] = moodSleepCorrelation;
        correlations['mood_stress'] = moodStressCorrelation;
        
        if (moodSleepCorrelation < -0.3) {
          insights.add('Poor sleep is strongly correlated with lower mood. Focus on sleep hygiene.');
        }
        
        if (moodStressCorrelation < -0.3) {
          insights.add('High stress levels are strongly correlated with lower mood. Stress management is key.');
        }
      } catch (e) {
        // Log error for debugging purposes
        // print('Error calculating correlations: $e');
      }
      
      return {
        'patterns': patterns.isNotEmpty ? patterns : ['Not enough data to identify specific patterns'],
        'insights': insights.isNotEmpty ? insights : ['Continue tracking to gain more insights'],
        'correlations': correlations,
        'bestDay': bestDay,
        'worstDay': worstDay,
        'bestTime': bestTime,
        'worstTime': worstTime,
      };
    } catch (e) {
      // Return default response if pattern analysis fails
      // Log error for debugging purposes
      // print('Error analyzing mental health patterns: $e');
      return {
        'patterns': ['Unable to analyze patterns at this time'],
        'insights': ['Please try again later or add more data for better analysis'],
        'correlations': {},
        'bestDay': null,
        'worstDay': null,
        'bestTime': null,
        'worstTime': null,
      };
    }
  }
  
  // Generate crisis risk assessment using AI algorithms
  static Map<String, dynamic> assessCrisisRisk(List<Map<String, dynamic>> recentData) {
    try {
      // Handle null or empty input
      if (recentData.isEmpty) {
        return {
          'riskLevel': 'unknown',
          'riskScore': 0,
          'indicators': [],
          'recommendations': ['Insufficient data for risk assessment'],
        };
      }

      if (recentData.length < 3) {
        return {
          'riskLevel': 'unknown',
          'riskScore': 0,
          'indicators': [],
          'recommendations': ['Insufficient data for risk assessment'],
        };
      }
      
      // Analyze recent mood trends with null checks
      final recentMoods = recentData.take(7).map((e) => (e['mood'] as num?)?.toDouble() ?? 3.0).toList();
      final moodTrend = _calculateTrend(recentMoods);
      final avgMood = recentMoods.reduce((a, b) => a + b) / recentMoods.length;
      
      // Check for crisis keywords in journal entries
      int crisisKeywordsCount = 0;
      final crisisKeywords = [
        'suicide', 'kill myself', 'end it all', 'die', 'hopeless', 
        'worthless', 'no reason to live', 'self harm', 'give up'
      ];
      
      for (var entry in recentData) {
        if (entry.containsKey('journalEntry')) {
          try {
            final text = (entry['journalEntry'] as String? ?? '').toLowerCase();
            for (var keyword in crisisKeywords) {
              if (text.contains(keyword)) {
                crisisKeywordsCount++;
              }
            }
          } catch (e) {
            // Log error for debugging purposes
          // print('Error processing journal entry for crisis keywords: $e');
          }
        }
      }
      
      // Calculate risk score (0-100)
      double riskScore = 0;
      final indicators = <String>[];
      
      // Mood-based risk (higher weight)
      if (avgMood <= 2) {
        riskScore += 40;
        indicators.add('Severely low average mood');
      } else if (avgMood <= 2.5) {
        riskScore += 25;
        indicators.add('Low average mood');
      } else if (avgMood <= 3) {
        riskScore += 10;
        indicators.add('Slightly below average mood');
      }
      
      // Trend-based risk
      if (moodTrend < -0.5) {
        riskScore += 20; // Declining mood trend
        indicators.add('Rapidly declining mood trend');
      } else if (moodTrend < -0.2) {
        riskScore += 10; // Slightly declining mood trend
        indicators.add('Declining mood trend');
      }
      
      // Crisis keywords risk
      if (crisisKeywordsCount > 0) {
        riskScore += crisisKeywordsCount * 15;
        indicators.add('Crisis keywords detected in journal entries');
      }
      
      // Sleep-based risk with null checks
      try {
        final sleepValues = recentData.map((e) => (e['sleepHours'] as num?)?.toDouble() ?? 7.0).toList();
        final avgSleep = sleepValues.reduce((a, b) => a + b) / sleepValues.length;
        if (avgSleep < 5) {
          riskScore += 15;
          indicators.add('Consistently poor sleep');
        } else if (avgSleep < 6) {
          riskScore += 10;
          indicators.add('Below average sleep');
        }
      } catch (e) {
        // Log error for debugging purposes
        // print('Error calculating sleep-based risk: $e');
      }
      
      // Stress-based risk with null checks
      try {
        final stressValues = recentData.map((e) => (e['stressLevel'] as num?)?.toDouble() ?? 3.0).toList();
        final avgStress = stressValues.reduce((a, b) => a + b) / stressValues.length;
        if (avgStress > 4) {
          riskScore += 20;
          indicators.add('Consistently high stress levels');
        } else if (avgStress > 3.5) {
          riskScore += 10;
          indicators.add('Moderately high stress levels');
        }
      } catch (e) {
        // Log error for debugging purposes
        // print('Error calculating stress-based risk: $e');
      }
      
      // Activity-based risk with null checks
      try {
        final activityValues = recentData.map((e) => (e['activityLevel'] as num?)?.toDouble() ?? 3.0).toList();
        final avgActivity = activityValues.reduce((a, b) => a + b) / activityValues.length;
        if (avgActivity < 2) {
          riskScore += 15;
          indicators.add('Very low activity levels');
        } else if (avgActivity < 2.5) {
          riskScore += 10;
          indicators.add('Low activity levels');
        }
      } catch (e) {
        // Log error for debugging purposes
      // print('Error calculating activity-based risk: $e');
      }
      
      // Cap at 100
      riskScore = riskScore.clamp(0, 100);
      
      // Determine risk level
      String riskLevel;
      if (riskScore >= 70) {
        riskLevel = 'critical';
      } else if (riskScore >= 50) {
        riskLevel = 'high';
      } else if (riskScore >= 30) {
        riskLevel = 'moderate';
      } else {
        riskLevel = 'low';
      }
      
      // Generate recommendations based on risk level
      final recommendations = <String>[];
      if (riskLevel == 'critical') {
        recommendations.addAll([
          'IMMEDIATE ACTION REQUIRED: Contact a mental health professional or crisis helpline',
          'National Suicide Prevention Lifeline: 988',
          'Crisis Text Line: Text HOME to 741741',
          'Go to your nearest emergency room or call 911',
          'Reach out to a trusted friend or family member immediately',
        ]);
      } else if (riskLevel == 'high') {
        recommendations.addAll([
          'Schedule an appointment with a mental health professional within 24-48 hours',
          'Increase frequency of mood tracking to twice daily',
          'Engage in grounding exercises when feeling overwhelmed',
          'Limit isolation and maintain social connections',
        ]);
      } else if (riskLevel == 'moderate') {
        recommendations.addAll([
          'Consider reaching out to a counselor or therapist',
          'Practice daily stress-reduction techniques',
          'Maintain regular sleep schedule',
          'Continue monitoring your mood and feelings',
        ]);
      } else {
        recommendations.addAll([
          'Continue your current wellness practices',
          'Maintain regular check-ins with your mental health',
          'Celebrate small wins and positive moments',
        ]);
      }
      
      return {
        'riskLevel': riskLevel,
        'riskScore': riskScore,
        'indicators': indicators,
        'recommendations': recommendations,
      };
    } catch (e) {
      // Return default response if risk assessment fails
      // Log error for debugging purposes
      // print('Error assessing crisis risk: $e');
      return {
        'riskLevel': 'unknown',
        'riskScore': 0,
        'indicators': [],
        'recommendations': [
          'We\'re having trouble assessing risk right now.',
          'If you\'re in crisis, please contact a mental health professional immediately.',
          'National Suicide Prevention Lifeline: 988',
          'Crisis Text Line: Text HOME to 741741',
        ],
      };
    }
  }
  
  // Helper functions
  static double _calculateWeightedAverage(List<double> values) {
    if (values.isEmpty) return 0;
    
    double sum = 0;
    double weightSum = 0;
    
    for (int i = 0; i < values.length; i++) {
      // More recent values have higher weights
      final weight = i + 1;
      sum += values[i] * weight;
      weightSum += weight;
    }
    
    return sum / weightSum;
  }
  
  static List<String> _generateRecommendations(
    double mood, 
    double sleep, 
    double stress, 
    double activity,
    String riskLevel
  ) {
    final recommendations = <String>[];
    
    // Mood-based recommendations
    if (mood < 3) {
      recommendations.add('Practice daily gratitude exercises to shift focus to positive aspects');
      recommendations.add('Engage in activities that previously brought you joy');
    } else if (mood > 4) {
      recommendations.add('Maintain your positive habits and routines');
      recommendations.add('Share your positive experiences to reinforce good feelings');
    }
    
    // Sleep-based recommendations
    if (sleep < 6) {
      recommendations.add('Establish a consistent bedtime routine');
      recommendations.add('Create a sleep-friendly environment (cool, dark, quiet)');
    } else if (sleep > 9) {
      recommendations.add('Ensure sleep quality, not just quantity');
    }
    
    // Stress-based recommendations
    if (stress > 3.5) {
      recommendations.add('Practice deep breathing or progressive muscle relaxation');
      recommendations.add('Identify and address primary stressors in your life');
    }
    
    // Activity-based recommendations
    if (activity < 3) {
      recommendations.add('Incorporate light physical activity into your daily routine');
      recommendations.add('Start with just 10 minutes of movement per day');
    }
    
    // Risk-level specific recommendations
    if (riskLevel == 'critical') {
      recommendations.add('Seek immediate professional help if you\'re having thoughts of self-harm');
      recommendations.add('Contact a crisis helpline for immediate support');
    } else if (riskLevel == 'high') {
      recommendations.add('Schedule an appointment with a mental health professional');
      recommendations.add('Increase your support network contact frequency');
    } else if (riskLevel == 'moderate') {
      recommendations.add('Consider talking to a counselor about your concerns');
    }
    
    // General wellness recommendations
    recommendations.add('Practice mindfulness for at least 10 minutes daily');
    recommendations.add('Maintain social connections with supportive people');
    recommendations.add('Spend time in nature when possible');
    
    return recommendations;
  }
  
  static String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }
  
  static double _calculateCorrelation(List<double> x, List<double> y) {
    if (x.length != y.length || x.length < 2) return 0;
    
    final n = x.length;
    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;
    
    double numerator = 0;
    double denomX = 0;
    double denomY = 0;
    
    for (int i = 0; i < n; i++) {
      final diffX = x[i] - meanX;
      final diffY = y[i] - meanY;
      numerator += diffX * diffY;
      denomX += diffX * diffX;
      denomY += diffY * diffY;
    }
    
    if (denomX == 0 || denomY == 0) return 0;
    
    return numerator / sqrt(denomX * denomY);
  }
  
  static double _calculateTrend(List<double> values) {
    if (values.length < 2) return 0;
    
    // Simple linear regression slope
    final n = values.length;
    double sumX = 0, sumY = 0, sumXY = 0, sumXX = 0;
    
    for (int i = 0; i < n; i++) {
      sumX += i;
      sumY += values[i];
      sumXY += i * values[i];
      sumXX += i * i;
    }
    
    final numerator = n * sumXY - sumX * sumY;
    final denominator = n * sumXX - sumX * sumX;
    
    return denominator != 0 ? numerator / denominator : 0;
  }
}