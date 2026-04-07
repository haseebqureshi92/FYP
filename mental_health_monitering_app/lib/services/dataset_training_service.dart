import 'dart:convert';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class DatasetTrainingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mental Health Datasets for training
  static const Map<String, String> mentalHealthDatasets = {
    'ISEAR': 'International Survey on Emotion Antecedents and Reactions',
    'AffectiveText': 'Affective Text Task Dataset',
    'RedditMentalHealth': 'Mental Health Subreddits Dataset',
    'DepressionDataset': 'Depression Detection Dataset',
    'SuicideWatch': 'Suicide Watch Detection Dataset',
    'MentalHealthText': 'General Mental Health Text Dataset',
  };

  // Train models using specified dataset
  Future<Map<String, dynamic>> trainModelsOnDataset({
    required String datasetName,
    required String datasetUrl,
    bool useLocalDataset = false,
  }) async {
    try {
      List<Map<String, dynamic>> dataset;
      
      if (useLocalDataset) {
        // Load from local dataset in Firestore
        dataset = await _loadLocalDataset(datasetName);
      } else {
        // Download from external URL
        dataset = await _downloadDataset(datasetUrl);
      }

      // Train sentiment analysis model
      final sentimentResult = await _trainSentimentModel(dataset);
      
      // Train mood prediction model
      final moodResult = await _trainMoodPredictionModel(dataset);
      
      // Save trained models
      await _saveTrainedModels(sentimentResult, moodResult, datasetName);
      
      return {
        'success': true,
        'message': 'Models trained successfully on $datasetName dataset',
        'datasetSize': dataset.length,
        'sentimentModel': sentimentResult,
        'moodModel': moodResult,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error training models: $e',
      };
    }
  }

  // Load local dataset from Firestore
  Future<List<Map<String, dynamic>>> _loadLocalDataset(String datasetName) async {
    try {
      final snapshot = await _firestore
          .collection('datasets')
          .doc(datasetName)
          .collection('entries')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'text': data['text'] ?? '',
          'label': data['label'] ?? '',
          'sentiment': data['sentiment'] ?? '',
          'mood': data['mood'] ?? 3.0,
          'category': data['category'] ?? 'general',
        };
      }).toList();
    } catch (e) {
      // Log error loading local dataset for debugging purposes but avoid print in production
      // print('Error loading local dataset: $e');
      return [];
    }
  }

  // Download dataset from URL
  Future<List<Map<String, dynamic>>> _downloadDataset(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        
        return jsonData.map((item) {
          return {
            'text': item['text'] ?? item['content'] ?? '',
            'label': item['label'] ?? item['sentiment'] ?? '',
            'sentiment': item['sentiment'] ?? item['label'] ?? '',
            'mood': item['mood'] ?? 3.0,
            'category': item['category'] ?? 'general',
          };
        }).toList();
      } else {
        throw Exception('Failed to download dataset: ${response.statusCode}');
      }
    } catch (e) {
      // Log error downloading dataset for debugging purposes but avoid print in production
      // print('Error downloading dataset: $e');
      // Return sample dataset for demonstration
      return getSampleDataset();
    }
  }

  // Get sample mental health dataset for demonstration
  List<Map<String, dynamic>> getSampleDataset() {
    return [
      {
        'text': 'I feel so happy and grateful today, everything is going well',
        'label': 'positive',
        'sentiment': 'positive',
        'mood': 5.0,
        'category': 'happiness'
      },
      {
        'text': 'I am feeling very sad and hopeless, nothing seems to work out',
        'label': 'negative',
        'sentiment': 'negative',
        'mood': 1.0,
        'category': 'depression'
      },
      {
        'text': 'Today was okay, nothing special happened',
        'label': 'neutral',
        'sentiment': 'neutral',
        'mood': 3.0,
        'category': 'neutral'
      },
      {
        'text': 'I am extremely anxious about my upcoming presentation',
        'label': 'negative',
        'sentiment': 'negative',
        'mood': 2.0,
        'category': 'anxiety'
      },
      {
        'text': 'I love spending time with my family, it brings me joy',
        'label': 'positive',
        'sentiment': 'positive',
        'mood': 4.0,
        'category': 'happiness'
      },
      {
        'text': 'I feel overwhelmed by all the responsibilities at work',
        'label': 'negative',
        'sentiment': 'negative',
        'mood': 2.0,
        'category': 'stress'
      },
      {
        'text': 'The sunset today was beautiful, it made me feel peaceful',
        'label': 'positive',
        'sentiment': 'positive',
        'mood': 4.0,
        'category': 'peace'
      },
      {
        'text': 'I am struggling with my mental health lately, feeling down',
        'label': 'negative',
        'sentiment': 'negative',
        'mood': 1.0,
        'category': 'depression'
      },
      {
        'text': 'I am hopeful about the future and excited for new opportunities',
        'label': 'positive',
        'sentiment': 'positive',
        'mood': 4.0,
        'category': 'hope'
      },
      {
        'text': 'I feel angry and frustrated with the current situation',
        'label': 'negative',
        'sentiment': 'negative',
        'mood': 1.0,
        'category': 'anger'
      },
    ];
  }

  // Train sentiment analysis model
  Future<Map<String, dynamic>> _trainSentimentModel(List<Map<String, dynamic>> dataset) async {
    try {
      // Build word frequency maps for each sentiment class
      final Map<String, Map<String, int>> wordCounts = {};
      final Map<String, int> classCounts = {};
      int totalEntries = 0;

      for (var entry in dataset) {
        final text = entry['text'] as String? ?? '';
        final sentiment = entry['sentiment'] as String? ?? 'neutral';
        
        // Initialize class counts
        classCounts[sentiment] = (classCounts[sentiment] ?? 0) + 1;
        totalEntries++;

        // Tokenize and count words
        final words = tokenizeText(text);
        for (var word in words) {
          if (!wordCounts.containsKey(word)) {
            wordCounts[word] = {};
          }
          wordCounts[word]![sentiment] = (wordCounts[word]![sentiment] ?? 0) + 1;
        }
      }

      // Calculate probabilities
      final Map<String, Map<String, double>> wordProbabilities = {};
      for (var word in wordCounts.keys) {
        wordProbabilities[word] = {};
        for (var sentiment in classCounts.keys) {
          final wordCountInClass = wordCounts[word]![sentiment] ?? 0;
          final totalWordsInClass = classCounts[sentiment]!;
          wordProbabilities[word]![sentiment] = wordCountInClass / totalWordsInClass;
        }
      }

      // Calculate class probabilities
      final Map<String, double> classProbabilities = {};
      for (var entry in classCounts.entries) {
        classProbabilities[entry.key] = entry.value / totalEntries;
      }

      return {
        'success': true,
        'wordProbabilities': wordProbabilities,
        'classProbabilities': classProbabilities,
        'vocabularySize': wordCounts.length,
        'trainingDataSize': dataset.length,
      };
    } catch (e) {
      // Log error training sentiment model for debugging purposes but avoid print in production
      // print('Error training sentiment model: $e');
      return {
        'success': false,
        'message': 'Error training sentiment model: $e',
      };
    }
  }

  // Train mood prediction model
  Future<Map<String, dynamic>> _trainMoodPredictionModel(List<Map<String, dynamic>> dataset) async {
    try {
      // Simple linear regression approach
      final features = <List<double>>[];
      final targets = <double>[];

      for (var entry in dataset) {
        final text = entry['text'] as String? ?? '';
        final mood = entry['mood'] as double? ?? 3.0;
        
        // Extract features from text
        final featureVector = extractFeatures(text, dataset);
        features.add(featureVector);
        targets.add(mood);
      }

      // Calculate regression coefficients using least squares method
      final coefficients = _calculateLinearRegressionCoefficients(features, targets);

      return {
        'success': true,
        'coefficients': coefficients,
        'featureCount': features.first.length,
        'trainingDataSize': features.length,
      };
    } catch (e) {
      // Log error training mood prediction model for debugging purposes but avoid print in production
      // print('Error training mood prediction model: $e');
      return {
        'success': false,
        'message': 'Error training mood prediction model: $e',
      };
    }
  }

  // Extract features from text
  List<double> extractFeatures(String text, List<Map<String, dynamic>> dataset) {
    final words = tokenizeText(text);
    
    // Calculate various text features
    final positiveWords = getPositiveWords();
    final negativeWords = getNegativeWords();
    
    int positiveCount = 0;
    int negativeCount = 0;
    
    for (var word in words) {
      if (positiveWords.contains(word)) positiveCount++;
      if (negativeWords.contains(word)) negativeCount++;
    }
    
    // Normalize by text length
    final textLength = words.length.toDouble();
    final positiveRatio = textLength > 0 ? positiveCount / textLength : 0;
    final negativeRatio = textLength > 0 ? negativeCount / textLength : 0;
    
    // Additional features
    final exclamationCount = (text.split('!').length - 1).toDouble();
    final questionCount = (text.split('?').length - 1).toDouble();
    final capitalCount = text.split('').where((char) => char == char.toUpperCase() && char.toLowerCase() != char).length;
    final capitalRatio = text.isNotEmpty ? capitalCount / text.length : 0.0;
    
    return [
      positiveRatio.toDouble(),
      negativeRatio.toDouble(),
      exclamationCount.toDouble(),
      questionCount.toDouble(),
      capitalRatio.toDouble(),
      textLength.toDouble(),
    ];
  }

  // Calculate linear regression coefficients
  List<double> _calculateLinearRegressionCoefficients(List<List<double>> features, List<double> targets) {
    try {
      // This is a simplified implementation
      // In a real scenario, you'd use proper matrix operations
      if (features.isEmpty || targets.isEmpty) return [];

      // Calculate means
      final featureMeans = <double>[];
      for (int i = 0; i < features.first.length; i++) {
        double sum = 0;
        for (var feature in features) {
          sum += feature[i];
        }
        featureMeans.add(sum / features.length);
      }

      final targetMean = targets.reduce((a, b) => a + b) / targets.length;

      // Calculate coefficients using least squares method
      final coefficients = <double>[];
      for (int i = 0; i < features.first.length; i++) {
        double numerator = 0;
        double denominator = 0;

        for (int j = 0; j < features.length; j++) {
          final xDiff = features[j][i] - featureMeans[i];
          final yDiff = targets[j] - targetMean;
          numerator += xDiff * yDiff;
          denominator += xDiff * xDiff;
        }

        coefficients.add(denominator != 0 ? numerator / denominator : 0);
      }

      return coefficients;
    } catch (e) {
      // Log error calculating regression coefficients for debugging purposes but avoid print in production
      // print('Error calculating regression coefficients: $e');
      return [];
    }
  }

  // Save trained models to Firestore
  Future<void> _saveTrainedModels(
    Map<String, dynamic> sentimentResult,
    Map<String, dynamic> moodResult,
    String datasetName,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Save sentiment model
      if (sentimentResult['success'] == true) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('models')
            .doc('sentiment_model')
            .set({
          'wordProbabilities': sentimentResult['wordProbabilities'],
          'classProbabilities': sentimentResult['classProbabilities'],
          'vocabularySize': sentimentResult['vocabularySize'],
          'trainingDataSize': sentimentResult['trainingDataSize'],
          'datasetName': datasetName,
          'trainingDate': DateTime.now().toIso8601String(),
        });
      }

      // Save mood prediction model
      if (moodResult['success'] == true) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('models')
            .doc('mood_prediction_model')
            .set({
          'coefficients': moodResult['coefficients'],
          'featureCount': moodResult['featureCount'],
          'trainingDataSize': moodResult['trainingDataSize'],
          'datasetName': datasetName,
          'trainingDate': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      // Log error saving trained models for debugging purposes but avoid print in production
      // print('Error saving trained models: $e');
    }
  }

  // Tokenize text into words
  List<String> tokenizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ') // Remove punctuation
        .split(RegExp(r'\s+')) // Split by whitespace
        .where((word) => word.length > 2) // Filter short words
        .map((word) => word.trim())
        .toList();
  }

  // Get positive words for feature extraction
  List<String> getPositiveWords() {
    return [
      'happy', 'joy', 'love', 'wonderful', 'amazing', 'great', 'fantastic',
      'excellent', 'good', 'great', 'perfect', 'beautiful', 'blessed', 'grateful',
      'thankful', 'blessed', 'peaceful', 'calm', 'relaxed', 'hopeful',
      'optimistic', 'confident', 'proud', 'excited', 'delighted', 'pleased',
      'satisfied', 'content', 'cheerful', 'upbeat', 'positive', 'encouraged'
    ];
  }

  // Get negative words for feature extraction
  List<String> getNegativeWords() {
    return [
      'sad', 'angry', 'frustrated', 'anxious', 'worried', 'stressed', 'upset',
      'depressed', 'hopeless', 'lonely', 'scared', 'fearful', 'nervous', 'tense',
      'irritated', 'annoyed', 'disappointed', 'hurt', 'rejected', 'ashamed',
      'guilty', 'embarrassed', 'overwhelmed', 'exhausted', 'tired', 'drained',
      'miserable', 'hateful', 'negative', 'pessimistic', 'concerned'
    ];
  }

  // Get available datasets
  Map<String, String> getAvailableDatasets() {
    return mentalHealthDatasets;
  }

  // Predict sentiment using trained model
  Future<Map<String, dynamic>> predictSentiment(String text) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return _ruleBasedSentimentAnalysis(text);

      // Load trained model
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('models')
          .doc('sentiment_model')
          .get();

      if (!doc.exists) {
        return _ruleBasedSentimentAnalysis(text);
      }

      final data = doc.data()!;
      final wordProbabilities = data['wordProbabilities'] as Map<String, dynamic>?;
      final classProbabilities = data['classProbabilities'] as Map<String, dynamic>?;
      
      if (wordProbabilities == null || classProbabilities == null) {
        return _ruleBasedSentimentAnalysis(text);
      }

      // Apply Naive Bayes classification
      final words = tokenizeText(text);
      final classScores = <String, double>{};

      // Initialize scores with class probabilities
      for (var entry in classProbabilities.entries) {
        classScores[entry.key] = ln(entry.value.toDouble());
      }

      // Update scores based on word probabilities
      for (var word in words) {
        if (wordProbabilities.containsKey(word)) {
          final wordProbs = wordProbabilities[word] as Map<String, dynamic>;
          for (var entry in wordProbs.entries) {
            final sentiment = entry.key;
            final prob = entry.value.toDouble();
            classScores[sentiment] = (classScores[sentiment] ?? 0) + ln(prob + 0.0001); // Add small value to avoid log(0)
          }
        }
      }

      // Find class with highest score
      String predictedSentiment = 'neutral';
      double maxScore = double.negativeInfinity;
      for (var entry in classScores.entries) {
        if (entry.value > maxScore) {
          maxScore = entry.value;
          predictedSentiment = entry.key;
        }
      }

      return {
        'sentiment': predictedSentiment,
        'confidence': maxScore > 0 ? maxScore / (maxScore + 1) : 0.5,
        'scores': classScores,
      };
    } catch (e) {
      // Log error predicting sentiment for debugging purposes but avoid print in production
      // print('Error predicting sentiment: $e');
      return _ruleBasedSentimentAnalysis(text);
    }
  }

  // Predict mood using trained model
  Future<double> predictMood(String text) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 3.0; // Neutral mood

      // Load trained model
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('models')
          .doc('mood_prediction_model')
          .get();

      if (!doc.exists) {
        return 3.0;
      }

      final data = doc.data()!;
      final coefficients = (data['coefficients'] as List<dynamic>?)
          ?.map((e) => e.toDouble())
          .toList();
      
      if (coefficients == null || coefficients.isEmpty) {
        return 3.0;
      }

      // Extract features from text
      final features = extractFeatures(text, []); // Empty dataset for prediction
      
      // Calculate predicted mood
      double predictedMood = 3.0; // Bias term
      for (int i = 0; i < coefficients.length && i < features.length; i++) {
        predictedMood += coefficients[i] * features[i];
      }

      // Clamp to valid range (1-5)
      return predictedMood.clamp(1.0, 5.0);
    } catch (e) {
      // Log error predicting mood for debugging purposes but avoid print in production
      // print('Error predicting mood: $e');
      return 3.0;
    }
  }

  // Rule-based sentiment analysis as fallback
  Map<String, dynamic> _ruleBasedSentimentAnalysis(String text) {
    final positiveWords = getPositiveWords();
    final negativeWords = getNegativeWords();

    final words = tokenizeText(text);
    int positiveCount = 0;
    int negativeCount = 0;

    for (final word in words) {
      if (positiveWords.contains(word)) {
        positiveCount++;
      } else if (negativeWords.contains(word)) {
        negativeCount++;
      }
    }

    String sentiment;
    if (positiveCount > negativeCount) {
      sentiment = 'positive';
    } else if (negativeCount > positiveCount) {
      sentiment = 'negative';
    } else {
      sentiment = 'neutral';
    }

    return {
      'sentiment': sentiment,
      'positiveCount': positiveCount,
      'negativeCount': negativeCount,
      'confidence': 0.5,
    };
  }
}

// Helper function for natural logarithm
double ln(double value) {
  return value <= 0 ? -1000 : math.log(value);
}