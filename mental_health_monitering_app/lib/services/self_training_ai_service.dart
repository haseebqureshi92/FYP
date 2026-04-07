import 'dart:math' as math;
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SelfTrainingAIService {
  static final SelfTrainingAIService _instance = SelfTrainingAIService._internal();
  factory SelfTrainingAIService() => _instance;
  SelfTrainingAIService._internal();

  // Mood prediction model that learns from user data
  final _moodModel = _SelfTrainingMoodModel();
  
  // Emotion correlation model that learns from user data
  final _emotionModel = _SelfTrainingEmotionModel();
  
  // Wellness prediction model that learns from user data
  final _wellnessModel = _SelfTrainingWellnessModel();
  
  // Stress prediction model that learns from user data
  final _stressModel = _SelfTrainingStressModel();

  // Initialize the service
  Future<void> initialize() async {
    await _moodModel.loadModel();
    await _emotionModel.loadModel();
    await _wellnessModel.loadModel();
    await _stressModel.loadModel();
  }

  // Auto train models with user data
  Future<void> autoTrainModels() async {
    try {
      final userData = await _collectUserData();
      
      if (userData['moodEntries'] != null && (userData['moodEntries'] as List).isNotEmpty) {
        await _moodModel.train(userData['moodEntries'] as List<Map<String, dynamic>>);
        await _moodModel.saveModel();
      }
      
      if (userData['journalEntries'] != null && (userData['journalEntries'] as List).isNotEmpty) {
        await _emotionModel.train(userData['journalEntries'] as List<Map<String, dynamic>>, userData['moodEntries'] as List<Map<String, dynamic>>);
        await _emotionModel.saveModel();
      }
      
      if (userData['moodEntries'] != null && (userData['moodEntries'] as List).isNotEmpty) {
        await _wellnessModel.train(userData['moodEntries'] as List<Map<String, dynamic>>);
        await _wellnessModel.saveModel();
      }
      
      if (userData['moodEntries'] != null && (userData['moodEntries'] as List).isNotEmpty) {
        await _stressModel.train(userData['moodEntries'] as List<Map<String, dynamic>>);
        await _stressModel.saveModel();
      }
    } catch (e) {
      debugPrint('Error in auto training: $e');
    }
  }

  // Helper method to safely convert dynamic value to int
  int _getIntFromDynamic(dynamic value, {int defaultValue = 3}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      // Try to convert mood string to integer value
      final normalized = value.toLowerCase().trim();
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
          return parsed ?? defaultValue; // Return default if parsing fails
      }
    }
    return defaultValue;
  }

  // Collect user data from Firestore
  Future<Map<String, dynamic>> _collectUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    try {
      // Get mood entries
      final moodSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(100) // Limit to recent entries
          .get();

      final moodEntries = moodSnapshot.docs.map((doc) => {
        'mood': _getIntFromDynamic(doc.data()['mood']),
        'timestamp': (doc.data()['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
        'moodLabel': doc.data()['moodLabel'] as String? ?? '',
        'notes': doc.data()['notes'] as String? ?? '',
      }).toList();

      // Get journal entries
      final journalSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(100) // Limit to recent entries
          .get();

      final journalEntries = journalSnapshot.docs.map((doc) => {
        'content': (doc.data()['content'] as String?) ?? '',
        'timestamp': (doc.data()['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
        'mood': _getIntFromDynamic(doc.data()['mood'], defaultValue: 3), // Default to neutral
      }).toList();

      // Get sleep entries
      final sleepSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .orderBy('timestamp', descending: true)
          .limit(100) // Limit to recent entries
          .get();

      final sleepEntries = sleepSnapshot.docs.map((doc) => {
        'duration': doc.data()['duration'] as double? ?? 0.0,
        'quality': _getIntFromDynamic(doc.data()['quality'], defaultValue: 3),
        'timestamp': (doc.data()['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      }).toList();

      // Get activity entries
      final activitySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(100) // Limit to recent entries
          .get();

      final activityEntries = activitySnapshot.docs.map((doc) => {
        'activity': doc.data()['activity'] as String? ?? '',
        'duration': doc.data()['duration'] as double? ?? 0.0,
        'timestamp': (doc.data()['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
        'mood': _getIntFromDynamic(doc.data()['mood'], defaultValue: 3),
      }).toList();

      return {
        'moodEntries': moodEntries,
        'journalEntries': journalEntries,
        'sleepEntries': sleepEntries,
        'activityEntries': activityEntries,
      };
    } catch (e) {
      debugPrint('Error collecting user data: $e');
      return {};
    }
  }

  // Mood prediction using self-trained model
  Future<Map<String, dynamic>> predictMood() async {
    return await _moodModel.predict();
  }

  // Emotion correlation using self-trained model
  Future<Map<String, dynamic>> analyzeEmotionCorrelation() async {
    return await _emotionModel.analyze();
  }

  // Wellness prediction using self-trained model
  Future<Map<String, dynamic>> predictWellness() async {
    return await _wellnessModel.predict();
  }

  // Stress prediction using self-trained model
  Future<Map<String, dynamic>> predictStress() async {
    return await _stressModel.predict();
  }

  // Get model performance metrics
  Future<Map<String, dynamic>> getModelMetrics() async {
    return {
      'moodModelAccuracy': await _moodModel.getAccuracy(),
      'emotionModelAccuracy': await _emotionModel.getAccuracy(),
      'wellnessModelAccuracy': await _wellnessModel.getAccuracy(),
      'stressModelAccuracy': await _stressModel.getAccuracy(),
    };
  }
}

// Self-training mood prediction model
class _SelfTrainingMoodModel {
  // Model parameters
  double _slope = 0.0;
  double _intercept = 3.0;
  double _accuracy = 0.0;
  int _trainingCount = 0;

  // Load model from storage
  Future<void> loadModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _slope = prefs.getDouble('moodModel_slope') ?? 0.0;
      _intercept = prefs.getDouble('moodModel_intercept') ?? 3.0;
      _accuracy = prefs.getDouble('moodModel_accuracy') ?? 0.0;
      _trainingCount = prefs.getInt('moodModel_trainingCount') ?? 0;
    } catch (e) {
      debugPrint('Error loading mood model: $e');
      // Use default values
      _slope = 0.0;
      _intercept = 3.0;
      _accuracy = 0.0;
      _trainingCount = 0;
    }
  }

  // Save model to storage
  Future<void> saveModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('moodModel_slope', _slope);
      await prefs.setDouble('moodModel_intercept', _intercept);
      await prefs.setDouble('moodModel_accuracy', _accuracy);
      await prefs.setInt('moodModel_trainingCount', _trainingCount);
    } catch (e) {
      debugPrint('Error saving mood model: $e');
    }
  }

  // Train the model with new data
  Future<void> train(List<Map<String, dynamic>> moodEntries) async {
    if (moodEntries.length < 2) return;

    // Prepare training data (timestamp as x, mood as y)
    final List<double> xValues = [];
    final List<double> yValues = [];
    
    // Normalize timestamps to start from 0
    final minTimestamp = moodEntries.last['timestamp'] as int;
    for (var entry in moodEntries) {
      xValues.add(((entry['timestamp'] as int) - minTimestamp) / 1000.0 / 60.0 / 60.0 / 24.0); // Convert to days
      yValues.add(_getIntFromDynamic(entry['mood']).toDouble());
    }

    // Perform linear regression
    final regressionResult = _linearRegression(xValues, yValues);
    _slope = regressionResult['slope'] as double;
    _intercept = regressionResult['intercept'] as double;
    
    // Calculate accuracy based on how well the model fits the data
    _accuracy = _calculateAccuracy(xValues, yValues, _slope, _intercept);
    _trainingCount += moodEntries.length;

    // Save the updated model
    await saveModel();
  }

  // Helper method to safely convert dynamic value to int
  int _getIntFromDynamic(dynamic value, {int defaultValue = 3}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      // Try to convert mood string to integer value
      final normalized = value.toLowerCase().trim();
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
          return parsed ?? defaultValue; // Return default if parsing fails
      }
    }
    return defaultValue;
  }

  // Predict next mood
  Future<Map<String, dynamic>> predict() async {
    // Check if model has enough training data
    if (_trainingCount < 2) {
      return {
        'predictedMood': 3.0,
        'trend': 0.0,
        'modelAccuracy': 0.0,
        'trainingCount': _trainingCount,
        'status': 'insufficient_data',
        'message': 'Keep tracking your mood to unlock predictions (needs 2+ entries)',
      };
    }

    // Predict based on current trend
    final now = DateTime.now().millisecondsSinceEpoch;
    final daysSinceStart = (now - DateTime.now().subtract(const Duration(days: 30)).millisecondsSinceEpoch) / 1000.0 / 60.0 / 60.0 / 24.0;
    
    final predictedMood = _slope * daysSinceStart + _intercept;
    final boundedPrediction = math.max(1.0, math.min(5.0, predictedMood));

    return {
      'predictedMood': boundedPrediction,
      'trend': _slope,
      'modelAccuracy': _accuracy,
      'trainingCount': _trainingCount,
      'status': 'active',
    };
  }

  // Get model accuracy
  Future<double> getAccuracy() async => _accuracy;

  // Linear regression calculation
  Map<String, double> _linearRegression(List<double> x, List<double> y) {
    if (x.length != y.length || x.length < 2) {
      return {'slope': 0.0, 'intercept': 3.0};
    }

    double sumX = 0, sumY = 0, sumXY = 0, sumXX = 0;
    for (int i = 0; i < x.length; i++) {
      sumX += x[i];
      sumY += y[i];
      sumXY += x[i] * y[i];
      sumXX += x[i] * x[i];
    }

    final n = x.length.toDouble();
    final slope = (n * sumXY - sumX * sumY) / (n * sumXX - sumX * sumX);
    final intercept = (sumY - slope * sumX) / n;

    return {'slope': slope, 'intercept': intercept};
  }

  // Calculate model accuracy (R-squared)
  double _calculateAccuracy(List<double> x, List<double> y, double slope, double intercept) {
    if (x.length != y.length || x.length < 2) return 0.0;

    // Calculate mean of y
    double yMean = 0;
    for (var val in y) {
      yMean += val;
    }
    yMean /= y.length;

    // Calculate total sum of squares
    double ssTotal = 0;
    for (var val in y) {
      ssTotal += math.pow(val - yMean, 2).toDouble();
    }

    // Calculate residual sum of squares
    double ssRes = 0;
    for (int i = 0; i < x.length; i++) {
      final predicted = slope * x[i] + intercept;
      ssRes += math.pow(y[i] - predicted, 2).toDouble();
    }

    // Calculate R-squared
    final rSquared = ssRes == 0 ? 1.0 : 1 - (ssRes / ssTotal);
    return math.max(0.0, math.min(1.0, rSquared.abs()));
  }
}

// Self-training emotion correlation model
class _SelfTrainingEmotionModel {
  // Model parameters
  Map<String, double> _positiveCorrelations = {};
  Map<String, double> _negativeCorrelations = {};
  double _accuracy = 0.0;
  int _trainingCount = 0;

  // Load model from storage
  Future<void> loadModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _positiveCorrelations = Map<String, double>.from(
        json.decode(prefs.getString('emotionModel_positiveCorrelations') ?? '{}') as Map<String, dynamic>,
      );
      _negativeCorrelations = Map<String, double>.from(
        json.decode(prefs.getString('emotionModel_negativeCorrelations') ?? '{}') as Map<String, dynamic>,
      );
      _accuracy = prefs.getDouble('emotionModel_accuracy') ?? 0.0;
      _trainingCount = prefs.getInt('emotionModel_trainingCount') ?? 0;
    } catch (e) {
      debugPrint('Error loading emotion model: $e');
      // Use default values
      _positiveCorrelations = {};
      _negativeCorrelations = {};
      _accuracy = 0.0;
      _trainingCount = 0;
    }
  }

  // Save model to storage
  Future<void> saveModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('emotionModel_positiveCorrelations', json.encode(_positiveCorrelations));
      await prefs.setString('emotionModel_negativeCorrelations', json.encode(_negativeCorrelations));
      await prefs.setDouble('emotionModel_accuracy', _accuracy);
      await prefs.setInt('emotionModel_trainingCount', _trainingCount);
    } catch (e) {
      debugPrint('Error saving emotion model: $e');
    }
  }

  // Helper method to safely convert dynamic value to int
  int _getIntFromDynamic(dynamic value, {int defaultValue = 3}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      // Try to convert mood string to integer value
      final normalized = value.toLowerCase().trim();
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
          return parsed ?? defaultValue; // Return default if parsing fails
      }
    }
    return defaultValue;
  }

  // Train the model with journal and mood data
  Future<void> train(List<Map<String, dynamic>> journalEntries, List<Map<String, dynamic>> moodEntries) async {
    if (journalEntries.isEmpty || moodEntries.isEmpty) return;

    // Create a map of dates to moods for correlation
    Map<int, int> moodMap = {};
    for (var moodEntry in moodEntries) {
      // Use day timestamp for correlation
      final dayTimestamp = (moodEntry['timestamp'] as int) ~/ (24 * 60 * 60 * 1000);
      moodMap[dayTimestamp] = _getIntFromDynamic(moodEntry['mood']);
    }

    // Analyze correlations between words and mood
    final positiveWords = <String, List<int>>{};
    final negativeWords = <String, List<int>>{};

    final positiveKeywords = ['happy', 'joy', 'love', 'excited', 'great', 'wonderful', 'amazing', 'fantastic', 'perfect', 'beautiful', 'good', 'nice', 'wonderful', 'fantastic', 'brilliant', 'awesome', 'excellent', 'outstanding', 'marvelous', 'superb'];
    final negativeKeywords = ['sad', 'angry', 'frustrated', 'hate', 'terrible', 'awful', 'horrible', 'disappointed', 'anxious', 'worried', 'bad', 'awful', 'dreadful', 'miserable', 'horrible', 'unhappy', 'depressed', 'sorrow', 'grief', 'melancholy'];

    for (var journalEntry in journalEntries) {
      final content = (journalEntry['content'] as String? ?? '').toLowerCase();
      final timestamp = journalEntry['timestamp'] as int;
      final dayTimestamp = timestamp ~/ (24 * 60 * 60 * 1000);
      
      final mood = moodMap[dayTimestamp] ?? 3; // Default to neutral

      // Extract words from content
      final words = content.split(RegExp(r'[^\w]')).where((w) => w.isNotEmpty).toList();

      for (var word in words) {
        // Check for positive keywords
        for (var keyword in positiveKeywords) {
          if (word.contains(keyword)) {
            if (!positiveWords.containsKey(keyword)) {
              positiveWords[keyword] = [];
            }
            positiveWords[keyword]?.add(mood);
          }
        }

        // Check for negative keywords
        for (var keyword in negativeKeywords) {
          if (word.contains(keyword)) {
            if (!negativeWords.containsKey(keyword)) {
              negativeWords[keyword] = [];
            }
            negativeWords[keyword]?.add(mood);
          }
        }
      }
    }

    // Calculate average mood for each keyword
    _positiveCorrelations = {};
    for (var entry in positiveWords.entries) {
      final avgMood = entry.value.reduce((a, b) => a + b) / entry.value.length;
      _positiveCorrelations[entry.key] = avgMood;
    }

    _negativeCorrelations = {};
    for (var entry in negativeWords.entries) {
      final avgMood = entry.value.reduce((a, b) => a + b) / entry.value.length;
      _negativeCorrelations[entry.key] = avgMood;
    }

    // Calculate accuracy based on consistency of correlations
    _accuracy = _calculateCorrelationAccuracy();
    _trainingCount += journalEntries.length;

    // Save the updated model
    await saveModel();
  }

  // Analyze emotions
  Future<Map<String, dynamic>> analyze() async {
    return {
      'positiveCorrelations': _positiveCorrelations,
      'negativeCorrelations': _negativeCorrelations,
      'modelAccuracy': _accuracy,
      'trainingCount': _trainingCount,
    };
  }

  // Get model accuracy
  Future<double> getAccuracy() async => _accuracy;

  // Calculate correlation accuracy
  double _calculateCorrelationAccuracy() {
    // Calculate accuracy based on how consistent the correlations are
    double totalConsistency = 0;
    int count = 0;

    for (var value in _positiveCorrelations.values) {
      // Higher moods for positive words indicate good correlation
      totalConsistency += math.max(0, value - 3); // Value above neutral
      count++;
    }

    for (var value in _negativeCorrelations.values) {
      // Lower moods for negative words indicate good correlation
      totalConsistency += math.max(0, 4 - value); // Value below neutral
      count++;
    }

    return count > 0 ? math.min(1.0, totalConsistency / (count * 2)) : 0.0;
  }
}

// Self-training wellness prediction model
class _SelfTrainingWellnessModel {
  // Model parameters
  double _baseWellness = 50.0;
  double _trend = 0.0;
  double _accuracy = 0.0;
  int _trainingCount = 0;

  // Load model from storage
  Future<void> loadModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _baseWellness = prefs.getDouble('wellnessModel_baseWellness') ?? 50.0;
      _trend = prefs.getDouble('wellnessModel_trend') ?? 0.0;
      _accuracy = prefs.getDouble('wellnessModel_accuracy') ?? 0.0;
      _trainingCount = prefs.getInt('wellnessModel_trainingCount') ?? 0;
    } catch (e) {
      debugPrint('Error loading wellness model: $e');
      // Use default values
      _baseWellness = 50.0;
      _trend = 0.0;
      _accuracy = 0.0;
      _trainingCount = 0;
    }
  }

  // Save model to storage
  Future<void> saveModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('wellnessModel_baseWellness', _baseWellness);
      await prefs.setDouble('wellnessModel_trend', _trend);
      await prefs.setDouble('wellnessModel_accuracy', _accuracy);
      await prefs.setInt('wellnessModel_trainingCount', _trainingCount);
    } catch (e) {
      debugPrint('Error saving wellness model: $e');
    }
  }

  // Helper method to safely convert dynamic value to int
  int _getIntFromDynamic(dynamic value, {int defaultValue = 3}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      // Try to convert mood string to integer value
      final normalized = value.toLowerCase().trim();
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
          return parsed ?? defaultValue; // Return default if parsing fails
      }
    }
    return defaultValue;
  }

  // Train the model with mood data
  Future<void> train(List<Map<String, dynamic>> moodEntries) async {
    if (moodEntries.isEmpty) return;

    // Calculate wellness based on average mood and stability
    final moods = moodEntries.map((entry) => _getIntFromDynamic(entry['mood'])).toList();
    final avgMood = moods.reduce((a, b) => a + b) / moods.length;

    // Calculate mood stability (inverse of variance)
    double variance = 0;
    for (var mood in moods) {
      variance += math.pow(mood - avgMood, 2).toDouble();
    }
    variance = variance / moods.length;
    final stability = 1.0 - (variance / 4.0); // Normalize to 0-1 (max variance is 4)

    // Calculate trend
    double trend = 0;
    if (moods.length > 1) {
      trend = (moods.last - moods.first) / moods.length;
    }

    // Calculate wellness score (0-100)
    final wellness = (avgMood / 5.0 * 50) + (stability * 30) + ((trend + 1) * 10);
    _baseWellness = math.max(0.0, math.min(100.0, wellness));
    _trend = trend;
    _accuracy = stability; // Use stability as a proxy for accuracy
    _trainingCount += moodEntries.length;

    // Save the updated model
    await saveModel();
  }

  // Predict wellness
  Future<Map<String, dynamic>> predict() async {
    if (_trainingCount < 2) {
      return {
        'wellnessScore': 50.0,
        'trend': 0.0,
        'modelAccuracy': 0.0,
        'trainingCount': _trainingCount,
        'status': 'insufficient_data',
        'message': 'Track your mood to see wellness insights',
      };
    }
    return {
      'wellnessScore': _baseWellness,
      'trend': _trend,
      'modelAccuracy': _accuracy,
      'trainingCount': _trainingCount,
      'status': 'active',
    };
  }

  // Get model accuracy
  Future<double> getAccuracy() async => _accuracy;
}

// Self-training stress prediction model
class _SelfTrainingStressModel {
  // Model parameters
  double _baseStress = 50.0;
  double _trend = 0.0;
  double _accuracy = 0.0;
  int _trainingCount = 0;

  // Load model from storage
  Future<void> loadModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _baseStress = prefs.getDouble('stressModel_baseStress') ?? 50.0;
      _trend = prefs.getDouble('stressModel_trend') ?? 0.0;
      _accuracy = prefs.getDouble('stressModel_accuracy') ?? 0.0;
      _trainingCount = prefs.getInt('stressModel_trainingCount') ?? 0;
    } catch (e) {
      debugPrint('Error loading stress model: $e');
      // Use default values
      _baseStress = 50.0;
      _trend = 0.0;
      _accuracy = 0.0;
      _trainingCount = 0;
    }
  }

  // Save model to storage
  Future<void> saveModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('stressModel_baseStress', _baseStress);
      await prefs.setDouble('stressModel_trend', _trend);
      await prefs.setDouble('stressModel_accuracy', _accuracy);
      await prefs.setInt('stressModel_trainingCount', _trainingCount);
    } catch (e) {
      debugPrint('Error saving stress model: $e');
    }
  }

  // Helper method to safely convert dynamic value to int
  int _getIntFromDynamic(dynamic value, {int defaultValue = 3}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      // Try to convert mood string to integer value
      final normalized = value.toLowerCase().trim();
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
          return parsed ?? defaultValue; // Return default if parsing fails
      }
    }
    return defaultValue;
  }

  // Train the model with mood data
  Future<void> train(List<Map<String, dynamic>> moodEntries) async {
    if (moodEntries.isEmpty) return;

    // Calculate stress based on low mood and high variation
    final moods = moodEntries.map((entry) => _getIntFromDynamic(entry['mood'])).toList();
    final avgMood = moods.reduce((a, b) => a + b) / moods.length;

    // Calculate mood variation (higher variation indicates more stress)
    double variance = 0;
    for (var mood in moods) {
      variance += math.pow(mood - avgMood, 2).toDouble();
    }
    variance = variance / moods.length;
    final variation = math.sqrt(variance);

    // Calculate trend
    double trend = 0;
    if (moods.length > 1) {
      trend = (moods.last - moods.first) / moods.length;
    }

    // Calculate stress score (0-100)
    // Lower average mood and higher variation indicate higher stress
    final stress = ((5 - avgMood) * 10) + (variation * 15) + ((trend > 0 ? 0 : -trend) * 10);
    _baseStress = math.max(0.0, math.min(100.0, stress));
    _trend = trend;
    _accuracy = 1.0 - (variation / 2.0); // Accuracy decreases with high variation
    _trainingCount += moodEntries.length;

    // Save the updated model
    await saveModel();
  }

  // Predict stress
  Future<Map<String, dynamic>> predict() async {
    if (_trainingCount < 2) {
      return {
        'stressLevel': 50.0,
        'trend': 0.0,
        'modelAccuracy': 0.0,
        'trainingCount': _trainingCount,
        'status': 'insufficient_data',
        'message': 'More data needed for stress analysis',
      };
    }
    return {
      'stressLevel': _baseStress,
      'trend': _trend,
      'modelAccuracy': _accuracy,
      'trainingCount': _trainingCount,
      'status': 'active',
    };
  }

  // Get model accuracy
  Future<double> getAccuracy() async => _accuracy;
}