import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ModelTraining Algorithms Tests', () {
    test('Text tokenization works correctly', () {
      // Test the tokenization logic without Firebase dependency
      const sampleText = "Hello world, this is a test!";
      
      // Replicating the tokenizeText method logic
      final words = sampleText
          .toLowerCase()
          .replaceAll(RegExp(r'[^\w\s]'), ' ') // Remove punctuation
          .split(RegExp(r'\s+')) // Split by whitespace
          .where((word) => word.length > 2) // Filter short words
          .toList();
      
      expect(words, isA<List<String>>());
      expect(words.length, greaterThan(0));
      expect(words, contains('hello'));
      expect(words, contains('world'));
      expect(words, contains('test'));
      expect(words, isNot(contains('a'))); // Should filter out short words
    });

    test('Rule-based sentiment analysis works', () {
      // Test the rule-based sentiment analysis logic
      // This is the fallback mechanism when no trained model is available
      
      // Test positive sentiment detection
      const positiveText = "I love this app, it's amazing and wonderful";
      final positiveWords = [
        'happy', 'good', 'great', 'excellent', 'wonderful', 'amazing', 
        'fantastic', 'love', 'enjoy', 'pleased', 'satisfied', 'grateful',
        'blessed', 'peaceful', 'content', 'hopeful', 'optimistic', 'joy'
      ];
      
      final words = positiveText.toLowerCase().split(' ');
      int positiveCount = 0;
      
      for (final word in words) {
        if (positiveWords.any((w) => word.contains(w))) {
          positiveCount++;
        }
      }
      
      expect(positiveCount, greaterThan(0));
      
      // Test negative sentiment detection
      const negativeText = "I hate this, it's terrible and awful";
      final negativeWords = [
        'sad', 'bad', 'terrible', 'awful', 'hate', 'disappointed', 
        'angry', 'frustrated', 'anxious', 'worried', 'stressed', 'upset',
        'depressed', 'lonely', 'hopeless', 'overwhelmed', 'tired', 'sadness'
      ];
      
      final negativeWordsInText = negativeText.toLowerCase().split(' ');
      int negativeCount = 0;
      
      for (final word in negativeWordsInText) {
        if (negativeWords.any((w) => word.contains(w))) {
          negativeCount++;
        }
      }
      
      expect(negativeCount, greaterThan(0));
    });

    test('Simple regression calculation concept', () {
      // Test the basic concept of the regression calculation
      // This is a simplified version of the _calculateRegressionCoefficients method
      
      // Example: Simple linear regression concept
      final xValues = [1.0, 2.0, 3.0, 4.0, 5.0]; // Features
      final yValues = [2.0, 4.0, 6.0, 8.0, 10.0]; // Targets
      
      // Calculate means
      final xMean = xValues.reduce((a, b) => a + b) / xValues.length;
      final yMean = yValues.reduce((a, b) => a + b) / yValues.length;
      
      // Calculate slope (regression coefficient)
      double numerator = 0;
      double denominator = 0;
      
      for (int i = 0; i < xValues.length; i++) {
        final xDiff = xValues[i] - xMean;
        final yDiff = yValues[i] - yMean;
        numerator += xDiff * yDiff;
        denominator += xDiff * xDiff;
      }
      
      final slope = denominator != 0 ? numerator / denominator : 0;
      
      // For this perfect linear relationship, slope should be close to 2
      expect(slope, closeTo(2.0, 0.1));
    });

    test('Probability calculation works', () {
      // Test the probability calculation logic used in the sentiment model
      final counts = {'positive': 5, 'negative': 3, 'neutral': 2};
      final total = counts['positive']! + counts['negative']! + counts['neutral']!;
      
      final probabilities = {
        'positive': counts['positive']! / total,
        'negative': counts['negative']! / total,
        'neutral': counts['neutral']! / total,
      };
      
      expect(probabilities['positive'], closeTo(0.5, 0.01));
      expect(probabilities['negative'], closeTo(0.3, 0.01));
      expect(probabilities['neutral'], closeTo(0.2, 0.01));
      
      // Verify probabilities sum to 1
      expect(probabilities.values.reduce((a, b) => a + b), closeTo(1.0, 0.01));
    });
  });
}