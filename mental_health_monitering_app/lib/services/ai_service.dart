import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'ai_model_service.dart';
import 'self_training_ai_service.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  final AIModelService _modelService = AIModelService();
  final SelfTrainingAIService _selfTrainingService = SelfTrainingAIService();

  // Initialize the service
  Future<void> initialize() async {
    await _selfTrainingService.initialize();
  }

  // Automatically train models with new data
  Future<void> autoTrainModels() async {
    await _selfTrainingService.autoTrainModels();
  }

  // Get model metrics from self-training service
  Future<Map<String, dynamic>> getModelMetrics() async {
    return await _selfTrainingService.getModelMetrics();
  }

  // Helper method to convert mood string to integer value
  int _convertMoodStringToInt(String moodString) {
    final normalized = moodString.toLowerCase().trim();
    switch (normalized) {
      case 'very sad':
      case 'verysad':
        return 1;
      case 'sad':
        return 2;
      case 'neutral':
      case 'average':
        return 3;
      case 'happy':
        return 4;
      case 'very happy':
      case 'veryhappy':
        return 5;
      default:
        // Try to parse as a number if it's a numeric string
        final parsed = int.tryParse(normalized);
        return parsed ?? 3; // Default to neutral
    }
  }

  // Mood pattern analysis using self-training models
  Future<Map<String, dynamic>> analyzeMoodPatterns() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Get self-trained model prediction
      final selfTrainedResult = await _selfTrainingService.predictMood();
      
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      if (snapshot.docs.isEmpty) return {};

      final moods = snapshot.docs.map((doc) {
              final moodValue = doc['mood'];
              if (moodValue is int) return moodValue;
              if (moodValue is String) {
                // Try to convert string mood to integer value
                final numericValue = _convertMoodStringToInt(moodValue);
                return numericValue;
              }
              // If it's a number but not int, convert to int
              if (moodValue is num) return moodValue.toInt();
              // Default to neutral mood
              return 3;
            }).toList();
      // final timestamps = snapshot.docs.map((doc) => (doc['timestamp'] as Timestamp).toDate()).toList(); // Unused

      // Use trained model to predict mood patterns
      final modelResult = await _modelService.predictMoodWithModel();
      
      // Calculate traditional metrics
      if (moods.isEmpty) return {};
      // Moods are already non-null from the query, cast directly
      final validMoods = moods.cast<int>().toList();
      if (validMoods.isEmpty) return {};
      
      double avgMood = validMoods.reduce((a, b) => a + b).toDouble() / validMoods.length;
      double moodVariation = 0;
      for (int mood in validMoods) {
        moodVariation += math.pow(mood - avgMood, 2).toDouble();
      }
      moodVariation = math.sqrt(moodVariation / validMoods.length);

      // Predict next mood using model
      final predictedMood = selfTrainedResult['predictedMood'] ?? modelResult['predictedMood'] ?? avgMood;

      // Identify patterns
      List<int> happyDays = [];
      List<int> sadDays = [];
      for (int i = 0; i < moods.length; i++) {
        if (moods[i] >= 4) happyDays.add(i);
        if (moods[i] <= 2) sadDays.add(i);
      }

      return {
        'averageMood': avgMood,
        'moodVariation': moodVariation,
        'predictedMood': predictedMood,
        'modelAccuracy': selfTrainedResult['modelAccuracy'] ?? modelResult['modelAccuracy'] ?? 0.5,
        'modelTrend': selfTrainedResult['trend'] ?? 0.0,
        'happyDaysCount': happyDays.length,
        'sadDaysCount': sadDays.length,
        'trend': avgMood > 3 ? 'improving' : avgMood < 3 ? 'declining' : 'stable',
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error analyzing mood patterns: $e');
      return {};
    }
  }

  // Emotion correlation analysis using self-training models
  Future<Map<String, dynamic>> analyzeEmotionCorrelations() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Get self-trained model analysis
      final selfTrainedResult = await _selfTrainingService.analyzeEmotionCorrelation();
      
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final journalSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      if (moodSnapshot.docs.isEmpty || journalSnapshot.docs.isEmpty) return {};

      // Use trained model for emotion correlation
      final modelResult = await _modelService.analyzeEmotionCorrelationModel();

      // Create a map of dates to moods
      Map<DateTime, int> moodMap = {};
      for (var doc in moodSnapshot.docs) {
        final timestamp = (doc['timestamp'] as Timestamp).toDate();
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
        
        // Safely convert mood value to int
        final moodValue = doc['mood'];
        int moodInt;
        if (moodValue is int) {
          moodInt = moodValue;
        } else if (moodValue is String) {
          moodInt = _convertMoodStringToInt(moodValue);
        } else if (moodValue is num) {
          moodInt = moodValue.toInt();
        } else {
          moodInt = 3; // Default to neutral
        }
        moodMap[date] = moodInt;
      }

      // Analyze correlations with journal content
      List<String> positiveWords = ['happy', 'joy', 'love', 'excited', 'great', 'wonderful', 'amazing', 'fantastic', 'perfect', 'beautiful'];
      List<String> negativeWords = ['sad', 'angry', 'frustrated', 'hate', 'terrible', 'awful', 'horrible', 'disappointed', 'anxious', 'worried'];

      int positiveCount = 0;
      int negativeCount = 0;
      int totalWords = 0;

      for (var doc in journalSnapshot.docs) {
        final content = doc.data()['content'] as String? ?? '';
        final timestamp = (doc.data()['timestamp'] as Timestamp?)?.toDate();
        
        if (timestamp == null) continue; // Skip if timestamp is null
        
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);

        if (moodMap.containsKey(date)) {
          final words = content.toLowerCase().split(' ');
          totalWords += words.length;

          for (var word in words) {
            if (positiveWords.any((posWord) => word.contains(posWord))) {
              positiveCount++;
            }
            if (negativeWords.any((negWord) => word.contains(negWord))) {
              negativeCount++;
            }
          }
        }
      }

      return {
        'positiveWordCorrelation': positiveCount / (totalWords > 0 ? totalWords : 1),
        'negativeWordCorrelation': negativeCount / (totalWords > 0 ? totalWords : 1),
        'totalPositiveWords': positiveCount,
        'totalNegativeWords': negativeCount,
        'totalWordsAnalyzed': totalWords,
        'modelAccuracy': selfTrainedResult['modelAccuracy'] ?? modelResult['modelAccuracy'] ?? 0.5,
        'positiveCorrelations': selfTrainedResult['positiveCorrelations'] ?? modelResult['positiveCorrelations'] ?? {},
        'negativeCorrelations': selfTrainedResult['negativeCorrelations'] ?? modelResult['negativeCorrelations'] ?? {},
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error analyzing emotion correlations: $e');
      return {};
    }
  }

  // Wellness prediction using self-training models
  Future<Map<String, dynamic>> predictWellness() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Get self-trained model prediction
      final selfTrainedResult = await _selfTrainingService.predictWellness();
      
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      // final journalSnapshot = await FirebaseFirestore.instance
          // .collection('users')
          // .doc(user.uid)
          // .collection('journalEntries')
          // .orderBy('timestamp', descending: true)
          // .limit(30)
          // .get(); // Unused

      if (moodSnapshot.docs.isEmpty) return {};

      final moods = moodSnapshot.docs.map((doc) {
        final moodValue = doc['mood'];
        if (moodValue is int) return moodValue;
        if (moodValue is String) {
          return _convertMoodStringToInt(moodValue);
        }
        if (moodValue is num) return moodValue.toInt();
        return 3; // Default to neutral
      }).toList();
      
      if (moods.isEmpty) return {};
      double avgMood = moods.reduce((a, b) => a + b) / moods.length;

      // Use trained model for wellness prediction
      final modelResult = await _modelService.predictWellnessWithModel();

      // Calculate wellness score based on mood stability and trends
      double wellnessScore = selfTrainedResult['wellnessScore'] ?? modelResult['wellnessScore'] ?? ((avgMood / 5.0) * 100); // Convert to percentage
      
      // Adjust based on mood stability
      double moodStability = 0;
      if (moods.length > 1) {
        double variance = 0;
        for (int mood in moods) {
          variance += math.pow(mood - avgMood, 2).toDouble();
        }
        variance = variance / moods.length;
        moodStability = (1 - variance / 4) * 100; // Max variance is 4 (5-1)^2
        wellnessScore = (wellnessScore + moodStability) / 2;
      }

      // Generate personalized recommendations using model
      List<String> recommendations = selfTrainedResult['recommendations'] as List<String>? ?? modelResult['recommendations'] as List<String>? ?? [];
      if (recommendations.isEmpty) {
        if (avgMood < 3) {
          recommendations.add('Consider speaking with a mental health professional');
          recommendations.add('Try meditation or breathing exercises');
          recommendations.add('Engage in physical activities');
        } else if (avgMood < 4) {
          recommendations.add('Spend time with loved ones');
          recommendations.add('Practice gratitude journaling');
          recommendations.add('Get more sleep and maintain a routine');
        } else {
          recommendations.add('Keep up the good work!');
          recommendations.add('Maintain your positive habits');
          recommendations.add('Consider helping others to maintain your positive mood');
        }
      }

      return {
        'wellnessScore': wellnessScore.round(),
        'recommendations': recommendations,
        'averageMood': avgMood,
        'moodStability': moodStability,
        'modelAccuracy': selfTrainedResult['modelAccuracy'] ?? modelResult['modelAccuracy'] ?? 0.5,
        'modelTrend': selfTrainedResult['trend'] ?? 0.0,
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error predicting wellness: $e');
      return {};
    }
  }

  // Mood trigger detection using trained models
  Future<Map<String, dynamic>> detectMoodTriggers() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      final journalSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      if (journalSnapshot.docs.isEmpty || moodSnapshot.docs.isEmpty) return {};

      // Create a map of dates to moods
      Map<DateTime, int> moodMap = {};
      for (var doc in moodSnapshot.docs) {
        final timestamp = (doc['timestamp'] as Timestamp).toDate();
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
        
        // Safely convert mood value to int
        final moodValue = doc['mood'];
        int moodInt;
        if (moodValue is int) {
          moodInt = moodValue;
        } else if (moodValue is String) {
          moodInt = _convertMoodStringToInt(moodValue);
        } else if (moodValue is num) {
          moodInt = moodValue.toInt();
        } else {
          moodInt = 3; // Default to neutral
        }
        moodMap[date] = moodInt;
      }

      // Analyze journal content for triggers
      List<String> positiveTriggers = [];
      List<String> negativeTriggers = [];

      for (var doc in journalSnapshot.docs) {
        final content = doc.data()['content'] as String? ?? '';
        final timestamp = (doc.data()['timestamp'] as Timestamp?)?.toDate();
        
        if (timestamp == null) continue; // Skip if timestamp is null
        
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);

        if (moodMap.containsKey(date)) {
          final mood = moodMap[date]!;
          final sentiment = await _analyzeSentiment(content);
          
          if (mood >= 4 && sentiment == 'positive') {
            // Likely positive trigger
            positiveTriggers.addAll(_extractKeyPhrases(content));
          } else if (mood <= 2 && sentiment == 'negative') {
            // Likely negative trigger
            negativeTriggers.addAll(_extractKeyPhrases(content));
          }
        }
      }

      // Get top triggers
      final topPositiveTriggers = _getTopEntries(positiveTriggers, 5);
      final topNegativeTriggers = _getTopEntries(negativeTriggers, 5);

      return {
        'positiveTriggers': topPositiveTriggers,
        'negativeTriggers': topNegativeTriggers,
        'totalPositiveTriggers': topPositiveTriggers.length,
        'totalNegativeTriggers': topNegativeTriggers.length,
      };
    } catch (e) {
      debugPrint('Error detecting mood triggers: $e');
      return {};
    }
  }

  // New Feature: Stress Level Prediction using self-training models
  Future<Map<String, dynamic>> predictStressLevel() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Get self-trained model prediction
      final selfTrainedResult = await _selfTrainingService.predictStress();
      
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      if (moodSnapshot.docs.isEmpty) return {};

      // Use trained model for stress prediction
      final modelResult = await _modelService.predictStressWithModel();

      final moods = moodSnapshot.docs.map((doc) {
        final moodValue = doc['mood'];
        if (moodValue is int) return moodValue;
        if (moodValue is String) {
          return _convertMoodStringToInt(moodValue);
        }
        if (moodValue is num) return moodValue.toInt();
        return 3; // Default to neutral
      }).toList();
      
      if (moods.isEmpty) return {};
      double avgMood = moods.reduce((a, b) => a + b) / moods.length;
      
      // Calculate stress level based on mood variation
      double moodVariation = 0;
      for (int mood in moods) {
        moodVariation += math.pow(mood - avgMood, 2).toDouble();
      }
      moodVariation = math.sqrt(moodVariation / moods.length);
      
      // Use model prediction or fallback calculation
      double stressLevel = selfTrainedResult['stressLevel'] ?? modelResult['stressLevel'] ?? 
                          ((5 - avgMood) / 4) * 50 + (moodVariation / 2) * 50;
      stressLevel = math.max(0, math.min(100, stressLevel));

      String stressCategory = 'Low';
      if (stressLevel > 60) {
        stressCategory = 'High';
      } else if (stressLevel > 30) {
        stressCategory = 'Medium';
      }

      // Get stress management tips from model
      List<String> stressManagementTips = selfTrainedResult['stressManagementTips'] as List<String>? ?? modelResult['stressManagementTips'] as List<String>? ?? [];
      if (stressManagementTips.isEmpty) {
        if (stressLevel > 60) {
          stressManagementTips.add('Practice deep breathing exercises');
          stressManagementTips.add('Consider meditation or mindfulness');
          stressManagementTips.add('Take regular breaks during the day');
          stressManagementTips.add('Engage in physical exercise');
        } else if (stressLevel > 30) {
          stressManagementTips.add('Maintain a regular sleep schedule');
          stressManagementTips.add('Stay hydrated and eat regularly');
          stressManagementTips.add('Take short walks during breaks');
        } else {
          stressManagementTips.add('Keep up your good stress management!');
          stressManagementTips.add('Maintain your current healthy habits');
        }
      }

      return {
        'stressLevel': stressLevel.round(),
        'stressCategory': stressCategory,
        'stressManagementTips': stressManagementTips,
        'moodVariation': moodVariation,
        'modelAccuracy': selfTrainedResult['modelAccuracy'] ?? modelResult['modelAccuracy'] ?? 0.5,
        'modelTrend': selfTrainedResult['trend'] ?? 0.0,
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error predicting stress level: $e');
      return {};
    }
  }

  // New Feature: Sleep Quality Analysis using self-training models
  Future<Map<String, dynamic>> analyzeSleepQuality() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Use trained model for sleep quality analysis
      final modelResult = await _modelService.analyzeSleepQualityWithModel();

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      if (snapshot.docs.isEmpty) return {};

      final sleepDurations = snapshot.docs.map((doc) => doc['duration'] as double? ?? 0.0).toList();
      final sleepQualities = snapshot.docs.map((doc) => doc['quality'] as int? ?? 1).toList();

      double avgSleepDuration = 0;
      if (sleepDurations.isNotEmpty) {
        avgSleepDuration = sleepDurations.reduce((a, b) => a + b) / sleepDurations.length;
      }

      double avgSleepQuality = 0;
      if (sleepQualities.isNotEmpty) {
        avgSleepQuality = sleepQualities.reduce((a, b) => a + b) / sleepQualities.length;
      }

      String sleepRecommendation = modelResult['sleepRecommendations']?.first ?? '';
      if (sleepRecommendation.isEmpty) {
        if (avgSleepDuration < 6) {
          sleepRecommendation = 'Try to get at least 7-9 hours of sleep per night';
        } else if (avgSleepDuration > 10) {
          sleepRecommendation = 'Avoid sleeping more than 10 hours regularly';
        } else {
          sleepRecommendation = 'Your sleep duration is optimal';
        }
      }

      // Correlation with mood
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      double moodSleepCorrelation = 0;
      if (moodSnapshot.docs.isNotEmpty) {
        final moods = moodSnapshot.docs.map((doc) {
          final moodValue = doc['mood'];
          if (moodValue is int) return moodValue;
          if (moodValue is String) {
            return _convertMoodStringToInt(moodValue);
          }
          if (moodValue is num) return moodValue.toInt();
          return 3; // Default to neutral
        }).toList();
        
        if (moods.isEmpty) return {};
        double avgMood = moods.reduce((a, b) => a + b) / moods.length;
        
        // Simple correlation calculation
        moodSleepCorrelation = (avgMood + avgSleepQuality) / 2;
      }

      return {
        'averageSleepDuration': modelResult['averageSleepDuration'] ?? avgSleepDuration,
        'averageSleepQuality': modelResult['averageSleepQuality'] ?? avgSleepQuality,
        'sleepRecommendation': sleepRecommendation,
        'moodSleepCorrelation': moodSleepCorrelation,
        'modelAccuracy': modelResult['modelAccuracy'],
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error analyzing sleep quality: $e');
      return {};
    }
  }

  // New Feature: Activity Impact Analysis using self-training models
  Future<Map<String, dynamic>> analyzeActivityImpact() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Use trained model for activity impact analysis
      final modelResult = await _modelService.analyzeActivityImpactWithModel();

      final activitySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      if (activitySnapshot.docs.isEmpty || moodSnapshot.docs.isEmpty) return {};

      // Create a map of dates to moods
      Map<DateTime, int> moodMap = {};
      for (var doc in moodSnapshot.docs) {
        final timestamp = (doc['timestamp'] as Timestamp).toDate();
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
        
        // Safely convert mood value to int
        final moodValue = doc['mood'];
        int moodInt;
        if (moodValue is int) {
          moodInt = moodValue;
        } else if (moodValue is String) {
          moodInt = _convertMoodStringToInt(moodValue);
        } else if (moodValue is num) {
          moodInt = moodValue.toInt();
        } else {
          moodInt = 3; // Default to neutral
        }
        moodMap[date] = moodInt;
      }

      // Analyze impact of different activities
      Map<String, List<int>> activityMoods = {};
      
      for (var doc in activitySnapshot.docs) {
        final activity = doc['activity'] as String? ?? 'Unknown';
        final timestamp = (doc['timestamp'] as Timestamp).toDate();
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);

        if (moodMap.containsKey(date)) {
          if (!activityMoods.containsKey(activity)) {
            activityMoods[activity] = [];
          }
          activityMoods[activity]?.add(moodMap[date]!);
        }
      }

      // Calculate average mood for each activity
      Map<String, double> activityImpact = {};
      for (var entry in activityMoods.entries) {
        final avgMood = entry.value.reduce((a, b) => a + b) / entry.value.length;
        activityImpact[entry.key] = avgMood;
      }

      // Sort activities by impact
      var sortedActivities = activityImpact.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      List<Map<String, dynamic>> topActivities = [];
      for (var entry in sortedActivities.take(5)) {
        topActivities.add({
          'activity': entry.key,
          'averageMood': entry.value,
          'impact': entry.value >= 4 ? 'Positive' : entry.value <= 2 ? 'Negative' : 'Neutral',
        });
      }

      return {
        'topActivities': modelResult['topActivities'] ?? topActivities,
        'activityImpact': modelResult['activityImpact'] ?? activityImpact,
        'modelAccuracy': modelResult['modelAccuracy'],
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error analyzing activity impact: $e');
      return {};
    }
  }

  // New Feature: Social Connection Analysis using self-training models
  Future<Map<String, dynamic>> analyzeSocialConnections() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Use trained model for social connection analysis
      final modelResult = await _modelService.analyzeSocialConnectionsWithModel();

      final socialSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('socialEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      if (socialSnapshot.docs.isEmpty || moodSnapshot.docs.isEmpty) return {};

      // Create a map of dates to moods
      Map<DateTime, int> moodMap = {};
      for (var doc in moodSnapshot.docs) {
        final timestamp = (doc['timestamp'] as Timestamp).toDate();
        final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
        
        // Safely convert mood value to int
        final moodValue = doc['mood'];
        int moodInt;
        if (moodValue is int) {
          moodInt = moodValue;
        } else if (moodValue is String) {
          moodInt = _convertMoodStringToInt(moodValue);
        } else if (moodValue is num) {
          moodInt = moodValue.toInt();
        } else {
          moodInt = 3; // Default to neutral
        }
        moodMap[date] = moodInt;
      }

      // Analyze social interactions
      int totalSocialInteractions = socialSnapshot.docs.length;
      int positiveSocialInteractions = 0;
      int negativeSocialInteractions = 0;
      
      for (var doc in socialSnapshot.docs) {
        final mood = doc['mood'] as String? ?? 'neutral';
        if (mood.toLowerCase() == 'positive') {
          positiveSocialInteractions++;
        } else if (mood.toLowerCase() == 'negative') {
          negativeSocialInteractions++;
        }
      }

      double positiveRatio = totalSocialInteractions > 0 
          ? positiveSocialInteractions / totalSocialInteractions 
          : 0;
      double negativeRatio = totalSocialInteractions > 0 
          ? negativeSocialInteractions / totalSocialInteractions 
          : 0;

      String socialHealth = modelResult['socialHealth'] ?? 'Balanced';
      if (socialHealth.isEmpty) {
        if (positiveRatio > 0.7) {
          socialHealth = 'Excellent';
        } else if (positiveRatio > 0.5) {
          socialHealth = 'Good';
        } else if (positiveRatio > 0.3) {
          socialHealth = 'Fair';
        } else {
          socialHealth = 'Needs Attention';
        }
      }

      return {
        'totalSocialInteractions': totalSocialInteractions,
        'positiveSocialInteractions': positiveSocialInteractions,
        'negativeSocialInteractions': negativeSocialInteractions,
        'positiveRatio': positiveRatio,
        'negativeRatio': negativeRatio,
        'socialHealth': socialHealth,
        'modelAccuracy': modelResult['modelAccuracy'],
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error analyzing social connections: $e');
      return {};
    }
  }

  // New Feature: Personality Assessment using self-training models
  Future<Map<String, dynamic>> assessPersonality() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Get various data points to assess personality
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final journalSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final socialSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('socialEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      // Analyze mood patterns to determine personality traits
      final List<int> moods = moodSnapshot.docs.map((doc) {
        final moodValue = doc['mood'];
        if (moodValue is int) return moodValue;
        if (moodValue is String) return _convertMoodStringToInt(moodValue);
        if (moodValue is num) return moodValue.toInt();
        return 3; // Default to neutral
      }).toList();
      
      double avgMood = moods.isNotEmpty ? moods.reduce((a, b) => a + b) / moods.length : 3.0;
      double moodStability = 0;
      if (moods.length > 1) {
        double variance = 0;
        for (int mood in moods) {
          variance += math.pow(mood - avgMood, 2).toDouble();
        }
        variance = variance / moods.length;
        moodStability = 1.0 - (variance / 4.0); // Normalize stability (0-1)
      }

      // Analyze journal content for personality indicators
      int positiveWordsCount = 0;
      int negativeWordsCount = 0;
      int totalWords = 0;

      final positiveWords = ['happy', 'joy', 'love', 'excited', 'great', 'wonderful', 'amazing', 'fantastic', 'perfect', 'beautiful', 'optimistic', 'hopeful', 'grateful'];
      final negativeWords = ['sad', 'angry', 'frustrated', 'hate', 'terrible', 'awful', 'horrible', 'disappointed', 'anxious', 'worried', 'pessimistic', 'hopeless'];

      for (var doc in journalSnapshot.docs) {
        final content = doc.data()['content'] as String? ?? '';
        final words = content.toLowerCase().split(' ');
        totalWords += words.length;

        for (var word in words) {
          if (positiveWords.any((posWord) => word.contains(posWord))) {
            positiveWordsCount++;
          }
          if (negativeWords.any((negWord) => word.contains(negWord))) {
            negativeWordsCount++;
          }
        }
      }

      double optimismScore = totalWords > 0 ? positiveWordsCount / totalWords : 0.5;
      double anxietyScore = totalWords > 0 ? negativeWordsCount / totalWords : 0.2;

      // Analyze social patterns
      int positiveSocialCount = 0;
      for (var doc in socialSnapshot.docs) {
        final mood = doc['mood'] as String? ?? 'neutral';
        if (mood.toLowerCase() == 'positive') positiveSocialCount++;
      }
      double socialPositivity = socialSnapshot.docs.isNotEmpty ? positiveSocialCount / socialSnapshot.docs.length : 0.5;

      // Determine personality type based on analysis
      String personalityType = 'Balanced';
      List<String> traits = [];

      if (avgMood > 4) {
        traits.add('Positive');
        if (optimismScore > 0.3) traits.add('Optimistic');
      } else if (avgMood < 2) {
        traits.add('Reserved');
        if (anxietyScore > 0.2) traits.add('Anxious');
      }

      if (moodStability > 0.7) {
        traits.add('Stable');
      } else {
        traits.add('Variable');
      }

      if (socialPositivity > 0.6) {
        traits.add('Social');
      }

      if (traits.contains('Positive') && traits.contains('Stable') && traits.contains('Optimistic')) {
        personalityType = 'Confident';
      } else if (traits.contains('Reserved') && traits.contains('Anxious')) {
        personalityType = 'Introverted';
      } else if (traits.contains('Social') && traits.contains('Positive')) {
        personalityType = 'Extroverted';
      } else if (traits.contains('Stable') && traits.contains('Variable')) {
        personalityType = 'Adaptable';
      }

      return {
        'personalityType': personalityType,
        'traits': traits,
        'avgMood': avgMood,
        'moodStability': moodStability,
        'optimismScore': optimismScore,
        'anxietyScore': anxietyScore,
        'socialPositivity': socialPositivity,
        'selfTrained': true,
      };
    } catch (e) {
      debugPrint('Error assessing personality: $e');
      return {};
    }
  }

  // Generate chatbot response
  static String generateChatbotResponse(String userMessage) {
    // Simple rule-based chatbot response
    final lowerMessage = userMessage.toLowerCase();
    
    // Crisis detection
    if (lowerMessage.contains('suicide') || 
        lowerMessage.contains('kill myself') || 
        lowerMessage.contains('end it all') ||
        lowerMessage.contains('hurt myself')) {
      return "I'm very concerned about what you've shared. Please reach out for immediate help:\n\n"
          "🏥 National Suicide Prevention Lifeline: 988\n"
          "📱 Crisis Text Line: Text HOME to 741741\n"
          "📞 Emergency Services: 911\n\n"
          "You matter, and there are people who want to help you. Please reach out now.";
    }
    
    // Greeting responses
    if (lowerMessage.contains('hello') || lowerMessage.contains('hi') || lowerMessage.contains('hey')) {
      return "Hello! I'm your AI mental health assistant. I'm here to support you. 😊\n\n"
          "How are you feeling today? I can help you track your mood, journal your thoughts, or provide wellness resources.";
    }
    
    // Mood-related responses
    if (lowerMessage.contains('sad') || lowerMessage.contains('depressed')) {
      return "I'm sorry you're feeling this way. Remember that difficult feelings are temporary.\n\n"
          "Consider trying our breathing exercises, writing in your journal, or going for a short walk.\n\n"
          "Would you like me to guide you through a breathing exercise?";
    }
    
    if (lowerMessage.contains('anxious') || lowerMessage.contains('worried')) {
      return "Anxiety can feel overwhelming, but you're not alone. Here are some techniques that might help:\n\n"
          "🧘 Try our breathing exercises (4-7-8 technique)\n"
          "👁️ 5-4-3-2-1 grounding technique\n"
          "📝 Write down your worries to externalize them\n\n"
          "Would you like me to guide you through a breathing exercise?";
    }
    
    if (lowerMessage.contains('happy') || lowerMessage.contains('good')) {
      return "That's wonderful to hear! It's great when we can acknowledge positive feelings.\n\n"
          "Consider noting what contributed to this good feeling - it might help you maintain this positive state!";
    }
    
    // General help responses
    if (lowerMessage.contains('help') || lowerMessage.contains('support')) {
      return "I'm here to support your mental wellness! I can help you:\n\n"
          "📊 Track mood patterns\n"
          "📝 Journal thoughts and feelings\n"
          "🧘 Practice breathing exercises\n"
          "📊 View your progress statistics\n"
          "🤖 Get AI-powered insights\n"
          "🎯 Set and track wellness goals\n\n"
          "What would you like to explore first?";
    }
    
    // Default response
    return "Thank you for sharing with me. Your mental health journey is important.\n\n"
        "I'm here to help you understand your emotional patterns and provide support.\n\n"
        "Would you like to try our mood tracker, journal feature, or breathing exercises?";
  }

  // Generate personalized insights based on mood history and journal entries
  static String generateInsight(List<Map<String, dynamic>> moodHistory, List<Map<String, dynamic>> journalEntries) {
    if (moodHistory.isEmpty && journalEntries.isEmpty) {
      return "Start tracking your mood and journaling to receive personalized insights!";
    }
    
    // Calculate average mood
    double avgMood = 0;
    if (moodHistory.isNotEmpty) {
      final sum = moodHistory.fold<double>(0, (sum, entry) {
        final moodValue = entry['mood'];
        if (moodValue is num) {
          return sum + moodValue.toDouble();
        } else if (moodValue is String) {
          // Convert mood string to number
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
              // Try to parse as a number if it's a numeric string
              final parsed = double.tryParse(normalized);
              return sum + (parsed ?? 3.0); // Default to neutral
          }
        } else {
          return sum + 3.0; // Default to neutral
        }
      });
      avgMood = sum / moodHistory.length;
    }
    
    // Analyze recent journal sentiments
    final recentJournals = journalEntries.take(7).toList();
    double avgSentiment = 0.5;
    if (recentJournals.isNotEmpty) {
      final sentiments = recentJournals.map((entry) {
        final content = entry['content'] as String? ?? '';
        final analysis = analyzeSentiment(content);
        return analysis['score'] as double;
      }).toList();
      avgSentiment = sentiments.reduce((a, b) => a + b) / sentiments.length;
    }
    
    // Generate insights based on patterns
    if (avgMood >= 4 && avgSentiment > 0.7) {
      return "🌟 You've been in exceptional spirits lately! Keep up the positive energy. "
          "Consider maintaining a gratitude journal to sustain this momentum. "
          "Your consistency in tracking shows great commitment to your mental wellness.";
    } else if (avgMood >= 3.5 && avgSentiment > 0.6) {
      return "✨ Your mood has been consistently positive! You're doing great. "
          "Continue with activities that bring you joy and maintain your healthy habits. "
          "Remember to celebrate your progress along the way.";
    } else if (avgMood <= 2.5 && avgSentiment < 0.4) {
      return "💙 We notice you've been feeling down recently. Remember, it's okay to not be okay. "
          "Consider trying our breathing exercises, reaching out to a mental health professional, "
          "or connecting with supportive friends and family. Small steps lead to big changes.";
    } else if (avgMood <= 3 && avgSentiment < 0.5) {
      return "🤗 We're here for you. Consider trying our relaxation exercises, journaling about what's on your mind, "
          "or exploring our mental health resources. Taking care of your mental health is a sign of strength.";
    } else {
      return "📊 Your mood patterns show a balanced state with some fluctuations. "
          "Keep tracking to discover more about your emotional well-being and identify what influences your mood. "
          "Maintaining awareness is the first step toward positive change.";
    }
  }

  // Predict mood based on historical data
  static Map<String, dynamic> predictMood(List<Map<String, dynamic>> moodHistory) {
    if (moodHistory.length < 3) {
      return {
        'prediction': 3.0,
        'confidence': 0.3,
        'trend': 'stable',
        'message': 'Need more data for accurate prediction',
      };
    }
    
    // Get recent moods (last 14 days)
    final recentMoods = moodHistory.take(14).map((e) {
      final moodValue = e['mood'];
      if (moodValue is num) {
        return moodValue;
      } else if (moodValue is String) {
        // Convert mood string to number
        final normalized = moodValue.toLowerCase().trim();
        switch (normalized) {
          case 'very sad':
          case 'verysad':
            return 1.0;
          case 'sad':
            return 2.0;
          case 'neutral':
          case 'average':
            return 3.0;
          case 'happy':
            return 4.0;
          case 'very happy':
          case 'veryhappy':
            return 5.0;
          default:
            // Try to parse as a number if it's a numeric string
            final parsed = double.tryParse(normalized);
            return parsed ?? 3.0; // Default to neutral
        }
      } else {
        return 3.0; // Default to neutral
      }
    }).toList();
    final recentAvg = recentMoods.reduce((a, b) => a + b) / recentMoods.length;
    
    // Calculate trend
    double slope = _calculateSlope(recentMoods);
    
    String trend;
    double predictedMood;
    
    if (slope > 0.1) {
      trend = 'improving';
      predictedMood = recentAvg + slope;
    } else if (slope < -0.1) {
      trend = 'declining';
      predictedMood = recentAvg + slope;
    } else {
      trend = 'stable';
      predictedMood = recentAvg;
    }
    
    // Clamp prediction between 1 and 5
    predictedMood = predictedMood.clamp(1.0, 5.0);
    
    // Calculate confidence based on data availability
    double confidence;
    if (recentMoods.length >= 14) {
      confidence = 0.8;
    } else if (recentMoods.length >= 7) {
      confidence = 0.6;
    } else {
      confidence = 0.4;
    }
    
    return {
      'prediction': predictedMood,
      'confidence': confidence,
      'trend': trend,
      'message': trend == 'improving' 
          ? 'Your mood is trending upward! 🌈 Keep up the positive habits that are working for you.'
          : trend == 'declining'
              ? 'Your mood appears to be declining. 💙 Consider focusing on self-care activities and reaching out for support.'
              : 'Your mood has been relatively stable. 📊 Maintaining consistency in your wellness routine is key.',
    };
  }

  // Helper function to calculate slope for trend analysis
  static double _calculateSlope(List<num> values) {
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

  // Pattern Recognition - Identifies patterns in mood and activities
  static Map<String, dynamic> analyzePatterns(List<Map<String, dynamic>> moodEntries) {
    if (moodEntries.length < 5) {
      return {
        'hasPatterns': false,
        'message': 'More data needed for pattern analysis. Continue tracking your mood for more insights.',
      };
    }
    
    // Analyze mood by day of week
    final Map<String, List<int>> moodByDay = {
      'Monday': [], 'Tuesday': [], 'Wednesday': [], 'Thursday': [],
      'Friday': [], 'Saturday': [], 'Sunday': [],
    };
    
    // Analyze mood by time of day
    final Map<String, List<int>> moodByTime = {
      'Morning': [], 'Afternoon': [], 'Evening': [], 'Night': [],
    };
    
    // Analyze mood by month
    final Map<String, List<int>> moodByMonth = {
      'January': [], 'February': [], 'March': [], 'April': [],
      'May': [], 'June': [], 'July': [], 'August': [],
      'September': [], 'October': [], 'November': [], 'December': [],
    };
    
    // Activity correlations
    final Map<String, List<int>> moodByActivity = {};
    
    // Weather correlations (if available)
    final Map<String, List<int>> moodByWeather = {};
    
    // Sleep correlations
    final Map<String, List<int>> moodBySleep = {
      'Less than 5 hours': [],
      '5-6 hours': [],
      '6-7 hours': [],
      '7-8 hours': [],
      'More than 8 hours': [],
    };
    
    for (var entry in moodEntries) {
      // Safely convert mood value to int
      final moodValue = entry['mood'];
      int mood;
      if (moodValue is int) {
        mood = moodValue;
      } else if (moodValue is String) {
        // Inline conversion for static method
        final normalized = moodValue.toLowerCase().trim();
        switch (normalized) {
          case 'very sad':
          case 'verysad':
            mood = 1;
            break;
          case 'sad':
            mood = 2;
            break;
          case 'neutral':
          case 'average':
            mood = 3;
            break;
          case 'happy':
            mood = 4;
            break;
          case 'very happy':
          case 'veryhappy':
            mood = 5;
            break;
          default:
            // Try to parse as a number if it's a numeric string
            final parsed = int.tryParse(normalized);
            mood = parsed ?? 3; // Default to neutral
            break;
        }
      } else if (moodValue is num) {
        mood = moodValue.toInt();
      } else {
        mood = 3; // Default to neutral
      }
      final timestamp = entry['timestamp'] as DateTime?;
      final activities = (entry['activities'] as List?)?.cast<String>() ?? [];
      final weather = entry['weather'] as String?;
      final sleepHours = entry['sleepHours'] as num?;
      
      if (timestamp != null) {
        // Day of week pattern
        final dayName = _getDayName(timestamp.weekday);
        moodByDay[dayName]!.add(mood);
        
        // Time of day pattern
        final hour = timestamp.hour;
        if (hour < 12) {
          moodByTime['Morning']!.add(mood);
        } else if (hour < 17) {
          moodByTime['Afternoon']!.add(mood);
        } else if (hour < 21) {
          moodByTime['Evening']!.add(mood);
        } else {
          moodByTime['Night']!.add(mood);
        }
        
        // Month pattern
        final monthName = _getMonthName(timestamp.month);
        moodByMonth[monthName]!.add(mood);
        
        // Weather pattern
        if (weather != null && weather.isNotEmpty) {
          if (!moodByWeather.containsKey(weather)) {
            moodByWeather[weather] = [];
          }
          moodByWeather[weather]!.add(mood);
        }
        
        // Sleep pattern
        if (sleepHours != null) {
          if (sleepHours < 5) {
            moodBySleep['Less than 5 hours']!.add(mood);
          } else if (sleepHours < 6) {
            moodBySleep['5-6 hours']!.add(mood);
          } else if (sleepHours < 7) {
            moodBySleep['6-7 hours']!.add(mood);
          } else if (sleepHours < 8) {
            moodBySleep['7-8 hours']!.add(mood);
          } else {
            moodBySleep['More than 8 hours']!.add(mood);
          }
        }
      }
      
      // Activity correlation
      for (var activity in activities) {
        if (!moodByActivity.containsKey(activity)) {
          moodByActivity[activity] = [];
        }
        moodByActivity[activity]!.add(mood);
      }
    }
    
    // Find best and worst days
    String? bestDay;
    String? worstDay;
    double highestAvg = 0;
    double lowestAvg = 6;
    
    moodByDay.forEach((day, moods) {
      if (moods.isNotEmpty) {
        final avg = moods.reduce((a, b) => a + b) / moods.length;
        if (avg > highestAvg) {
          highestAvg = avg;
          bestDay = day;
        }
        if (avg < lowestAvg) {
          lowestAvg = avg;
          worstDay = day;
        }
      }
    });
    
    // Find best and worst months
    String? bestMonth;
    String? worstMonth;
    double highestMonthAvg = 0;
    double lowestMonthAvg = 6;
    
    moodByMonth.forEach((month, moods) {
      if (moods.isNotEmpty) {
        final avg = moods.reduce((a, b) => a + b) / moods.length;
        if (avg > highestMonthAvg) {
          highestMonthAvg = avg;
          bestMonth = month;
        }
        if (avg < lowestMonthAvg) {
          lowestMonthAvg = avg;
          worstMonth = month;
        }
      }
    });
    
    // Find best time of day
    String? bestTime;
    double bestTimeAvg = 0;
    
    moodByTime.forEach((time, moods) {
      if (moods.isNotEmpty) {
        final avg = moods.reduce((a, b) => a + b) / moods.length;
        if (avg > bestTimeAvg) {
          bestTimeAvg = avg;
          bestTime = time;
        }
      }
    });
    
    // Find best and worst sleep patterns
    String? bestSleepPattern;
    String? worstSleepPattern;
    double bestSleepAvg = 0;
    double worstSleepAvg = 6;
    
    moodBySleep.forEach((sleepPattern, moods) {
      if (moods.isNotEmpty) {
        final avg = moods.reduce((a, b) => a + b) / moods.length;
        if (avg > bestSleepAvg) {
          bestSleepAvg = avg;
          bestSleepPattern = sleepPattern;
        }
        if (avg < worstSleepAvg) {
          worstSleepAvg = avg;
          worstSleepPattern = sleepPattern;
        }
      }
    });
    
    // Find mood-boosting activities
    final List<Map<String, dynamic>> activityImpact = [];
    moodByActivity.forEach((activity, moods) {
      if (moods.length >= 2) {
        final avg = moods.reduce((a, b) => a + b) / moods.length;
        activityImpact.add({
          'activity': activity,
          'averageMood': avg,
          'count': moods.length,
        });
      }
    });
    activityImpact.sort((a, b) => b['averageMood'].compareTo(a['averageMood']));
    
    return {
      'hasPatterns': true,
      'bestDay': bestDay,
      'worstDay': worstDay,
      'bestMonth': bestMonth,
      'worstMonth': worstMonth,
      'bestTime': bestTime,
      'bestSleepPattern': bestSleepPattern,
      'worstSleepPattern': worstSleepPattern,
      'topActivities': activityImpact.take(5).toList(),
      'recommendations': _generatePatternRecommendations(bestDay, worstDay, bestTime, activityImpact),
    };
  }

  static String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }
  
  static String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
  
  static List<String> _generatePatternRecommendations(String? bestDay, String? worstDay, String? bestTime, List<Map<String, dynamic>> activities) {
    final recommendations = <String>[];
    
    if (bestDay != null && worstDay != null) {
      recommendations.add('You tend to feel best on $bestDay and lowest on $worstDay. Plan self-care activities on $worstDay.');
    }
    
    if (bestTime != null) {
      recommendations.add('Your mood is typically highest during the $bestTime. Consider scheduling important tasks then.');
    }
    
    if (activities.isNotEmpty) {
      final topActivity = activities.first['activity'];
      recommendations.add('$topActivity positively impacts your mood. Try to do it more often!');
    }
    
    if (recommendations.isEmpty) {
      recommendations.add('Continue tracking your mood to discover more patterns. Consistency is key to gaining insights.');
    }
    
    return recommendations;
  }

  // Static method to analyze sentiment (called as AIService.analyzeSentiment)
  static Map<String, dynamic> analyzeSentiment(String text) {
    if (text.isEmpty) {
      return {
        'sentiment': 'neutral',
        'score': 0.5,
        'emotions': [],
        'keywords': [],
        'confidence': 0.0,
      };
    }

    final lowerText = text.toLowerCase();
    
    // More comprehensive positive keywords with weights
    final Map<String, double> positiveWords = {
      'happy': 1.0, 'joy': 1.2, 'excited': 1.1, 'great': 0.9, 'wonderful': 1.2,
      'amazing': 1.3, 'love': 1.4, 'good': 0.7, 'better': 0.8, 'grateful': 1.3,
      'thankful': 1.2, 'blessed': 1.1, 'proud': 1.0, 'accomplished': 1.1,
      'peaceful': 1.0, 'calm': 0.9, 'relaxed': 0.9, 'energetic': 1.0,
      'motivated': 1.1, 'hopeful': 1.2, 'confident': 1.0, 'optimistic': 1.2,
      'content': 0.9, 'satisfied': 0.9, 'fulfilled': 1.1, 'joyful': 1.3,
      'cheerful': 1.0, 'delighted': 1.2, 'pleased': 0.8, 'thrilled': 1.3,
      'ecstatic': 1.4, 'blissful': 1.3, 'elated': 1.2, 'euphoric': 1.4,
      'radiant': 1.1, 'upbeat': 1.0, 'buoyant': 1.0, 'exhilarated': 1.2,
      'jubilant': 1.3, 'merry': 1.0, 'gleeful': 1.2, 'overjoyed': 1.3,
      'enthusiastic': 1.1, 'lively': 0.9, 'spirited': 1.0, 'vibrant': 1.0,
      'playful': 0.9, 'fun': 0.8, 'awesome': 1.2, 'fantastic': 1.3,
      'brilliant': 1.1, 'excellent': 1.2, 'outstanding': 1.2, 'superb': 1.2,
      'marvelous': 1.1, 'terrific': 1.0, 'fabulous': 1.2, 'incredible': 1.3,
      'phenomenal': 1.3, 'remarkable': 1.1, 'extraordinary': 1.2, 'splendid': 1.1,
    };
    
    // More comprehensive negative keywords with weights
    final Map<String, double> negativeWords = {
      'sad': 1.0, 'angry': 1.2, 'frustrated': 1.0, 'anxious': 1.3, 'worried': 1.1,
      'stressed': 1.2, 'depressed': 1.5, 'tired': 0.7, 'exhausted': 1.0,
      'lonely': 1.3, 'scared': 1.2, 'afraid': 1.2, 'nervous': 1.0, 'upset': 0.9,
      'disappointed': 1.0, 'hurt': 1.1, 'pain': 1.2, 'suffering': 1.4,
      'difficult': 0.8, 'hard': 0.7, 'bad': 0.9, 'terrible': 1.3,
      'awful': 1.3, 'hate': 1.5, 'dread': 1.3, 'overwhelmed': 1.3,
      'helpless': 1.4, 'hopeless': 1.5, 'miserable': 1.4, 'worthless': 1.5,
      'despair': 1.5, 'grief': 1.4, 'anguish': 1.4, 'melancholy': 1.2,
      'desolate': 1.4, 'forlorn': 1.2, 'woeful': 1.3, 'dismal': 1.2,
      'gloomy': 1.1, 'sullen': 1.0, 'morose': 1.1, 'glum': 1.0,
      'distressed': 1.3, 'agitated': 1.1, 'irritated': 0.9, 'annoyed': 0.8,
      'resentful': 1.0, 'bitter': 1.1, 'hostile': 1.2, 'rage': 1.4,
      'furious': 1.4, 'livid': 1.3, 'outraged': 1.2, 'incensed': 1.1,
      'disgusted': 1.0, 'repulsed': 1.1, 'revolted': 1.2, 'nauseated': 0.9,
      'guilty': 1.0, 'ashamed': 1.2, 'embarrassed': 1.0, 'humiliated': 1.3,
    };
    
    // Intensity modifiers
    final Map<String, double> intensityModifiers = {
      'very': 1.3, 'extremely': 1.5, 'incredibly': 1.4, 'really': 1.2,
      'quite': 1.1, 'so': 1.2, 'absolutely': 1.4, 'completely': 1.3,
      'totally': 1.3, 'utterly': 1.4, 'entirely': 1.3, 'fully': 1.2,
      'highly': 1.2, 'exceedingly': 1.4, 'exceptionally': 1.3, 'unusually': 1.1,
      'particularly': 1.1, 'especially': 1.2, 'remarkably': 1.2, 'significantly': 1.1,
      'substantially': 1.1, 'considerably': 1.1, 'decidedly': 1.2, 'distinctly': 1.1,
    };
    
    // Count and weight positive and negative words
    double positiveScore = 0.0;
    double negativeScore = 0.0;
    final foundKeywords = <String>[];

    // Advanced word matching with context
    final words = lowerText.split(RegExp(r'\s+'));
    
    for (var i = 0; i < words.length; i++) {
      final word = words[i].replaceAll(RegExp(r'[^\w]'), '');
      
      // Check for intensity modifiers
      double intensity = 1.0;
      if (i > 0 && intensityModifiers.containsKey(words[i-1])) {
        intensity = intensityModifiers[words[i-1]]!;
      }
      
      // Check for negation (not, never, can't)
      final hasNegation = i > 0 && 
          (words[i-1].contains('not') || 
           words[i-1].contains('never') || 
           words[i-1].contains("can't") ||
           words[i-1].contains("won't"));
      
      if (positiveWords.containsKey(word)) {
        if (hasNegation) {
          negativeScore += positiveWords[word]! * 0.8 * intensity; // Inverted sentiment
        } else {
          positiveScore += positiveWords[word]! * intensity;
          foundKeywords.add(word);
        }
      }
      
      if (negativeWords.containsKey(word)) {
        if (hasNegation) {
          positiveScore += negativeWords[word]! * 0.6 * intensity; // Reduced negative
        } else {
          negativeScore += negativeWords[word]! * intensity;
          foundKeywords.add(word);
        }
      }
    }
    
    // Calculate sentiment score with improved algorithm
    double score;
    String sentiment;
    double confidence;
    final totalScore = positiveScore + negativeScore;
    
    if (totalScore == 0) {
      score = 0.5;
      sentiment = 'neutral';
      confidence = 0.3;
    } else {
      score = (positiveScore / totalScore).clamp(0.0, 1.0);
      confidence = (totalScore / words.length * 2).clamp(0.0, 1.0);
      
      if (score >= 0.8) {
        sentiment = 'very positive';
      } else if (score >= 0.6) {
        sentiment = 'positive';
      } else if (score >= 0.4) {
        sentiment = 'neutral';
      } else if (score >= 0.2) {
        sentiment = 'negative';
      } else {
        sentiment = 'very negative';
      }
    }
    
    // Enhanced emotion detection with more nuanced emotions
    final emotions = <String>[];
    if (lowerText.contains('happy') || lowerText.contains('joy') || lowerText.contains('cheerful') || lowerText.contains('delighted')) emotions.add('😄 Happy');
    if (lowerText.contains('sad') || lowerText.contains('depressed') || lowerText.contains('miserable') || lowerText.contains('gloomy')) emotions.add('😢 Sad');
    if (lowerText.contains('anxious') || lowerText.contains('worried') || lowerText.contains('nervous') || lowerText.contains('panicked')) emotions.add('😰 Anxious');
    if (lowerText.contains('angry') || lowerText.contains('frustrated') || lowerText.contains('furious') || lowerText.contains('irritated')) emotions.add('😠 Angry');
    if (lowerText.contains('calm') || lowerText.contains('peaceful') || lowerText.contains('relaxed') || lowerText.contains('serene')) emotions.add('😌 Calm');
    if (lowerText.contains('excited') || lowerText.contains('energetic') || lowerText.contains('thrilled') || lowerText.contains('enthusiastic')) emotions.add('🤩 Excited');
    if (lowerText.contains('tired') || lowerText.contains('exhausted') || lowerText.contains('weary') || lowerText.contains('fatigued')) emotions.add('😴 Tired');
    if (lowerText.contains('grateful') || lowerText.contains('thankful') || lowerText.contains('blessed') || lowerText.contains('appreciative')) emotions.add('🙏 Grateful');
    if (lowerText.contains('scared') || lowerText.contains('afraid') || lowerText.contains('fearful') || lowerText.contains('terrified')) emotions.add('😨 Scared');
    if (lowerText.contains('lonely') || lowerText.contains('isolated') || lowerText.contains('alone') || lowerText.contains('solitary')) emotions.add('😔 Lonely');
    if (lowerText.contains('confused') || lowerText.contains('bewildered') || lowerText.contains('perplexed')) emotions.add('🤔 Confused');
    if (lowerText.contains('bored') || lowerText.contains('uninterested') || lowerText.contains('apathetic')) emotions.add('😑 Bored');
    if (lowerText.contains('surprised') || lowerText.contains('astonished') || lowerText.contains('amazed')) emotions.add('😲 Surprised');
    if (lowerText.contains('loved') || lowerText.contains('cared') || lowerText.contains('cherished') || lowerText.contains('valued')) emotions.add('🥰 Loved');
    if (lowerText.contains('jealous') || lowerText.contains('envious') || lowerText.contains('covetous')) emotions.add('😒 Jealous');
    if (lowerText.contains('nostalgic') || lowerText.contains('reminiscent') || lowerText.contains('wistful')) emotions.add('怊 Nostalgic');

    return {
      'sentiment': sentiment,
      'score': score,
      'emotions': emotions,
      'keywords': foundKeywords,
      'confidence': confidence,
    };
  }

  // Helper method to analyze sentiment (for instance methods)
  Future<String> _analyzeSentiment(String text) async {
    // Fallback to simple keyword analysis
    final positiveWords = ['happy', 'joy', 'love', 'excited', 'great', 'wonderful', 'amazing', 'fantastic', 'perfect', 'beautiful'];
    final negativeWords = ['sad', 'angry', 'frustrated', 'hate', 'terrible', 'awful', 'horrible', 'disappointed', 'anxious', 'worried'];
    
    int posCount = 0;
    int negCount = 0;
    
    final words = text.toLowerCase().split(' ');
    for (var word in words) {
      if (positiveWords.any((posWord) => word.contains(posWord))) posCount++;
      if (negativeWords.any((negWord) => word.contains(negWord))) negCount++;
    }
    
    if (posCount > negCount) return 'positive';
    if (negCount > posCount) return 'negative';
    return 'neutral';
  }



  // Helper method to extract key phrases
  List<String> _extractKeyPhrases(String text) {
    final words = text.toLowerCase().split(' ');
    final commonWords = {'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for', 'of', 'with', 'by', 'is', 'are', 'was', 'were', 'be', 'been', 'being', 'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'could', 'should', 'may', 'might', 'must', 'can', 'i', 'you', 'he', 'she', 'it', 'we', 'they', 'me', 'him', 'her', 'us', 'them', 'my', 'your', 'his', 'its', 'our', 'their', 'this', 'that', 'these', 'those'};
    
    final phrases = <String>[];
    for (var word in words) {
      word = word.replaceAll(RegExp(r'[^\w\s]'), '');
      if (word.length > 3 && !commonWords.contains(word)) {
        phrases.add(word);
      }
    }
    
    return phrases;
  }

  // Helper method to get top entries
  List<String> _getTopEntries(List<String> items, int count) {
    final itemCounts = <String, int>{};
    for (var item in items) {
      itemCounts[item] = (itemCounts[item] ?? 0) + 1;
    }
    
    final sortedEntries = itemCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedEntries.take(count).map((entry) => entry.key).toList();
  }
}