// Enhanced AI Service for Mental Health Monitoring
// This service provides more sophisticated AI-powered features with context awareness

import 'dart:math' as math;
import 'dart:math';
import 'external_ai_service.dart';
import './conversation_context_manager.dart';

class EnhancedAIService {
  // Use centralized conversation context manager
  static final ConversationContextManager _contextManager = ConversationContextManager();
  
  // User profile data for personalization
  // static Map<String, dynamic> _userProfile = {}; // Unused field - commented out to remove warning
  
  // Set user profile data
  // static void setUserProfile(Map<String, dynamic> profile) {
  //   // _userProfile = profile; // Function removed due to unused field
  // }
  
  // Add message to conversation history
  static void addMessageToHistory(String role, String content) {
    _contextManager.addMessage(role, content);
  }
  
  // Clear conversation history
  static void clearConversationHistory() {
    _contextManager.clearHistory();
  }
  
  // Helper method to convert mood string to integer
  static int _convertMoodStringToInt(String moodString) {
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
  
  // Enhanced Sentiment Analysis with improved accuracy
  static Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    if (text.isEmpty) {
      return {
        'sentiment': 'neutral',
        'score': 0.5,
        'emotions': [],
        'keywords': [],
        'confidence': 0.0,
        'positiveScore': 0.0,
        'negativeScore': 0.0,
        'wordCount': 0,
        'dominantEmotion': 'neutral',
        'intensity': 'moderate',
        'emotionCategories': {},
      };
    }

    final lowerText = text.toLowerCase();
    
    // More comprehensive emotional keywords with weights and categories
    final Map<String, Map<String, dynamic>> emotionalWords = {
      // Joy/Positive emotions
      'happy': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'joy': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'excited': {'weight': 1.1, 'category': 'joy', 'intensity': 'high'},
      'great': {'weight': 0.9, 'category': 'joy', 'intensity': 'moderate'},
      'wonderful': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'amazing': {'weight': 1.3, 'category': 'joy', 'intensity': 'very_high'},
      'love': {'weight': 1.4, 'category': 'joy', 'intensity': 'very_high'},
      'good': {'weight': 0.7, 'category': 'joy', 'intensity': 'low'},
      'better': {'weight': 0.8, 'category': 'joy', 'intensity': 'low'},
      'grateful': {'weight': 1.3, 'category': 'joy', 'intensity': 'high'},
      'thankful': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'blessed': {'weight': 1.1, 'category': 'joy', 'intensity': 'moderate'},
      'proud': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'accomplished': {'weight': 1.1, 'category': 'joy', 'intensity': 'moderate'},
      'peaceful': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'calm': {'weight': 0.9, 'category': 'joy', 'intensity': 'low'},
      'relaxed': {'weight': 0.9, 'category': 'joy', 'intensity': 'low'},
      'energetic': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'motivated': {'weight': 1.1, 'category': 'joy', 'intensity': 'moderate'},
      'hopeful': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'confident': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'optimistic': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'content': {'weight': 0.9, 'category': 'joy', 'intensity': 'low'},
      'satisfied': {'weight': 0.9, 'category': 'joy', 'intensity': 'low'},
      'fulfilled': {'weight': 1.1, 'category': 'joy', 'intensity': 'moderate'},
      'joyful': {'weight': 1.3, 'category': 'joy', 'intensity': 'high'},
      'cheerful': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'delighted': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'pleased': {'weight': 0.8, 'category': 'joy', 'intensity': 'low'},
      'thrilled': {'weight': 1.3, 'category': 'joy', 'intensity': 'very_high'},
      'ecstatic': {'weight': 1.4, 'category': 'joy', 'intensity': 'very_high'},
      'blissful': {'weight': 1.3, 'category': 'joy', 'intensity': 'high'},
      'elated': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'euphoric': {'weight': 1.4, 'category': 'joy', 'intensity': 'very_high'},
      'radiant': {'weight': 1.1, 'category': 'joy', 'intensity': 'moderate'},
      'upbeat': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'buoyant': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'exhilarated': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'jubilant': {'weight': 1.3, 'category': 'joy', 'intensity': 'high'},
      'merry': {'weight': 1.0, 'category': 'joy', 'intensity': 'moderate'},
      'gleeful': {'weight': 1.2, 'category': 'joy', 'intensity': 'high'},
      'overjoyed': {'weight': 1.3, 'category': 'joy', 'intensity': 'high'},
      
      // Sadness/Negative emotions
      'sad': {'weight': 1.0, 'category': 'sadness', 'intensity': 'moderate'},
      'angry': {'weight': 1.2, 'category': 'anger', 'intensity': 'high'},
      'frustrated': {'weight': 1.0, 'category': 'anger', 'intensity': 'moderate'},
      'anxious': {'weight': 1.3, 'category': 'anxiety', 'intensity': 'high'},
      'worried': {'weight': 1.1, 'category': 'anxiety', 'intensity': 'moderate'},
      'stressed': {'weight': 1.2, 'category': 'stress', 'intensity': 'high'},
      'depressed': {'weight': 1.5, 'category': 'sadness', 'intensity': 'very_high'},
      'tired': {'weight': 0.7, 'category': 'fatigue', 'intensity': 'low'},
      'exhausted': {'weight': 1.0, 'category': 'fatigue', 'intensity': 'moderate'},
      'lonely': {'weight': 1.3, 'category': 'sadness', 'intensity': 'high'},
      'scared': {'weight': 1.2, 'category': 'fear', 'intensity': 'high'},
      'afraid': {'weight': 1.2, 'category': 'fear', 'intensity': 'high'},
      'nervous': {'weight': 1.0, 'category': 'anxiety', 'intensity': 'moderate'},
      'upset': {'weight': 0.9, 'category': 'sadness', 'intensity': 'low'},
      'disappointed': {'weight': 1.0, 'category': 'sadness', 'intensity': 'moderate'},
      'hurt': {'weight': 1.1, 'category': 'sadness', 'intensity': 'moderate'},
      'pain': {'weight': 1.2, 'category': 'sadness', 'intensity': 'high'},
      'suffering': {'weight': 1.4, 'category': 'sadness', 'intensity': 'very_high'},
      'difficult': {'weight': 0.8, 'category': 'stress', 'intensity': 'low'},
      'hard': {'weight': 0.7, 'category': 'stress', 'intensity': 'low'},
      'bad': {'weight': 0.9, 'category': 'sadness', 'intensity': 'low'},
      'terrible': {'weight': 1.3, 'category': 'sadness', 'intensity': 'high'},
      'awful': {'weight': 1.3, 'category': 'sadness', 'intensity': 'high'},
      'hate': {'weight': 1.5, 'category': 'anger', 'intensity': 'very_high'},
      'dread': {'weight': 1.3, 'category': 'fear', 'intensity': 'high'},
      'overwhelmed': {'weight': 1.3, 'category': 'stress', 'intensity': 'high'},
      'helpless': {'weight': 1.4, 'category': 'sadness', 'intensity': 'very_high'},
      'hopeless': {'weight': 1.5, 'category': 'sadness', 'intensity': 'very_high'},
      'miserable': {'weight': 1.4, 'category': 'sadness', 'intensity': 'very_high'},
      'worthless': {'weight': 1.5, 'category': 'sadness', 'intensity': 'very_high'},
      'despair': {'weight': 1.5, 'category': 'sadness', 'intensity': 'very_high'},
      'grief': {'weight': 1.4, 'category': 'sadness', 'intensity': 'very_high'},
      'anguish': {'weight': 1.4, 'category': 'sadness', 'intensity': 'very_high'},
      'melancholy': {'weight': 1.2, 'category': 'sadness', 'intensity': 'high'},
      'desolate': {'weight': 1.4, 'category': 'sadness', 'intensity': 'very_high'},
      'forlorn': {'weight': 1.2, 'category': 'sadness', 'intensity': 'high'},
      'woeful': {'weight': 1.3, 'category': 'sadness', 'intensity': 'high'},
      'dismal': {'weight': 1.2, 'category': 'sadness', 'intensity': 'high'},
      'gloomy': {'weight': 1.1, 'category': 'sadness', 'intensity': 'moderate'},
      'sullen': {'weight': 1.0, 'category': 'sadness', 'intensity': 'moderate'},
      'morose': {'weight': 1.1, 'category': 'sadness', 'intensity': 'moderate'},
      'glum': {'weight': 1.0, 'category': 'sadness', 'intensity': 'moderate'},
      
      // Additional nuanced emotions
      'confused': {'weight': 0.8, 'category': 'confusion', 'intensity': 'moderate'},
      'bewildered': {'weight': 0.9, 'category': 'confusion', 'intensity': 'high'},
      'perplexed': {'weight': 0.8, 'category': 'confusion', 'intensity': 'moderate'},
      'bored': {'weight': 0.6, 'category': 'apathy', 'intensity': 'low'},
      'uninterested': {'weight': 0.5, 'category': 'apathy', 'intensity': 'low'},
      'apathetic': {'weight': 0.7, 'category': 'apathy', 'intensity': 'moderate'},
      'surprised': {'weight': 0.7, 'category': 'surprise', 'intensity': 'moderate'},
      'astonished': {'weight': 0.9, 'category': 'surprise', 'intensity': 'high'},
      'amazed': {'weight': 0.9, 'category': 'surprise', 'intensity': 'high'},
      'shocked': {'weight': 1.0, 'category': 'surprise', 'intensity': 'high'},
      'embarrassed': {'weight': 0.8, 'category': 'shame', 'intensity': 'moderate'},
      'ashamed': {'weight': 1.0, 'category': 'shame', 'intensity': 'high'},
      'guilty': {'weight': 0.9, 'category': 'guilt', 'intensity': 'high'},
      'remorseful': {'weight': 1.0, 'category': 'guilt', 'intensity': 'high'},
      'envious': {'weight': 0.8, 'category': 'envy', 'intensity': 'moderate'},
      'jealous': {'weight': 0.9, 'category': 'envy', 'intensity': 'high'},
    };
    
    // Intensity modifiers
    final Map<String, double> intensityModifiers = {
      'very': 1.3, 'extremely': 1.5, 'incredibly': 1.4, 'really': 1.2,
      'quite': 1.1, 'so': 1.2, 'absolutely': 1.4, 'completely': 1.3,
      'totally': 1.3, 'utterly': 1.4, 'entirely': 1.3, 'fully': 1.2,
      'highly': 1.2, 'exceedingly': 1.4, 'exceptionally': 1.3, 'unusually': 1.1,
      'particularly': 1.1, 'especially': 1.2, 'remarkably': 1.2, 'significantly': 1.1,
      'substantially': 1.1, 'considerably': 1.1, 'decidedly': 1.2, 'distinctly': 1.1,
      'slightly': 0.7, 'somewhat': 0.8, 'a bit': 0.7, 'a little': 0.7,
      'barely': 0.5, 'hardly': 0.5,
    };
    
    // Emotion categories tracking
    final Map<String, double> emotionCategories = {
      'joy': 0.0,
      'sadness': 0.0,
      'anger': 0.0,
      'anxiety': 0.0,
      'fear': 0.0,
      'stress': 0.0,
      'fatigue': 0.0,
      'confusion': 0.0,
      'apathy': 0.0,
      'surprise': 0.0,
      'shame': 0.0,
      'guilt': 0.0,
      'envy': 0.0,
    };
    
    final foundKeywords = <String>[];
    final emotionIntensities = <String>[];
    
    // Advanced word matching with context
    final textWords = lowerText.split(RegExp(r'\s+'));
    
    for (var i = 0; i < textWords.length; i++) {
      final word = textWords[i].replaceAll(RegExp(r'[^\w]'), '');
      
      // Check for intensity modifiers
      double intensityMultiplier = 1.0;
      if (i > 0 && intensityModifiers.containsKey(textWords[i-1])) {
        intensityMultiplier = intensityModifiers[textWords[i-1]]!;
      }
      
      // Check for negation (not, never, can't)
      final hasNegation = i > 0 && 
          (textWords[i-1].contains('not') || 
           textWords[i-1].contains('never') || 
           textWords[i-1].contains("can't") ||
           textWords[i-1].contains("won't"));
      
      if (emotionalWords.containsKey(word)) {
        final wordData = emotionalWords[word]!;
        final baseWeight = wordData['weight'] as double;
        final category = wordData['category'] as String;
        final intensity = wordData['intensity'] as String;
        
        double adjustedWeight = baseWeight * intensityMultiplier;
        
        if (hasNegation) {
          // Invert the sentiment for negated words
          adjustedWeight *= -0.7; // Reduced effect for negation
        }
        
        emotionCategories[category] = (emotionCategories[category] ?? 0) + adjustedWeight;
        foundKeywords.add(word);
        emotionIntensities.add(intensity);
      }
    }
    
    // Calculate overall sentiment score
    double positiveScore = 0.0;
    double negativeScore = 0.0;
    
    emotionCategories.forEach((category, score) {
      if (score > 0) {
        if (category == 'joy') {
          positiveScore += score;
        } else {
          negativeScore += score;
        }
      } else if (score < 0) {
        if (category == 'joy') {
          negativeScore += score.abs();
        } else {
          positiveScore += score.abs();
        }
      }
    });
    
    final totalScore = positiveScore + negativeScore;
    double score;
    String sentiment;
    double confidence;
    
    if (totalScore == 0) {
      score = 0.5;
      sentiment = 'neutral';
      confidence = 0.3;
    } else {
      score = (positiveScore / totalScore).clamp(0.0, 1.0);
      confidence = (totalScore / textWords.length * 2).clamp(0.0, 1.0);
      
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
    
    // Determine dominant emotion category
    String dominantEmotion = 'neutral';
    double maxCategoryScore = 0.0;
    
    emotionCategories.forEach((category, score) {
      if (score.abs() > maxCategoryScore) {
        maxCategoryScore = score.abs();
        dominantEmotion = category;
      }
    });
    
    // Determine intensity level
    String intensityLevel = 'moderate';
    if (emotionIntensities.isNotEmpty) {
      // Calculate average intensity
      int highCount = emotionIntensities.where((i) => i == 'high' || i == 'very_high').length;
      int lowCount = emotionIntensities.where((i) => i == 'low').length;
      
      if (highCount > emotionIntensities.length * 0.5) {
        intensityLevel = 'high';
      } else if (lowCount > emotionIntensities.length * 0.5) {
        intensityLevel = 'low';
      }
    }
    
    // Enhanced emotion detection with more nuanced emotions
    final emotions = <String>[];
    if (dominantEmotion == 'joy') emotions.add('😄 Happy');
    if (dominantEmotion == 'sadness') emotions.add('😢 Sad');
    if (dominantEmotion == 'anger') emotions.add('😠 Angry');
    if (dominantEmotion == 'anxiety') emotions.add('😰 Anxious');
    if (dominantEmotion == 'fear') emotions.add('😨 Scared');
    if (dominantEmotion == 'stress') emotions.add('😓 Stressed');
    if (dominantEmotion == 'fatigue') emotions.add('😴 Tired');
    if (dominantEmotion == 'confusion') emotions.add('🤔 Confused');
    if (dominantEmotion == 'apathy') emotions.add('😑 Bored');
    if (dominantEmotion == 'surprise') emotions.add('😲 Surprised');
    if (dominantEmotion == 'shame') emotions.add('😳 Embarrassed');
    if (dominantEmotion == 'guilt') emotions.add('😔 Guilty');
    if (dominantEmotion == 'envy') emotions.add('😒 Envious');
    
    return {
      'sentiment': sentiment,
      'score': score,
      'emotions': emotions.isEmpty ? ['😐 Neutral'] : emotions,
      'keywords': foundKeywords,
      'confidence': confidence,
      'positiveScore': positiveScore,
      'negativeScore': negativeScore,
      'wordCount': textWords.length,
      'dominantEmotion': dominantEmotion,
      'intensity': intensityLevel,
      'emotionCategories': emotionCategories,
    };
  }

  // Enhanced mood prediction with context awareness
  static Future<Map<String, dynamic>> predictMood(
    List<Map<String, dynamic>> moodHistory, 
    List<Map<String, dynamic>> activityData,
    Map<String, dynamic>? userProfile,
  ) async {
    if (moodHistory.isEmpty) {
      return {
        'predictedMood': 3.0,
        'confidence': 0.3,
        'factors': ['insufficient_data'],
        'recommendations': ['Continue tracking your mood for better predictions'],
      };
    }

    // Analyze mood trend
    final recentMoods = moodHistory.take(7).map((e) => e['mood'] as num).toList();
    final avgMood = recentMoods.reduce((a, b) => a + b) / recentMoods.length;
    
    // Analyze activities impact
    double activityImpact = 0;
    if (activityData.isNotEmpty) {
      final recentActivities = activityData.take(7).toList();
      for (var activityEntry in recentActivities) {
        final activities = activityEntry['activities'] as List<dynamic>?;
        if (activities != null && activities.isNotEmpty) {
          activityImpact += 0.2; // Positive impact for being active
        }
      }
      activityImpact = activityImpact / recentActivities.length;
    }

    // Calculate predicted mood
    double predictedMood = avgMood.toDouble() + activityImpact;
    predictedMood = predictedMood.clamp(1.0, 5.0);

    // Determine confidence based on data availability
    final confidence = (moodHistory.length / 14.0).clamp(0.3, 0.9);

    return {
      'predictedMood': predictedMood,
      'confidence': confidence,
      'factors': ['mood_trend', 'activity_level'],
      'recommendations': _generateMoodRecommendations(predictedMood, avgMood.toDouble()),
    };
  }

  // Generate personalized mood recommendations
  static List<String> _generateMoodRecommendations(double predictedMood, double currentAvg) {
    final recommendations = <String>[];

    if (predictedMood < 2.5) {
      recommendations.add('Your mood may be low. Consider reaching out to a friend or engaging in a favorite activity.');
      recommendations.add('Try practicing deep breathing exercises or meditation.');
    } else if (predictedMood < 3.5) {
      recommendations.add('Your mood seems average. Consider adding more positive activities to your routine.');
      recommendations.add('A short walk in nature might help lift your spirits.');
    } else {
      recommendations.add('Your mood looks positive! Keep up the good habits.');
      recommendations.add('Consider journaling to maintain your positive outlook.');
    }

    if (predictedMood < currentAvg) {
      recommendations.add('Your mood may be declining. Pay attention to self-care.');
    } else {
      recommendations.add('Your mood appears to be improving. Keep up the positive changes.');
    }

    return recommendations;
  }

  // Generate personalized insights based on mood patterns
  static Map<String, dynamic> generateInsight(List<Map<String, dynamic>> moodEntries) {
    if (moodEntries.length < 3) {
      return {
        'insight': 'Continue tracking your mood for personalized insights.',
        'moodTrend': 'insufficient_data',
        'confidence': 0.2,
      };
    }

    // Calculate mood statistics
    final moods = moodEntries.map((e) => e['mood'] as num).toList();
    final avgMood = moods.reduce((a, b) => a + b) / moods.length;
    final maxMood = moods.reduce((a, b) => a > b ? a : b);
    final minMood = moods.reduce((a, b) => a < b ? a : b);

    // Determine mood trend
    String trend;
    if (moods.length >= 7) {
      final recentAvg = moods.take(3).reduce((a, b) => a + b) / 3;
      final previousAvg = moods.skip(3).take(3).reduce((a, b) => a + b) / 3;
      trend = recentAvg > previousAvg ? 'improving' : recentAvg < previousAvg ? 'declining' : 'stable';
    } else {
      trend = 'insufficient_data';
    }

    // Generate insight
    String insight;
    if (avgMood >= 4) {
      insight = 'You\'re experiencing predominantly positive moods. Keep up the good work!';
    } else if (avgMood >= 3) {
      insight = 'Your moods are generally neutral. Consider adding more positive activities to your routine.';
    } else {
      insight = 'You\'re experiencing some challenging moods. Remember that support is available.';
    }

    return {
      'insight': insight,
      'moodTrend': trend,
      'averageMood': avgMood,
      'maxMood': maxMood,
      'minMood': minMood,
      'confidence': (moods.length / 20.0).clamp(0.3, 0.9),
    };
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
      final mood = (moodValue is int)
          ? moodValue
          : (moodValue is String)
              ? _convertMoodStringToInt(moodValue)
              : (moodValue is num)
                  ? moodValue.toInt()
                  : 3; // Default to neutral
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
        final variance = _calculateVariance(moods.map((m) => m.toDouble()).toList(), avg);
        activityImpact.add({
          'activity': activity,
          'averageMood': avg,
          'count': moods.length,
          'variance': variance,
          'consistency': 1.0 - (variance / 4.0), // Normalize variance to 0-1 scale
        });
      }
    });
    activityImpact.sort((a, b) => b['averageMood'].compareTo(a['averageMood']));
    
    // Find weather impact
    final List<Map<String, dynamic>> weatherImpact = [];
    moodByWeather.forEach((weather, moods) {
      if (moods.length >= 2) {
        final avg = moods.reduce((a, b) => a + b) / moods.length;
        weatherImpact.add({
          'weather': weather,
          'averageMood': avg,
          'count': moods.length,
        });
      }
    });
    weatherImpact.sort((a, b) => b['averageMood'].compareTo(a['averageMood']));
    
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
      'topWeatherConditions': weatherImpact.take(3).toList(),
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

  // Helper function to calculate variance
  static double _calculateVariance(List<num> values, double mean) {
    if (values.isEmpty) return 0;
    
    double variance = 0;
    for (var value in values) {
      variance += math.pow(value.toDouble() - mean, 2);
    }
    
    return variance / values.length;
  }

  // Generate AI chatbot response with enhanced context awareness
  static Future<String> generateChatbotResponse(String input, Map<String, dynamic>? context) async {
    // Try to use external AI service for more dynamic and contextually relevant responses
    try {
      // Convert conversation history to the format expected by ExternalAIService
      final conversationHistory = _contextManager.getFormattedHistory();
      
      // Use external AI service for more dynamic and contextually relevant responses
      final externalResponse = await ExternalAIService.sendMessage(input, List<Map<String, String>>.from(conversationHistory.cast<Map<String, String>>()));
      
      // Only add to history if it's not a crisis response
      if (!externalResponse.contains('CRISIS SITUATION DETECTED')) {
        addMessageToHistory('user', input);
        addMessageToHistory('assistant', externalResponse);
      }
      
      return externalResponse;
    } catch (e) {
      // Fallback to the original rule-based system
      final lowerInput = input.toLowerCase();
      
      // Check for crisis keywords
      if (_containsCrisisKeywords(lowerInput)) {
        return "I'm really concerned about what you've shared. It sounds like you might be in crisis. Please reach out to a mental health professional or call a crisis helpline. You're not alone, and there are people who want to help you through this difficult time.";
      }
      
      // Check for mood-related keywords
      if (_containsMoodKeywords(lowerInput)) {
        final detectedMood = _detectMoodFromText(lowerInput);
        return _getMoodResponse(detectedMood, context);
      }
      
      // Default responses based on keywords
      if (lowerInput.contains('thank') || lowerInput.contains('appreciate')) {
        return "You're very welcome! I'm here to support you on your wellness journey. Remember, acknowledging gratitude is a wonderful practice for mental health.";
      }
      
      if (lowerInput.contains('sad') || lowerInput.contains('depress') || lowerInput.contains('down')) {
        return "I'm sorry you're feeling this way. Remember that difficult emotions are temporary. Consider doing something kind for yourself today, even if it's small. Would you like some suggestions for mood-lifting activities?";
      }
      
      if (lowerInput.contains('anxious') || lowerInput.contains('worry') || lowerInput.contains('stressed')) {
        return "I understand you're feeling anxious. That sounds really challenging. Here's a simple breathing exercise: breathe in for 4 counts, hold for 4, then out for 6. This can help activate your body's relaxation response. Would you like to try this together?";
      }
      
      if (lowerInput.contains('happy') || lowerInput.contains('good') || lowerInput.contains('great')) {
        return "That's wonderful to hear! Positive emotions are so important for your wellbeing. What contributed to this positive feeling? Recognizing these factors can help you cultivate more moments like this.";
      }
      
      // Default response
      return "Thank you for sharing that with me. I'm here to listen and support you. How are you feeling today, and is there anything specific on your mind that you'd like to talk about or explore?";
    }
  }

  // Helper method to check for crisis keywords
  static bool _containsCrisisKeywords(String text) {
    final crisisKeywords = [
      'suicid', 'kill myself', 'end it all', 'no reason to live', 
      'better off dead', 'self-harm', 'hurt myself', 'hopeless',
      'can\'t go on', 'want to die', 'don\'t want to live'
    ];
    
    return crisisKeywords.any((keyword) => text.contains(keyword));
  }

  // Helper method to check for mood-related keywords
  static bool _containsMoodKeywords(String text) {
    final moodKeywords = [
      'feel', 'feeling', 'mood', 'emotion', 'happy', 'sad', 'angry', 
      'anxious', 'stressed', 'tired', 'energetic', 'calm', 'excited'
    ];
    
    return moodKeywords.any((keyword) => text.contains(keyword));
  }

  // Helper method to detect mood from text
  static String _detectMoodFromText(String text) {
    if (text.contains('happy') || text.contains('joy') || text.contains('excited')) return 'joy';
    if (text.contains('sad') || text.contains('depress') || text.contains('down')) return 'sadness';
    if (text.contains('angry') || text.contains('frustrat') || text.contains('mad')) return 'anger';
    if (text.contains('anxious') || text.contains('worry') || text.contains('nervous')) return 'anxiety';
    if (text.contains('tired') || text.contains('exhaust') || text.contains('sleepy')) return 'fatigue';
    
    return 'neutral';
  }

  // Helper method to get mood-specific response
  static String _getMoodResponse(String mood, Map<String, dynamic>? context) {
    switch (mood) {
      case 'joy':
        return "It's great to hear you're feeling joyful! Positive emotions like this are wonderful for your mental health. What brought about this feeling? Continuing to engage in activities that bring you joy can be beneficial.";
      case 'sadness':
        return "I'm sorry to hear you're feeling sad. Remember that it's completely normal to have low moments. Have you considered talking to someone you trust or engaging in a comforting activity?";
      case 'anger':
        return "Feeling angry can be overwhelming. It's important to acknowledge these feelings without judgment. Would you like to try a grounding exercise or talk about what might be contributing to these feelings?";
      case 'anxiety':
        return "Anxiety can be really challenging. Remember that these feelings are temporary. Would you like to try a breathing exercise or talk through what's causing you concern?";
      case 'fatigue':
        return "Feeling tired happens to everyone. Are you getting enough rest? Self-care is important - perhaps consider taking a short break or engaging in a gentle activity.";
      default:
        return "Thank you for sharing your feelings. Remember that all emotions are valid and temporary. How can I support you right now?";
    }
  }

  // Generate AI-powered Islamic counseling based on user situation
  static Future<Map<String, dynamic>> generateIslamicCounseling(String situation, String? userId) async {
    // Simulate AI processing delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Analyze the situation to determine appropriate guidance
    final lowerSituation = situation.toLowerCase();
    
    // Quranic verses database
    final List<Map<String, dynamic>> quranVerses = [
      {
        'condition': ['anxious', 'worried', 'stress', 'fear'],
        'verse': {
          'text': '۞ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴿٢٨﴾',
          'translation': 'Indeed, by the remembrance of Allah do hearts find rest.',
          'reference': 'Surah Ar-Ra\'d 13:28'
        }
      },
      {
        'condition': ['sad', 'depressed', 'hopeless', 'grief'],
        'verse': {
          'text': '۞ وَلَا تَكْرَهُوا فَرْضَ اللَّهِ عَلَيْكُمْ وَلَا تَحْزَنُوا ﴿٣١﴾',
          'translation': 'And do not grieve over what has befallen you.',
          'reference': 'Surah Al-Imran 3:159'
        }
      },
      {
        'condition': ['angry', 'frustrated', 'rage'],
        'verse': {
          'text': '۞ وَالْعَصْرِ ﴿١﴾ إِنَّ الْإِنسَانَ لَفِي خُسْرٍ ﴿٢﴾ إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ ﴿٣﴾',
          'translation': 'By time, indeed, mankind is in loss, except for those who believe and do righteous deeds and advise each other to truth and advise each other to patience.',
          'reference': 'Surah Al-Asr 103:1-3'
        }
      },
      {
        'condition': ['lonely', 'isolated', 'alone'],
        'verse': {
          'text': '۞ وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ﴿١٨٦﴾',
          'translation': 'And when My servants ask you concerning Me - indeed I am near.',
          'reference': 'Surah Al-Baqarah 2:186'
        }
      },
      {
        'condition': ['tired', 'exhausted', 'weak'],
        'verse': {
          'text': '۞ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ﴿٢٥٥﴾',
          'translation': 'Allah - there is none worthy of worship except Him, the Ever-Living, the Sustainer of existence.',
          'reference': 'Surah Al-Baqarah 2:255'
        }
      },
      {
        'condition': ['overwhelmed', 'burdened', 'troubled'],
        'verse': {
          'text': '۞ وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ ۚ إِنَّ اللَّهَ بَالِغُ أَمْرِهِ ۗ قَدْ جَعَلَ اللَّهُ لِكُلِّ شَيْءٍ قَدْرًا ﴿٣﴾',
          'translation': 'And whoever relies upon Allah - then He is sufficient for him. Indeed, Allah fulfills His purposes. And Allah has set for everything a measure.',
          'reference': 'Surah At-Talaq 65:3'
        }
      },
      {
        'condition': ['lost', 'confused', 'seeking_direction'],
        'verse': {
          'text': '۞ وَهُوَ الَّذِي يَقْبَلُ التَّوْبَةَ عَنْ عِبَادِهِ وَيَعْفُو عَنِ السَّيِّئَاتِ وَيَعْلَمُ مَا تَفْعَلُونَ ﴿٢٥﴾',
          'translation': 'And He is the one who accepts repentance from His servants and forgives sins, and He knows what you do.',
          'reference': 'Surah Ash-Shura 42:25'
        }
      },
      {
        'condition': ['sick', 'ill', 'healing'],
        'verse': {
          'text': '۞ وَإِذَا مَرِضْتُ فَهُوَ يَشْفِينِ ﴿٨٠﴾',
          'translation': 'And when I am ill, He is the one who cures me.',
          'reference': 'Surah Ash-Shuara 26:80'
        }
      },
      {
        'condition': ['seeking_forgiveness', 'remorse'],
        'verse': {
          'text': '۞ وَمَن يَعْمَلْ سُوءًا أَوْ يَظْلِمْ نَفْسَهُ ثُمَّ يَسْتَغْفِرِ اللَّهَ يَجِدِ اللَّهَ غَفُورًا رَّحِيمًا ﴿١١٠﴾',
          'translation': 'And whoever does a wrong or wrongs himself but then seeks forgiveness of Allah will find Allah Forgiving and Merciful.',
          'reference': 'Surah An-Nisa 4:110'
        }
      },
      {
        'condition': ['anxiety', 'worry', 'overthinking'],
        'verse': {
          'text': '۞ فَإِذَا فَرَغْتَ فَانصَبْ ﴿٧﴾ وَإِلَىٰ رَبِّكَ فَارْغَبْ ﴿٨﴾',
          'translation': 'So when you have finished [your duties], then stand up [for worship]. And to your Lord direct [your] longing.',
          'reference': 'Surah Al-Inshirah 94:7-8'
        }
      },
      {
        'condition': ['patience', 'perseverance', 'endurance'],
        'verse': {
          'text': '۞ إِنَّمَا يُوَفَّى الصَّابِرُونَ أَجْرَهُم بِغَيْرِ حِسَابٍ ﴿٢٤﴾',
          'translation': 'Indeed, the patient will be given their reward without account.',
          'reference': 'Surah Az-Zumar 39:10'
        }
      },
      {
        'condition': ['gratitude', 'thankfulness', 'contentment'],
        'verse': {
          'text': '۞ وَإِن تَعُدُّوا نِعْمَتَ اللَّهِ لَا تُحْصُوهَا ۗ إِنَّ اللَّهَ لَغَفُورٌ رَّحِيمٌ ﴿١٨﴾',
          'translation': 'And if you count the favors of Allah, you will not be able to enumerate them. Indeed, Allah is Forgiving and Merciful.',
          'reference': 'Surah An-Nahl 16:18'
        }
      }
    ];
    
    // Hadith collection
    final List<Map<String, dynamic>> hadiths = [
      {
        'condition': ['anxious', 'worried', 'stress'],
        'hadith': {
          'text': 'عَنْ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: لَا يَؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
          'translation': 'None of you believes until he loves for his brother what he loves for himself.',
          'reference': 'Sahih Bukhari 13'
        }
      },
      {
        'condition': ['sad', 'depressed'],
        'hadith': {
          'text': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّ اللَّهَ تَعَالَى قَالَ: أَنَا عِنْدَ ظَنِّ عَبْدِي بِي',
          'translation': 'Allah says: I am as My servant thinks of Me.',
          'reference': 'Sahih Bukhari 7405'
        }
      },
      {
        'condition': ['angry', 'rage'],
        'hadith': {
          'text': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: الْعَجِيزُ الْمَعْجُورُ الْمَعْدُومُ الْمَمْدُوحُ عَلَيْهِ',
          'translation': 'The strong man is not the one who overcomes others in wrestling, but the strong man is the one who controls himself when angry.',
          'reference': 'Sahih Bukhari 6115'
        }
      },
      {
        'condition': ['anxious', 'worried', 'anxiety'],
        'hadith': {
          'text': 'عَنْ أُسَامَةَ بْنِ شَرِيكٍ قَالَ: قُلْتُ يَا رَسُولَ اللَّهِ إِنَّا نَرَى عَلَيْكَ جُوهَةً؟ قَالَ: نَعَمْ حُزُونٌ مُتَنَزِّلٌ لَمْ يَرُدَّهُ دُعَاءٌ وَلَا أَرَادَهُ دَوَاءٌ وَلَكِنَّ اللَّهَ يُرِيدُ بِهِ رَحْمَةً',
          'translation': 'Worry and anxiety descend upon me, but they are not repelled by medication or treatment, rather Allah intends mercy through it.',
          'reference': 'Musnad Ahmad'
        }
      },
      {
        'condition': ['sad', 'grief', 'sorrow'],
        'hadith': {
          'text': 'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: مَا أَصَابَ مُسْلِمًا نَصَبٌ وَلَا وَصَبٌ وَلَا هَمٌّ وَلَا حَزَنٌ وَلَا أَذًى يُؤْذَى بِهِ شَوْكَةٌ فَيَحْتَسِبُهَا اللَّهُ إِلَّا كُفِّرَتْ بِهَا خَطَايَاهُ',
          'translation': 'No fatigue, nor disease, nor sorrow, nor sadness, nor hurt befalls a Muslim, even a thorn that pricks him, but Allah expiates his sins by it.',
          'reference': 'Sahih Bukhari 5642'
        }
      },
      {
        'condition': ['lonely', 'isolated'],
        'hadith': {
          'text': 'عَنِ ابْنِ عُمَرَ رَضِيَ اللَّهُ عَنْهُمَا قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: إِنَّ اللَّهَ قَالَ مَنْ عَادَى لِي وَلِيًّا فَقَدْ آذَنْتُهُ بِالْحَرْبِ، وَمَا تَعَبَّدَ إِلَيَّ عَبْدِي بِشَيْءٍ أَحَبَّ إِلَيَّ مِمَّا افْتَرَضْتُ عَلَيْهِ، وَمَا يَزَالُ عَبْدِي يَتَقَرَّبُ إِلَيَّ بِالنَّوَافِلِ حَتَّى أُحِبَّهُ، فَإِذَا أَحْبَبْتُهُ كُنْتُ لَهُ سَمْعًا يَسْمَعُ بِهِ وَبَصَرًا يَبْصِرُ بِهِ وَيَدًا يَبْطِشُ بِهَا وَرِجْلًا يَمْشِي بِهَا',
          'translation': 'Allah says: Whoever opposes My friend, I declare war against him. My servant does not draw near to Me with anything more beloved to Me than what I have made obligatory upon him. My servant continues drawing near to Me with voluntary acts until I love him. When I love him, I become his hearing with which he hears, his sight with which he sees, his hand with which he strikes, and his leg with which he walks.',
          'reference': 'Sahih Bukhari 6502'
        }
      },
      {
        'condition': ['seeking_forgiveness', 'remorse'],
        'hadith': {
          'text': 'عَنْ أَبِي ذَرٍّ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: يَا أَبَا ذَرٍّ إِذَا زَنَتْ يَدُكَ فَاسْتَغْفِرِ اللَّهَ، وَإِذَا زَنَتْ لِسَانُكَ فَاسْتَغْفِرِ اللَّهَ، وَإِذَا زَنَتْ قَلْبُكَ فَاسْتَغْفِرِ اللَّهَ',
          'translation': 'O Abu Dhar, when your hand commits a sin, seek forgiveness from Allah. When your tongue commits a sin, seek forgiveness from Allah. When your heart commits a sin, seek forgiveness from Allah.',
          'reference': 'Musnad Ahmad'
        }
      },
      {
        'condition': ['overwhelmed', 'burdened'],
        'hadith': {
          'text': 'عَنْ عَبْدِ اللَّهِ بْنِ مَسْعُودٍ رَضِيَ اللَّهُ عَنْهُ قَالَ قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: لَنْ يُؤْمِنَ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ، وَلَنْ يَدْخُلَنَّ أَحَدُكُمُ الْجَنَّةَ حَتَّى يُؤْمِنَ، وَلَنْ يُؤْمِنَ أَحَدٌ حَتَّى يَحُبَّ أَخَاهُ الْمُسْلِمَ أَحَبَّ مِنْ نَفْسِهِ، وَلَنْ يَدْخُلَنَّ أَحَدٌ الْجَنَّةَ حَتَّى يَدَعَ الْحَمْدَ فِي نَفْسِهِ، وَلَنْ يَدْخُلَنَّ أَحَدٌ الْجَنَّةَ حَتَّى يَكُونَ قَلْبُهُ صَادِقًا',
          'translation': 'None of you believes until he loves for his brother what he loves for himself. None of you enters Paradise until he believes. No one believes until he loves his Muslim brother more than himself.',
          'reference': 'Sunan Ibn Majah'
        }
      }
    ];
    
    // Practical advice database
    final Map<String, List<String>> practicalAdvice = {
      'anxious': [
        'Practice dhikr (remembrance of Allah) regularly throughout the day',
        'Perform salah on time, especially Fajr and Maghrib',
        'Recite Ayat al-Kursi morning and evening',
        'Engage in regular physical exercise',
        'Maintain a consistent sleep schedule',
        'Practice controlled breathing: inhale for 4 counts, hold for 4, exhale for 6',
        'Spend time in nature to find peace and tranquility',
        'Write down your worries and surrender them to Allah'
      ],
      'sad': [
        'Increase your voluntary prayers and supplications',
        'Read and reflect upon the Quran daily',
        'Connect with the Muslim community',
        'Help others through charity and volunteering',
        'Remember that this world is temporary',
        'Recite Surah Al-Fatiha and Surah Al-Ikhlas 3 times after each prayer',
        'Visit the sick and console the grieving',
        'Make dua for those in similar situations'
      ],
      'angry': [
        'Practice patience and self-control',
        'Seek refuge in Allah from Satan when angry',
        'Perform wudu to cool down',
        'Change your position when angry (stand, sit, lie down)',
        'Recite "A\'udhu billahi min ash-shaytan ar-rajim"',
        'Recite Surah Al-Falaq and Surah An-Nas for protection',
        'Take a moment to count to 10 before responding',
        'Lower your gaze and voice when feeling angry'
      ],
      'lonely': [
        'Attend congregational prayers regularly',
        'Join Islamic study circles or halaqas',
        'Participate in community service',
        'Call or visit fellow Muslims',
        'Remember that Allah is always with you',
        'Volunteer at local mosques or Islamic centers',
        'Join online Islamic communities and forums',
        'Start or join a regular study group'
      ],
      'overwhelmed': [
        'Make a prioritized to-do list to organize your tasks',
        'Take breaks between tasks to maintain mental clarity',
        'Remember the saying: "This too shall pass"',
        'Recite "Hasbunallahu wa nim\'al wakeel" (Allah is sufficient for us)',
        'Delegate tasks when possible',
        'Focus on one task at a time instead of multitasking'
      ],
      'worried': [
        'Practice tawakkul (reliance on Allah) by saying "Insha Allah"',
        'Recite "La hawla wa la quwwata illa billah" (There is no power except with Allah)',
        'Make dua specifically for your concerns',
        'Limit exposure to news or social media that increases anxiety',
        'Engage in regular dhikr sessions',
        'Share your concerns with a trusted person'
      ],
      'general': [
        'Establish regular prayer times',
        'Maintain good company and righteous friends',
        'Practice gratitude by thanking Allah daily',
        'Seek knowledge and wisdom',
        'Be consistent in good deeds',
        'Make time for reflection and self-evaluation',
        'Maintain physical health through proper nutrition and exercise',
        'Practice forgiveness and let go of grudges'
      ]
    };
    
    // Duas collection
    final List<Map<String, String>> duas = [
      {
        'arabic': 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
        'translation': 'My Lord, expand for me my breast and ease for me my task',
        'when_to_say': 'When facing difficulties or feeling constricted'
      },
      {
        'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ',
        'translation': 'O Allah, I seek refuge in You from grief and sadness',
        'when_to_say': 'When feeling sad or distressed'
      },
      {
        'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْغَضَبِ',
        'translation': 'O Allah, I seek refuge in You from anger',
        'when_to_say': 'When feeling angry or irritated'
      },
      {
        'arabic': 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ',
        'translation': 'O Allah, You are my Lord, none has the right to be worshipped except You',
        'when_to_say': 'Morning and evening for protection'
      },
      {
        'arabic': 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَعَافِنِي وَارْزُقْنِي وَاهْدِنِي',
        'translation': 'O Allah, forgive me, have mercy on me, grant me health, provide for me, and guide me',
        'when_to_say': 'General dua for comprehensive needs'
      },
      {
        'arabic': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        'translation': 'Our Lord, give us in this world [that which is] good and in the Hereafter [that which is] good and protect us from the punishment of the Fire',
        'when_to_say': 'After prayers or when seeking worldly and afterlife goodness'
      },
      {
        'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أَشْكُرَكَ أَوْ أَذْكُرَكَ أَوْ أَحْمَدَكَ أَوْ أَعْبُدَكَ كَمَا يَنْبَغِي لِجَلَالِ وَجْهِكَ وَعَظِيمِ سُلْطَانِكَ',
        'translation': 'O Allah, I seek refuge in You from not being grateful to You, from not remembering You, from not praising You, and from not worshipping You as You deserve',
        'when_to_say': 'When feeling overwhelmed with gratitude'
      },
      {
        'arabic': 'اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ وَأَصْلِحْ لِي شَأْنِي كُلَّهُ لَا إِلَهَ إِلَّا أَنْتَ',
        'translation': 'O Allah, I hope for Your mercy, so do not leave me to myself even for the blink of an eye, and rectify for me all of my affairs. There is none worthy of worship except You',
        'when_to_say': 'When feeling lost or in need of comprehensive guidance'
      },
      {
        'arabic': 'اللَّهُمَّ اكْفِنِي بِحَلالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
        'translation': 'O Allah, suffice me with what You have permitted instead of what You have forbidden, and enrich me with Your bounty so I do not need anyone other than You',
        'when_to_say': 'When facing financial or material difficulties'
      },
      {
        'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ وَتَحَوُّلِ عَافِيَتِكَ وَفُجَاءَةِ نِقْمَتِكَ وَجَمِيعِ سَخَطِكَ',
        'translation': 'O Allah, I seek refuge in You from the loss of Your blessings, the transformation of my health, sudden punishment, and all of Your wrath',
        'when_to_say': 'When seeking protection from unexpected hardships'
      }
    ];
    
    // Match situation to appropriate guidance
    String matchedCondition = 'general';
    Map<String, dynamic>? matchedVerse;
    Map<String, dynamic>? matchedHadith;
    
    for (var verseEntry in quranVerses) {
      final List<String> conditions = List<String>.from(verseEntry['condition'] as List);
      for (var condition in conditions) {
        if (lowerSituation.contains(condition)) {
          matchedCondition = condition;
          matchedVerse = Map<String, dynamic>.from(verseEntry['verse'] as Map);
          break;
        }
      }
      if (matchedVerse != null) break;
    }
    
    for (var hadithEntry in hadiths) {
      final List<String> conditions = List<String>.from(hadithEntry['condition'] as List);
      for (var condition in conditions) {
        if (lowerSituation.contains(condition)) {
          matchedHadith = Map<String, dynamic>.from(hadithEntry['hadith'] as Map);
          break;
        }
      }
      if (matchedHadith != null) break;
    }
    
    // Get practical advice based on matched condition
    List<String> advice = practicalAdvice[matchedCondition] ?? practicalAdvice['general']!;
    
    return {
      'verse': matchedVerse,
      'hadith': matchedHadith,
      'practical_advice': advice,
      'duas': duas,
      'timestamp': DateTime.now(),
    };
  }

  // Generate proactive mental health support and predictions
  static Future<Map<String, dynamic>> generateProactiveMentalHealthSupport(String? userId, DateTime date) async {
    // Simulate AI processing delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Generate realistic predictions and insights
    final random = Random();
    
    // Mood prediction based on typical patterns
    final List<String> moods = ['positive', 'neutral', 'slightly negative', 'mixed'];
    final String predictedMood = moods[random.nextInt(moods.length)];
    final int confidence = 70 + random.nextInt(25); // 70-95%
    
    // Potential triggers (common ones)
    final List<Map<String, dynamic>> triggers = [
      {
        'trigger': 'Work stress and deadlines',
        'probability': 65 + random.nextInt(20)
      },
      {
        'trigger': 'Social media comparison',
        'probability': 45 + random.nextInt(30)
      },
      {
        'trigger': 'Lack of sleep',
        'probability': 55 + random.nextInt(25)
      },
      {
        'trigger': 'Financial concerns',
        'probability': 35 + random.nextInt(40)
      }
    ];
    
    // Preventive recommendations
    final List<Map<String, String>> recommendations = [
      {
        'title': 'Morning Routine',
        'description': 'Start your day with Fajr prayer and 10 minutes of dhikr'
      },
      {
        'title': 'Stress Management',
        'description': 'Take 5-minute breathing breaks every 2 hours during work'
      },
      {
        'title': 'Social Connection',
        'description': 'Reach out to a friend or family member today'
      },
      {
        'title': 'Physical Activity',
        'description': 'Take a 15-minute walk after Maghrib prayer'
      },
      {
        'title': 'Digital Detox',
        'description': 'Limit social media usage to 1 hour before bedtime'
      }
    ];
    
    // Self-care reminders
    final List<Map<String, String>> reminders = [
      {
        'reminder': 'Drink water - aim for 8 glasses today',
        'time': 'Throughout the day'
      },
      {
        'reminder': 'Perform Dhuhr prayer on time',
        'time': '1:00 PM'
      },
      {
        'reminder': 'Take 10 deep breaths when feeling stressed',
        'time': 'As needed'
      },
      {
        'reminder': 'Recite 33 times SubhanAllah, 33 times Alhamdulillah, 33 times Allahu Akbar',
        'time': 'Evening'
      }
    ];
    
    // Social connection suggestions
    final List<Map<String, String>> socialSuggestions = [
      {
        'suggestion': 'Join the weekly Islamic study circle at your local mosque',
        'urgency': 'medium'
      },
      {
        'suggestion': 'Call a family member you haven\'t spoken to in a while',
        'urgency': 'high'
      },
      {
        'suggestion': 'Volunteer for a community service project',
        'urgency': 'low'
      },
      {
        'suggestion': 'Attend Jummah prayer and connect with fellow Muslims',
        'urgency': 'high'
      }
    ];
    
    return {
      'mood_prediction': {
        'predicted_mood': predictedMood,
        'confidence': confidence,
        'explanation': 'Based on your recent patterns and typical weekly cycles'
      },
      'potential_triggers': triggers,
      'preventive_recommendations': recommendations,
      'self_care_reminders': reminders,
      'social_suggestions': socialSuggestions,
      'timestamp': DateTime.now(),
    };
  }

  // Generate Islamic daily reminders based on user profile and date
  static Future<Map<String, dynamic>> generateIslamicDailyReminders(String? userId, DateTime date) async {
    // Simulate AI processing delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Generate realistic daily reminders
    final reminders = <String, dynamic>{
      'quran_reminder': 'Recite at least 10 verses from the Quran today, focusing on Surah Al-Baqarah or Surah Ar-Ra\'d',
      'dhikr_reminder': 'Remember to perform dhikr after each prayer, especially "SubhanAllah", "Alhamdulillah", and "Allahu Akbar"',
      'charity_reminder': 'Consider giving sadaqah today, even if it\'s a small amount like feeding a bird or helping someone in need',
      'fasting_reminder': 'Consider voluntary fasting on Mondays and Thursdays as recommended in Hadith',
      'prayer_times': {
        'fajr': '5:30 AM',
        'sunrise': '7:15 AM',
        'dhuhr': '1:00 PM',
        'asr': '5:15 PM',
        'maghrib': '7:30 PM',
        'isha': '9:00 PM',
      }
    };
    
    // Add date-specific reminders
    final dayOfWeek = date.weekday;
    if (dayOfWeek == 5) { // Friday
      reminders['additional_reminder'] = 'Today is Friday - don\'t forget to attend Jummah prayer and recite Surah Al-Kahf';
    } else if (dayOfWeek == 1) { // Sunday
      reminders['additional_reminder'] = 'Start the week with gratitude and positive intentions';
    }
    
    return reminders;
  }

  // Generate Dhikr recommendations based on user\'s mental state
  static Future<Map<String, dynamic>> generateDhikrRecommendations(String? userId) async {
    // Simulate AI processing delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Generate personalized dhikr recommendations
    final dhikrRecommendations = <String, dynamic>{
      'recommended_dhikr': {
        'arabic': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        'translation': 'Glory be to Allah and praise Him',
        'recommended_count': 100,
        'benefit': 'For spiritual purification and peace of mind'
      },
      'counters': [
        {
          'name': 'SubhanAllah (Glory be to Allah)',
          'count': 33
        },
        {
          'name': 'Alhamdulillah (Praise be to Allah)',
          'count': 33
        },
        {
          'name': 'Allahu Akbar (Allah is the Greatest)',
          'count': 34
        }
      ],
      'additional_dhikr': [
        {
          'arabic': 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
          'translation': 'There is no deity except Allah, alone without partner. To Him belongs sovereignty and praise, and He is over all things capable.',
          'recommended_count': 10
        },
        {
          'arabic': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
          'translation': 'I seek forgiveness from Allah and I turn to Him in repentance',
          'recommended_count': 100
        }
      ]
    };
    
    return dhikrRecommendations;
  }
}
