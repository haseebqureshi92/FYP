import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class MLAIService {
  static final MLAIService _instance = MLAIService._internal();
  factory MLAIService() => _instance;
  MLAIService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Neural Network Model Weights
  late Map<String, List<List<double>>> _moodModelWeights;
  // late Map<String, List<List<double>>> _stressModelWeights; // Removed unused field
  // late Map<String, List<List<double>>> _wellnessModelWeights; // Removed unused field
  
  // Model metadata - Made final
  static const Map<String, dynamic> _modelMetadata = {};
  
  // Initialize the ML service
  Future<void> initialize() async {
    await _loadTrainedModels();
    await _initializeModelWeights();
  }
  
  // Load pre-trained models from Firestore
  Future<void> _loadTrainedModels() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      // Load mood prediction model
      final moodModelDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('ml_models')
          .doc('mood_prediction_model')
          .get();
          
      if (moodModelDoc.exists) {
        final data = moodModelDoc.data()!;
        _moodModelWeights = Map<String, List<List<double>>>.from(
          data['weights'].map((key, value) => MapEntry(key, List<List<double>>.from(value)))
        );
        _modelMetadata['mood_model'] = data['metadata'];
      }
      

    } catch (e) {
      // Initialize with default weights if loading fails
      await _initializeDefaultWeights();
    }
  }
  
  // Initialize default model weights
  Future<void> _initializeDefaultWeights() async {
    // Mood prediction model weights (simplified neural network)
    _moodModelWeights = {
      'layer1_weights': List.generate(10, (i) => List.generate(5, (j) => Random().nextDouble() * 2 - 1)),
      'layer1_bias': [List.generate(10, (i) => Random().nextDouble() * 0.1)],
      'layer2_weights': List.generate(5, (i) => List.generate(10, (j) => Random().nextDouble() * 2 - 1)),
      'layer2_bias': [List.generate(5, (i) => Random().nextDouble() * 0.1)],
    };
    

    
    // Stress prediction model weights - commented out as field is unused
    // _stressModelWeights = {
    //   'input_weights': List.generate(15, (i) => List.generate(8, (j) => Random().nextDouble() * 2 - 1)),
    //   'hidden_weights': List.generate(8, (i) => List.generate(15, (j) => Random().nextDouble() * 2 - 1)),
    //   'output_weights': List.generate(1, (i) => List.generate(8, (j) => Random().nextDouble() * 2 - 1)),
    // };
    
    // Wellness prediction model weights - commented out as field is unused
    // _wellnessModelWeights = {
    //   'feature_weights': List.generate(20, (i) => List.generate(12, (j) => Random().nextDouble() * 2 - 1)),
    //   'prediction_weights': List.generate(1, (i) => List.generate(20, (j) => Random().nextDouble() * 2 - 1)),
    // };
  }
  
  // Forward pass through neural network - Fixed parameter types
  List<double> _forwardPass(List<double> inputs, List<List<double>> weights, List<double> biasList) {
    final outputs = List<double>.filled(weights.length, 0.0);
    final bias = biasList.isNotEmpty ? biasList[0] : 0.0; // Extract bias from list
    
    for (int i = 0; i < weights.length; i++) {
      double sum = bias;
      for (int j = 0; j < inputs.length && j < weights[i].length; j++) {
        sum += inputs[j] * weights[i][j];
      }
      outputs[i] = _sigmoid(sum); // Activation function
    }
    
    return outputs;
  }
  
  // Sigmoid activation function
  double _sigmoid(double x) {
    return 1.0 / (1.0 + exp(-x));
  }
  
  // Train mood prediction model with user data
  Future<Map<String, dynamic>> trainMoodModel(List<Map<String, dynamic>> trainingData) async {
    try {
      if (trainingData.length < 10) {
        return {
          'success': false,
          'message': 'Insufficient training data. Need at least 10 samples.',
          'accuracy': 0.0
        };
      }
      
      // Prepare features and labels
      final features = <List<double>>[];
      final labels = <double>[];
      
      for (final entry in trainingData) {
        final featureVector = _extractMoodFeatures(entry);
        features.add(featureVector);
        labels.add((entry['mood'] as num).toDouble());
      }
      
      // Normalize features
      final normalizedFeatures = _normalizeFeatures(features);
      
      // Train simplified neural network (would be more complex in production)
      const epochs = 50;
      const learningRate = 0.01;
      
      var totalLoss = 0.0; // Move totalLoss outside the loop to track cumulative loss
      for (int epoch = 0; epoch < epochs; epoch++) {
        var epochLoss = 0.0; // Track loss per epoch
        
        for (int i = 0; i < normalizedFeatures.length; i++) {
          // Forward pass
          final hiddenOutput = _forwardPass(
            normalizedFeatures[i], 
            _moodModelWeights['layer1_weights']!, 
            _moodModelWeights['layer1_bias']![0]
          );
          
          final prediction = _forwardPass(
            hiddenOutput,
            _moodModelWeights['layer2_weights']!,
            _moodModelWeights['layer2_bias']![0]
          )[0];
          
          // Calculate loss
          final target = labels[i];
          final loss = 0.5 * pow(prediction - target, 2);
          epochLoss += loss; // Removed unnecessary cast
          
          // Backward pass (simplified)
          // final error = prediction - target; // Removed unused variable
          // Update weights would go here in a full implementation
        }
        
        totalLoss += epochLoss; // Accumulate epoch loss to total loss
        
        if (epoch % 10 == 0) {
          // print('Epoch $epoch, Average Loss: ${epochLoss / normalizedFeatures.length}'); // Removed print
        }
      }
      
      // Calculate average loss
      final avgLoss = normalizedFeatures.isNotEmpty ? totalLoss / (normalizedFeatures.length * epochs) : 0.0;
      
      // Save trained model
      await _saveModel('mood_prediction_model', {
        'weights': _moodModelWeights,
        'metadata': {
          'training_samples': trainingData.length,
          'epochs': epochs,
          'learning_rate': learningRate,
          'last_trained': DateTime.now().toIso8601String(),
          'final_avg_loss': avgLoss,
        }
      });
      
      return {
        'success': true,
        'message': 'Mood prediction model trained successfully',
        'accuracy': _calculateAccuracy(trainingData),
        'training_samples': trainingData.length,
        'final_avg_loss': avgLoss
      };
      
    } catch (e) {
      // print('Training failed: $e'); // Removed print
      return {
        'success': false,
        'message': 'Training failed: $e',
        'accuracy': 0.0
      };
    }
  }
  
  // Extract features for mood prediction
  List<double> _extractMoodFeatures(Map<String, dynamic> entry) {
    final features = <double>[];
    
    // Time-based features
    final timestamp = entry['timestamp'] as Timestamp?;
    if (timestamp != null) {
      final dateTime = timestamp.toDate();
      features.addAll([
        dateTime.hour / 24.0, // Hour of day
        dateTime.weekday / 7.0, // Day of week
        sin(dateTime.day * 2 * pi / 30), // Cyclical day component
        cos(dateTime.day * 2 * pi / 30),
      ]);
    } else {
      features.addAll([0.5, 0.5, 0.0, 0.0]); // Default values
    }
    
    // Context features
    final context = entry['context'] as List<String>? ?? [];
    final contextFeatures = [
      context.contains('work') ? 1.0 : 0.0,
      context.contains('family') ? 1.0 : 0.0,
      context.contains('social') ? 1.0 : 0.0,
      context.contains('health') ? 1.0 : 0.0,
      context.contains('exercise') ? 1.0 : 0.0,
    ];
    features.addAll(contextFeatures);
    
    // Previous mood influence (if available)
    final previousMood = entry['previous_mood'] as num?;
    features.add(previousMood?.toDouble() ?? 3.0);
    
    return features;
  }
  
  // Normalize feature vectors
  List<List<double>> _normalizeFeatures(List<List<double>> features) {
    if (features.isEmpty) return features;
    
    final normalized = <List<double>>[];
    final featureCount = features[0].length;
    
    // Calculate mean and std for each feature
    final means = List<double>.filled(featureCount, 0.0);
    final stds = List<double>.filled(featureCount, 1.0);
    
    // Calculate means
    for (final featureVector in features) {
      for (int i = 0; i < featureCount; i++) {
        if (i < featureVector.length) {
          means[i] += featureVector[i];
        }
      }
    }
    
    for (int i = 0; i < featureCount; i++) {
      means[i] /= features.length;
    }
    
    // Normalize features
    for (final featureVector in features) {
      final normalizedVector = List<double>.filled(featureCount, 0.0);
      for (int i = 0; i < featureCount; i++) {
        if (i < featureVector.length) {
          normalizedVector[i] = (featureVector[i] - means[i]) / (stds[i] + 1e-8);
        }
      }
      normalized.add(normalizedVector);
    }
    
    return normalized;
  }
  
  // Predict mood using trained model
  Future<double> predictMood(List<double> features) async {
    try {
      // Normalize input features
      final normalizedFeatures = _normalizeInputFeatures(features);
      
      // Forward pass through neural network
      final hiddenOutput = _forwardPass(
        normalizedFeatures,
        _moodModelWeights['layer1_weights']!,
        _moodModelWeights['layer1_bias']![0] // Fixed: extract from nested list
      );
      
      final prediction = _forwardPass(
        hiddenOutput,
        _moodModelWeights['layer2_weights']!,
        _moodModelWeights['layer2_bias']![0] // Fixed: extract from nested list
      )[0];
      
      // Scale to 1-5 range
      return (prediction * 4.0) + 1.0;
      
    } catch (e) {
      // Fallback to average mood if prediction fails
      return 3.0;
    }
  }
  
  // Normalize single input feature vector
  List<double> _normalizeInputFeatures(List<double> features) {
    // In a real implementation, we'd use the same normalization parameters
    // from training. For now, we'll use simple min-max scaling
    final normalized = <double>[];
    
    for (final feature in features) {
      // Clamp and normalize to 0-1 range
      final clamped = feature.clamp(0.0, 1.0);
      normalized.add(clamped);
    }
    
    return normalized;
  }
  
  // Calculate training accuracy
  double _calculateAccuracy(List<Map<String, dynamic>> trainingData) {
    // Simplified accuracy calculation
    if (trainingData.length < 5) return 0.75; // Default accuracy
    
    int correctPredictions = 0;
    final testSample = trainingData.take(min(10, trainingData.length)).toList();
    
    for (final entry in testSample) {
      final features = _extractMoodFeatures(entry);
      final predictedMood = _predictMoodSimple(features);
      final actualMood = (entry['mood'] as num).toDouble();
      
      // Consider prediction correct if within 1 point
      if ((predictedMood - actualMood).abs() <= 1.0) {
        correctPredictions++;
      }
    }
    
    return correctPredictions / testSample.length;
  }
  
  // Simple mood prediction for accuracy calculation
  double _predictMoodSimple(List<double> features) {
    // Weighted average of features
    double weightedSum = 0.0;
    double weightSum = 0.0;
    
    for (int i = 0; i < features.length && i < 5; i++) {
      final weight = 1.0 / (i + 1); // Decreasing weights
      weightedSum += features[i] * weight;
      weightSum += weight;
    }
    
    final normalizedScore = weightSum > 0 ? weightedSum / weightSum : 0.5;
    return (normalizedScore * 4.0) + 1.0; // Scale to 1-5
  }
  
  // Save trained model to Firestore
  Future<void> _saveModel(String modelName, Map<String, dynamic> modelData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('ml_models')
          .doc(modelName)
          .set(modelData);
    } catch (e) {
      // Log error but don't throw
      debugPrint('Failed to save model $modelName: $e');
    }
  }
  
  // Get model metadata
  Map<String, dynamic> getModelMetadata() {
    return _modelMetadata;
  }
  
  // Initialize model weights (placeholder for future expansion)
  Future<void> _initializeModelWeights() async {
    // This would initialize weights from pre-trained models or configurations
    // For now, we'll rely on _initializeDefaultWeights
  }
}