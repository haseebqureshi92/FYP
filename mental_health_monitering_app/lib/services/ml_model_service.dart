import 'dart:math';

/// Machine Learning Model Service with proper training and validation
class MLModelService {
  // Model parameters
  late List<List<double>> weightsInputHidden;
  late List<double> biasesHidden;
  late List<double> weightsHiddenOutput;
  late double biasOutput;
  
  // Training hyperparameters
  static const double learningRate = 0.01;
  static const int hiddenLayerSize = 20; // Increased for better capacity
  static const int maxEpochs = 100;
  static const double tolerance = 0.001;
  
  // Feature names for the model
  static const List<String> featureNames = [
    'stress_level', 'anxiety_score', 'sleep_hours', 'social_activity', 
    'exercise_minutes', 'work_hours', 'age', 'depression_score'
  ];
  
  bool isTrained = false;
  Map<String, dynamic>? trainingMetrics;

  /// Initialize the neural network with random weights
  void initializeNetwork() {
    final random = Random(DateTime.now().millisecondsSinceEpoch);
    
    // Initialize input-hidden weights (8 features -> hidden layer)
    weightsInputHidden = List.generate(
      featureNames.length, 
      (i) => List.generate(hiddenLayerSize, (j) => random.nextDouble() * 0.4 - 0.2)
    );
    
    // Initialize hidden biases
    biasesHidden = List.generate(hiddenLayerSize, (i) => random.nextDouble() * 0.2 - 0.1);
    
    // Initialize hidden-output weights (hidden layer -> 1 output)
    weightsHiddenOutput = List.generate(hiddenLayerSize, (i) => random.nextDouble() * 0.4 - 0.2);
    
    // Initialize output bias
    biasOutput = random.nextDouble() * 0.2 - 0.1;
    
    isTrained = false;
  }

  /// Extract features from input data
  List<double> extractFeatures(Map<String, dynamic> inputData) {
    final features = <double>[];
    
    for (final featureName in featureNames) {
      final value = inputData[featureName];
      if (value is num) {
        features.add(value.toDouble());
      } else {
        features.add(0.0); // Default value if missing
      }
    }
    
    return features;
  }

  /// Apply sigmoid activation function
  double sigmoid(double x) {
    return 1.0 / (1.0 + exp(-x));
  }

  /// Apply derivative of sigmoid for backpropagation
  double sigmoidDerivative(double x) {
    final sig = sigmoid(x);
    return sig * (1 - sig);
  }

  /// Forward propagation through the neural network
  Map<String, dynamic> forwardPropagation(List<double> features) {
    // Hidden layer computation
    final hiddenInputs = <double>[];
    final hiddenOutputs = <double>[];
    
    for (int j = 0; j < hiddenLayerSize; j++) {
      double sum = biasesHidden[j];
      for (int i = 0; i < features.length; i++) {
        sum += features[i] * weightsInputHidden[i][j];
      }
      hiddenInputs.add(sum);
      hiddenOutputs.add(sigmoid(sum));
    }
    
    // Output layer computation
    double outputInput = biasOutput;
    for (int j = 0; j < hiddenLayerSize; j++) {
      outputInput += hiddenOutputs[j] * weightsHiddenOutput[j];
    }
    final output = sigmoid(outputInput);
    
    return {
      'hidden_inputs': hiddenInputs,
      'hidden_outputs': hiddenOutputs,
      'output_input': outputInput,
      'output': output,
    };
  }

  /// Backward propagation for training
  void backwardPropagation(
    List<double> features, 
    double target, 
    Map<String, dynamic> forwardResults
  ) {
    // Get forward results
    final hiddenOutputs = forwardResults['hidden_outputs'] as List<double>;
    final networkOutput = forwardResults['output'] as double;
    
    // Calculate output error and delta
    final outputError = target - networkOutput;
    final outputDelta = outputError * sigmoidDerivative(networkOutput);
    
    // Calculate hidden layer errors and deltas
    final hiddenErrors = <double>[];
    final hiddenDeltas = <double>[];
    
    for (int j = 0; j < hiddenLayerSize; j++) {
      double error = outputDelta * weightsHiddenOutput[j];
      hiddenErrors.add(error);
      hiddenDeltas.add(error * sigmoidDerivative(hiddenOutputs[j]));
    }
    
    // Update weights and biases
    // Output layer updates
    for (int j = 0; j < hiddenLayerSize; j++) {
      weightsHiddenOutput[j] += learningRate * outputDelta * hiddenOutputs[j];
    }
    biasOutput += learningRate * outputDelta;
    
    // Hidden layer updates
    for (int j = 0; j < hiddenLayerSize; j++) {
      biasesHidden[j] += learningRate * hiddenDeltas[j];
      for (int i = 0; i < features.length; i++) {
        weightsInputHidden[i][j] += learningRate * hiddenDeltas[j] * features[i];
      }
    }
  }

  /// Train the model on provided dataset
  Future<Map<String, dynamic>> trainModel(
    List<Map<String, dynamic>> trainingData,
    String targetFeature,
    {Function(double progress)? onProgress}
  ) async {
    if (trainingData.isEmpty) {
      throw Exception('Training data cannot be empty');
    }

    initializeNetwork();
    
    final startTime = DateTime.now();
    final metrics = <String, dynamic>{
      'epoch_losses': <double>[],
      'training_accuracy': 0.0,
      'validation_accuracy': 0.0,
      'training_time': 0,
      'converged': false,
    };

    // Prepare features and targets
    final featureData = <List<double>>[];
    final targets = <double>[];
    
    for (final record in trainingData) {
      final features = extractFeatures(record);
      final target = record[targetFeature] as num? ?? 0.5; // Default to 0.5 if missing
      
      // Normalize target to 0-1 range if needed
      final normalizedTarget = target.toDouble().clamp(0.0, 1.0);
      
      featureData.add(features);
      targets.add(normalizedTarget.toDouble());
    }

    // Training loop
    for (int epoch = 0; epoch < maxEpochs; epoch++) {
      double totalLoss = 0.0;
      
      for (int i = 0; i < featureData.length; i++) {
        final features = featureData[i];
        final target = targets[i];
        
        // Forward propagation
        final forwardResults = forwardPropagation(features);
        final prediction = forwardResults['output'] as double;
        
        // Calculate loss (mean squared error)
        final loss = pow(prediction - target, 2).toDouble();
        totalLoss += loss;
        
        // Backward propagation
        backwardPropagation(features, target, forwardResults);
      }
      
      final avgLoss = totalLoss / featureData.length;
      metrics['epoch_losses'].add(avgLoss);
      
      // Report progress
      if (onProgress != null) {
        onProgress((epoch + 1) / maxEpochs);
      }
      
      // Check for convergence
      if (avgLoss < tolerance) {
        metrics['converged'] = true;
        break;
      }
    }
    
    final endTime = DateTime.now();
    metrics['training_time'] = endTime.difference(startTime).inMilliseconds;
    
    // Calculate final training accuracy
    metrics['training_accuracy'] = _calculateAccuracy(featureData, targets);
    
    isTrained = true;
    trainingMetrics = metrics;
    
    return metrics;
  }

  /// Calculate accuracy of the model
  double _calculateAccuracy(List<List<double>> features, List<double> targets) {
    if (features.isEmpty) return 0.0;
    
    int correct = 0;
    int total = 0;
    
    for (int i = 0; i < features.length; i++) {
      final result = forwardPropagation(features[i]);
      final prediction = result['output'] as double;
      final actual = targets[i];
      
      // For binary classification, round to nearest class
      final predictedClass = prediction > 0.5 ? 1 : 0;
      final actualClass = actual > 0.5 ? 1 : 0;
      
      if (predictedClass == actualClass) {
        correct++;
      }
      total++;
    }
    
    return total > 0 ? correct / total : 0.0;
  }

  /// Validate the model on validation dataset
  Future<Map<String, dynamic>> validateModel(
    List<Map<String, dynamic>> validationData,
    String targetFeature
  ) async {
    if (!isTrained) {
      throw Exception('Model must be trained before validation');
    }
    
    final featureData = <List<double>>[];
    final targets = <double>[];
    
    for (final record in validationData) {
      final features = extractFeatures(record);
      final target = record[targetFeature] as num? ?? 0.5;
      final normalizedTarget = target.toDouble().clamp(0.0, 1.0);
      
      featureData.add(features);
      targets.add(normalizedTarget.toDouble());
    }
    
    // Calculate validation metrics
    double totalLoss = 0.0;
    int correct = 0;
    int total = 0;
    final predictions = <double>[];
    final actualValues = <double>[];
    
    for (int i = 0; i < featureData.length; i++) {
      final result = forwardPropagation(featureData[i]);
      final prediction = result['output'] as double;
      final actual = targets[i];
      
      final loss = pow(prediction - actual, 2).toDouble();
      totalLoss += loss;
      
      // For accuracy calculation
      final predictedClass = prediction > 0.5 ? 1 : 0;
      final actualClass = actual > 0.5 ? 1 : 0;
      
      if (predictedClass == actualClass) {
        correct++;
      }
      total++;
      
      predictions.add(prediction);
      actualValues.add(actual);
    }
    
    final avgLoss = totalLoss / featureData.length;
    final accuracy = total > 0 ? correct / total : 0.0;
    
    // Calculate additional metrics
    final mse = avgLoss;
    final rmse = sqrt(mse);
    final mae = _calculateMAE(predictions, actualValues);
    
    return {
      'accuracy': accuracy,
      'mse': mse,
      'rmse': rmse,
      'mae': mae,
      'validation_size': featureData.length,
      'predictions': predictions,
      'actual': actualValues,
    };
  }

  /// Calculate Mean Absolute Error
  double _calculateMAE(List<double> predictions, List<double> actual) {
    if (predictions.isEmpty) return 0.0;
    
    double totalError = 0.0;
    for (int i = 0; i < predictions.length; i++) {
      totalError += (predictions[i] - actual[i]).abs();
    }
    
    return totalError / predictions.length;
  }

  /// Make predictions using the trained model
  Future<double> predict(Map<String, dynamic> inputData) async {
    if (!isTrained) {
      throw Exception('Model must be trained before making predictions');
    }
    
    final features = extractFeatures(inputData);
    final result = forwardPropagation(features);
    
    return (result['output'] as double) * 100; // Scale back to 0-100 range
  }

  /// Evaluate model performance on test dataset
  Future<Map<String, dynamic>> evaluateModel(
    List<Map<String, dynamic>> testData,
    String targetFeature
  ) async {
    if (!isTrained) {
      throw Exception('Model must be trained before evaluation');
    }
    
    // Perform validation to get metrics
    final validationResults = await validateModel(testData, targetFeature);
    
    // Additional evaluation metrics
    final confusionMatrix = _calculateConfusionMatrix(
      validationResults['predictions'] as List<double>,
      validationResults['actual'] as List<double>
    );
    
    return {
      'accuracy': validationResults['accuracy'],
      'mse': validationResults['mse'],
      'rmse': validationResults['rmse'],
      'mae': validationResults['mae'],
      'confusion_matrix': confusionMatrix,
      'test_size': validationResults['validation_size'],
      'precision': _calculatePrecision(confusionMatrix),
      'recall': _calculateRecall(confusionMatrix),
      'f1_score': _calculateF1Score(confusionMatrix),
    };
  }

  /// Calculate confusion matrix for binary classification
  List<List<int>> _calculateConfusionMatrix(List<double> predictions, List<double> actual) {
    int tp = 0, tn = 0, fp = 0, fn = 0;
    
    for (int i = 0; i < predictions.length; i++) {
      final predClass = predictions[i] > 0.5 ? 1 : 0;
      final actualClass = actual[i] > 0.5 ? 1 : 0;
      
      if (predClass == 1 && actualClass == 1) {
        tp++; // True Positive
      } else if (predClass == 0 && actualClass == 0) {
        tn++; // True Negative
      } else if (predClass == 1 && actualClass == 0) {
        fp++; // False Positive
      } else {
        fn++; // False Negative
      }
    }
    
    return [
      [tp, fp], // Predicted Positive
      [fn, tn]  // Predicted Negative
    ];
  }

  /// Calculate precision from confusion matrix
  double _calculatePrecision(List<List<int>> cm) {
    final tp = cm[0][0];
    final fp = cm[0][1];
    return (tp + fp) > 0 ? tp / (tp + fp) : 0.0;
  }

  /// Calculate recall from confusion matrix
  double _calculateRecall(List<List<int>> cm) {
    final tp = cm[0][0];
    final fn = cm[1][0];
    return (tp + fn) > 0 ? tp / (tp + fn) : 0.0;
  }

  /// Calculate F1 score from precision and recall
  double _calculateF1Score(List<List<int>> cm) {
    final precision = _calculatePrecision(cm);
    final recall = _calculateRecall(cm);
    
    if ((precision + recall) > 0) {
      return 2 * (precision * recall) / (precision + recall);
    }
    return 0.0;
  }

  /// Get model information and training metrics
  Map<String, dynamic> getModelInfo() {
    return {
      'is_trained': isTrained,
      'architecture': {
        'input_size': featureNames.length,
        'hidden_size': hiddenLayerSize,
        'output_size': 1,
      },
      'hyperparameters': {
        'learning_rate': learningRate,
        'max_epochs': maxEpochs,
        'tolerance': tolerance,
      },
      'training_metrics': trainingMetrics,
      'feature_names': featureNames,
    };
  }

  /// Reset the model to untrained state
  void resetModel() {
    isTrained = false;
    trainingMetrics = null;
    initializeNetwork();
  }
}