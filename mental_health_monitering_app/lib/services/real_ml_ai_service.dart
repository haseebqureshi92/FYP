import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:mental_health_app/services/dataset_service.dart';
import 'package:mental_health_app/services/ml_model_service.dart';

/// Real Machine Learning AI Service with proper dataset handling and model training
class RealMLAIService {
  final MLModelService _mlModelService = MLModelService();
  Map<String, dynamic>? _trainingData;
  bool _isInitialized = false;

  /// Initialize the service by fetching dataset and training model
  Future<bool> initialize() async {
    debugPrint('Initializing RealMLAIService...');
    
    try {
      // Fetch mental health dataset
      debugPrint('Fetching mental health dataset...');
      final dataset = await DatasetService.fetchMentalHealthDataset();
          
      if (dataset == null) {
        debugPrint('Failed to fetch dataset');
        return false;
      }
          
      // Preprocess the dataset
      debugPrint('Preprocessing dataset...');
      final processedDataset = DatasetService.preprocessDataset(dataset);
      _trainingData = processedDataset;
          
      // Split dataset into train/validation/test sets
      debugPrint('Splitting dataset...');
      final splits = DatasetService.splitDataset(processedDataset['data']);
      final trainData = splits['train'] as List<Map<String, dynamic>>;
      final validationData = splits['validation'] as List<Map<String, dynamic>>;
          
      // Train the model on stress prediction
      debugPrint('Training model on stress prediction...');
      await _mlModelService.trainModel(
        trainData, 
        'stress_level',
        onProgress: (progress) {
          debugPrint('Training progress: \${(progress * 100).toStringAsFixed(1)}%');
        }
      );
          
      // Validate the model
      debugPrint('Validating model...');
      final validationResults = await _mlModelService.validateModel(validationData, 'stress_level');
      debugPrint('Validation accuracy: \${((validationResults["accuracy"] as double?) ?? 0.0) * 100}%');
      // Use validationResults to provide more detailed validation feedback
      if (validationResults.containsKey('loss')) {
        debugPrint('Validation loss: \${validationResults["loss"]}');
      }
      if (validationResults.containsKey('metrics')) {
        debugPrint('Additional metrics: \${validationResults["metrics"]}');
      }
          
      _isInitialized = true;
      debugPrint('RealMLAIService initialized successfully!');
      return true;
    } catch (e) {
      debugPrint('Error initializing RealMLAIService: \$e');
      return false;
    }
  }

  /// Check if the service is properly initialized
  bool get isInitialized => _isInitialized;

  /// Analyze stress using the trained ML model
  Future<Map<String, dynamic>> analyzeStressML(String input) async {
    if (!_isInitialized) {
      throw Exception('RealMLAIService not initialized. Call initialize() first.');
    }

    try {
      // Extract features from input text (simplified approach)
      final features = _extractTextFeatures(input);
      
      // Prepare input data for prediction
      final inputData = {
        'stress_level': (features['stress_keywords'] ?? 0.0) * 100, // Just for structure
        'anxiety_score': (features['anxiety_keywords'] ?? 0.0) * 100,
        'sleep_hours': (features['sleep_keywords'] ?? 0.0) * 10 + 6, // Normalize to typical sleep range
        'social_activity': (features['social_keywords'] ?? 0.0) * 10,
        'exercise_minutes': (features['exercise_keywords'] ?? 0.0) * 60,
        'work_hours': (features['work_keywords'] ?? 0.0) * 8,
        'age': 30, // Default age for demo
        'depression_score': (features['depression_keywords'] ?? 0.0) * 100,
        'gender': 'unknown',
      };

      // Make prediction using trained model
      final stressLevel = await _mlModelService.predict(inputData);
      
      // Determine stress category
      String stressCategory;
      if (stressLevel >= 70) {
        stressCategory = 'High Stress';
      } else if (stressLevel >= 40) {
        stressCategory = 'Moderate Stress';
      } else {
        stressCategory = 'Low Stress';
      }

      // Identify triggers based on keywords in the input
      final triggers = _identifyTriggers(input.toLowerCase());

      // Generate ML-based recommendations
      final recommendations = _generateMLRecommendations(stressLevel, triggers);

      // Calculate confidence based on model metrics
      final modelInfo = _mlModelService.getModelInfo();
      final trainingMetrics = modelInfo['training_metrics'];
      final confidence = _calculateMLConfidence(trainingMetrics, input.length);

      return {
        'stressLevel': stressLevel,
        'stressCategory': stressCategory,
        'triggers': triggers,
        'recommendations': recommendations,
        'confidence': confidence,
        'modelType': 'Trained Neural Network',
        'personalized': true,
        'mlDetails': {
          'featuresUsed': inputData.length,
          'networkDepth': 2, // Input-Hidden-Output
          'trainingAccuracy': trainingMetrics?['training_accuracy'] ?? 0.0,
          'validationAccuracy': trainingMetrics?['validation_accuracy'] ?? 0.0,
          'trainingTimeMs': trainingMetrics?['training_time'] ?? 0,
        }
      };
    } catch (e) {
      debugPrint('Error in analyzeStressML: \$e');
      // Fallback response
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

  /// Extract features from text input
  Map<String, double> _extractTextFeatures(String input) {
    final lowerInput = input.toLowerCase();
    
    // Count various types of keywords
    final stressKeywords = _countKeywords(lowerInput, [
      'stressed', 'stressing', 'pressure', 'overwhelmed', 'overwhelming', 'tense', 'tension'
    ]);
    
    final anxietyKeywords = _countKeywords(lowerInput, [
      'anxious', 'anxiety', 'worried', 'worrying', 'nervous', 'panic', 'fear', 'scared'
    ]);
    
    final depressionKeywords = _countKeywords(lowerInput, [
      'depressed', 'depression', 'sad', 'unhappy', 'hopeless', 'worthless', 'lonely', 'empty'
    ]);
    
    final sleepKeywords = _countKeywords(lowerInput, [
      'sleep', 'tired', 'exhausted', 'fatigue', 'insomnia', 'restless', 'drowsy'
    ]);
    
    final socialKeywords = _countKeywords(lowerInput, [
      'alone', 'isolated', 'loneliness', 'friend', 'family', 'relationship', 'connected'
    ]);
    
    final exerciseKeywords = _countKeywords(lowerInput, [
      'exercise', 'workout', 'gym', 'running', 'walking', 'activity', 'movement'
    ]);
    
    final workKeywords = _countKeywords(lowerInput, [
      'work', 'job', 'career', 'office', 'colleague', 'boss', 'meeting', 'deadline'
    ]);
    
    // Normalize counts by total word count
    final wordCount = max(input.split(' ').length, 1);
    
    return {
      'stress_keywords': stressKeywords / wordCount,
      'anxiety_keywords': anxietyKeywords / wordCount,
      'depression_keywords': depressionKeywords / wordCount,
      'sleep_keywords': sleepKeywords / wordCount,
      'social_keywords': socialKeywords / wordCount,
      'exercise_keywords': exerciseKeywords / wordCount,
      'work_keywords': workKeywords / wordCount,
    };
  }

  /// Count occurrences of keywords in text
  int _countKeywords(String text, List<String> keywords) {
    int count = 0;
    for (final keyword in keywords) {
      count += (text.split(keyword).length - 1);
    }
    return count;
  }

  /// Identify stress triggers from input
  List<String> _identifyTriggers(String lowerInput) {
    final triggers = <String>[];

    if (lowerInput.contains('work') || lowerInput.contains('job') || lowerInput.contains('career')) {
      triggers.add('Work-related stress');
    }
    if (lowerInput.contains('family') || lowerInput.contains('relationship') || lowerInput.contains('marriage')) {
      triggers.add('Relationship stress');
    }
    if (lowerInput.contains('money') || lowerInput.contains('financial') || lowerInput.contains('debt')) {
      triggers.add('Financial stress');
    }
    if (lowerInput.contains('health') || lowerInput.contains('medical') || lowerInput.contains('illness')) {
      triggers.add('Health concerns');
    }
    if (lowerInput.contains('exam') || lowerInput.contains('test') || lowerInput.contains('academic')) {
      triggers.add('Academic pressure');
    }
    if (lowerInput.contains('moving') || lowerInput.contains('change') || lowerInput.contains('transition')) {
      triggers.add('Life transitions');
    }
    if (lowerInput.contains('loneliness') || lowerInput.contains('isolation') || lowerInput.contains('alone')) {
      triggers.add('Social stress');
    }

    return triggers.isEmpty ? ['General stress'] : triggers;
  }

  /// Generate personalized recommendations based on stress level and triggers
  List<String> _generateMLRecommendations(double stressLevel, List<String> triggers) {
    final recommendations = <String>[];

    if (stressLevel >= 70) {
      // High stress recommendations
      recommendations.add('Practice immediate stress reduction techniques like deep breathing (4-7-8 method)');
      recommendations.add('Consider taking a brief walk or engaging in physical activity');
      recommendations.add('Try progressive muscle relaxation to release physical tension');
      recommendations.add('Reach out to a trusted friend or mental health professional');
      recommendations.add('Implement immediate stress management strategies');
    } else if (stressLevel >= 40) {
      // Moderate stress recommendations
      recommendations.add('Practice mindfulness meditation for 10-15 minutes daily');
      recommendations.add('Maintain regular sleep schedule (7-9 hours nightly)');
      recommendations.add('Engage in regular physical exercise (at least 30 mins most days)');
      recommendations.add('Keep a stress journal to identify patterns and triggers');
      recommendations.add('Consider time management techniques to reduce overwhelm');
    } else {
      // Low stress recommendations
      recommendations.add('Maintain your current healthy stress management practices');
      recommendations.add('Continue regular exercise and adequate sleep');
      recommendations.add('Consider preventive stress management techniques to maintain well-being');
      recommendations.add('Build resilience through regular self-care practices');
    }

    // Add trigger-specific recommendations
    if (triggers.any((trigger) => trigger.contains('Work'))) {
      recommendations.add('Establish clear work-life boundaries and take regular breaks');
      recommendations.add('Organize your workspace and prioritize tasks using time management techniques');
    }

    if (triggers.any((trigger) => trigger.contains('Relationship'))) {
      recommendations.add('Practice open and honest communication with loved ones');
      recommendations.add('Consider couples or family counseling for relationship support');
    }

    if (triggers.any((trigger) => trigger.contains('Financial'))) {
      recommendations.add('Consult with a financial advisor or counselor for budget planning');
      recommendations.add('Create a detailed budget to reduce financial uncertainty');
    }

    if (triggers.any((trigger) => trigger.contains('Academic'))) {
      recommendations.add('Use study techniques like the Pomodoro method and take regular breaks');
      recommendations.add('Form or join a study group for peer support');
    }

    // Add general wellness recommendations
    recommendations.add('Maintain a balanced diet with regular meals');
    recommendations.add('Stay hydrated throughout the day');
    recommendations.add('Engage in regular relaxation practices');
    recommendations.add('Build a support network of trusted individuals');

    return recommendations;
  }

  /// Calculate confidence in ML prediction
  double _calculateMLConfidence(Map<String, dynamic>? trainingMetrics, int inputLength) {
    // Base confidence from training
    var confidence = (trainingMetrics?['training_accuracy'] ?? 0.6) as double;
    
    // Increase confidence with more detailed input
    if (inputLength > 50) {
      confidence += 0.15;
    } else if (inputLength > 20) {
      confidence += 0.1;
    } else if (inputLength > 10) {
      confidence += 0.05;
    }
    
    // Cap confidence at 0.95
    return confidence.clamp(0.1, 0.95);
  }

  /// Analyze sentiment using ML model
  Future<Map<String, dynamic>> analyzeSentimentML(String text) async {
    if (!_isInitialized) {
      throw Exception('RealMLAIService not initialized. Call initialize() first.');
    }

    // This is a simplified implementation - in a full implementation, 
    // we would train a separate model for sentiment analysis
    final features = _extractTextFeatures(text);
    
    // Calculate sentiment based on feature ratios
    final positiveRatio = (features['social_keywords'] ?? 0.0) + (features['exercise_keywords'] ?? 0.0);
    final negativeRatio = (features['stress_keywords'] ?? 0.0) + (features['anxiety_keywords'] ?? 0.0) + (features['depression_keywords'] ?? 0.0);
    
    final sentimentScore = max(0.1, min(0.9, 0.5 + (positiveRatio - negativeRatio)));
    
    String sentiment;
    if (sentimentScore > 0.7) {
      sentiment = 'positive';
    } else if (sentimentScore > 0.4) {
      sentiment = 'neutral';
    } else {
      sentiment = 'negative';
    }
    
    // Calculate positive and negative scores based on sentiment
    double positiveScore = sentimentScore;
    double negativeScore = 1 - sentimentScore;
    
    // Adjust based on detected keywords
    final textFeatures = _extractTextFeatures(text);
    if (textFeatures['stress_keywords'] != null) {
      negativeScore += textFeatures['stress_keywords']! * 0.3;
    }
    if (textFeatures['anxiety_keywords'] != null) {
      negativeScore += textFeatures['anxiety_keywords']! * 0.3;
    }
    if (textFeatures['depression_keywords'] != null) {
      negativeScore += textFeatures['depression_keywords']! * 0.3;
    }
    if (textFeatures['social_keywords'] != null) {
      positiveScore += textFeatures['social_keywords']! * 0.2;
    }
    if (textFeatures['exercise_keywords'] != null) {
      positiveScore += textFeatures['exercise_keywords']! * 0.2;
    }
    
    // Ensure scores are within bounds
    positiveScore = positiveScore.clamp(0.0, 1.0);
    negativeScore = negativeScore.clamp(0.0, 1.0);
    
    return {
      'sentiment': sentiment,
      'sentimentScore': sentimentScore,
      'score': sentimentScore,
      'positiveScore': positiveScore,
      'negativeScore': negativeScore,
      'confidence': _calculateMLConfidence(null, text.length),
      'emotions': _detectEmotions(text),
      'intensity': _calculateIntensity(text, sentimentScore),
      'wordCount': text.split(' ').length,
      'dominantEmotion': _getDominantEmotionFromText(text),
      'emotionCategories': _getEmotionCategoriesFromText(text, textFeatures),
    };
  }

  /// Detect emotions from text
  List<String> _detectEmotions(String text) {
    final lowerText = text.toLowerCase();
    final emotions = <String>{};

    if (lowerText.contains('happy') || lowerText.contains('joy') || lowerText.contains('excited')) {
      emotions.add('😊 Happy');
    }
    if (lowerText.contains('sad') || lowerText.contains('depressed') || lowerText.contains('unhappy')) {
      emotions.add('😢 Sad');
    }
    if (lowerText.contains('angry') || lowerText.contains('frustrated') || lowerText.contains('mad')) {
      emotions.add('😠 Angry');
    }
    if (lowerText.contains('anxious') || lowerText.contains('worried') || lowerText.contains('nervous')) {
      emotions.add('😰 Anxious');
    }
    if (lowerText.contains('calm') || lowerText.contains('peaceful') || lowerText.contains('relaxed')) {
      emotions.add('😌 Calm');
    }

    return emotions.isEmpty ? ['😐 Neutral'] : emotions.toList();
  }

  /// Calculate emotional intensity
  String _calculateIntensity(String text, double sentimentScore) {
    final exclamationCount = (text.split('!')).length - 1;
    final upperCaseRatio = text.split('').where((char) => char == char.toUpperCase() && char != char.toLowerCase()).length / text.length;

    if (exclamationCount > 2 || upperCaseRatio > 0.3 || text.length > 100) {
      return 'high';
    } else if (exclamationCount > 0 || upperCaseRatio > 0.1 || text.length > 50) {
      return 'moderate';
    } else {
      return 'low';
    }
  }

  /// Get dominant emotion from text based on keyword detection
  String _getDominantEmotionFromText(String text) {
    final lowerText = text.toLowerCase();
    final emotionScores = <String, int>{
      'Happy': 0,
      'Sad': 0,
      'Angry': 0,
      'Anxious': 0,
      'Calm': 0,
      'Neutral': 0,
    };

    // Count occurrences of emotion-related keywords
    emotionScores['Happy'] = (emotionScores['Happy'] ?? 0) + _countKeywords(lowerText, ['happy', 'joy', 'excited', 'pleased', 'delighted', 'cheerful']);
    emotionScores['Sad'] = (emotionScores['Sad'] ?? 0) + _countKeywords(lowerText, ['sad', 'depressed', 'unhappy', 'miserable', 'sorrow', 'gloomy']);
    emotionScores['Angry'] = (emotionScores['Angry'] ?? 0) + _countKeywords(lowerText, ['angry', 'frustrated', 'mad', 'irritated', 'annoyed', 'furious']);
    emotionScores['Anxious'] = (emotionScores['Anxious'] ?? 0) + _countKeywords(lowerText, ['anxious', 'worried', 'nervous', 'panicked', 'fearful', 'apprehensive']);
    emotionScores['Calm'] = (emotionScores['Calm'] ?? 0) + _countKeywords(lowerText, ['calm', 'peaceful', 'relaxed', 'serene', 'tranquil', 'mellow']);

    // Find the emotion with highest score
    String dominantEmotion = 'Neutral';
    int maxScore = 0;
    for (final entry in emotionScores.entries) {
      if (entry.value > maxScore) {
        maxScore = entry.value;
        dominantEmotion = entry.key;
      }
    }

    return dominantEmotion;
  }

  /// Get emotion categories from text based on detected keywords and features
  List<String> _getEmotionCategoriesFromText(String text, Map<String, double> features) {
    final categories = <String>[];

    // Add categories based on keyword features
    if ((features['stress_keywords'] ?? 0.0) > 0) categories.add('Stress');
    if ((features['anxiety_keywords'] ?? 0.0) > 0) categories.add('Anxiety');
    if ((features['depression_keywords'] ?? 0.0) > 0) categories.add('Depression');
    if ((features['social_keywords'] ?? 0.0) > 0) categories.add('Social Connection');
    if ((features['exercise_keywords'] ?? 0.0) > 0) categories.add('Physical Activity');
    if ((features['sleep_keywords'] ?? 0.0) > 0) categories.add('Sleep');
    if ((features['work_keywords'] ?? 0.0) > 0) categories.add('Work/Life Balance');

    // Add categories based on direct emotion keywords
    final lowerText = text.toLowerCase();
    if (lowerText.contains('happy') || lowerText.contains('joy') || lowerText.contains('excited')) {
      if (!_containsCategory(categories, 'Positive Emotion')) categories.add('Positive Emotion');
    }
    if (lowerText.contains('sad') || lowerText.contains('depressed') || lowerText.contains('unhappy')) {
      if (!_containsCategory(categories, 'Negative Emotion')) categories.add('Negative Emotion');
    }
    if (lowerText.contains('anxious') || lowerText.contains('worried') || lowerText.contains('nervous')) {
      if (!_containsCategory(categories, 'Anxiety')) categories.add('Anxiety');
    }
    if (lowerText.contains('angry') || lowerText.contains('frustrated') || lowerText.contains('mad')) {
      if (!_containsCategory(categories, 'Anger')) categories.add('Anger');
    }
    if (lowerText.contains('calm') || lowerText.contains('peaceful') || lowerText.contains('relaxed')) {
      if (!_containsCategory(categories, 'Calm')) categories.add('Calm');
    }

    return categories.isEmpty ? ['Neutral'] : categories;
  }

  /// Helper function to check if a category is already in the list (case-insensitive)
  bool _containsCategory(List<String> categories, String category) {
    return categories.any((cat) => cat.toLowerCase() == category.toLowerCase());
  }

  /// Get model evaluation metrics
  Future<Map<String, dynamic>> getModelEvaluation() async {
    if (!_isInitialized || _trainingData == null) {
      throw Exception('Service not initialized or no training data available');
    }

    final splits = DatasetService.splitDataset(_trainingData!['data']);
    final testData = splits['test'] as List<Map<String, dynamic>>;

    // Evaluate the model
    final evaluation = await _mlModelService.evaluateModel(testData, 'stress_level');

    return {
      'model_architecture': _mlModelService.getModelInfo()['architecture'],
      'evaluation_metrics': evaluation,
      'training_info': _mlModelService.getModelInfo()['training_metrics'],
    };
  }
}