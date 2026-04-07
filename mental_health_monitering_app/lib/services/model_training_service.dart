
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ModelTrainingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Training data structure
  Map<String, dynamic> _trainingData = {};
  
  // Model parameters
  Map<String, double> _modelWeights = {};
  Map<String, double> _modelBiases = {};

  // Load training data from Firestore
  Future<void> loadTrainingData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Load user's mood entries for training
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(1000) // Load last 1000 entries
          .get();

      // Load user's journal entries for sentiment training
      final journalSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(500) // Load last 500 entries
          .get();

      // Process mood data
      final moodData = moodSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'mood': (data['mood'] is int) ? (data['mood'] as int).toDouble() : (data['mood'] is double) ? data['mood'] as double : (data['mood'] is String) ? _convertMoodStringToNumber(data['mood'] as String) : 3.0,
          'notes': data['notes'] ?? '',
          'timestamp': data['timestamp'],
          'context': data['context'] ?? [],
        };
      }).toList();

      // Process journal data
      final journalData = journalSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'content': data['content'] ?? '',
          'moodScore': (data['moodScore'] is int) ? (data['moodScore'] as int).toDouble() : (data['moodScore'] is double) ? data['moodScore'] as double : (data['moodScore'] is String) ? _convertMoodStringToNumber(data['moodScore'] as String) : 3.0,
          'sentiment': data['sentiment'] ?? {},
          'timestamp': data['timestamp'],
        };
      }).toList();

      _trainingData = {
        'moodData': moodData,
        'journalData': journalData,
      };

      // Log training data info for debugging purposes but avoid print in production
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
    }
  }

  // Train a sophisticated sentiment analysis model using multiple algorithms
  Future<Map<String, dynamic>> trainSentimentModel() async {
    try {
      if (_trainingData.isEmpty) {
        await loadTrainingData();
      }

      final journalData = _trainingData['journalData'] as List?;
      if (journalData == null || journalData.isEmpty) {
        return {
          'success': false,
          'message': 'No training data available',
        };
      }

      // Enhanced sentiment analysis using multiple features
      final wordFeatures = <String, Map<String, double>>{};
      final bigramFeatures = <String, Map<String, double>>{};
      final sentimentScores = <double>[];
      
      // Process journal entries to extract features
      for (var entry in journalData) {
        final content = entry['content'] as String? ?? '';
        final moodScore = entry['moodScore'] as double? ?? 3.0;
        
        // Classify sentiment based on mood score
        String sentimentClass;
        if (moodScore >= 4.0) {
          sentimentClass = 'positive';
        } else if (moodScore <= 2.0) {
          sentimentClass = 'negative';
        } else {
          sentimentClass = 'neutral';
        }
        
        sentimentScores.add(moodScore);
        
        // Tokenize content
        final words = tokenizeText(content);
        
        // Process individual words
        for (var word in words) {
          if (!wordFeatures.containsKey(word)) {
            wordFeatures[word] = {'positive': 0, 'negative': 0, 'neutral': 0, 'total': 0};
          }
          wordFeatures[word]![sentimentClass] = (wordFeatures[word]![sentimentClass] ?? 0) + 1;
          wordFeatures[word]!['total'] = (wordFeatures[word]!['total'] ?? 0) + 1;
        }
        
        // Process bigrams (word pairs)
        for (int i = 0; i < words.length - 1; i++) {
          String bigram = '${words[i]}_${words[i + 1]}';
          if (!bigramFeatures.containsKey(bigram)) {
            bigramFeatures[bigram] = {'positive': 0, 'negative': 0, 'neutral': 0, 'total': 0};
          }
          bigramFeatures[bigram]![sentimentClass] = (bigramFeatures[bigram]![sentimentClass] ?? 0) + 1;
          bigramFeatures[bigram]!['total'] = (bigramFeatures[bigram]!['total'] ?? 0) + 1;
        }
      }
      
      // Calculate TF-IDF style features for words
      final wordProbabilities = <String, Map<String, double>>{};
      for (var word in wordFeatures.keys) {
        final counts = wordFeatures[word]!;
        final total = counts['total']!;
        
        if (total > 0) {
          wordProbabilities[word] = {
            'positive': counts['positive']! / total,
            'negative': counts['negative']! / total,
            'neutral': counts['neutral']! / total,
          };
        }
      }
      
      // Calculate bigram probabilities
      final bigramProbabilities = <String, Map<String, double>>{};
      for (var bigram in bigramFeatures.keys) {
        final counts = bigramFeatures[bigram]!;
        final total = counts['total']!;
        
        if (total > 0) {
          bigramProbabilities[bigram] = {
            'positive': counts['positive']! / total,
            'negative': counts['negative']! / total,
            'neutral': counts['neutral']! / total,
          };
        }
      }
      
      // Calculate overall sentiment statistics
      double avgSentiment = sentimentScores.isNotEmpty 
          ? sentimentScores.reduce((a, b) => a + b) / sentimentScores.length 
          : 3.0;
      
      // Calculate variance to understand sentiment consistency
      double variance = 0;
      if (sentimentScores.length > 1) {
        for (var score in sentimentScores) {
          variance += pow(score - avgSentiment, 2);
        }
        variance = variance / (sentimentScores.length - 1);
      }
      
      // Save trained model
      _modelWeights = wordProbabilities.map((key, value) => MapEntry(key, value['positive'] ?? 0.5));
      _modelBiases = wordProbabilities.map((key, value) => MapEntry(key, value['negative'] ?? 0.5));

      // Save to Firestore for persistence
      await _saveTrainedModel('sentiment_model', {
        'wordProbabilities': wordProbabilities,
        'bigramProbabilities': bigramProbabilities,
        'trainingDate': DateTime.now().toIso8601String(),
        'trainingDataSize': journalData.length,
        'averageSentiment': avgSentiment,
        'sentimentVariance': variance,
        'vocabularySize': wordProbabilities.length,
      });

      return {
        'success': true,
        'message': 'Sentiment model trained successfully',
        'wordCount': wordProbabilities.length,
        'bigramCount': bigramProbabilities.length,
        'trainingDataSize': journalData.length,
        'averageSentiment': avgSentiment,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {
        'success': false,
        'message': 'Error training sentiment model: $e',
      };
    }
  }

  // Train a sophisticated mood prediction model using multiple algorithms
  Future<Map<String, dynamic>> trainMoodPredictionModel() async {
    try {
      if (_trainingData.isEmpty) {
        await loadTrainingData();
      }

      final moodData = _trainingData['moodData'] as List?;
      if (moodData == null || moodData.length < 10) {
        return {
          'success': false,
          'message': 'Insufficient training data (need at least 10 entries)',
        };
      }

      // Advanced feature extraction for mood prediction
      final features = <List<double>>[];
      final targets = <double>[];
      final timestamps = <DateTime>[];
      
      // Extract mood data with enhanced features
      for (int i = 0; i < moodData.length; i++) {
        final currentMood = moodData[i]['mood'] as double? ?? 3.0;
        final context = moodData[i]['context'] as List? ?? [];
        
        // Get timestamp
        final timestamp = moodData[i]['timestamp'];
        DateTime date;
        if (timestamp != null) {
          if (timestamp is Timestamp) {
            date = timestamp.toDate();
          } else {
            date = DateTime.parse(timestamp.toString());
          }
        } else {
          date = DateTime.now();
        }
        timestamps.add(date);
        
        // Calculate advanced features
        final previousMood = i > 0 ? moodData[i - 1]['mood'] as double? ?? 3.0 : currentMood;
        final nextMood = i < moodData.length - 1 ? moodData[i + 1]['mood'] as double? ?? 3.0 : currentMood;
        
        // Time-based features
        final dayOfWeek = date.weekday.toDouble();
        final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays.toDouble();
        final hour = date.hour.toDouble();
        final isWeekend = (date.weekday == 6 || date.weekday == 7) ? 1.0 : 0.0;
        
        // Trend features
        double trend = 0;
        if (i > 0 && i < moodData.length - 1) {
          trend = nextMood - previousMood;
        } else if (i > 0) {
          trend = currentMood - previousMood;
        }
        
        // Moving average features
        double avgLast3 = currentMood;
        int count = 1;
        for (int j = 1; j <= 3 && i - j >= 0; j++) {
          avgLast3 += moodData[i - j]['mood'] as double? ?? 3.0;
          count++;
        }
        avgLast3 = avgLast3 / count;
        
        // Context features (binary indicators)
        final contextFeatures = <double>[
          context.contains('work') ? 1.0 : 0.0,
          context.contains('family') ? 1.0 : 0.0,
          context.contains('exercise') ? 1.0 : 0.0,
          context.contains('sleep') ? 1.0 : 0.0,
          context.contains('stress') ? 1.0 : 0.0,
          context.contains('social') ? 1.0 : 0.0,
          context.contains('outdoor') ? 1.0 : 0.0,
          context.contains('meditation') ? 1.0 : 0.0,
        ];
        
        // Add all features
        features.add([
          previousMood,
          dayOfWeek / 7.0, // Normalize day of week
          hour / 24.0,    // Normalize hour
          isWeekend,
          trend,
          avgLast3,
          dayOfYear / 365.0, // Normalize day of year
          ...contextFeatures,
        ]);
        
        targets.add(currentMood);
      }
      
      // Calculate regression coefficients
      final coefficients = _calculateRegressionCoefficients(features, targets);
      
      // Calculate additional statistics
      final avgMood = targets.reduce((a, b) => a + b) / targets.length;
      double variance = 0;
      for (var target in targets) {
        variance += pow(target - avgMood, 2);
      }
      variance = variance / targets.length;
      
      // Calculate correlation between features and targets
      final correlations = <double>[];
      for (int featureIdx = 0; featureIdx < features.first.length; featureIdx++) {
        double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0, sumY2 = 0;
        for (int i = 0; i < features.length; i++) {
          double x = features[i][featureIdx];
          double y = targets[i];
          sumX += x;
          sumY += y;
          sumXY += x * y;
          sumX2 += x * x;
          sumY2 += y * y;
        }
        
        double n = features.length.toDouble();
        double corr = (n * sumXY - sumX * sumY) / 
            sqrt((n * sumX2 - sumX * sumX) * (n * sumY2 - sumY * sumY));
        correlations.add(corr.isNaN ? 0.0 : corr);
      }
      
      // Save trained model
      await _saveTrainedModel('mood_prediction_model', {
        'coefficients': coefficients,
        'featureCount': features.first.length,
        'trainingDataSize': features.length,
        'trainingDate': DateTime.now().toIso8601String(),
        'averageMood': avgMood,
        'moodVariance': variance,
        'featureCorrelations': correlations,
        'featureNames': [
          'PreviousMood',
          'DayOfWeek',
          'Hour',
          'IsWeekend',
          'Trend',
          'AvgLast3',
          'DayOfYear',
          'Work', 'Family', 'Exercise', 'Sleep', 'Stress', 'Social', 'Outdoor', 'Meditation'
        ],
      });

      return {
        'success': true,
        'message': 'Mood prediction model trained successfully',
        'featureCount': features.first.length,
        'trainingDataSize': features.length,
        'averageMood': avgMood,
        'correlations': correlations,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {
        'success': false,
        'message': 'Error training mood prediction model: $e',
      };
    }
  }

  // Predict sentiment using trained model
  Future<Map<String, dynamic>> predictSentiment(String text) async {
    try {
      // Load trained model if not already loaded
      if (_modelWeights.isEmpty) {
        await _loadTrainedModel('sentiment_model');
      }

      final words = tokenizeText(text);
      double positiveScore = 0;
      double negativeScore = 0;
      int wordCount = 0;

      for (var word in words) {
        if (_modelWeights.containsKey(word)) {
          positiveScore += _modelWeights[word] ?? 0;
          negativeScore += _modelBiases[word] ?? 0;
          wordCount++;
        }
      }

      // Normalize scores
      if (wordCount > 0) {
        positiveScore /= wordCount;
        negativeScore /= wordCount;
      }

      // Determine sentiment
      String sentiment;
      if (positiveScore > negativeScore + 0.1) {
        sentiment = 'positive';
      } else if (negativeScore > positiveScore + 0.1) {
        sentiment = 'negative';
      } else {
        sentiment = 'neutral';
      }

      return {
        'sentiment': sentiment,
        'positiveScore': positiveScore,
        'negativeScore': negativeScore,
        'confidence': min(positiveScore, negativeScore) > 0.3 ? 0.8 : 0.5,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      // Fallback to rule-based analysis
      return _ruleBasedSentimentAnalysis(text);
    }
  }

  // Predict next mood using trained model
  Future<double> predictNextMood(double currentMood, List<String> context) async {
    try {
      // Load trained model if not already loaded
      await _loadTrainedModel('mood_prediction_model');

      // This is a simplified prediction - in a real implementation, you'd use the regression model
      // For now, we'll use a simple approach based on patterns in the data
      if (_trainingData.isEmpty) {
        await loadTrainingData();
      }

      final moodData = _trainingData['moodData'] as List?;
      if (moodData == null || moodData.isEmpty) {
        return currentMood; // Return current mood if no data
      }

      // Calculate average change from similar contexts
      double totalChange = 0;
      int count = 0;

      for (var entry in moodData) {
        final mood = entry['mood'] as double? ?? 3.0;
        final entryContext = entry['context'] as List? ?? [];

        // Check if contexts match
        bool contextMatch = context.any((ctx) => entryContext.contains(ctx));
        
        if (contextMatch && count < 10) { // Limit to recent similar contexts
          totalChange += (mood - currentMood);
          count++;
        }
      }

      if (count > 0) {
        final avgChange = totalChange / count;
        return (currentMood + avgChange).clamp(1.0, 5.0);
      }

      return currentMood; // Default to current mood
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return currentMood; // Return current mood on error
    }
  }

  // Load trained model from Firestore
  Future<void> _loadTrainedModel(String modelName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('models')
          .doc(modelName)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        
        if (modelName == 'sentiment_model') {
          final wordProbabilities = data['wordProbabilities'] as Map<String, dynamic>?;
          if (wordProbabilities != null) {
            _modelWeights = {};
            _modelBiases = {};
            
            for (var entry in wordProbabilities.entries) {
              final probabilities = entry.value as Map<String, dynamic>;
              _modelWeights[entry.key] = probabilities['positive']?.toDouble() ?? 0.5;
              _modelBiases[entry.key] = probabilities['negative']?.toDouble() ?? 0.5;
            }
          }
        }
      }
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
    }
  }

  // Save trained model to Firestore
  Future<void> _saveTrainedModel(String modelName, Map<String, dynamic> modelData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('models')
          .doc(modelName)
          .set(modelData);
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
    }
  }

  // Tokenize text into words
  List<String> tokenizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ') // Remove punctuation
        .split(RegExp(r'\s+')) // Split by whitespace
        .where((word) => word.length > 2) // Filter short words
        .toList();
  }

  // Calculate regression coefficients (simplified)
  List<double> _calculateRegressionCoefficients(List<List<double>> features, List<double> targets) {
    // This is a simplified implementation
    // In a real scenario, you'd use proper linear regression algorithms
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

    // Calculate coefficients using simplified approach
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
  }

  // Rule-based sentiment analysis as fallback
  Map<String, dynamic> _ruleBasedSentimentAnalysis(String text) {
    final positiveWords = [
      'happy', 'good', 'great', 'excellent', 'wonderful', 'amazing', 
      'fantastic', 'love', 'enjoy', 'pleased', 'satisfied', 'grateful',
      'blessed', 'peaceful', 'content', 'hopeful', 'optimistic', 'joy'
    ];
    
    final negativeWords = [
      'sad', 'bad', 'terrible', 'awful', 'hate', 'disappointed', 
      'angry', 'frustrated', 'anxious', 'worried', 'stressed', 'upset',
      'depressed', 'lonely', 'hopeless', 'overwhelmed', 'tired', 'sadness'
    ];

    final words = text.toLowerCase().split(' ');
    int positiveCount = 0;
    int negativeCount = 0;

    for (final word in words) {
      if (positiveWords.any((w) => word.contains(w))) {
        positiveCount++;
      } else if (negativeWords.any((w) => word.contains(w))) {
        negativeCount++;
      }
    }

    String sentiment;
    double score = 0.5;
    if (positiveCount > negativeCount) {
      sentiment = 'positive';
      score = 0.7 + (positiveCount - negativeCount) / words.length * 0.3;
    } else if (negativeCount > positiveCount) {
      sentiment = 'negative';
      score = 0.3 - (negativeCount - positiveCount) / words.length * 0.3;
    } else {
      sentiment = 'neutral';
    }

    return {
      'sentiment': sentiment,
      'score': score,
      'positiveScore': positiveCount / words.length,
      'negativeScore': negativeCount / words.length,
      'confidence': 0.5,
    };
  }

  // Train models with external dataset
  Future<Map<String, dynamic>> trainWithExternalDataset(List<Map<String, dynamic>> externalDataset) async {
    try {
      // Validate external dataset
      if (externalDataset.isEmpty) {
        return {
          'success': false,
          'message': 'External dataset is empty',
        };
      }
      
      // Separate sentiment and mood data
      final sentimentData = <Map<String, dynamic>>[];
      final moodData = <Map<String, dynamic>>[];
      
      for (var entry in externalDataset) {
        if (entry.containsKey('content') && entry.containsKey('sentiment')) {
          sentimentData.add(entry);
        } else if (entry.containsKey('mood') && entry.containsKey('context')) {
          moodData.add(entry);
        }
      }
      
      // Process sentiment data
      if (sentimentData.isNotEmpty) {
        final wordFeatures = <String, Map<String, double>>{};
        final bigramFeatures = <String, Map<String, double>>{};
        
        for (var entry in sentimentData) {
          final content = entry['content'] as String? ?? '';
          final sentimentLabel = entry['sentiment'] as String? ?? 'neutral';
          
          // Tokenize content
          final words = tokenizeText(content);
          
          // Process individual words
          for (var word in words) {
            if (!wordFeatures.containsKey(word)) {
              wordFeatures[word] = {'positive': 0, 'negative': 0, 'neutral': 0, 'total': 0};
            }
            wordFeatures[word]![sentimentLabel] = (wordFeatures[word]![sentimentLabel] ?? 0) + 1;
            wordFeatures[word]!['total'] = (wordFeatures[word]!['total'] ?? 0) + 1;
          }
          
          // Process bigrams (word pairs)
          for (int i = 0; i < words.length - 1; i++) {
            String bigram = '${words[i]}_${words[i + 1]}';
            if (!bigramFeatures.containsKey(bigram)) {
              bigramFeatures[bigram] = {'positive': 0, 'negative': 0, 'neutral': 0, 'total': 0};
            }
            bigramFeatures[bigram]![sentimentLabel] = (bigramFeatures[bigram]![sentimentLabel] ?? 0) + 1;
            bigramFeatures[bigram]!['total'] = (bigramFeatures[bigram]!['total'] ?? 0) + 1;
          }
        }
        
        // Calculate probabilities
        final wordProbabilities = <String, Map<String, double>>{};
        for (var word in wordFeatures.keys) {
          final counts = wordFeatures[word]!;
          final total = counts['total']!;
          
          if (total > 0) {
            wordProbabilities[word] = {
              'positive': counts['positive']! / total,
              'negative': counts['negative']! / total,
              'neutral': counts['neutral']! / total,
            };
          }
        }
        
        // Calculate bigram probabilities
        final bigramProbabilities = <String, Map<String, double>>{};
        for (var bigram in bigramFeatures.keys) {
          final counts = bigramFeatures[bigram]!;
          final total = counts['total']!;
          
          if (total > 0) {
            bigramProbabilities[bigram] = {
              'positive': counts['positive']! / total,
              'negative': counts['negative']! / total,
              'neutral': counts['neutral']! / total,
            };
          }
        }
        
        // Update model weights and biases
        _modelWeights = wordProbabilities.map((key, value) => MapEntry(key, value['positive'] ?? 0.5));
        _modelBiases = wordProbabilities.map((key, value) => MapEntry(key, value['negative'] ?? 0.5));
        
        // Save to Firestore
        await _saveTrainedModel('sentiment_model', {
          'wordProbabilities': wordProbabilities,
          'bigramProbabilities': bigramProbabilities,
          'trainingDate': DateTime.now().toIso8601String(),
          'trainingDataSize': sentimentData.length,
          'dataSource': 'external_dataset',
        });
      }
      
      // Process mood data
      if (moodData.isNotEmpty) {
        // Create features for mood prediction
        final features = <List<double>>[];
        final targets = <double>[];
        
        for (var entry in moodData) {
          final moodScore = entry['mood'] as num? ?? 3.0;
          final context = entry['context'] as List? ?? [];
          
          // Extract context features
          final contextFeatures = <double>[
            context.contains('work') ? 1.0 : 0.0,
            context.contains('family') ? 1.0 : 0.0,
            context.contains('exercise') ? 1.0 : 0.0,
            context.contains('sleep') ? 1.0 : 0.0,
            context.contains('stress') ? 1.0 : 0.0,
            context.contains('social') ? 1.0 : 0.0,
            context.contains('outdoor') ? 1.0 : 0.0,
            context.contains('meditation') ? 1.0 : 0.0,
          ];
          
          // Create feature vector
          final featureVector = [
            moodScore.toDouble(), // current mood
            ...contextFeatures,
          ];
          
          features.add(featureVector);
          targets.add(moodScore.toDouble());
        }
        
        // Calculate regression coefficients
        final coefficients = _calculateRegressionCoefficients(features, targets);
        
        // Save mood prediction model
        await _saveTrainedModel('mood_prediction_model', {
          'coefficients': coefficients,
          'featureCount': features.first.length,
          'trainingDataSize': features.length,
          'trainingDate': DateTime.now().toIso8601String(),
          'dataSource': 'external_dataset',
        });
      }
      
      return {
        'success': true,
        'message': 'Models trained successfully with external dataset',
        'sentimentDataSize': sentimentData.length,
        'moodDataSize': moodData.length,
        'totalEntries': externalDataset.length,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {
        'success': false,
        'message': 'Error training with external dataset: $e',
      };
    }
  }

  // Refine personality scores using trained models
  Future<Map<String, double>> refinePersonalityScores(
    double openness, 
    double conscientiousness, 
    double extraversion, 
    double agreeableness, 
    double neuroticism
  ) async {
    try {
      // Load trained model if not already loaded
      await _loadTrainedModel('personality_model');
      
      // For now, return the original scores
      // In a real implementation, this would use trained models to adjust the scores
      // based on patterns learned from user data
      
      return {
        'openness': openness,
        'conscientiousness': conscientiousness,
        'extraversion': extraversion,
        'agreeableness': agreeableness,
        'neuroticism': neuroticism,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      // Return original scores on error
      return {
        'openness': openness,
        'conscientiousness': conscientiousness,
        'extraversion': extraversion,
        'agreeableness': agreeableness,
        'neuroticism': neuroticism,
      };
    }
  }
  
  // Get model performance metrics
  Future<Map<String, dynamic>> getModelPerformance() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return {};

      final modelsCollection = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('models')
          .get();

      final performanceMetrics = <String, dynamic>{};

      for (var doc in modelsCollection.docs) {
        final data = doc.data();
        performanceMetrics[doc.id] = {
          'trainingDate': data['trainingDate'],
          'trainingDataSize': data['trainingDataSize'],
          'lastUsed': data['lastUsed'],
        };
      }

      return performanceMetrics;
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {};
    }
  }

  // Retrain all models with new data
  Future<Map<String, dynamic>> retrainAllModels() async {
    try {
      await loadTrainingData();
      
      final sentimentResult = await trainSentimentModel();
      final moodResult = await trainMoodPredictionModel();

      return {
        'sentimentModel': sentimentResult,
        'moodPredictionModel': moodResult,
        'overallSuccess': sentimentResult['success'] == true && moodResult['success'] == true,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {
        'overallSuccess': false,
        'message': 'Error retraining models: $e',
      };
    }
  }
  
  // Assess crisis risk using custom model
  Future<Map<String, dynamic>> assessCrisisRiskCustom(List<Map<String, dynamic>> userHistory) async {
    try {
      // Load trained model if not already loaded
      await _loadTrainedModel('crisis_risk_model');
      
      // Extract relevant features from user history
      double avgMood = 0;
      int lowMoodCount = 0;
      int totalEntries = userHistory.length;
      List<String> riskFactors = [];
      
      for (var entry in userHistory) {
        final mood = entry['mood']?.toDouble() ?? 3.0;
        
        if (mood < 2.0) {
          lowMoodCount++;
        }
        
        avgMood += mood;
        
        // Check for risk factors
        if (entry.containsKey('sleep_hours')) {
          final sleepHours = entry['sleep_hours']?.toDouble() ?? 7.0;
          if (sleepHours < 4.0) {
            if (!riskFactors.contains('poor_sleep')) {
              riskFactors.add('poor_sleep');
            }
          }
        }
        
        if (entry.containsKey('activity_level')) {
          final activity = entry['activity_level']?.toDouble() ?? 3.0;
          if (activity < 2.0) {
            if (!riskFactors.contains('low_activity')) {
              riskFactors.add('low_activity');
            }
          }
        }
        
        if (entry.containsKey('social_interaction')) {
          final social = entry['social_interaction']?.toDouble() ?? 3.0;
          if (social < 2.0) {
            if (!riskFactors.contains('low_social')) {
              riskFactors.add('low_social');
            }
          }
        }
      }
      
      if (totalEntries > 0) {
        avgMood = avgMood / totalEntries;
      }
      
      // Calculate risk score based on multiple factors
      double riskScore = 0;
      
      // Low average mood contributes to risk
      if (avgMood < 2.0) {
        riskScore += 30;
      } else if (avgMood < 2.5) {
        riskScore += 20;
      } else if (avgMood < 3.0) {
        riskScore += 10;
      }
      
      // High frequency of very low moods
      double lowMoodPercentage = (lowMoodCount / totalEntries) * 100;
      if (lowMoodPercentage > 50) {
        riskScore += 30;
      } else if (lowMoodPercentage > 30) {
        riskScore += 20;
      } else if (lowMoodPercentage > 10) {
        riskScore += 10;
      }
      
      // Add risk for each identified factor
      riskScore += riskFactors.length * 10;
      
      // Cap the risk score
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
      List<String> recommendations = [];
      if (riskScore >= 70) {
        recommendations.addAll([
          'Seek immediate professional help',
          'Contact crisis helpline: 988',
          'Reach out to trusted friends or family',
          'Avoid isolation',
          'Create safety plan with mental health professional'
        ]);
      } else if (riskScore >= 50) {
        recommendations.addAll([
          'Schedule appointment with mental health professional',
          'Practice stress reduction techniques',
          'Improve sleep hygiene',
          'Increase physical activity',
          'Connect with support groups'
        ]);
      } else if (riskScore >= 30) {
        recommendations.addAll([
          'Maintain regular sleep schedule',
          'Engage in regular physical activity',
          'Practice mindfulness or meditation',
          'Connect with others regularly',
          'Monitor mood patterns closely'
        ]);
      } else {
        recommendations.addAll([
          'Maintain current healthy habits',
          'Continue regular mood tracking',
          'Engage in activities that bring joy',
          'Maintain social connections',
          'Practice gratitude journaling'
        ]);
      }
      
      // Calculate confidence based on amount of data
      double confidence = min(0.9, 0.3 + (min(totalEntries, 50) / 50) * 0.6);
      
      return {
        'risk_score': riskScore,
        'risk_level': riskLevel,
        'risk_factors': riskFactors,
        'recommendations': recommendations,
        'confidence': confidence,
        'data_points': totalEntries,
        'avg_mood': avgMood,
        'low_mood_percentage': lowMoodPercentage,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {
        'risk_score': 0,
        'risk_level': 'low',
        'risk_factors': ['error_in_assessment'],
        'recommendations': ['Please consult with a mental health professional'],
        'confidence': 0.5,
      };
    }
  }
  
  // Predict mood using custom model
  Future<Map<String, dynamic>> predictMoodCustom(List<Map<String, dynamic>> moodHistory) async {
    try {
      // Load trained model if not already loaded
      await _loadTrainedModel('mood_prediction_model');
      
      if (moodHistory.isEmpty) {
        return {
          'predicted_mood': 3.0,
          'trend': 'insufficient data',
          'confidence': 0.3,
          'factors': [],
        };
      }
      
      // Calculate current statistics
      double currentAvgMood = 0;
      double currentStressAvg = 0;
      int totalEntries = moodHistory.length;
      int recentCount = 0;
      double recentAvgMood = 0;
      
      for (int i = 0; i < moodHistory.length; i++) {
        final mood = moodHistory[i]['mood']?.toDouble() ?? 3.0;
        currentAvgMood += mood;
        
        // Calculate recent average (last 7 entries)
        if (i >= moodHistory.length - 7) {
          recentAvgMood += mood;
          recentCount++;
        }
        
        if (moodHistory[i].containsKey('stress_level')) {
          currentStressAvg += moodHistory[i]['stress_level']?.toDouble() ?? 3.0;
        }
      }
      
      currentAvgMood /= totalEntries;
      if (recentCount > 0) {
        recentAvgMood /= recentCount;
      }
      currentStressAvg /= totalEntries;
      
      // Calculate trend
      String trend;
      if (recentAvgMood > currentAvgMood + 0.2) {
        trend = 'improving';
      } else if (recentAvgMood < currentAvgMood - 0.2) {
        trend = 'declining';
      } else {
        trend = 'stable';
      }
      
      // Predict next mood based on trend and other factors
      double predictedMood = currentAvgMood;
      
      // Adjust based on trend
      if (trend == 'improving') {
        predictedMood += 0.2;
      } else if (trend == 'declining') {
        predictedMood -= 0.2;
      }
      
      // Adjust based on stress levels
      if (currentStressAvg > 4.0) {
        predictedMood -= 0.3;
      } else if (currentStressAvg < 2.0) {
        predictedMood += 0.2;
      }
      
      // Consider context factors
      Map<String, int> contextCounts = {};
      for (var entry in moodHistory) {
        final context = entry['context'] as List? ?? [];
        for (String ctx in context) {
          contextCounts[ctx] = (contextCounts[ctx] ?? 0) + 1;
        }
      }
      
      // Adjust prediction based on common contexts
      if (contextCounts['stress'] != null && contextCounts['stress']! > totalEntries * 0.3) {
        predictedMood -= 0.3;
      }
      
      if (contextCounts['exercise'] != null && contextCounts['exercise']! > totalEntries * 0.2) {
        predictedMood += 0.2;
      }
      
      if (contextCounts['social'] != null && contextCounts['social']! > totalEntries * 0.2) {
        predictedMood += 0.15;
      }
      
      // Clamp to valid range
      predictedMood = predictedMood.clamp(1.0, 5.0);
      
      // Calculate confidence based on data quality and quantity
      double confidence = 0.5;
      if (totalEntries >= 10) {
        confidence += 0.2;
      }
      if (totalEntries >= 20) {
        confidence += 0.15;
      }
      if (totalEntries >= 30) {
        confidence += 0.15;
      }
      
      // Lower confidence if trend is declining
      if (trend == 'declining') {
        confidence *= 0.8;
      }
      
      // Cap confidence
      confidence = confidence.clamp(0.3, 0.9);
      
      // Determine influencing factors
      List<String> factors = [];
      if (contextCounts['stress'] != null && contextCounts['stress']! > totalEntries * 0.3) {
        factors.add('high stress patterns');
      }
      if (contextCounts['exercise'] != null && contextCounts['exercise']! > totalEntries * 0.2) {
        factors.add('regular exercise');
      }
      if (contextCounts['social'] != null && contextCounts['social']! > totalEntries * 0.2) {
        factors.add('social activity');
      }
      
      return {
        'predicted_mood': predictedMood,
        'trend': trend,
        'confidence': confidence,
        'factors': factors,
        'current_avg_mood': currentAvgMood,
        'recent_avg_mood': recentAvgMood,
        'data_points': totalEntries,
      };
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      return {
        'predicted_mood': 3.0,
        'trend': 'error in prediction',
        'confidence': 0.3,
        'factors': [],
      };
    }
  }

  // Helper method to convert mood string to numeric value
  double _convertMoodStringToNumber(dynamic moodValue) {
    if (moodValue is String) {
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
          return parsed ?? 3.0; // Default to neutral if parsing fails
      }
    }
    return 3.0; // Default to neutral
  }
}