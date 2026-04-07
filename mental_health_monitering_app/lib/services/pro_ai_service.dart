// Professional AI Service for Mental Health Monitoring
// This service provides advanced AI-powered features with deep learning capabilities
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mental_health_app/services/custom_ai_service.dart';
import './external_ai_service.dart';
import './real_ml_ai_service.dart';
import './real_emotion_ml_service.dart';
import './real_stress_ml_service.dart';
import './conversation_context_manager.dart';

// Remove duplicate import if it exists later
// import './real_ml_ai_service.dart'; // This import might be duplicated

class ProAIService {
  // Use centralized conversation context manager
  static final ConversationContextManager _contextManager = ConversationContextManager();
  
    
  // Set user profile data
  static void setUserProfile(Map<String, dynamic> profile) {
    // User profile data for personalization - functionality may be implemented later
  }
    
  // Set user mood history
  static void setMoodHistory(List<Map<String, dynamic>> moodHistory) {
    // User mood history for pattern recognition - functionality may be implemented later
  }

  // Add message to conversation history
  static void addMessageToHistory(String role, String content) {
    _contextManager.addMessage(role, content);
  }
  
  // Clear conversation history
  static void clearConversationHistory() {
    _contextManager.clearHistory();
  }
  
  // Get conversation context as a string
  static String _getConversationContext() {
    return _contextManager.getConversationContext(15);
  }
  
  // Advanced Sentiment Analysis with emotional intelligence
  static Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    // Use our custom AI service with our own trained models
    try {
      // Use the real emotion ML service if available
      if (_realEmotionService != null) {
        final emotionResult = await _realEmotionService!.analyzeEmotion(text);
              
        // Map the emotion result to the expected format
        return <String, dynamic>{
          'sentiment': emotionResult['sentiment'],
          'score': (emotionResult['confidence'] as double) / 100,
          'confidence': emotionResult['confidence'] as double,
          'emotions': emotionResult['topEmotions']?.map((e) => e['emotion']).toList() ?? [],
          'keywords': [],
          'intensity': 'moderate',
          'positiveScore': (emotionResult['allEmotions'] as Map)['joy'] ?? 0.0,
          'negativeScore': (emotionResult['allEmotions'] as Map)['sadness'] ?? 0.0,
          'wordCount': text.length,
          'dominantEmotion': emotionResult['dominantEmotion'],
          'emotionCategories': emotionResult['allEmotions'],
        };
      } else {
        // Fallback to existing custom service
        CustomAIService aiService = CustomAIService();
        final customResult = await aiService.analyzeSentimentCustom(text);
        // Ensure all required keys exist in the result and handle type casting safely
        return <String, dynamic>{
          'sentiment': (customResult['sentiment'] as String?) ?? _determineSentimentFromScores(customResult),
        'score': (customResult['sentimentScore'] as num?)?.toDouble() ?? 0.5,
        'confidence': (customResult['confidence'] as num?)?.toDouble() ?? 0.0,
        'emotions': (customResult['emotions'] as List?) ?? [],
        'keywords': [],
        'intensity': 'moderate',
        'positiveScore': (customResult['positiveScore'] as num?) ?? 0,
        'negativeScore': (customResult['negativeScore'] as num?) ?? 0,
        'wordCount': text.length,
        'dominantEmotion': (customResult['sentiment'] as String?) ?? 'neutral',
        'emotionCategories': <String, dynamic>{},
      };
    }
  } catch (e) {
      // Fallback to existing rule-based analysis
      // ErrorHandler.handleError(e, null, null, showSnackBar: false); // Don't show snackbar since this is a service
      return _analyzeSentimentRuleBased(text);
    }
  }
  
  // Helper method to determine sentiment from scores when custom result is incomplete
  static String _determineSentimentFromScores(Map<String, dynamic> result) {
    final positiveScore = result['positiveScore'] as num? ?? 0.5;
    final negativeScore = result['negativeScore'] as num? ?? 0.5;
    
    if (positiveScore > negativeScore + 0.2) {
      return 'positive';
    } else if (negativeScore > positiveScore + 0.2) {
      return 'negative';
    } else {
      return 'neutral';
    }
  }
  
  // Fallback rule-based sentiment analysis (existing implementation)
  static Map<String, dynamic> _analyzeSentimentRuleBased(String text) {
    if (text.isEmpty) {
      return <String, dynamic>{
        'sentiment': 'neutral',
        'score': 0.5,
        'emotions': [],
        'keywords': [],
        'confidence': 0.0,
        'intensity': 'moderate',
      };
    }

    final lowerText = text.toLowerCase();
    
    // Comprehensive emotional keywords with weights and categories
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
        positiveScore += score;
      } else {
        negativeScore += score.abs();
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
      if (score > maxCategoryScore) {
        maxCategoryScore = score;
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
      'confidence': confidence,
      'emotions': emotions.isEmpty ? ['😐 Neutral'] : emotions,
      'keywords': foundKeywords,
      'positiveScore': positiveScore,
      'negativeScore': negativeScore,
      'wordCount': textWords.length,
      'dominantEmotion': dominantEmotion,
      'intensity': intensityLevel,
      'emotionCategories': emotionCategories,
    };
  }
  
  // Advanced emotion analysis with personalized insights
  static Future<Map<String, dynamic>> analyzeEmotionsDeeply(String text, List<Map<String, dynamic>> moodHistory) async {
    final sentimentAnalysis = await analyzeSentiment(text);
    
    // Get user-specific patterns
    final userPatterns = _analyzeUserPatterns(moodHistory);
    
    // Combine current analysis with historical patterns
    final emotionalState = {
      'current': sentimentAnalysis,
      'patterns': userPatterns,
      'recommendations': <String>[],
    };
    
    // Generate personalized recommendations based on current state and patterns
    final recommendations = <String>[];
    
    // Based on current emotional state
    final dominantEmotion = sentimentAnalysis['dominantEmotion'] as String?;
    final intensity = sentimentAnalysis['intensity'] as String?;
    final sentimentScore = sentimentAnalysis['score'] as double?;
    
    if (dominantEmotion == 'sadness' && intensity == 'high') {
      recommendations.add('Consider journaling about what\'s troubling you or speaking with a trusted friend.');
      recommendations.add('Our breathing exercises might help calm your mind.');
    } else if (dominantEmotion == 'anxiety' && intensity == 'high') {
      recommendations.add('Try our guided breathing exercise to help manage anxiety.');
      recommendations.add('Progressive muscle relaxation can be very effective for anxiety.');
    } else if (dominantEmotion == 'anger' && intensity == 'high') {
      recommendations.add('Take a few moments to cool down with our mindfulness timer.');
      recommendations.add('Physical activity can help release pent-up energy and frustration.');
    } else if (sentimentScore != null && sentimentScore > 0.7) {
      recommendations.add('Maintain this positive state by continuing activities that bring you joy.');
      recommendations.add('Consider sharing your positive experience in our community forum.');
    }
    
    // Based on user patterns
    if (userPatterns['hasPatterns'] as bool) {
      final bestDay = userPatterns['bestDay'];
      final worstDay = userPatterns['worstDay'];
      final bestTime = userPatterns['bestTime'];
      
      if (bestDay != null) {
        recommendations.add('You tend to feel most positive on $bestDay. Plan important activities for this day.');
      }
      
      if (worstDay != null) {
        recommendations.add('You tend to feel less positive on $worstDay. Consider extra self-care on this day.');
      }
      
      if (bestTime != null) {
        recommendations.add('Your mood is typically highest during the $bestTime. Schedule challenging tasks then.');
      }
    }
    
    emotionalState['recommendations'] = recommendations;
    
    return emotionalState;
  }
  
  // Analyze user patterns from mood history
  static Map<String, dynamic> _analyzeUserPatterns(List<Map<String, dynamic>> moodHistory) {
    if (moodHistory.length < 5) {
      return <String, dynamic>{
        'hasPatterns': false,
        'message': 'More data needed for pattern analysis',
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
    
    // Activity correlations
    final Map<String, List<int>> moodByActivity = {};
    
    for (var entry in moodHistory) {
      final mood = entry['mood'] as int? ?? 3;
      final timestamp = entry['timestamp'] as dynamic;
      final activities = (entry['activities'] as List?)?.cast<String>() ?? [];
      
      DateTime? dateTime;
      if (timestamp is Timestamp) {
        dateTime = timestamp.toDate();
      } else if (timestamp is DateTime) {
        dateTime = timestamp;
      } else if (timestamp is String) {
        try {
          dateTime = DateTime.parse(timestamp);
        } catch (e) {
          // Handle parsing error
        }
      }
      
      if (dateTime != null) {
        // Day of week pattern
        final dayName = _getDayName(dateTime.weekday);
        moodByDay[dayName]!.add(mood);
        
        // Time of day pattern
        final hour = dateTime.hour;
        if (hour < 12) {
          moodByTime['Morning']!.add(mood);
        } else if (hour < 17) {
          moodByTime['Afternoon']!.add(mood);
        } else if (hour < 21) {
          moodByTime['Evening']!.add(mood);
        } else {
          moodByTime['Night']!.add(mood);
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
      'bestTime': bestTime,
      'topActivities': activityImpact.take(3).toList(),
      'recommendations': _generatePatternRecommendations(bestDay, worstDay, bestTime, activityImpact),
    };
  }
  
  static String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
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
  
  // Generate more sophisticated chatbot responses with deep context awareness
  static Future<String> generateChatbotResponse(String userMessage) async {
    // First, try using the external AI service (OpenAI/Gemini) for more dynamic responses
    try {
      // Convert conversation history to the format expected by ExternalAIService
      final conversationHistory = _contextManager.getFormattedHistory();
      
      // Use external AI service for more dynamic and contextually relevant responses
      final externalResponse = await ExternalAIService.sendMessage(userMessage, List<Map<String, String>>.from(conversationHistory.cast<Map<String, String>>()));
      
      // Only add to history if it's not a crisis response
      if (!externalResponse.contains('CRISIS SITUATION DETECTED')) {
        addMessageToHistory('user', userMessage);
        addMessageToHistory('assistant', externalResponse);
      }
      
      return externalResponse;
    } catch (e) {
      // If external service fails, fall back to rule-based response
      // ErrorHandler.handleError(e, null, null, showSnackBar: false); // Don't show snackbar since this is a service
      
      // Add user message to history for the rule-based system
      addMessageToHistory('user', userMessage);
      
      // Use our rule-based response as backup
      final ruleBasedResponse = _generateChatbotResponseRuleBased(userMessage);
      
      // Add bot response to history
      addMessageToHistory('assistant', ruleBasedResponse);
      
      return ruleBasedResponse;
    }
  }
  
  // Fallback rule-based chatbot response (existing implementation)
  static String _generateChatbotResponseRuleBased(String userMessage) {
    // Add user message to history
    addMessageToHistory('user', userMessage);
    
    final lowerMessage = userMessage.toLowerCase();
    final context = _getConversationContext();
    
    // Analyze sentiment of user message using rule-based approach
    final sentimentResult = _analyzeSentimentRuleBased(userMessage);
    final sentimentScore = sentimentResult['score'] as double;
    final dominantEmotion = sentimentResult['dominantEmotion'] as String?;
    final intensity = sentimentResult['intensity'] as String?;
    
    // Enhanced crisis detection with more comprehensive keywords
    if (lowerMessage.contains('suicide') || lowerMessage.contains('kill myself') || 
        lowerMessage.contains('end it all') || lowerMessage.contains('die') ||
        lowerMessage.contains('want to die') || lowerMessage.contains('no reason to live') ||
        lowerMessage.contains('self harm') || lowerMessage.contains('cut myself') ||
        lowerMessage.contains('hurt myself') || lowerMessage.contains('not worth it') ||
        lowerMessage.contains('لا suicides') || lowerMessage.contains('kill کرنا') ||
        lowerMessage.contains('end زندگی') || lowerMessage.contains('مرنا') ||
        lowerMessage.contains('خودکشی') || lowerMessage.contains('worthless') ||
        lowerMessage.contains('hopeless') || lowerMessage.contains('nothing to live for')) {
      const response = "🚨 CRISIS SITUATION DETECTED 🚨\n\n"
          "I'm very concerned about what you've shared. Please reach out for immediate help:\n\n"
          "🏥 National Suicide Prevention Lifeline: 988\n"
          "📱 Crisis Text Line: Text HOME to 741741\n"
          "🌐 International Association for Suicide Prevention: https://www.iasp.info/resources/Crisis_Centres/\n"
          "📞 Emergency Services: 911 (US) or your local emergency number\n\n"
          "For Pakistan:\n"
          "📞 Rozan Mental Health Helpline: 0304-846-0444\n"
          "🌐 Pakistan Association for Mental Health: https://www.pamh.org.pk\n\n"
          "You matter, and there are people who want to help you. Please reach out now.\n\n"
          "If you're in immediate danger, please call emergency services right away.";
      
      // Add bot response to history
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Greeting responses with context awareness
    if (lowerMessage.contains('hello') || lowerMessage.contains('hi') || lowerMessage.contains('hey') ||
        lowerMessage.contains('good morning') || lowerMessage.contains('good afternoon') || lowerMessage.contains('good evening') ||
        lowerMessage.contains('assalam') || lowerMessage.contains('salam')) {
      String response;
      
      // Check if this is the first interaction
      if (_contextManager.messageCount <= 2) {
        response = "Hello! I'm your Professional AI Mental Health Assistant. I'm here to provide advanced support on your wellness journey. 🤗\n\n"
            "I can help you:\n"
            "📊 Track mood patterns with advanced analytics\n"
            "📝 Journal thoughts and feelings with sentiment analysis\n"
            "🧘 Practice breathing exercises and mindfulness\n"
            "📈 View detailed progress statistics\n"
            "🤖 Get AI-powered personalized insights\n"
            "🎯 Set and track wellness goals\n"
            "🌙 Track sleep patterns\n"
            "🎧 Access meditation guides\n"
            "📚 Get mental health resources\n"
            "🧠 Analyze emotional patterns\n\n"
            "How are you feeling today?";
      } else {
        // Context-aware greeting
        response = "Hello again! I'm here and ready to help you. 😊\n\n"
            "Based on our conversation, I remember you mentioned ${_getUserContext()}. "
            "How are you doing with that today?";
      }
      
      // Add bot response to history
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('how are you') || lowerMessage.contains('how do you do') || lowerMessage.contains('whats up')) {
      const response = "Thank you for asking! I'm here and ready to help you. More importantly, how are YOU doing today? 😊";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Very negative sentiment (severe distress)
    if (sentimentScore < 0.25) {
      if (lowerMessage.contains('sad') || lowerMessage.contains('depressed') || lowerMessage.contains('down') ||
          lowerMessage.contains('blue') || lowerMessage.contains('unhappy') || lowerMessage.contains('hopeless')) {
        const response = "I hear you, and I'm sorry you're going through this difficult time. 💙 It takes courage to share these feelings.\n\n"
            "Consider:\n"
            "• Writing in your journal to process emotions\n"
            "• Trying our breathing exercises\n"
            "• Reaching out to a trusted friend or therapist\n"
            "• Taking a walk in nature\n"
            "• Listening to calming music\n\n"
            "Would any of these help right now? Or would you like to talk more about what's on your mind?";
        addMessageToHistory('assistant', response);
        return response;
      }
      
      if (lowerMessage.contains('anxious') || lowerMessage.contains('panic') || lowerMessage.contains('overwhelmed') ||
          lowerMessage.contains('nervous') || lowerMessage.contains('worried') || lowerMessage.contains('scared')) {
        const response = "I understand anxiety can feel overwhelming. Let's try to ground you:\n\n"
            "🧘 Deep breathing: Inhale 4 counts, hold 4, exhale 6\n"
            "👁️ 5-4-3-2-1 technique: Name 5 things you see, 4 you hear, 3 you feel, 2 you smell, 1 you taste\n"
            "📝 Write down your worries to externalize them\n"
            "🎵 Listen to calming music or nature sounds\n\n"
            "Take it one moment at a time. You've got this. Would you like me to guide you through a breathing exercise?";
        addMessageToHistory('assistant', response);
        return response;
      }
      
      const response = "💙 I can sense you're struggling right now. Remember:\n\n"
          "• These feelings are temporary\n"
          "• It's okay to ask for help\n"
          "• You're stronger than you know\n"
          "• You're not alone in this\n\n"
          "Would you like to try a guided breathing exercise, talk more about what's on your mind, or explore some coping strategies?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Negative sentiment
    if (sentimentScore < 0.45) {
      if (lowerMessage.contains('stressed') || lowerMessage.contains('pressure') || lowerMessage.contains('burden') ||
          lowerMessage.contains('overloaded') || lowerMessage.contains('burnout')) {
        const response = "Stress is challenging. Let's work on managing it together:\n\n"
            "• 📋 Break tasks into smaller steps\n"
            "• 🧘 Use our breathing exercises\n"
            "• 📝 Journal about stressors\n"
            "• 💪 Remember past times you overcame challenges\n"
            "• ⏰ Set boundaries with work/life balance\n\n"
            "What's the main source of stress right now? Would you like to explore some stress management techniques?";
        addMessageToHistory('assistant', response);
        return response;
      }
      
      if (lowerMessage.contains('tired') || lowerMessage.contains('exhausted') || lowerMessage.contains('sleep') ||
          lowerMessage.contains('fatigue') || lowerMessage.contains('drained') || lowerMessage.contains('low energy')) {
        const response = "Fatigue affects everything. Some suggestions:\n\n"
            "• 😴 Try our sleep tracker\n"
            "• 📅 Maintain consistent sleep schedule\n"
            "• 🧘 Evening relaxation routine\n"
            "• ☕ Limit caffeine after 2pm\n"
            "• 🌿 Consider a warm bath or herbal tea\n\n"
            "How's your sleep been lately? Would you like to explore our sleep tracking feature?";
        addMessageToHistory('assistant', response);
        return response;
      }
      
      const response = "🤗 I hear that things aren't easy right now. You're taking a positive step by being here. Our app offers:\n\n"
          "• Mood tracking to identify patterns\n"
          "• Journaling for processing emotions\n"
          "• Relaxation exercises\n"
          "• Breathing techniques\n"
          "• Meditation guides\n\n"
          "What would be most helpful for you today? Would you like to try a breathing exercise or journaling?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Positive sentiment
    if (sentimentScore > 0.65) {
      if (lowerMessage.contains('happy') || lowerMessage.contains('good') || lowerMessage.contains('great') ||
          lowerMessage.contains('wonderful') || lowerMessage.contains('fantastic') || lowerMessage.contains('excited')) {
        const response = "🌟 That's wonderful to hear! I'm so glad you're feeling positive. To maintain this momentum:\n\n"
            "• Track this mood in your journal\n"
            "• Note what contributed to these good feelings\n"
            "• Plan more of what makes you happy\n"
            "• Celebrate small wins\n\n"
            "Keep spreading that positive energy! Would you like to set a wellness goal to maintain this positive state?";
        addMessageToHistory('assistant', response);
        return response;
      }
      
      if (lowerMessage.contains('grateful') || lowerMessage.contains('thankful') || lowerMessage.contains('blessed') ||
          lowerMessage.contains('appreciate') || lowerMessage.contains('gratitude')) {
        const response = "🙏 Gratitude is so powerful! Consider starting a gratitude journal to capture these moments. "
            "Research shows practicing gratitude regularly can improve overall well-being.\n\n"
            "What are you grateful for today? Would you like to start a gratitude journal entry?";
        addMessageToHistory('assistant', response);
        return response;
      }
      
      const response = "✨ It's great to hear you're in a good place! This is a perfect time to:\n\n"
          "• Build resilience for future challenges\n"
          "• Establish healthy routines\n"
          "• Support others on their journey\n"
          "• Set new wellness goals\n\n"
          "How can I help you maintain this positive state? Would you like to explore goal setting or journaling?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Specific topic responses with context awareness
    if (lowerMessage.contains('meditation') || lowerMessage.contains('mindfulness') || lowerMessage.contains('zen') ||
        lowerMessage.contains('meditate') || lowerMessage.contains('mindful')) {
      const response = "🧘 Meditation and mindfulness are excellent for mental wellness! Our app includes:\n\n"
          "• Guided meditation sessions\n"
          "• Breathing exercises\n"
          "• Sleep meditation\n"
          "• Anxiety relief techniques\n\n"
          "Would you like me to guide you to our meditation section or would you prefer to try a breathing exercise right now?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('medication') || lowerMessage.contains('therapy') || lowerMessage.contains('therapist') ||
        lowerMessage.contains('psychiatrist') || lowerMessage.contains('counselor') || lowerMessage.contains('professional help')) {
      const response = "👨‍⚕️ Professional support is valuable! While I can help with daily tracking and coping strategies, "
          "a licensed therapist or psychiatrist can provide personalized treatment.\n\n"
          "Consider:\n"
          "• Speaking with your primary care doctor\n"
          "• Checking with your insurance for covered providers\n"
          "• Looking into community mental health centers\n"
          "• Telehealth options for convenience\n"
          "• Our Professional Help section for local resources\n\n"
          "Have you considered reaching out to a mental health professional? Would you like me to show you our professional help resources?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('exercise') || lowerMessage.contains('workout') || lowerMessage.contains('activity') ||
        lowerMessage.contains('fitness') || lowerMessage.contains('sports') || lowerMessage.contains('physical')) {
      const response = "🏃 Exercise is fantastic for mental health! Even 10-15 minutes can boost mood. Try:\n\n"
          "• Walking outdoors\n"
          "• Yoga or stretching\n"
          "• Light jogging\n"
          "• Dancing to your favorite music\n"
          "• Any movement you enjoy\n\n"
          "What physical activities do you like? Would you like to set a movement goal or try our breathing exercises?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('friend') || lowerMessage.contains('family') || lowerMessage.contains('relationship') ||
        lowerMessage.contains('social') || lowerMessage.contains('lonely') || lowerMessage.contains('connect')) {
      const response = "🤝 Relationships significantly impact mental health. Consider:\n\n"
          "• Sharing your feelings with trusted people\n"
          "• Setting healthy boundaries\n"
          "• Seeking quality over quantity in connections\n"
          "• Joining clubs or groups with shared interests\n"
          "• Our Community Forum to connect with others\n\n"
          "Do you have someone you can talk to about how you're feeling? Would you like to explore our community forum?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('help') || lowerMessage.contains('support') || lowerMessage.contains('what can you do') ||
        lowerMessage.contains('features') || lowerMessage.contains('functions') || lowerMessage.contains('menu')) {
      const response = "I'm here to support your mental wellness! I can help you:\n\n"
          "📊 Track mood patterns with advanced analytics\n"
          "📝 Journal thoughts and feelings with sentiment analysis\n"
          "🧘 Practice breathing exercises\n"
          "📊 View detailed progress statistics\n"
          "🤖 Get AI-powered personalized insights\n"
          "🎯 Set and track wellness goals\n"
          "🌙 Track sleep patterns\n"
          "🎧 Access meditation guides\n"
          "📚 Get mental health resources\n"
          "👥 Connect with community support\n"
          "🚨 Access crisis intervention resources\n"
          "🧠 Analyze emotional patterns\n\n"
          "What would you like to explore first? You can also ask me about any specific topic related to mental wellness!";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('mood') || lowerMessage.contains('track') || lowerMessage.contains('monitor') ||
        lowerMessage.contains('emotion')) {
      const response = "Tracking your mood is a great way to understand patterns in your emotional well-being. "
          "Our app makes it easy to:\n\n"
          "• Log daily mood with our 5-point scale\n"
          "• View trends over time with beautiful charts\n"
          "• Get insights based on your mood history\n"
          "• Identify triggers and positive influences\n"
          "• See mood patterns in our analytics dashboard\n\n"
          "Would you like me to guide you through tracking your mood today or show you your mood patterns?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('journal') || lowerMessage.contains('write') || lowerMessage.contains('diary') ||
        lowerMessage.contains('journaling')) {
      const response = "Journaling is a powerful tool for mental wellness! Our app's journal feature:\n\n"
          "• Provides real-time sentiment analysis\n"
          "• Helps identify emotional patterns\n"
          "• Offers privacy with secure cloud storage\n"
          "• Integrates with your mood tracking\n"
          "• Shows insights from your entries\n\n"
          "Would you like to start a journal entry now or learn more about journaling benefits?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('breath') || lowerMessage.contains('relax') || lowerMessage.contains('calm') ||
        lowerMessage.contains('relaxation') || lowerMessage.contains('stress')) {
      const response = "Breathing exercises are excellent for stress relief and relaxation. Our app includes:\n\n"
          "• Guided 4-7-8 breathing technique\n"
          "• Visual breathing circle\n"
          "• Real-time phase indicators\n"
          "• Cycle counter\n"
          "• Calming background sounds\n\n"
      "Would you like to try a breathing exercise right now or learn more about relaxation techniques?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('sleep') || lowerMessage.contains('bed') || lowerMessage.contains('insomnia') ||
        lowerMessage.contains('rest') || lowerMessage.contains('tired')) {
      const response = "Quality sleep is crucial for mental health. Our sleep tracker helps you:\n\n"
          "• Monitor sleep patterns\n"
          "• Identify factors affecting sleep\n"
          "• Set sleep goals\n"
          "• Get personalized recommendations\n"
          "• Track sleep quality over time\n\n"
          "Are you having trouble with sleep? Would you like to try our sleep tracking feature or a relaxation exercise?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('goal') || lowerMessage.contains('achieve') || lowerMessage.contains('target') ||
        lowerMessage.contains('improve') || lowerMessage.contains('better')) {
      const response = "Setting goals is a great way to focus on positive changes. Our goal setting feature:\n\n"
          "• Helps define achievable wellness goals\n"
          "• Tracks progress over time\n"
          "• Sends gentle reminders\n"
          "• Celebrates milestones\n"
          "• Provides motivation and insights\n\n"
          "What wellness goal would you like to work on? We can help with mood, sleep, exercise, mindfulness, or anything else!";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Emotion-specific responses
    if (dominantEmotion == 'anxiety' && intensity == 'high') {
      const response = "I notice you're feeling quite anxious right now. Let's work on calming those feelings:\n\n"
          "1. 🌬️ Try the 4-7-8 breathing technique\n"
          "2. 🧠 Practice grounding with the 5-4-3-2-1 method\n"
          "3. 📝 Write down your worries to externalize them\n"
          "4. 🎧 Listen to calming music or nature sounds\n\n"
          "Would you like me to guide you through one of these techniques?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (dominantEmotion == 'anger' && intensity == 'high') {
      const response = "I can sense you're feeling angry or frustrated. Here are some ways to manage these intense feelings:\n\n"
          "1. ⏸️ Take a timeout to cool down\n"
          "2. 🏃 Do some physical activity to release energy\n"
          "3. 🧘 Practice deep breathing or progressive muscle relaxation\n"
          "4. 📝 Journal about what's causing your anger\n\n"
          "Which approach would work best for you right now?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (dominantEmotion == 'sadness' && intensity == 'high') {
      const response = "I hear that you're feeling quite sad. It's okay to feel this way, and you're not alone:\n\n"
          "1. 💙 Allow yourself to feel these emotions without judgment\n"
          "2. 🤗 Reach out to a trusted friend or family member\n"
          "3. 📝 Journal about what's contributing to your sadness\n"
          "4. 🌿 Engage in self-care activities that comfort you\n\n"
          "Would you like to talk about what's troubling you?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Context-aware responses based on conversation history
    if (context.contains('mood') && (lowerMessage.contains('pattern') || lowerMessage.contains('trend') || lowerMessage.contains('analyze'))) {
      const response = "Based on our conversation about mood tracking, identifying patterns can be very insightful. "
          "Our analytics show:\n\n"
          "• Weekly and monthly mood trends\n"
          "• Correlation with activities\n"
          "• Predictive insights\n"
          "• Personalized recommendations\n\n"
          "Have you noticed any patterns in your mood lately? Would you like to see your mood analytics dashboard?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (context.contains('journal') && (lowerMessage.contains('benefit') || lowerMessage.contains('help') || lowerMessage.contains('advantage'))) {
      const response = "Building on our discussion about journaling, the benefits include:\n\n"
          "• Emotional processing and clarity\n"
          "• Stress reduction\n"
          "• Pattern recognition\n"
          "• Enhanced self-awareness\n"
          "• Improved problem-solving\n\n"
          "Regular journaling can be a valuable part of your wellness routine. Would you like to start a journal entry now?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (context.contains('breath') && (lowerMessage.contains('technique') || lowerMessage.contains('exercise') || lowerMessage.contains('how to'))) {
      const response = "Based on our conversation about breathing, here's a quick refresher:\n\n"
          "4-7-8 Technique:\n"
          "1. Inhale through your nose for 4 counts\n"
          "2. Hold your breath for 7 counts\n"
          "3. Exhale completely through your mouth for 8 counts\n"
          "4. Repeat for 3-4 cycles\n\n"
          "This technique can help with anxiety, sleep, and stress. Would you like to try it now?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Additional topic responses
    if (lowerMessage.contains('motivation') || lowerMessage.contains('inspire') || lowerMessage.contains('encourage')) {
      const response = "🌟 Here's something to inspire you:\n\n"
          "\"You are braver than you believe, stronger than you seem, and smarter than you think.\" - A.A. Milne\n\n"
          "Remember:\n"
          "• Every small step counts\n"
          "• Progress, not perfection\n"
          "• You've overcome challenges before\n"
          "• Your mental health journey is valid\n\n"
          "What's one small thing you can do today for your wellbeing?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    if (lowerMessage.contains('quote') || lowerMessage.contains('inspiration') || lowerMessage.contains('daily motivation')) {
      const response = "Here's today's dose of inspiration:\n\n"
          "\"The best way to take care of the future is to take care of the present moment.\" - Thich Nhat Hanh\n\n"
          "Our Daily Motivation feature provides new quotes every day to uplift your spirits. Would you like me to show you today's quote?";
      addMessageToHistory('assistant', response);
      return response;
    }
    
    // Default empathetic response with context awareness
    final response = "💚 Thank you for sharing with me. Your mental health journey is important. I'm here to help you:\n\n"
        "• Understand your emotional patterns\n"
        "• Develop healthy coping strategies\n"
        "• Track your progress over time\n"
        "• Access mental wellness resources\n\n"
        "Based on our conversation, I notice you mentioned ${_getUserContext()}. "
        "Would you like to explore that further, try a breathing exercise, or see what other wellness tools we have available?";
    addMessageToHistory('assistant', response);
    return response;
  }
  
  // Get user context from conversation history
  static String _getUserContext() {
    // Get recent conversation themes to identify key topics
    final themes = _contextManager.getConversationThemes();
    
    if (themes.isEmpty) return 'your wellness journey';
    
    // Simple topic detection based on themes
    if (themes.any((theme) => theme.contains('mood'))) {
      return 'mood tracking';
    } else if (themes.any((theme) => theme.contains('sleep'))) {
      return 'sleep patterns';
    } else if (themes.any((theme) => theme.contains('stress'))) {
      return 'stress management';
    } else if (themes.any((theme) => theme.contains('anxious'))) {
      return 'anxiety';
    } else if (themes.any((theme) => theme.contains('depress'))) {
      return 'depression';
    } else if (themes.any((theme) => theme.contains('exercise'))) {
      return 'physical activity';
    } else {
      return 'your wellness journey';
    }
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
          return sum + _convertMoodStringToNumber(moodValue);
        } else {
          return sum + 3.0; // Default to neutral
        }
      });
      avgMood = sum / moodHistory.length;
    }
    
    // Analyze recent journal sentiments using enhanced analysis
    final recentJournals = journalEntries.take(7).toList();
    double avgSentiment = 0.5;
    if (recentJournals.isNotEmpty) {
      // Use enhanced sentiment analysis for better accuracy
      avgSentiment = 0.5; // Placeholder - in a real implementation, we would calculate this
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
  
  // Predict mood based on historical data with enhanced algorithm
  static Map<String, dynamic> predictMood(List<Map<String, dynamic>> moodHistory) {
    if (moodHistory.length < 3) {
      return <String, dynamic>{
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
        return _convertMoodStringToNumber(moodValue);
      } else {
        return 3.0; // Default to neutral
      }
    }).toList();
    final recentAvg = recentMoods.reduce((a, b) => a + b) / recentMoods.length;
    
    // Calculate trend using linear regression for better accuracy
    double slope = _calculateSlope(recentMoods);
    
    String trend;
    double predictedMood;
    
    if (slope > 0.1) {
      trend = 'improving';
      predictedMood = recentAvg + (slope * 3); // Project 3 days ahead
    } else if (slope < -0.1) {
      trend = 'declining';
      predictedMood = recentAvg + (slope * 3); // Project 3 days ahead
    } else {
      trend = 'stable';
      predictedMood = recentAvg;
    }
    
    // Clamp prediction between 1 and 5
    predictedMood = predictedMood.clamp(1.0, 5.0);
    
    // Calculate confidence based on data consistency
    double confidence = 0.5;
    if (recentMoods.length >= 10) {
      confidence = 0.8;
    } else if (recentMoods.length >= 7) {
      confidence = 0.7;
    } else {
      confidence = 0.5;
    }
    
    // Adjust confidence based on variance
    final variance = _calculateVariance(recentMoods, recentAvg);
    if (variance > 1.0) {
      confidence *= 0.8; // Lower confidence for high variance
    }
    
    return {
      'prediction': predictedMood,
      'confidence': confidence.clamp(0.1, 0.9),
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
  
  // Helper function to calculate variance
  // Helper method to safely convert value to double (preserved for future use)
  // ignore: unused_element
  static double _toDoubleSafe(dynamic value) {
    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value) ?? 0.0;
    } else {
      return 0.0;
    }
  }
  
  static double _calculateVariance(List<num> values, double mean) {
    if (values.isEmpty) return 0;
    
    double variance = 0;
    for (var value in values) {
      variance += pow(value.toDouble() - mean, 2);
    }
    
    return variance / values.length;
  }

  // Predict user's emotional state based on historical patterns and current context
  static Future<Map<String, dynamic>> predictEmotionalState(
    List<Map<String, dynamic>> moodHistory,
    List<Map<String, dynamic>> journalEntries,
    String currentContext,
  ) async {
    try {
      // Analyze mood trends
      final moodPrediction = predictMood(moodHistory);
      
      // Analyze recent journal sentiments
      final recentJournals = journalEntries.take(5).toList();
      double avgSentiment = 0.5;
      if (recentJournals.isNotEmpty) {
        double totalSentiment = 0;
        for (var entry in recentJournals) {
          final content = entry['content'] as String? ?? '';
          final analysis = await analyzeSentiment(content);
          totalSentiment += (analysis['score'] as double?) ?? 0.5;
        }
        avgSentiment = totalSentiment / recentJournals.length;
      }
      
      // Analyze current context
      final contextAnalysis = _analyzeContext(currentContext);
      
      // Combine predictions
      final moodPred = moodPrediction['prediction'] as double? ?? 3.0;
      final contextPred = contextAnalysis['prediction'] as double? ?? 3.0;
      final overallPrediction = moodPred * 0.4 +
                                (avgSentiment * 5 * 0.3) + 
                                contextPred * 0.3;
      
      final moodConf = moodPrediction['confidence'] as double? ?? 0.5;
      final contextConf = contextAnalysis['confidence'] as double? ?? 0.5;
      final confidence = (moodConf * 0.4) +
                         (0.7 * 0.3) + // Journal confidence
                         (contextConf * 0.3);
      
      String predictedState;
      if (overallPrediction >= 4.0) {
        predictedState = 'very positive';
      } else if (overallPrediction >= 3.0) {
        predictedState = 'positive';
      } else if (overallPrediction >= 2.5) {
        predictedState = 'neutral';
      } else if (overallPrediction >= 1.5) {
        predictedState = 'negative';
      } else {
        predictedState = 'very negative';
      }
      
      return {
        'predictedState': predictedState,
        'predictionScore': overallPrediction.clamp(1.0, 5.0),
        'confidence': confidence.clamp(0.1, 0.9),
        'reasoning': {
          'moodTrend': moodPrediction['trend'],
          'journalSentiment': avgSentiment,
          'contextImpact': contextAnalysis['description'],
        },
        'recommendations': _generateEmotionPredictionRecommendations(predictedState),
      };
    } catch (e) {
      // ErrorHandler.handleError(e, null, null, showSnackBar: false); // Don't show snackbar since this is a service
      // Return fallback prediction
      return {
        'predictedState': 'neutral',
        'predictionScore': 3.0,
        'confidence': 0.5,
        'reasoning': {'error': 'Prediction failed'},
        'recommendations': ['Continue tracking your mood for better predictions'],
      };
    }
  }
  
  // Analyze context for emotional prediction
  static Map<String, dynamic> _analyzeContext(String context) {
    final lowerContext = context.toLowerCase();
    
    // Look for key indicators in the context
    if (lowerContext.contains('stress') || lowerContext.contains('overwhelmed') || 
        lowerContext.contains('anxious')) {
      return {'prediction': 2.0, 'confidence': 0.8, 'description': 'Context indicates stress/anxiety'};
    } else if (lowerContext.contains('happy') || lowerContext.contains('excited') || 
               lowerContext.contains('great')) {
      return {'prediction': 4.5, 'confidence': 0.8, 'description': 'Context indicates positive emotions'};
    } else if (lowerContext.contains('sad') || lowerContext.contains('depressed') || 
               lowerContext.contains('down')) {
      return {'prediction': 1.5, 'confidence': 0.8, 'description': 'Context indicates sadness'};
    } else {
      return {'prediction': 3.0, 'confidence': 0.5, 'description': 'Neutral context'};
    }
  }
  
  // Generate recommendations based on predicted emotional state
  static List<String> _generateEmotionPredictionRecommendations(String predictedState) {
    switch (predictedState) {
      case 'very positive':
        return [
          'Maintain your positive habits that are working well',
          'Consider sharing your positive energy with others',
          'Keep up the great work on your mental wellness journey',
        ];
      case 'positive':
        return [
          'Continue with activities that contribute to your positive mood',
          'Try to identify what\'s contributing to your good mood',
          'Maintain your wellness routine',
        ];
      case 'neutral':
        return [
          'This is a good time to try new wellness activities',
          'Consider setting a small positive goal for yourself',
          'Take time for self-reflection',
        ];
      case 'negative':
        return [
          'Consider reaching out to a trusted friend or family member',
          'Try our breathing exercises to help manage difficult emotions',
          'Engage in self-care activities that comfort you',
        ];
      case 'very negative':
        return [
          'Consider speaking with a mental health professional',
          'Try our relaxation techniques to help manage difficult emotions',
          'Remember that difficult emotions are temporary',
          'Reach out to our crisis support resources if needed',
        ];
      default:
        return ['Continue tracking your mood for better insights'];
    }
  }
  
  // Generate personalized wellness insights based on multiple data sources
  static Future<Map<String, dynamic>> generatePersonalizedInsights(
    List<Map<String, dynamic>> moodHistory,
    List<Map<String, dynamic>> journalEntries,
    List<Map<String, dynamic>> sleepData,
    List<Map<String, dynamic>> activityData,
  ) async {
    try {
      final insights = <String, dynamic>{};
      
      // Analyze mood patterns
      final moodInsights = _analyzeMoodInsights(moodHistory);
      
      // Analyze journal content
      final journalInsights = _analyzeJournalInsights(journalEntries);
      
      // Analyze sleep patterns
      final sleepInsights = _analyzeSleepInsights(sleepData);
      
      // Analyze activity patterns
      final activityInsights = _analyzeActivityInsights(activityData);
      
      // Identify correlations
      final correlations = _identifyCorrelations(moodHistory, sleepData, activityData);
      
      // Generate summary
      final summary = _generateInsightSummary(moodInsights, journalInsights, sleepInsights, activityInsights);
      
      // Generate personalized recommendations
      final recommendations = _generatePersonalizedRecommendations(
        moodInsights, journalInsights, sleepInsights, activityInsights, correlations);
      
      insights['summary'] = summary;
      insights['moodInsights'] = moodInsights;
      insights['journalInsights'] = journalInsights;
      insights['sleepInsights'] = sleepInsights;
      insights['activityInsights'] = activityInsights;
      insights['correlations'] = correlations;
      insights['recommendations'] = recommendations;
      insights['timestamp'] = DateTime.now();
      
      return insights;
    } catch (e) {
      // ErrorHandler.handleError(e, null, null, showSnackBar: false); // Don't show snackbar since this is a service
      // Return fallback insights
      return {
        'summary': 'Continue tracking your data to receive personalized insights',
        'moodInsights': {},
        'journalInsights': {},
        'sleepInsights': {},
        'activityInsights': {},
        'correlations': {},
        'recommendations': ['Start tracking your mood, sleep, and activities for personalized insights'],
      };
    }
  }
  
  // Analyze mood insights
  static double _convertMoodStringToNumber(String moodString) {
    final normalized = moodString.toLowerCase().trim();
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
  }
  
  static Map<String, dynamic> _analyzeMoodInsights(List<Map<String, dynamic>> moodHistory) {
    if (moodHistory.isEmpty) {
      return {};
    }
    
    // Calculate statistics
    final moods = moodHistory.map((entry) {
      // Use 'value' field instead of 'mood' field for numeric calculations
      final moodValue = entry['value'] ?? entry['mood'];
      if (moodValue is num) {
        return moodValue.toDouble();
      } else if (moodValue is String) {
        // Convert string mood to number if needed
        return _convertMoodStringToNumber(moodValue);
      } else {
        // Default to neutral mood if unknown type
        return 3.0;
      }
    }).toList(); // Convert to list first without filtering nulls since there shouldn't be any
    
    if (moods.isEmpty) {
      return {};
    }
    
    // Moods are already non-null, sum directly
    final avgMood = moods.fold<double>(0, (a, b) => a + b) / moods.length;
    
    // Find trends
    String trend;
    if (moods.length >= 7) {
      final recentMoods = moods.take(7).toList();
      final olderMoods = moods.skip(7).take(7).toList();
      
      if (recentMoods.isNotEmpty && olderMoods.isNotEmpty) {
        // Moods are already non-null, sum directly
        final recentAvg = recentMoods.fold<double>(0, (a, b) => a + b) / recentMoods.length;
        final olderAvg = olderMoods.fold<double>(0, (a, b) => a + b) / olderMoods.length;
        
        if (recentAvg > olderAvg + 0.2) {
          trend = 'improving';
        } else if (recentAvg < olderAvg - 0.2) {
          trend = 'declining';
        } else {
          trend = 'stable';
        }
      } else {
        trend = 'insufficient_data';
      }
    } else {
      trend = 'insufficient_data';
    }
    
    // Identify patterns
    final patterns = <String, dynamic>{};
    if (moodHistory.length > 14) {
      // Find best/worst days of week
      final Map<int, List<double>> moodByDay = {};
      for (int i = 1; i <= 7; i++) {
        moodByDay[i] = [];
      }
      
      for (var entry in moodHistory) {
        final timestamp = entry['timestamp'];
        DateTime? date;
        
        if (timestamp is Timestamp) {
          date = timestamp.toDate();
        } else if (timestamp is DateTime) {
          date = timestamp;
        }
        
        if (date != null) {
          final dayOfWeek = date.weekday;
          final moodValue = entry['mood'];
          double mood;
          if (moodValue is num) {
            mood = moodValue.toDouble();
          } else if (moodValue is String) {
            mood = _convertMoodStringToNumber(moodValue);
          } else {
            mood = 3.0;
          }
          moodByDay[dayOfWeek]?.add(mood);
        }
      }
      
      // Find best and worst days
      int bestDay = 1;
      int worstDay = 1;
      double bestAvg = 0;
      double worstAvg = 5;
      
      for (int i = 1; i <= 7; i++) {
        final dayMoods = moodByDay[i]!;
        if (dayMoods.isNotEmpty) {
          final avg = dayMoods.reduce((a, b) => a + b) / dayMoods.length;
          if (avg > bestAvg) {
            bestAvg = avg;
            bestDay = i;
          }
          if (avg < worstAvg) {
            worstAvg = avg;
            worstDay = i;
          }
        }
      }
      
      patterns['bestDay'] = bestDay;
      patterns['worstDay'] = worstDay;
    }
    
    return {
      'averageMood': avgMood,
      'trend': trend,
      'patterns': patterns,
    };
  }
  
  // Analyze journal insights
  static Map<String, dynamic> _analyzeJournalInsights(List<Map<String, dynamic>> journalEntries) {
    if (journalEntries.isEmpty) {
      return {};
    }
    
    // Calculate average sentiment
    double totalSentiment = 0;
    int positiveCount = 0;
    int negativeCount = 0;
    int neutralCount = 0;
    
    for (var entry in journalEntries) {
      final sentiment = entry['sentiment'] as Map<String, dynamic>?;
      if (sentiment != null) {
        final score = sentiment['score'] as double?;
        if (score != null) {
          totalSentiment += score;
          
          if (score >= 0.7) {
            positiveCount++;
          } else if (score <= 0.3) {
            negativeCount++;
          } else {
            neutralCount++;
          }
        }
      }
    }
    
    final avgSentiment = journalEntries.isNotEmpty ? totalSentiment / journalEntries.length : 0.5;
    
    return {
      'averageSentiment': avgSentiment,
      'positiveEntries': positiveCount,
      'negativeEntries': negativeCount,
      'neutralEntries': neutralCount,
      'totalEntries': journalEntries.length,
    };
  }
  
  // Analyze sleep insights
  static Map<String, dynamic> _analyzeSleepInsights(List<Map<String, dynamic>> sleepData) {
    if (sleepData.isEmpty) {
      return {};
    }
    
    // Calculate average sleep metrics
    double totalHours = 0;
    int totalEntries = 0;
    int goodSleepCount = 0;
    
    for (var entry in sleepData) {
      final hours = entry['hours'] as num?;
      if (hours != null) {
        totalHours += hours.toDouble();
        totalEntries++;
        
        if (hours.toDouble() >= 7 && hours.toDouble() <= 9) {
          goodSleepCount++;
        }
      }
    }
    
    final avgHours = totalEntries > 0 ? totalHours / totalEntries : 0;
    
    return {
      'averageHours': avgHours,
      'goodSleepPercentage': totalEntries > 0 ? (goodSleepCount / totalEntries) * 100 : 0,
      'totalEntries': totalEntries,
    };
  }
  
  // Analyze activity insights
  static Map<String, dynamic> _analyzeActivityInsights(List<Map<String, dynamic>> activityData) {
    if (activityData.isEmpty) {
      return {};
    }
    
    // Calculate activity metrics
    int totalActivities = 0;
    int completedActivities = 0;
    final activityTypes = <String, int>{};
    
    for (var entry in activityData) {
      final activity = entry['activity'] as String?;
      final completed = entry['completed'] as bool? ?? false;
      
      if (activity != null) {
        totalActivities++;
        if (completed) {
          completedActivities++;
        }
        
        activityTypes[activity] = (activityTypes[activity] ?? 0) + 1;
      }
    }
    
    return {
      'totalActivities': totalActivities,
      'completedActivities': completedActivities,
      'completionRate': totalActivities > 0 ? (completedActivities / totalActivities) * 100 : 0,
      'activityTypes': activityTypes,
    };
  }
  
  // Identify correlations between different data sources
  static Map<String, dynamic> _identifyCorrelations(
    List<Map<String, dynamic>> moodHistory,
    List<Map<String, dynamic>> sleepData,
    List<Map<String, dynamic>> activityData,
  ) {
    final correlations = <String, dynamic>{};
    
    // Check if we have enough data for correlation
    if (moodHistory.length < 5 || sleepData.length < 5) {
      correlations['moodSleep'] = 'insufficient_data';
    } else {
      // Calculate correlation between mood and sleep
      // This is a simplified correlation calculation
      final moodValues = moodHistory.map((e) {
        final moodValue = e['mood'];
        if (moodValue is num) {
          return moodValue.toDouble();
        } else if (moodValue is String) {
          return _convertMoodStringToNumber(moodValue);
        } else {
          return 3.0; // Default to neutral
        }
      }).toList();
      final sleepValues = sleepData.map((e) => (e['hours'] as num?)?.toDouble() ?? 0).where((v) => v > 0).toList();
      
      if (sleepValues.length >= moodValues.length) {
        // Take corresponding sleep values for mood entries
        final relevantSleep = sleepValues.take(moodValues.length).toList();
        
        if (relevantSleep.isNotEmpty) {
          double moodSum = moodValues.reduce((a, b) => a + b);
          double sleepSum = relevantSleep.reduce((a, b) => a + b);
          double moodAvg = moodSum / moodValues.length;
          double sleepAvg = sleepSum / relevantSleep.length;
          
          double numerator = 0;
          double moodDiffSum = 0;
          double sleepDiffSum = 0;
          
          for (int i = 0; i < moodValues.length; i++) {
            final moodDiff = moodValues[i] - moodAvg;
            final sleepDiff = relevantSleep[i] - sleepAvg;
            numerator += moodDiff * sleepDiff;
            moodDiffSum += moodDiff * moodDiff;
            sleepDiffSum += sleepDiff * sleepDiff;
          }
          
          final denominator = sqrt(moodDiffSum * sleepDiffSum);
          final correlation = denominator != 0 ? numerator / denominator : 0;
          
          correlations['moodSleep'] = correlation;
        }
      }
    }
    
    return correlations;
  }
  
  // Generate insight summary
  static Map<String, dynamic> _generateInsightSummary(
    Map<String, dynamic> moodInsights,
    Map<String, dynamic> journalInsights,
    Map<String, dynamic> sleepInsights,
    Map<String, dynamic> activityInsights,
  ) {
    final summary = <String, dynamic>{};
    
    // Mood summary
    if (moodInsights.isNotEmpty) {
      final avgMood = moodInsights['averageMood'] as double? ?? 0;
      final trend = moodInsights['trend'] as String? ?? 'unknown';
      
      summary['moodSummary'] = 'Average mood: ${avgMood.toStringAsFixed(1)}/5, Trend: $trend';
    }
    
    // Journal summary
    if (journalInsights.isNotEmpty) {
      final avgSentiment = journalInsights['averageSentiment'] as double? ?? 0;
      final totalEntries = journalInsights['totalEntries'] as int? ?? 0;
      
      summary['journalSummary'] = 'Average sentiment: ${(avgSentiment * 100).toStringAsFixed(1)}%, Entries: $totalEntries';
    }
    
    // Sleep summary
    if (sleepInsights.isNotEmpty) {
      final avgHours = sleepInsights['averageHours'] as double? ?? 0;
      final goodSleepPct = sleepInsights['goodSleepPercentage'] as double? ?? 0;
      
      summary['sleepSummary'] = 'Average sleep: ${avgHours.toStringAsFixed(1)} hours, Quality: ${goodSleepPct.toStringAsFixed(1)}%';
    }
    
    // Activity summary
    if (activityInsights.isNotEmpty) {
      final completionRate = activityInsights['completionRate'] as double? ?? 0;
      final totalActivities = activityInsights['totalActivities'] as int? ?? 0;
      
      summary['activitySummary'] = 'Completion rate: ${completionRate.toStringAsFixed(1)}%, Total: $totalActivities activities';
    }
    
    return summary;
  }
  
  // Generate personalized recommendations
  static List<String> _generatePersonalizedRecommendations(
    Map<String, dynamic> moodInsights,
    Map<String, dynamic> journalInsights,
    Map<String, dynamic> sleepInsights,
    Map<String, dynamic> activityInsights,
    Map<String, dynamic> correlations,
  ) {
    final recommendations = <String>[];
    
    // Mood-based recommendations
    final avgMood = moodInsights['averageMood'] as double? ?? 3.0;
    final trend = moodInsights['trend'] as String? ?? 'stable';
    
    if (avgMood < 2.5) {
      recommendations.add('Your mood appears low. Consider speaking with a mental health professional or using our breathing exercises.');
    } else if (avgMood > 4.0) {
      recommendations.add('Great mood levels! Continue with activities that make you feel positive.');
    }
    
    if (trend == 'declining') {
      recommendations.add('Your mood is declining. Consider increasing self-care activities and reaching out for support.');
    } else if (trend == 'improving') {
      recommendations.add('Great to see your mood improving! Keep up the positive habits.');
    }
    
    // Sleep-based recommendations
    final avgHours = sleepInsights['averageHours'] as double? ?? 7.0;
    final goodSleepPct = sleepInsights['goodSleepPercentage'] as double? ?? 50.0;
    
    if (avgHours < 6) {
      recommendations.add('You\'re getting insufficient sleep. Try to get 7-9 hours per night for optimal mental health.');
    } else if (avgHours > 10) {
      recommendations.add('You\'re getting excessive sleep. Consider checking for depression symptoms if this continues.');
    }
    
    if (goodSleepPct < 50) {
      recommendations.add('Your sleep quality is low. Consider a consistent sleep schedule and sleep hygiene practices.');
    }
    
    // Activity-based recommendations
    final completionRate = activityInsights['completionRate'] as double? ?? 50.0;
    
    if (completionRate < 50) {
      recommendations.add('Your activity completion rate is low. Try setting smaller, achievable goals.');
    }
    
    // Add general recommendations
    if (recommendations.isEmpty) {
      recommendations.add('Your wellness metrics look good! Continue tracking to maintain awareness of your mental health.');
    }
    
    recommendations.add('Remember to stay consistent with tracking for the most accurate insights.');
    
    return recommendations;
  }
  
  // Generate personality insights based on scores
  static Future<String> generatePersonalityInsights(Map<String, double> scores, int answeredQuestions, int totalQuestions) async {
    try {
      final percentageComplete = (answeredQuestions / totalQuestions * 100).round();
      
      String insights = "Based on your personality assessment ($percentageComplete% complete):\n\n";
      
      // Analyze each trait
      if (scores.containsKey('openness')) {
        final openness = scores['openness']!;
        if (openness >= 70) {
          insights += "• High openness suggests creativity and love for new experiences.\n";
        } else if (openness <= 30) {
          insights += "• Lower openness indicates preference for familiar routines.\n";
        }
      }
      
      if (scores.containsKey('conscientiousness')) {
        final conscientiousness = scores['conscientiousness']!;
        if (conscientiousness >= 70) {
          insights += "• High conscientiousness shows strong organizational skills.\n";
        } else if (conscientiousness <= 30) {
          insights += "• Lower conscientiousness suggests flexible approach to life.\n";
        }
      }
      
      if (scores.containsKey('extraversion')) {
        final extraversion = scores['extraversion']!;
        if (extraversion >= 70) {
          insights += "• High extraversion indicates energy from social interactions.\n";
        } else if (extraversion <= 30) {
          insights += "• Lower extraversion suggests preference for solitude.\n";
        }
      }
      
      if (scores.containsKey('agreeableness')) {
        final agreeableness = scores['agreeableness']!;
        if (agreeableness >= 70) {
          insights += "• High agreeableness shows empathy and cooperation.\n";
        } else if (agreeableness <= 30) {
          insights += "• Lower agreeableness indicates direct communication style.\n";
        }
      }
      
      if (scores.containsKey('neuroticism')) {
        final neuroticism = scores['neuroticism']!;
        if (neuroticism >= 70) {
          insights += "• Higher neuroticism suggests sensitivity to stress.\n";
        } else if (neuroticism <= 30) {
          insights += "• Lower neuroticism indicates emotional stability.\n";
        }
      }
      
      insights += "\nContinue answering questions for more detailed insights.";
      
      return insights;
    } catch (e) {
      return "Based on your responses, we're analyzing your personality traits. Continue with more questions for detailed insights.";
    }
  }
  
  // Generate personality recommendations
  static Future<List<String>> generatePersonalityRecommendations(Map<String, dynamic> scores) async {
    try {
      final recommendations = <String>[];
      
      // Based on personality traits, provide recommendations
      if ((scores['neuroticism'] ?? 0) >= 60) {
        recommendations.add('Consider stress management techniques and mindfulness practices');
      }
      
      if ((scores['conscientiousness'] ?? 0) >= 70) {
        recommendations.add('Your organizational skills are a strength - use them for goal achievement');
      } else {
        recommendations.add('Try implementing small organizational habits to improve productivity');
      }
      
      if ((scores['openness'] ?? 0) >= 70) {
        recommendations.add('Your creativity and curiosity are assets - explore new hobbies and experiences');
      }
      
      if ((scores['extraversion'] ?? 0) >= 70) {
        recommendations.add('Social connections contribute to your wellbeing - maintain regular interactions');
      } else {
        recommendations.add('Honor your need for alone time and quiet reflection');
      }
      
      recommendations.add('Remember that personality is just one aspect of who you are - continue to grow and develop');
      recommendations.add('Consider discussing your results with a mental health professional for deeper insights');
      
      return recommendations;
    } catch (e) {
      return [
        'Focus on self-awareness and personal growth',
        'Practice mindfulness and stress management',
        'Maintain healthy relationships',
        'Set realistic goals for personal development'
      ];
    }
  }
  
  // Analyze stress levels with comprehensive assessment
  static Future<Map<String, dynamic>> analyzeStress(String input) async {
    try {
      final lowerInput = input.toLowerCase().trim();
      
      // Use enhanced sentiment analysis for more accurate emotional state detection
      final sentimentAnalysis = await analyzeSentiment(input);
      final emotionCategories = sentimentAnalysis['emotionCategories'] as Map<String, double>? ?? {};
      
      // Get ML-based stress prediction
      final mlStressResult = await _getMLStressPrediction(input);
      
      // Identify stress triggers with expanded categories
      final triggers = <String>[];
      
      // Work-related triggers
      if (lowerInput.contains('work') || lowerInput.contains('job') || lowerInput.contains('career') ||
          lowerInput.contains('deadline') || lowerInput.contains('boss') || lowerInput.contains('colleague') ||
          lowerInput.contains('meeting') || lowerInput.contains('project') || lowerInput.contains('performance')) {
        triggers.add('Work-related stress');
      }
      
      // Relationship triggers
      if (lowerInput.contains('family') || lowerInput.contains('relationship') || lowerInput.contains('marriage') ||
          lowerInput.contains('partner') || lowerInput.contains('spouse') || lowerInput.contains('children') ||
          lowerInput.contains('divorce') || lowerInput.contains('breakup') || lowerInput.contains('conflict')) {
        triggers.add('Relationship stress');
      }
      
      // Financial triggers
      if (lowerInput.contains('money') || lowerInput.contains('financial') || lowerInput.contains('debt') ||
          lowerInput.contains('bills') || lowerInput.contains('loan') || lowerInput.contains('mortgage') ||
          lowerInput.contains('expenses') || lowerInput.contains('income') || lowerInput.contains('unemployment')) {
        triggers.add('Financial stress');
      }
      
      // Health triggers
      if (lowerInput.contains('health') || lowerInput.contains('medical') || lowerInput.contains('illness') ||
          lowerInput.contains('doctor') || lowerInput.contains('hospital') || lowerInput.contains('diagnosis') ||
          lowerInput.contains('treatment') || lowerInput.contains('symptoms') || lowerInput.contains('pain')) {
        triggers.add('Health concerns');
      }
      
      // Academic triggers
      if (lowerInput.contains('school') || lowerInput.contains('study') || lowerInput.contains('exam') ||
          lowerInput.contains('test') || lowerInput.contains('homework') || lowerInput.contains('grades') ||
          lowerInput.contains('thesis') || lowerInput.contains('presentation')) {
        triggers.add('Academic pressure');
      }
      
      // Life transition triggers
      if (lowerInput.contains('moving') || lowerInput.contains('relocation') || lowerInput.contains('change') ||
          lowerInput.contains('transition') || lowerInput.contains('adjustment') || lowerInput.contains('adaptation')) {
        triggers.add('Life transitions');
      }
      
      // Social triggers
      if (lowerInput.contains('loneliness') || lowerInput.contains('isolation') || lowerInput.contains('social') ||
          lowerInput.contains('peer') || lowerInput.contains('bullying') || lowerInput.contains('rejection')) {
        triggers.add('Social stress');
      }
      
      // Personal triggers
      if (lowerInput.contains('anxiety') || lowerInput.contains('panic') || lowerInput.contains('overwhelm') ||
          lowerInput.contains('pressure') || lowerInput.contains('burnout') || lowerInput.contains('tension')) {
        triggers.add('Emotional stress');
      }
      
      // Combine traditional analysis with ML prediction
      final traditionalStressLevel = _calculateTraditionalStressLevel(input, sentimentAnalysis, emotionCategories);
      final mlStressLevel = mlStressResult['stressLevel'] as double? ?? traditionalStressLevel;
      
      // Weighted combination of both approaches (ML gets higher weight for accuracy)
      final combinedStressLevel = (traditionalStressLevel * 0.4) + (mlStressLevel * 0.6);
      
      // Determine stress category
      String stressCategory;
      if (combinedStressLevel >= 80) {
        stressCategory = 'Extreme Stress';
      } else if (combinedStressLevel >= 65) {
        stressCategory = 'High Stress';
      } else if (combinedStressLevel >= 40) {
        stressCategory = 'Moderate Stress';
      } else if (combinedStressLevel >= 20) {
        stressCategory = 'Mild Stress';
      } else {
        stressCategory = 'Low Stress';
      }
      
      // Combine triggers from both approaches
      final allTriggers = <String>{...triggers, ...(mlStressResult['triggers'] as List<String>? ?? [])};
      
      // Generate professional recommendations based on stress level and triggers
      final recommendations = _generateProfessionalStressRecommendations(combinedStressLevel, allTriggers.toList());
      
      // Add personalized insights
      final personalizedInsights = _generatePersonalizedStressInsights(combinedStressLevel, allTriggers.toList(), emotionCategories, sentimentAnalysis);
      
      return {
        'stressLevel': combinedStressLevel,
        'stressCategory': stressCategory,
        'triggers': allTriggers.toList(),
        'recommendations': recommendations,
        'confidence': mlStressResult['confidence'] as double? ?? _calculateStressAnalysisConfidence(input, sentimentAnalysis),
        'detailedAssessment': _generateEnhancedDetailedStressAssessment(combinedStressLevel, allTriggers.toList(), emotionCategories),
        'personalizedInsights': personalizedInsights,
        'mlEnhanced': true,
        'mlDetails': mlStressResult['mlDetails'],
      };
    } catch (e) {
      // ErrorHandler.handleError(e, null, null, showSnackBar: false); // Don't show snackbar since this is a service
      return {
        'stressLevel': 50.0,
        'stressCategory': 'Moderate Stress',
        'triggers': ['General stress'],
        'recommendations': ['Practice basic relaxation techniques', 'Maintain regular sleep schedule'],
        'confidence': 0.5,
        'personalizedInsights': 'The stress analysis encountered an error. Please try again with more detailed input.',
      };
    }
  }
  
  // Generate personalized stress insights
  static String _generatePersonalizedStressInsights(double stressLevel, List<String> triggers, Map<String, double> emotionCategories, Map<String, dynamic> sentimentAnalysis) {
    final insights = StringBuffer();
    
    // Add stress level interpretation
    if (stressLevel >= 80) {
      insights.write('You appear to be experiencing extreme stress levels. This requires immediate attention and stress management strategies. Consider seeking professional support if symptoms persist. ');
    } else if (stressLevel >= 65) {
      insights.write('You are experiencing high stress levels. It\'s important to implement stress-reduction techniques and monitor your emotional well-being closely. ');
    } else if (stressLevel >= 40) {
      insights.write('You are experiencing moderate stress, which is manageable but should be addressed proactively to prevent escalation. ');
    } else if (stressLevel >= 20) {
      insights.write('You are experiencing mild stress, which is normal but worth monitoring to maintain your mental well-being. ');
    } else {
      insights.write('Your stress levels are low, indicating good emotional regulation and stress management. ');
    }
    
    // Add trigger-specific insights
    if (triggers.isNotEmpty) {
      insights.write('The main stressors identified in your input are: ${triggers.join(', ')}. Addressing these specific triggers can significantly reduce your stress levels. ');
    }
    
    // Add emotional insights
    if (emotionCategories.isNotEmpty) {
      final dominantEmotion = emotionCategories.entries.reduce((a, b) => a.value > b.value ? a : b);
      if (dominantEmotion.value > 1.0) { // Only mention if significantly present
        insights.write('Your input shows strong presence of ${dominantEmotion.key} emotions, which may be amplifying your stress response. ');
      }
    }
    
    // Add sentiment-based insights
    final sentimentScore = sentimentAnalysis['score'] as double? ?? 0.5;
    if (sentimentScore < 0.3) {
      insights.write('Your overall sentiment is quite negative, which may be contributing to elevated stress levels. Consider reframing negative thought patterns. ');
    } else if (sentimentScore > 0.7) {
      insights.write('Your overall sentiment is positive, which is protective against stress. Continue leveraging positive emotions. ');
    }
    
    // Add confidence indicator
    final confidence = sentimentAnalysis['confidence'] as double? ?? 0.5;
    if (confidence < 0.6) {
      insights.write('The analysis confidence is moderate, suggesting that providing more detailed information could yield more accurate insights. ');
    }
    
    return insights.toString();
  }
  
  // Calculate traditional stress level (original algorithm)
  static double _calculateTraditionalStressLevel(String input, Map<String, dynamic> sentimentAnalysis, Map<String, double> emotionCategories) {
    final sentimentScore = sentimentAnalysis['score'] as double? ?? 0.5;
    
    // Calculate stress level using multiple factors
    double baseStressLevel = 50.0;
    
    // Factor in negative emotion intensity
    final anxietyLevel = emotionCategories['anxiety'] ?? 0.0;
    final stressLevel = emotionCategories['stress'] ?? 0.0;
    final angerLevel = emotionCategories['anger'] ?? 0.0;
    final fearLevel = emotionCategories['fear'] ?? 0.0;
    
    // Weighted calculation based on emotional indicators
    double calculatedStress = baseStressLevel +
        (anxietyLevel * 15) +
        (stressLevel * 20) +
        (angerLevel * 12) +
        (fearLevel * 18);
    
    // Adjust based on sentiment score (lower sentiment score = higher stress)
    calculatedStress += (1 - sentimentScore) * 30;
    
    // Word count factor - more detailed descriptions may indicate higher stress
    final wordCount = input.trim().split(RegExp(r'\s+')).length;
    if (wordCount > 30) {
      calculatedStress += 5; // More detailed input may indicate higher concern
    } else if (wordCount < 10) {
      calculatedStress -= 5; // Less detail may indicate lower engagement with issue
    }
    
    // Final stress level clamped between 0-100
    return calculatedStress.clamp(0, 100);
  }
  
  static RealMLAIService? _realMLService;
  static RealEmotionMLService? _realEmotionService;
  static RealStressMLService? _realStressService;
  
  // Initialize the real ML services
  static Future<void> initializeRealMLService() async {
    _realMLService = RealMLAIService();
    await _realMLService!.initialize();
    
    _realEmotionService = RealEmotionMLService();
    await _realEmotionService!.trainModel();
    
    _realStressService = RealStressMLService();
    await _realStressService!.trainModel();
  }
  
  // Get ML-based stress prediction
  static Future<Map<String, dynamic>> _getMLStressPrediction(String input) async {
    try {
      // Initialize the real ML service if not already done
      if (_realStressService == null) {
        await initializeRealMLService();
      }
      
      // Call the real stress ML service for analysis
      return await _realStressService!.analyzeStress(input);
    } catch (e) {
      debugPrint('Error in real ML stress prediction: \$e');
      // Fallback to traditional analysis if ML fails
      // Instead of returning a fixed 50.0, calculate from the input
      final fallbackStressLevel = _calculateFallbackStressLevel(input);
      return {
        'stressLevel': fallbackStressLevel,
        'triggers': _identifyFallbackTriggers(input),
        'recommendations': _generateFallbackRecommendations(fallbackStressLevel),
        'confidence': 0.6, // Lower confidence for fallback
        'mlDetails': {'modelType': 'fallback', 'reason': e.toString()},
      };
    }
  }
  
  // Calculate stress level using improved keyword analysis
  static double _calculateFallbackStressLevel(String input) {
    final lowerInput = input.toLowerCase();
    
    // Define stress-related keywords with weights
    final stressKeywords = {
      'stressed': 80,
      'stressing': 75,
      'pressure': 70,
      'overwhelmed': 85,
      'overwhelming': 85,
      'anxious': 75,
      'anxiety': 75,
      'worried': 70,
      'worrying': 70,
      'nervous': 65,
      'panic': 90,
      'fear': 75,
      'scared': 70,
      'tense': 65,
      'tension': 65,
      'frustrated': 70,
      'burnout': 80,
      'exhausted': 70,
      'tired': 50,
      'sleepless': 60,
      'insomnia': 65,
      'difficulty concentrating': 70,
      'headache': 60,
      'muscle tension': 65,
      'irritable': 70,
      'mood swings': 75,
      'restless': 65,
      'agitated': 75,
    };
    
    // Define positive/calm keywords that reduce stress
    final positiveKeywords = {
      'calm': -30,
      'relaxed': -40,
      'peaceful': -35,
      'content': -25,
      'happy': -20,
      'good': -15,
      'better': -15,
      'fine': -10,
      'okay': -10,
      'manageable': -25,
      'under control': -30,
      'confident': -25,
      'motivated': -20,
      'hopeful': -25,
      'optimistic': -20,
    };
    
    double stressScore = 50.0; // Base neutral score
    // int stressKeywordCount = 0; // Unused variable
    // int positiveKeywordCount = 0; // Unused variable
    
    // Check for stress keywords
    for (final entry in stressKeywords.entries) {
      if (lowerInput.contains(entry.key)) {
        stressScore += entry.value * 0.5; // Apply partial weight
      }
    }
    
    // Check for positive keywords
    for (final entry in positiveKeywords.entries) {
      if (lowerInput.contains(entry.key)) {
        stressScore += entry.value * 0.5; // Apply partial weight
      }
    }
    
    // Apply word count adjustment (longer inputs may indicate more concern)
    final wordCount = input.trim().split(RegExp(r'\s+')).length;
    if (wordCount > 50) {
      stressScore += 5; // More detailed inputs may indicate higher concern
    } else if (wordCount > 20) {
      stressScore += 2;
    }
    
    // Apply punctuation adjustment (more exclamations may indicate higher stress)
    final exclamationCount = (input.split('!')).length - 1;
    stressScore += exclamationCount * 3;
    
    // Apply caps adjustment
    final capsRatio = input.split('').where((char) => char == char.toUpperCase() && char != char.toLowerCase()).length / input.length;
    if (capsRatio > 0.3) {
      stressScore += 10; // High capitalization may indicate stress
    }
    
    // Clamp to valid range
    stressScore = stressScore.clamp(0.0, 100.0);
    
    return stressScore;
  }
  
  // Identify triggers based on keywords in input
  static List<String> _identifyFallbackTriggers(String input) {
    final lowerInput = input.toLowerCase();
    final triggers = <String>{}; // Use Set to avoid duplicates
    
    if (lowerInput.contains('work') || lowerInput.contains('job') || lowerInput.contains('career') ||
        lowerInput.contains('deadline') || lowerInput.contains('boss') || lowerInput.contains('colleague') ||
        lowerInput.contains('meeting') || lowerInput.contains('project') || lowerInput.contains('performance')) {
      triggers.add('Work-related stress');
    }
    
    if (lowerInput.contains('family') || lowerInput.contains('relationship') || lowerInput.contains('marriage') ||
        lowerInput.contains('partner') || lowerInput.contains('spouse') || lowerInput.contains('children') ||
        lowerInput.contains('divorce') || lowerInput.contains('breakup') || lowerInput.contains('conflict')) {
      triggers.add('Relationship stress');
    }
    
    if (lowerInput.contains('money') || lowerInput.contains('financial') || lowerInput.contains('debt') ||
        lowerInput.contains('bills') || lowerInput.contains('loan') || lowerInput.contains('mortgage') ||
        lowerInput.contains('expenses') || lowerInput.contains('income') || lowerInput.contains('unemployment')) {
      triggers.add('Financial stress');
    }
    
    if (lowerInput.contains('health') || lowerInput.contains('medical') || lowerInput.contains('illness') ||
        lowerInput.contains('doctor') || lowerInput.contains('hospital') || lowerInput.contains('diagnosis') ||
        lowerInput.contains('treatment') || lowerInput.contains('symptoms') || lowerInput.contains('pain')) {
      triggers.add('Health concerns');
    }
    
    if (lowerInput.contains('school') || lowerInput.contains('study') || lowerInput.contains('exam') ||
        lowerInput.contains('test') || lowerInput.contains('homework') || lowerInput.contains('grades') ||
        lowerInput.contains('thesis') || lowerInput.contains('presentation')) {
      triggers.add('Academic pressure');
    }
    
    if (lowerInput.contains('moving') || lowerInput.contains('relocation') || lowerInput.contains('change') ||
        lowerInput.contains('transition') || lowerInput.contains('adjustment') || lowerInput.contains('adaptation')) {
      triggers.add('Life transitions');
    }
    
    if (lowerInput.contains('loneliness') || lowerInput.contains('isolation') || lowerInput.contains('social') ||
        lowerInput.contains('peer') || lowerInput.contains('bullying') || lowerInput.contains('rejection')) {
      triggers.add('Social stress');
    }
    
    if (lowerInput.contains('anxiety') || lowerInput.contains('panic') || lowerInput.contains('overwhelm') ||
        lowerInput.contains('pressure') || lowerInput.contains('burnout') || lowerInput.contains('tension')) {
      triggers.add('Emotional stress');
    }
    
    // If no specific triggers found, use general
    if (triggers.isEmpty) {
      triggers.add('General stress');
    }
    
    return triggers.toList();
  }
  
  // Generate recommendations based on calculated stress level
  static List<String> _generateFallbackRecommendations(double stressLevel) {
    final recommendations = <String>[];
    
    if (stressLevel >= 70) {
      recommendations.add('Practice immediate stress reduction techniques like deep breathing (4-7-8 method)');
      recommendations.add('Consider taking a brief walk or engaging in physical activity');
      recommendations.add('Try progressive muscle relaxation to release physical tension');
      recommendations.add('Reach out to a trusted friend or mental health professional');
      recommendations.add('Implement immediate stress management strategies');
    } else if (stressLevel >= 40) {
      recommendations.add('Practice mindfulness meditation for 10-15 minutes daily');
      recommendations.add('Maintain regular sleep schedule (7-9 hours nightly)');
      recommendations.add('Engage in regular physical exercise (at least 30 mins most days)');
      recommendations.add('Keep a stress journal to identify patterns and triggers');
      recommendations.add('Consider time management techniques to reduce overwhelm');
    } else {
      recommendations.add('Maintain your current healthy stress management practices');
      recommendations.add('Continue regular exercise and adequate sleep');
      recommendations.add('Consider preventive stress management techniques to maintain well-being');
      recommendations.add('Build resilience through regular self-care practices');
    }
    
    return recommendations;
  }
  
  // Predict emotions based on situation description using a more sophisticated approach
  static Future<Map<String, dynamic>> predictEmotion(String situation) async {
    try {
      
      // Use enhanced sentiment analysis for more accurate emotion detection
      final sentimentAnalysis = await analyzeSentiment(situation);
      final sentimentScore = sentimentAnalysis['score'] as double? ?? 0.5;
      final dominantEmotion = sentimentAnalysis['dominantEmotion'] as String? ?? 'neutral';
      
      // Perform context analysis to understand emotional nuances
      final contextAnalysis = _analyzeEmotionalContext(situation);
      
      // Advanced emotion prediction using multiple factors
      String predictedEmotion = _determinePredictedEmotion(situation, sentimentScore, dominantEmotion);
      
      // Generate related emotions based on psychological models
      final relatedEmotions = _generateRelatedEmotions(situation, predictedEmotion);
      
      // Calculate confidence based on multiple factors
      double confidence = _calculateEmotionConfidence(situation, sentimentAnalysis);
      
      // Generate professional coping strategies based on clinical psychology
      final copingStrategies = _generateProfessionalCopingStrategies(predictedEmotion);
      
      // Determine emotional intensity
      final intensity = _calculateEmotionalIntensity(situation, sentimentAnalysis);
      
      // Get emotional subcategories for more granularity
      final subcategories = _getEmotionalSubcategories(predictedEmotion);
      
      // Generate professional insights
      final insights = _generateProfessionalEmotionalInsights(predictedEmotion, intensity, confidence);
      
      return {
        'predictedEmotion': predictedEmotion,
        'confidence': confidence,
        'relatedEmotions': relatedEmotions,
        'copingStrategies': copingStrategies,
        'intensity': intensity,
        'subcategories': subcategories,
        'insights': insights,
        'contextualFactors': contextAnalysis,
      };
    } catch (e) {
      // ErrorHandler.handleError(e, null, null, showSnackBar: false); // Don't show snackbar since this is a service
      return {
        'predictedEmotion': 'Neutral',
        'confidence': 0.5,
        'relatedEmotions': ['Unclear'],
        'copingStrategies': ['Practice general self-care', 'Monitor your emotions', 'Seek support when needed'],
        'intensity': 'moderate',
        'subcategories': [],
        'insights': 'Unable to generate emotional insights due to processing error.',
        'contextualFactors': {},
      };
    }
  }
  
  // Helper method to determine predicted emotion based on multiple factors
  static String _determinePredictedEmotion(String situation, double sentimentScore, String dominantEmotion) {
    // Use sentiment analysis as primary factor
    if (dominantEmotion != 'neutral') {
      return _capitalizeFirst(dominantEmotion);
    }
    
    // If sentiment analysis didn't yield a clear emotion, use contextual analysis
    final lowerSituation = situation.toLowerCase();
    
    // Positive emotions
    if (lowerSituation.contains('happy') || lowerSituation.contains('excited') || lowerSituation.contains('joy') ||
        lowerSituation.contains('exciting') || lowerSituation.contains('wonderful') || lowerSituation.contains('amazing')) {
      return 'Happy';
    } else if (lowerSituation.contains('success') || lowerSituation.contains('achievement') || lowerSituation.contains('accomplished') ||
              lowerSituation.contains('proud') || lowerSituation.contains('accomplishment')) {
      return 'Proud';
    } else if (lowerSituation.contains('love') || lowerSituation.contains('romantic') || lowerSituation.contains('affection') ||
              lowerSituation.contains('caring') || lowerSituation.contains('cared for')) {
      return 'Loving';
    }
    
    // Negative emotions
    else if (lowerSituation.contains('sad') || lowerSituation.contains('depressed') || lowerSituation.contains('unhappy') ||
             lowerSituation.contains('grief') || lowerSituation.contains('mourning')) {
      return 'Sad';
    } else if (lowerSituation.contains('angry') || lowerSituation.contains('frustrated') || lowerSituation.contains('mad') ||
              lowerSituation.contains('furious') || lowerSituation.contains('irate')) {
      return 'Angry';
    } else if (lowerSituation.contains('anxious') || lowerSituation.contains('worried') || lowerSituation.contains('nervous') ||
              lowerSituation.contains('anxiety') || lowerSituation.contains('panicked')) {
      return 'Anxious';
    } else if (lowerSituation.contains('stressed') || lowerSituation.contains('overwhelmed') || lowerSituation.contains('pressure') ||
              lowerSituation.contains('stressing') || lowerSituation.contains('overwhelming')) {
      return 'Stressed';
    }
    
    // Neutral or mixed emotions
    else if (lowerSituation.contains('tired') || lowerSituation.contains('exhausted') || lowerSituation.contains('fatigue') ||
             lowerSituation.contains('sleepy') || lowerSituation.contains('drained')) {
      return 'Tired';
    } else if (lowerSituation.contains('confused') || lowerSituation.contains('uncertain') || lowerSituation.contains('unsure') ||
              lowerSituation.contains('bewildered') || lowerSituation.contains('perplexed')) {
      return 'Confused';
    } else if (lowerSituation.contains('calm') || lowerSituation.contains('peaceful') || lowerSituation.contains('relaxed')) {
      return 'Calm';
    }
    
    // Default based on sentiment score
    if (sentimentScore > 0.7) {
      return 'Positive';
    } else if (sentimentScore < 0.3) {
      return 'Negative';
    } else {
      return 'Neutral';
    }
  }
  
  // Helper method to generate related emotions based on psychological models
  static List<String> _generateRelatedEmotions(String situation, String predictedEmotion) {
    switch (predictedEmotion.toLowerCase()) {
      case 'happy':
        return ['Joyful', 'Excited', 'Content', 'Grateful', 'Optimistic'];
      case 'proud':
        return ['Accomplished', 'Confident', 'Satisfied', 'Successful', 'Valued'];
      case 'loving':
        return ['Affectionate', 'Warm', 'Caring', 'Compassionate', 'Connected'];
      case 'sad':
        return ['Melancholy', 'Grieving', 'Lonely', 'Disappointed', 'Hurt'];
      case 'angry':
        return ['Frustrated', 'Irritated', 'Annoyed', 'Upset', 'Resentful'];
      case 'anxious':
        return ['Worried', 'Nervous', 'Concerned', 'Apprehensive', 'Fearful'];
      case 'stressed':
        return ['Overwhelmed', 'Pressured', 'Tense', 'Burdened', 'Strained'];
      case 'tired':
        return ['Exhausted', 'Drained', 'Weary', 'Fatigued', 'Burned out'];
      case 'confused':
        return ['Uncertain', 'Perplexed', 'Bewildered', 'Disoriented', 'Baffled'];
      case 'calm':
        return ['Peaceful', 'Relaxed', 'Serene', 'Tranquil', 'Balanced'];
      case 'positive':
        return ['Hopeful', 'Cheerful', 'Optimistic', 'Enthusiastic', 'Energetic'];
      case 'negative':
        return ['Down', 'Uncomfortable', 'Distressed', 'Discouraged', 'Disheartened'];
      default:
        return ['Unclear', 'Mixed', 'Complex', 'Shifting', 'Ambiguous'];
    }
  }
  
  // Helper method to calculate confidence based on multiple factors
  static double _calculateEmotionConfidence(String situation, Map<String, dynamic> sentimentAnalysis) {
    double baseConfidence = 0.7;
    
    // Factor in sentiment analysis confidence
    final sentimentConfidence = sentimentAnalysis['confidence'] as double? ?? 0.5;
    
    // Factor in word count (more words usually mean clearer context)
    final wordCount = situation.trim().split(RegExp(r'\s+')).length;
    double wordCountFactor = 0.1; // Base adjustment
    if (wordCount > 20) {
      wordCountFactor = 0.15; // Longer text usually gives higher confidence
    } else if (wordCount < 5) {
      wordCountFactor = 0.05; // Shorter text may be less reliable
    }
    
    // Factor in presence of emotion words
    final emotionsList = sentimentAnalysis['emotions'] as List? ?? [];
    double emotionWordFactor = 0.0;
    if (emotionsList.isNotEmpty) {
      emotionWordFactor = 0.15; // Presence of detected emotions increases confidence
    }
    
    // Calculate final confidence
    double confidence = (sentimentConfidence * 0.6) + (baseConfidence * 0.4);
    confidence += wordCountFactor;
    confidence += emotionWordFactor;
    
    // Cap confidence at 0.95
    return confidence.clamp(0.1, 0.95);
  }
  
  // Helper method to generate professional coping strategies based on clinical psychology
  static List<String> _generateProfessionalCopingStrategies(String predictedEmotion) {
    switch (predictedEmotion.toLowerCase()) {
      case 'happy':
      case 'proud':
      case 'loving':
        return [
          'Savor and appreciate these positive emotions',
          'Practice gratitude to strengthen positive feelings',
          'Share positive experiences with supportive individuals',
          'Engage in activities that reinforce these positive emotions',
          'Mindfully acknowledge and accept these feelings'
        ];
      case 'sad':
        return [
          'Allow yourself to experience sadness without judgment',
          'Connect with trusted friends, family, or a counselor',
          'Engage in gentle physical activity like walking',
          'Practice self-compassion and self-care',
          'Consider seeking professional support if sadness persists'
        ];
      case 'angry':
        return [
          'Use breathing techniques to calm physiological arousal',
          'Take a pause before responding to situations',
          'Express feelings assertively rather than aggressively',
          'Engage in physical exercise to release tension',
          'Identify underlying needs that aren\'t being met'
        ];
      case 'anxious':
        return [
          'Practice grounding techniques (5-4-3-2-1 sensory exercise)',
          'Use controlled breathing to regulate nervous system',
          'Challenge anxious thoughts with evidence-based thinking',
          'Engage in mindfulness or meditation practices',
          'Gradually expose yourself to anxiety-provoking situations'
        ];
      case 'stressed':
        return [
          'Prioritize and organize tasks to reduce overwhelm',
          'Practice time management and boundary-setting',
          'Use relaxation techniques like progressive muscle relaxation',
          'Ensure adequate sleep, nutrition, and physical activity',
          'Delegate responsibilities when possible'
        ];
      case 'tired':
        return [
          'Prioritize adequate sleep and consistent sleep schedule',
          'Take regular breaks throughout the day',
          'Stay hydrated and maintain balanced nutrition',
          'Evaluate if lifestyle changes are needed',
          'Consider whether emotional factors contribute to fatigue'
        ];
      case 'confused':
        return [
          'Take time to reflect and process your thoughts',
          'Seek input from trusted advisors or professionals',
          'Break complex decisions into smaller, manageable parts',
          'Practice mindfulness to increase present-moment awareness',
          'Gather more information before making important decisions'
        ];
      case 'calm':
        return [
          'Notice what contributes to this peaceful state',
          'Practice mindfulness to maintain present-moment awareness',
          'Create conditions that support continued calm',
          'Use this state for thoughtful decision-making',
          'Share this centered energy with others'
        ];
      default:
        return [
          'Observe and acknowledge your current emotional state',
          'Practice mindful awareness without judgment',
          'Engage in self-care activities that feel supportive',
          'Consider keeping a brief emotional log for insight',
          'Seek professional support if emotions feel overwhelming'
        ];
    }
  }
  
  // Helper method to capitalize the first letter of a string
  static String _capitalizeFirst(String str) {
    if (str.isEmpty) return str;
    return str[0].toUpperCase() + str.substring(1);
  }
  
  // Analyze emotional context to understand nuances in the situation
  static Map<String, dynamic> _analyzeEmotionalContext(String situation) {
    final context = <String, dynamic>{};
    
    final lowerSituation = situation.toLowerCase();
    
    // Identify temporal context (past, present, future)
    if (lowerSituation.contains('will ') || lowerSituation.contains('going to') || 
        lowerSituation.contains('might ') || lowerSituation.contains('could ') ||
        lowerSituation.contains('plan to')) {
      context['temporalContext'] = 'future-oriented';
    } else if (lowerSituation.contains('yesterday') || lowerSituation.contains('before') ||
               lowerSituation.contains('already') || lowerSituation.contains('did ')) {
      context['temporalContext'] = 'past-oriented';
    } else {
      context['temporalContext'] = 'present-oriented';
    }
    
    // Identify relationship context
    if (lowerSituation.contains('family') || lowerSituation.contains('parents') ||
        lowerSituation.contains('siblings') || lowerSituation.contains('mother') ||
        lowerSituation.contains('father') || lowerSituation.contains('home')) {
      context['relationshipContext'] = 'family';
    } else if (lowerSituation.contains('friend') || lowerSituation.contains('colleague') ||
               lowerSituation.contains('coworker') || lowerSituation.contains('boss') ||
               lowerSituation.contains('team')) {
      context['relationshipContext'] = 'work/social';
    } else if (lowerSituation.contains('partner') || lowerSituation.contains('spouse') ||
               lowerSituation.contains('significant other') || lowerSituation.contains('relationship')) {
      context['relationshipContext'] = 'romantic';
    } else {
      context['relationshipContext'] = 'individual';
    }
    
    // Identify stress context
    if (lowerSituation.contains('deadline') || lowerSituation.contains('exam') ||
        lowerSituation.contains('test') || lowerSituation.contains('presentation') ||
        lowerSituation.contains('interview') || lowerSituation.contains('performance')) {
      context['stressContext'] = 'performance';
    } else if (lowerSituation.contains('decision') || lowerSituation.contains('choice') ||
               lowerSituation.contains('choosing') || lowerSituation.contains('deciding')) {
      context['stressContext'] = 'decision-making';
    } else if (lowerSituation.contains('change') || lowerSituation.contains('moved') ||
               lowerSituation.contains('moving') || lowerSituation.contains('transition')) {
      context['stressContext'] = 'life-transition';
    } else {
      context['stressContext'] = 'general';
    }
    
    // Identify emotional intensity markers
    final exclamationCount = (situation.split('!')).length - 1;
    final uppercaseRatio = situation.split('').where((char) => char == char.toUpperCase() && char != char.toLowerCase()).length / situation.length;
    
    context['intensityMarkers'] = {
      'exclamations': exclamationCount,
      'uppercaseRatio': uppercaseRatio,
      'wordCount': situation.split(' ').length,
    };
    
    return context;
  }
  
  // Calculate emotional intensity based on various factors
  static String _calculateEmotionalIntensity(String situation, Map<String, dynamic> sentimentAnalysis) {
    final emotionCategories = sentimentAnalysis['emotionCategories'] as Map<String, double>? ?? {};
    
    // Calculate intensity based on emotion category scores
    double maxEmotionScore = 0;
    
    emotionCategories.forEach((category, score) {
      if (score > maxEmotionScore) {
        maxEmotionScore = score;
      }
    });
    
    // Calculate intensity based on intensity markers in text
    final wordCount = situation.split(' ').length;
    final exclamationCount = (situation.split('!')).length - 1;
    final sentimentScore = sentimentAnalysis['score'] as double? ?? 0.5;
    
    // Calculate composite intensity score
    double intensityScore = maxEmotionScore;
    
    // Factor in exclamation marks
    if (exclamationCount > 0) {
      intensityScore += exclamationCount * 0.5;
    }
    
    // Factor in sentiment score (negative sentiment can indicate emotional intensity)
    if (sentimentScore < 0.3) {
      intensityScore += 0.2; // More negative sentiment adds to emotional intensity
    } else if (sentimentScore > 0.7) {
      intensityScore += 0.1; // Strong positive sentiment also adds to emotional intensity
    }
    
    // Factor in word count (longer descriptions might indicate more intensity)
    if (wordCount > 50) {
      intensityScore += 0.3;
    } else if (wordCount > 20) {
      intensityScore += 0.1;
    }
    
    // Normalize to intensity categories
    if (intensityScore >= 3.0) {
      return 'very high';
    } else if (intensityScore >= 2.0) {
      return 'high';
    } else if (intensityScore >= 1.0) {
      return 'moderate';
    } else if (intensityScore >= 0.5) {
      return 'low';
    } else {
      return 'minimal';
    }
  }
  
  // Get emotional subcategories for more granularity
  static List<String> _getEmotionalSubcategories(String predictedEmotion) {
    switch (predictedEmotion.toLowerCase()) {
      case 'happy':
        return ['Joyful', 'Elated', 'Cheerful', 'Delighted', 'Pleased'];
      case 'sad':
        return ['Melancholy', 'Depressed', 'Sorrowful', 'Heartbroken', 'Dejected'];
      case 'angry':
        return ['Furious', 'Irate', 'Annoyed', 'Irritated', 'Outraged'];
      case 'anxious':
        return ['Worried', 'Nervous', 'Apprehensive', 'Panicked', 'Tense'];
      case 'stressed':
        return ['Overwhelmed', 'Pressured', 'Tense', 'Burdened', 'Strained'];
      case 'calm':
        return ['Peaceful', 'Serene', 'Tranquil', 'Relaxed', 'Content'];
      case 'confused':
        return ['Perplexed', 'Bewildered', 'Baffled', 'Uncertain', 'Disoriented'];
      case 'tired':
        return ['Exhausted', 'Drained', 'Weary', 'Fatigued', 'Burned out'];
      case 'proud':
        return ['Accomplished', 'Satisfied', 'Confident', 'Esteemed', 'Valued'];
      case 'loving':
        return ['Affectionate', 'Caring', 'Compassionate', 'Nurturing', 'Tender'];
      default:
        return ['Mixed', 'Complex', 'Subtle', 'Nuanced', 'Variable'];
    }
  }
  
  // Generate professional emotional insights
  static String _generateProfessionalEmotionalInsights(String predictedEmotion, String intensity, double confidence) {
    final stringBuilder = StringBuffer();
    
    stringBuilder.write('Emotional Assessment: ');
    
    // Add emotion-specific insights
    switch (predictedEmotion.toLowerCase()) {
      case 'happy':
        stringBuilder.write('You\'re experiencing positive emotions, which is beneficial for mental wellbeing. ');
        stringBuilder.write('These feelings can enhance creativity and problem-solving abilities. ');
        break;
      case 'sad':
        stringBuilder.write('Experiencing sadness is a natural human emotion. It\'s important to acknowledge these feelings without judgment. ');
        stringBuilder.write('Consider connecting with supportive individuals or engaging in self-care activities. ');
        break;
      case 'angry':
        stringBuilder.write('Anger is a protective emotion that signals unmet needs or boundaries. ');
        stringBuilder.write('Focus on expressing your needs assertively rather than aggressively. ');
        break;
      case 'anxious':
        stringBuilder.write('Anxiety often stems from uncertainty about the future. ');
        stringBuilder.write('Grounding techniques and present-moment awareness can help manage these feelings. ');
        break;
      case 'stressed':
        stringBuilder.write('Stress indicates you\'re facing challenges or demands. ');
        stringBuilder.write('Consider prioritizing tasks and implementing stress-management techniques. ');
        break;
      case 'calm':
        stringBuilder.write('A calm state is beneficial for mental clarity and decision-making. ');
        stringBuilder.write('Maintain practices that promote this peaceful state. ');
        break;
      default:
        stringBuilder.write('Your emotional state appears complex. ');
        stringBuilder.write('This is normal and reflects the nuanced nature of human emotions. ');
        break;
    }
    
    // Add intensity insights
    stringBuilder.write('The intensity of this emotion is $intensity, ');
    
    switch (intensity) {
      case 'very high':
        stringBuilder.write('indicating strong emotional activation. Consider using grounding techniques if these feelings become overwhelming. ');
        break;
      case 'high':
        stringBuilder.write('suggesting significant emotional activation. This level of emotion can be motivating but may require regulation. ');
        break;
      case 'moderate':
        stringBuilder.write('indicating a balanced emotional response. This is typically manageable and adaptive. ');
        break;
      case 'low':
        stringBuilder.write('suggesting mild emotional activation. These subtle feelings are still important to acknowledge. ');
        break;
      case 'minimal':
        stringBuilder.write('indicating minimal emotional activation. This may suggest emotional numbness or detachment. ');
        break;
    }
    
    // Add confidence assessment
    String confidenceLevel;
    if (confidence >= 0.8) {
      confidenceLevel = 'high';
    } else if (confidence >= 0.6) {
      confidenceLevel = 'moderate';
    } else {
      confidenceLevel = 'low';
    }
    
    stringBuilder.write('The AI\'s confidence in this assessment is $confidenceLevel (${(confidence * 100).round()}%), suggesting this evaluation is ${(confidence >= 0.7) ? "reliable" : "preliminary"}. ');
    
    // Add professional recommendation
    stringBuilder.write('Remember that emotions are temporary and serve important functions. Consider tracking this emotion to identify patterns over time.');
    
    return stringBuilder.toString();
  }
  
  // Generate professional stress recommendations based on stress level and triggers
  static List<String> _generateProfessionalStressRecommendations(double stressLevel, List<String> triggers) {
    final recommendations = <String>[];
    
    // Core stress management techniques
    recommendations.add('Practice diaphragmatic breathing: breathe in for 4 counts, hold for 4, exhale for 6');
    recommendations.add('Engage in regular physical activity for 30 minutes most days');
    recommendations.add('Maintain a consistent sleep schedule with 7-9 hours per night');
    recommendations.add('Keep a stress journal to identify patterns and triggers');
    
    if (stressLevel >= 70) {
      // High stress recommendations
      recommendations.insert(0, 'Consider seeking support from a licensed mental health professional');
      recommendations.add('Practice progressive muscle relaxation daily');
      recommendations.add('Implement stress-reduction techniques like mindfulness meditation');
      recommendations.add('Avoid caffeine, alcohol, and other substances that may increase stress');
      recommendations.add('Take regular breaks and set healthy boundaries');
      
      // Specific recommendations based on triggers
      if (triggers.any((trigger) => trigger.contains('Work'))) {
        recommendations.add('Establish clear work-life boundaries and take regular breaks');
      }
      if (triggers.any((trigger) => trigger.contains('Relationship'))) {
        recommendations.add('Consider couples or family counseling for relationship support');
      }
      if (triggers.any((trigger) => trigger.contains('Financial'))) {
        recommendations.add('Consult with a financial advisor or counselor for budget planning');
      }
      if (triggers.any((trigger) => trigger.contains('Health'))) {
        recommendations.add('Follow up with healthcare providers for proper medical care');
      }
    } else if (stressLevel >= 40) {
      // Moderate stress recommendations
      recommendations.add('Practice mindfulness meditation for 10-15 minutes daily');
      recommendations.add('Engage in stress-reducing activities like yoga or tai chi');
      recommendations.add('Connect with supportive friends, family, or support groups');
      recommendations.add('Take time for hobbies and activities you enjoy');
      
      // Specific recommendations based on triggers
      if (triggers.any((trigger) => trigger.contains('Work'))) {
        recommendations.add('Organize your workspace and prioritize tasks using time management techniques');
      }
      if (triggers.any((trigger) => trigger.contains('Relationship'))) {
        recommendations.add('Practice open and honest communication with loved ones');
      }
      if (triggers.any((trigger) => trigger.contains('Academic'))) {
        recommendations.add('Use study techniques like the Pomodoro method and take regular breaks');
      }
    } else {
      // Low stress recommendations
      recommendations.add('Maintain your current healthy stress management practices');
      recommendations.add('Continue regular exercise and adequate sleep');
      recommendations.add('Consider preventive stress management techniques to maintain well-being');
    }
    
    // General wellness recommendations
    recommendations.add('Maintain a balanced diet with regular meals');
    recommendations.add('Stay hydrated throughout the day');
    recommendations.add('Engage in regular relaxation practices');
    recommendations.add('Build a support network of trusted individuals');
    
    return recommendations;
  }
  
  // Calculate confidence level for stress analysis
  static double _calculateStressAnalysisConfidence(String input, Map<String, dynamic> sentimentAnalysis) {
    double baseConfidence = 0.7;
    
    // Factor in sentiment analysis confidence
    final sentimentConfidence = sentimentAnalysis['confidence'] as double? ?? 0.5;
    
    // Factor in word count (more words usually mean clearer context)
    final wordCount = input.trim().split(RegExp(r'\s+')).length;
    double wordCountFactor = 0.0;
    if (wordCount >= 15) {
      wordCountFactor = 0.15; // Good amount of text
    } else if (wordCount >= 5) {
      wordCountFactor = 0.1; // Decent amount of text
    } else {
      wordCountFactor = 0.05; // Minimal text
    }
    
    // Factor in presence of emotion words
    final emotionsList = sentimentAnalysis['emotions'] as List? ?? [];
    double emotionFactor = 0.0;
    if (emotionsList.isNotEmpty) {
      emotionFactor = 0.1; // Presence of detected emotions increases confidence
    }
    
    // Calculate final confidence
    double confidence = (sentimentConfidence * 0.5) + (baseConfidence * 0.3) + (wordCountFactor * 0.1) + (emotionFactor * 0.1);
    
    // Cap confidence at 0.95
    return confidence.clamp(0.1, 0.95);
  }
  
  // Generate enhanced detailed stress assessment with clinical insights
  static String _generateEnhancedDetailedStressAssessment(
    double stressLevel, 
    List<String> triggers, 
    Map<String, double> emotionCategories
  ) {
    final assessment = StringBuffer();
    
    // Add stress level interpretation
    assessment.write('Stress Level Assessment: ');
    if (stressLevel >= 70) {
      assessment.write('High stress detected. This indicates significant psychological strain that may impact daily functioning. Immediate stress management interventions are recommended. Consider seeking professional support if symptoms persist.');
    } else if (stressLevel >= 40) {
      assessment.write('Moderate stress identified. While manageable, this level of stress may affect concentration and mood. Implementing stress-reduction techniques would be beneficial for optimal well-being.');
    } else {
      assessment.write('Low stress levels observed. Maintain current stress management practices to preserve mental well-being and prevent escalation of stress symptoms.');
    }
    
    assessment.write('\n\n');
    
    // Add trigger analysis
    if (triggers.isNotEmpty) {
      assessment.write('Identified Stress Triggers: ');
      assessment.write(triggers.join(', '));
      assessment.write('. These triggers are contributing factors to your current stress level. Addressing these specific sources can lead to significant improvements in stress management. '); 
    }
    
    assessment.write('\n\n');
    
    // Add emotional pattern analysis
    if (emotionCategories.isNotEmpty) {
      assessment.write('Emotional Pattern Analysis: ');
      final sortedEmotions = emotionCategories.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      
      if (sortedEmotions.isNotEmpty) {
        assessment.write('Dominant emotional state is \${sortedEmotions.first.key} (\${(sortedEmotions.first.value * 100).round()}% intensity). This emotional pattern correlates with stress indicators and may amplify stress responses. '); 
      }
      
      if (sortedEmotions.length > 1) {
        assessment.write('Secondary emotions include: ');
        for (int i = 1; i < sortedEmotions.length && i < 4; i++) { // Show top 3 secondary emotions
          if (i > 1) assessment.write(', ');
          assessment.write('\${sortedEmotions[i].key} (\${(sortedEmotions[i].value * 100).round()}%)');
        }
      }
    }
    
    assessment.write('\n\n');
    
    // Add clinical recommendations
    assessment.write('Clinical Recommendations: Based on the assessment, consider implementing evidence-based stress management techniques. For high stress levels, combining multiple approaches such as cognitive behavioral strategies, mindfulness practices, and physical activity tends to be most effective. Regular monitoring of stress patterns can help identify early warning signs and prevent stress escalation.');
    
    return assessment.toString();
  }
}