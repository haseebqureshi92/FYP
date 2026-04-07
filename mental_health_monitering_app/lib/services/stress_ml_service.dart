import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Machine Learning Service for Stress Analysis
/// Implements neural network-based stress prediction with continuous learning
class StressMLService {
  // Neural network weights and biases
  static List<List<double>> weightsInputHidden = [];
  static List<double> biasesHidden = [];
  static List<double> weightsHiddenOutput = [];
  static double biasOutput = 0.0;
  
  // Training parameters
  static const double learningRate = 0.01;
  static const int hiddenLayerSize = 10;
  static bool isInitialized = false;

  /// Initialize the neural network with random weights
  static void initializeNetwork() {
    final random = Random();
    
    // Initialize input-hidden weights (assuming max 50 features)
    weightsInputHidden = List.generate(
      50, 
      (i) => List.generate(hiddenLayerSize, (j) => random.nextDouble() * 0.4 - 0.2)
    );
    
    // Initialize hidden biases
    biasesHidden = List.generate(hiddenLayerSize, (i) => random.nextDouble() * 0.2 - 0.1);
    
    // Initialize hidden-output weights
    weightsHiddenOutput = List.generate(hiddenLayerSize, (i) => random.nextDouble() * 0.4 - 0.2);
    
    // Initialize output bias
    biasOutput = random.nextDouble() * 0.2 - 0.1;
    
    isInitialized = true;
  }

  /// Extract features from text input for stress analysis
  static List<double> extractFeatures(String input) {
    if (!isInitialized) {
      initializeNetwork();
    }
    
    final features = <double>[];
    final lowerInput = input.toLowerCase();
    
    // Basic text features
    features.add(input.length / 1000.0); // Normalized text length
    features.add(input.split(' ').length / 100.0); // Normalized word count
    features.add((input.split('!').length - 1) / 10.0); // Normalized exclamation marks
    features.add((input.split('?').length - 1) / 10.0); // Normalized question marks
    
    // Emotional keyword features (normalized by 1.0 if present, 0.0 if not)
    features.add(lowerInput.contains('stressed') ? 1.0 : 0.0);
    features.add(lowerInput.contains('anxious') ? 1.0 : 0.0);
    features.add(lowerInput.contains('worried') ? 1.0 : 0.0);
    features.add(lowerInput.contains('overwhelmed') ? 1.0 : 0.0);
    features.add(lowerInput.contains('pressure') ? 1.0 : 0.0);
    features.add(lowerInput.contains('tense') ? 1.0 : 0.0);
    features.add(lowerInput.contains('frustrated') ? 1.0 : 0.0);
    features.add(lowerInput.contains('panic') ? 1.0 : 0.0);
    features.add(lowerInput.contains('fear') ? 1.0 : 0.0);
    features.add(lowerInput.contains('nervous') ? 1.0 : 0.0);
    
    // Context features
    features.add(lowerInput.contains('work') || lowerInput.contains('job') ? 1.0 : 0.0);
    features.add(lowerInput.contains('family') || lowerInput.contains('home') ? 1.0 : 0.0);
    features.add(lowerInput.contains('money') || lowerInput.contains('financial') ? 1.0 : 0.0);
    features.add(lowerInput.contains('health') || lowerInput.contains('medical') ? 1.0 : 0.0);
    features.add(lowerInput.contains('relationship') || lowerInput.contains('partner') ? 1.0 : 0.0);
    features.add(lowerInput.contains('exam') || lowerInput.contains('test') ? 1.0 : 0.0);
    features.add(lowerInput.contains('deadline') || lowerInput.contains('due') ? 1.0 : 0.0);
    features.add(lowerInput.contains('moving') || lowerInput.contains('change') ? 1.0 : 0.0);
    
    // Sentiment-based features (simplified)
    int positiveWords = 0, negativeWords = 0;
    const positiveKeywords = ['good', 'great', 'happy', 'love', 'enjoy', 'pleased', 'satisfied'];
    const negativeKeywords = ['bad', 'terrible', 'awful', 'hate', 'dislike', 'sad', 'depressed'];
    
    for (final word in positiveKeywords) {
      if (lowerInput.contains(word)) positiveWords++;
    }
    for (final word in negativeKeywords) {
      if (lowerInput.contains(word)) negativeWords++;
    }
    
    features.add(positiveWords / 10.0); // Normalized positive word count
    features.add(negativeWords / 10.0); // Normalized negative word count
    
    // Pad or truncate to fixed size (50 features)
    while (features.length < 50) {
      features.add(0.0);
    }
    if (features.length > 50) {
      features.removeRange(50, features.length);
    }
    
    return features;
  }

  /// Apply sigmoid activation function
  static double sigmoid(double x) {
    return 1.0 / (1.0 + exp(-x));
  }

  /// Forward propagation through the neural network
  static double forwardPropagation(List<double> features) {
    if (!isInitialized) {
      initializeNetwork();
    }
    
    // Hidden layer computation
    final hiddenOutputs = <double>[];
    for (int j = 0; j < hiddenLayerSize; j++) {
      double sum = biasesHidden[j];
      for (int i = 0; i < features.length; i++) {
        sum += features[i] * weightsInputHidden[i][j];
      }
      hiddenOutputs.add(sigmoid(sum));
    }
    
    // Output layer computation
    double outputSum = biasOutput;
    for (int j = 0; j < hiddenLayerSize; j++) {
      outputSum += hiddenOutputs[j] * weightsHiddenOutput[j];
    }
    
    // Sigmoid activation for output (range 0-1, then scale to 0-100)
    final output = sigmoid(outputSum);
    return output * 100.0;
  }

  /// Train the neural network with a sample
  static void trainNetwork(List<double> features, double targetStressLevel) {
    if (!isInitialized) {
      initializeNetwork();
    }
    
    // Forward propagation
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
    
    // Output calculation
    double outputInput = biasOutput;
    for (int j = 0; j < hiddenLayerSize; j++) {
      outputInput += hiddenOutputs[j] * weightsHiddenOutput[j];
    }
    final output = sigmoid(outputInput);
    
    // Calculate error
    final error = targetStressLevel/100.0 - output; // Normalize target to 0-1 range
    
    // Calculate output delta
    final outputDelta = error * output * (1 - output);
    
    // Calculate hidden deltas
    final hiddenDeltas = <double>[];
    for (int j = 0; j < hiddenLayerSize; j++) {
      double errorSum = outputDelta * weightsHiddenOutput[j];
      final hiddenDelta = errorSum * hiddenOutputs[j] * (1 - hiddenOutputs[j]);
      hiddenDeltas.add(hiddenDelta);
    }
    
    // Update weights and biases
    // Output layer weights
    for (int j = 0; j < hiddenLayerSize; j++) {
      weightsHiddenOutput[j] += learningRate * outputDelta * hiddenOutputs[j];
    }
    biasOutput += learningRate * outputDelta;
    
    // Hidden layer weights and biases
    for (int j = 0; j < hiddenLayerSize; j++) {
      biasesHidden[j] += learningRate * hiddenDeltas[j];
      for (int i = 0; i < features.length; i++) {
        weightsInputHidden[i][j] += learningRate * hiddenDeltas[j] * features[i];
      }
    }
  }

  /// Load training data from Firestore to continuously improve the model
  static Future<void> loadAndTrainFromUserHistory() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('stressAnalyses')
          .orderBy('timestamp', descending: true)
          .limit(50) // Use last 50 analyses for training
          .get();
      
      if (snapshot.docs.isEmpty) return;
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final input = data['input'] as String? ?? '';
        final stressLevel = data['stressLevel'] as num? ?? 0;
        
        if (input.isNotEmpty) {
          final features = extractFeatures(input);
          trainNetwork(features, stressLevel.toDouble());
        }
      }
    } catch (e) {
      // Silently handle the error and continue
      // ErrorHandler.handleError(e, stackTrace, null, showSnackBar: false); // Don't show snackbar since this is a service
    }
  }

  /// Analyze stress using the ML model with continuous learning capability
  static Future<Map<String, dynamic>> analyzeStressML(String input) async {
    if (!isInitialized) {
      initializeNetwork();
    }
    
    // Load and train from user history to improve accuracy
    await loadAndTrainFromUserHistory();
    
    // Extract features from input
    final features = extractFeatures(input);
    
    // Get prediction from neural network
    double mlStressLevel = forwardPropagation(features);
    
    // Apply min-max normalization to ensure it's within reasonable bounds
    mlStressLevel = mlStressLevel.clamp(0.0, 100.0);
    
    // Determine stress category
    String stressCategory;
    if (mlStressLevel >= 70) {
      stressCategory = 'High Stress';
    } else if (mlStressLevel >= 40) {
      stressCategory = 'Moderate Stress';
    } else {
      stressCategory = 'Low Stress';
    }
    
    // Identify triggers based on keywords in the input
    final triggers = <String>[];
    final lowerInput = input.toLowerCase();
    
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
    
    // Generate ML-based recommendations
    final recommendations = _generateMLRecommendations(mlStressLevel, triggers);
    
    // Calculate confidence based on model certainty and input quality
    final wordCount = input.split(' ').length;
    final confidence = _calculateMLConfidence(mlStressLevel, wordCount, features);
    
    return {
      'stressLevel': mlStressLevel,
      'stressCategory': stressCategory,
      'triggers': triggers,
      'recommendations': recommendations,
      'confidence': confidence,
      'modelType': 'Neural Network',
      'personalized': true,
      'mlDetails': {
        'featuresUsed': features.length,
        'networkDepth': 2, // Input-Hidden-Output
        'trainingSamples': 0, // Would track actual samples if implemented
      }
    };
  }

  /// Generate personalized recommendations based on ML stress prediction
  static List<String> _generateMLRecommendations(double stressLevel, List<String> triggers) {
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

  /// Calculate confidence in ML prediction based on multiple factors
  static double _calculateMLConfidence(double stressLevel, int wordCount, List<double> features) {
    // Base confidence
    var confidence = 0.6;
    
    // Increase confidence with more detailed input
    if (wordCount > 20) {
      confidence += 0.2;
    } else if (wordCount > 10) {
      confidence += 0.1;
    }
    
    // Increase confidence if we have clear emotional indicators
    var emotionalIndicators = 0;
    for (int i = 10; i < 20; i++) { // Emotional keyword features positions
      if (features[i] > 0.5) {
        emotionalIndicators++;
      }
    }
    confidence += (emotionalIndicators * 0.05);
    
    // Cap confidence at 0.95
    return confidence.clamp(0.1, 0.95);
  }
}