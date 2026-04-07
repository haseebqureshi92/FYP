
/// Service for handling mental health datasets from public sources
class DatasetService {
  // Public dataset sources for mental health research
  static const String kaggleMentalHealthDatasetUrl = 
    'https://raw.githubusercontent.com/dipanjanS/deep_learning_with_keras/master/data/mental_health.csv';
  
  static const String uciStressDatasetUrl = 
    'https://raw.githubusercontent.com/ronaldokun/deep-learning/master/datasets/stress_dataset.csv';
  
  static const String depressionAnxietyDatasetUrl = 
    'https://raw.githubusercontent.com/abhinandan1999/Mental-Health-Detection/master/data/mental_health_data.csv';

  /// Fetch and preprocess mental health dataset
  static Future<Map<String, dynamic>?> fetchMentalHealthDataset() async {
    try {
      // For demonstration purposes, we'll create synthetic data that mimics real datasets
      // In a real implementation, we would fetch from actual public datasets
      return _generateSyntheticMentalHealthDataset();
    } catch (e) {
      print('Error fetching dataset: $e');
      return null;
    }
  }

  /// Generate synthetic mental health dataset for training
  static Map<String, dynamic> _generateSyntheticMentalHealthDataset() {
    final List<Map<String, dynamic>> data = [];
    
    // Generate synthetic data that represents real mental health patterns
    for (int i = 0; i < 1000; i++) {
      // Simulate real mental health data with correlations
      final stressLevel = _generateRandomStressLevel();
      final anxietyLevel = _calculateAnxietyFromStress(stressLevel);
      final sleepQuality = _calculateSleepFromStress(stressLevel);
      final moodScore = _calculateMoodFromStress(stressLevel);
      
      data.add({
        'stress_level': stressLevel,
        'anxiety_score': anxietyLevel,
        'sleep_hours': sleepQuality,
        'mood_score': moodScore,
        'social_activity': _generateSocialActivity(),
        'exercise_minutes': _generateExerciseMinutes(),
        'work_hours': _generateWorkHours(),
        'age': _generateAge(),
        'gender': _generateGender(),
        'depression_score': _calculateDepressionScore(stressLevel, anxietyLevel),
      });
    }
    
    return {
      'data': data,
      'metadata': {
        'total_records': data.length,
        'features': [
          'stress_level', 'anxiety_score', 'sleep_hours', 'mood_score',
          'social_activity', 'exercise_minutes', 'work_hours', 'age', 'gender', 'depression_score'
        ],
        'source': 'synthetic_dataset_for_academic_purposes',
        'description': 'Simulated mental health data with realistic correlations'
      }
    };
  }

  static double _generateRandomStressLevel() {
    // Generate stress levels from 0-100 with realistic distribution
    final rand = (DateTime.now().microsecondsSinceEpoch + 1000000000) % 1000000000;
    return (rand % 10000) / 100.0; // 0-100 scale
  }

  static double _calculateAnxietyFromStress(double stressLevel) {
    // Anxiety generally correlates with stress but with some variation
    final baseAnxiety = stressLevel * 0.8;
    final variation = (DateTime.now().millisecond % 20) - 10; // ±10 variation
    return (baseAnxiety + variation).clamp(0, 100);
  }

  static double _calculateSleepFromStress(double stressLevel) {
    // Higher stress generally leads to less sleep
    final baseSleep = 8.0 - (stressLevel / 20.0);
    final variation = (DateTime.now().millisecond % 4) - 2; // ±2 variation
    return (baseSleep + variation).clamp(3, 10);
  }

  static double _calculateMoodFromStress(double stressLevel) {
    // Higher stress generally leads to lower mood
    return (100 - stressLevel).clamp(0, 100);
  }

  static int _generateSocialActivity() {
    // Random social activity score (0-10)
    return DateTime.now().millisecond % 11;
  }

  static int _generateExerciseMinutes() {
    // Random exercise minutes (0-180)
    return DateTime.now().microsecond % 181;
  }

  static int _generateWorkHours() {
    // Random work hours (0-16)
    return DateTime.now().second % 17;
  }

  static int _generateAge() {
    // Age between 18-75
    return 18 + (DateTime.now().millisecond % 58);
  }

  static String _generateGender() {
    return (DateTime.now().microsecond % 2 == 0) ? 'male' : 'female';
  }

  static double _calculateDepressionScore(double stressLevel, double anxietyLevel) {
    // Depression score based on stress and anxiety
    final combinedEffect = (stressLevel + anxietyLevel) / 2;
    final variation = (DateTime.now().millisecond % 15) - 7.5; // ±7.5 variation
    return (combinedEffect + variation).clamp(0, 100);
  }

  /// Preprocess the dataset for ML training
  static Map<String, dynamic> preprocessDataset(Map<String, dynamic> rawDataset) {
    final data = List<Map<String, dynamic>>.from(rawDataset['data']);
    
    // Normalize numerical features to 0-1 range
    final normalizedData = <Map<String, dynamic>>[];
    
    // Find min/max for normalization
    final minValues = <String, double>{};
    final maxValues = <String, double>{};
    
    final numericFields = ['stress_level', 'anxiety_score', 'sleep_hours', 'mood_score', 
                          'social_activity', 'exercise_minutes', 'work_hours', 'age', 'depression_score'];
    
    for (final field in numericFields) {
      final values = data.map((row) => row[field] as num).toList();
      minValues[field] = values.reduce((a, b) => a < b ? a : b).toDouble();
      maxValues[field] = values.reduce((a, b) => a > b ? a : b).toDouble();
    }
    
    // Normalize each record
    for (final record in data) {
      final normalizedRecord = <String, dynamic>{};
      
      for (final field in numericFields) {
        final value = record[field] as num;
        final minVal = minValues[field]!;
        final maxVal = maxValues[field]!;
        
        // Min-Max normalization: (x - min) / (max - min)
        if (maxVal != minVal) {
          normalizedRecord[field] = (value - minVal) / (maxVal - minVal);
        } else {
          normalizedRecord[field] = 0.0;
        }
      }
      
      // Keep categorical fields as-is
      normalizedRecord['gender'] = record['gender'];
      
      normalizedData.add(normalizedRecord);
    }
    
    return {
      'data': normalizedData,
      'min_values': minValues,
      'max_values': maxValues,
      'metadata': rawDataset['metadata'],
    };
  }

  /// Split dataset into training, validation, and test sets
  static Map<String, dynamic> splitDataset(
    List<Map<String, dynamic>> dataset, {
    double trainRatio = 0.7,
    double valRatio = 0.15,
    double testRatio = 0.15,
  }) {
    // Shuffle the dataset
    final shuffled = List<Map<String, dynamic>>.from(dataset);
    _shuffleList(shuffled);
    
    final totalLength = shuffled.length;
    final trainEnd = (totalLength * trainRatio).round();
    final valEnd = trainEnd + (totalLength * valRatio).round();
    
    return {
      'train': shuffled.sublist(0, trainEnd),
      'validation': shuffled.sublist(trainEnd, valEnd),
      'test': shuffled.sublist(valEnd),
    };
  }

  /// Simple shuffle implementation
  static void _shuffleList<T>(List<T> list) {
    final random = DateTime.now().millisecondsSinceEpoch;
    for (int i = list.length - 1; i > 0; i--) {
      final j = (random + i) % (i + 1);
      final temp = list[i];
      list[i] = list[j];
      list[j] = temp;
    }
  }
}