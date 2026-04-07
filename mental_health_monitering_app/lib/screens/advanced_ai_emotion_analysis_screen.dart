import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/pro_ai_service.dart';

class AdvancedAIEmotionAnalysisScreen extends StatefulWidget {
  final bool isUrdu;

  const AdvancedAIEmotionAnalysisScreen({super.key, required this.isUrdu});

  @override
  State<AdvancedAIEmotionAnalysisScreen> createState() => _AdvancedAIEmotionAnalysisScreenState();
}

class _AdvancedAIEmotionAnalysisScreenState extends State<AdvancedAIEmotionAnalysisScreen> {
  final TextEditingController _textController = TextEditingController();
  
  // Helper method to safely convert value to double
  double _toDoubleSafe(dynamic value) {
    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value) ?? 0.0;
    } else {
      return 0.0;
    }
  }
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;
  List<Map<String, dynamic>> _previousAnalyses = [];
  
  // Note: Using ProAIService static methods directly, no instance needed

  @override
  void initState() {
    super.initState();
    _loadPreviousAnalyses();
  }

  Future<void> _loadPreviousAnalyses() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('emotion_analyses')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      setState(() {
        _previousAnalyses = snapshot.docs.map((doc) => doc.data()).toList();
      });
    } catch (e) {
      // Handle error silently in production
    }
  }

  // Add the missing _saveAnalysis method
  Future<void> _saveAnalysis(Map<String, dynamic> result) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('emotion_analyses')
          .add({
        'text': _textController.text,
        'result': result,
        'timestamp': FieldValue.serverTimestamp(),
        'sentiment': result['sentiment'] ?? '',
        'confidence': result['confidence'] ?? 0.0,
        'positiveScore': result['positiveScore'] ?? 0.0,
        'negativeScore': result['negativeScore'] ?? 0.0,
      });
      
      // Reload previous analyses to include the new one
      await _loadPreviousAnalyses();
    } catch (e) {
      // Handle error silently in production
    }
  }

  Future<void> _analyzeText() async {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isUrdu 
              ? 'برائے کرم متن درج کریں' 
              : 'Please enter some text'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Use the enhanced analysis function that provides more detailed results
      final sentimentResult = await _analyzeSentimentWithEnhancedDetails(_textController.text);
      
      setState(() {
        _analysisResult = sentimentResult;
        _isAnalyzing = false;
      });

      // Save to history
      await _saveAnalysis(sentimentResult);
      
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isUrdu 
              ? 'تجزیہ میں خرابی ہوئی' 
              : 'Analysis failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // Enhanced sentiment analysis with more detailed emotional breakdown
  Future<Map<String, dynamic>> _analyzeSentimentWithEnhancedDetails(String text) async {
    try {
      // Use ProAIService for the main analysis
      final sentimentResult = await ProAIService.analyzeSentiment(text);
      
      // If the confidence is low or sentiment is neutral, perform additional analysis
      final confidence = sentimentResult['confidence'] as double? ?? 0.5;
      final sentiment = sentimentResult['sentiment'] as String? ?? 'neutral';
      
      // If we have low confidence or neutral result, enrich it with additional context
      if (confidence < 0.7 || sentiment.toLowerCase().contains('neutral')) {
        // Perform additional analysis to improve authenticity
        final enhancedResult = await _performEnhancedEmotionalAnalysis(text);
        
        // Merge results, giving priority to the enhanced analysis
        return {
          ...sentimentResult,
          'sentiment': enhancedResult['sentiment'],
          'confidence': enhancedResult['confidence'],
          'emotions': enhancedResult['emotions'],
          'dominantEmotion': enhancedResult['dominantEmotion'],
          'intensity': enhancedResult['intensity'],
          'emotionCategories': enhancedResult['emotionCategories'],
        };
      }
      
      return sentimentResult;
    } catch (e) {
      // Fallback to basic analysis if enhanced analysis fails
      return await ProAIService.analyzeSentiment(text);
    }
  }
  
  // Perform enhanced emotional analysis to provide more authentic results
  Future<Map<String, dynamic>> _performEnhancedEmotionalAnalysis(String text) async {
    final lowerText = text.toLowerCase();
    
    // More comprehensive emotional keywords with weights and categories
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
      'highly': 1.2, 'exceedingly': 1.4, 'exceptionally': 1.3, 'unusually': 1.1,
      'particularly': 1.1, 'especially': 1.2, 'remarkably': 1.2, 'significantly': 1.1,
      'substantially': 1.1, 'considerably': 1.1, 'decidedly': 1.2, 'distinctly': 1.1,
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
        if (category == 'joy') {
          positiveScore += score;
        } else {
          negativeScore += score;
        }
      } else if (score < 0) {
        if (category == 'joy') {
          negativeScore += score.abs();
        } else {
          positiveScore += score.abs();
        }
      }
    });
    
    final totalScore = positiveScore + negativeScore;
    double score;
    String sentiment;
    double confidence;
    
    if (totalScore == 0) {
      score = 0.5;
      sentiment = 'complex emotional state';
      confidence = 0.4; // Slightly higher than default for effort
    } else {
      score = (positiveScore / totalScore).clamp(0.0, 1.0);
      confidence = (totalScore / textWords.length * 3).clamp(0.4, 1.0); // Increased minimum confidence
      
      if (score >= 0.8) {
        sentiment = 'very positive emotional state';
      } else if (score >= 0.6) {
        sentiment = 'positive emotional state';
      } else if (score >= 0.4) {
        sentiment = 'balanced emotional state';
      } else if (score >= 0.2) {
        sentiment = 'challenging emotional state';
      } else {
        sentiment = 'difficult emotional state';
      }
    }
    
    // Determine dominant emotion category
    String dominantEmotion = 'neutral';
    double maxCategoryScore = 0.0;
    
    emotionCategories.forEach((category, score) {
      if (score.abs() > maxCategoryScore) {
        maxCategoryScore = score.abs();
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
    if (dominantEmotion == 'joy') emotions.add('😄 Feeling Joyful');
    if (dominantEmotion == 'sadness') emotions.add('😢 Feeling Down');
    if (dominantEmotion == 'anger') emotions.add('😠 Feeling Frustrated');
    if (dominantEmotion == 'anxiety') emotions.add('😰 Feeling Anxious');
    if (dominantEmotion == 'fear') emotions.add('😨 Feeling Fearful');
    if (dominantEmotion == 'stress') emotions.add('😓 Feeling Stressed');
    if (dominantEmotion == 'fatigue') emotions.add('😴 Feeling Tired');
    if (dominantEmotion == 'confusion') emotions.add('🤔 Feeling Uncertain');
    if (dominantEmotion == 'apathy') emotions.add('😑 Feeling Disconnected');
    if (dominantEmotion == 'surprise') emotions.add('😲 Feeling Surprised');
    if (dominantEmotion == 'shame') emotions.add('😳 Feeling Self-Conscious');
    if (dominantEmotion == 'guilt') emotions.add('😔 Feeling Remorseful');
    if (dominantEmotion == 'envy') emotions.add('😒 Feeling Jealous');
    
    // Generate emotional insights
    final insights = <String>[];
    if (positiveScore > negativeScore * 1.5) {
      insights.add('Your positive emotions significantly outweigh negative ones');
    } else if (negativeScore > positiveScore * 1.5) {
      insights.add('Your emotional state shows more negative feelings that may need attention');
    } else {
      insights.add('Your emotional state shows a mix of feelings which is completely normal');
    }
    
    if (maxCategoryScore > 3.0) {
      insights.add('The most prominent emotion is $dominantEmotion which may be influencing your current state');
    }
    
    return {
      'sentiment': sentiment,
      'score': score,
      'emotions': emotions.isEmpty ? ['😐 Processing Emotions...'] : emotions,
      'keywords': foundKeywords,
      'confidence': confidence,
      'positiveScore': positiveScore,
      'negativeScore': negativeScore,
      'wordCount': textWords.length,
      'dominantEmotion': dominantEmotion,
      'intensity': intensityLevel,
      'emotionCategories': emotionCategories,
      'insights': insights,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.deepPurple.shade900 : Colors.deepPurple.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.deepPurple,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Advanced AI Emotion Analysis',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [Colors.deepPurple.shade900, Colors.grey.shade900]
                : [Colors.deepPurple.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Input Section
                Container(
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: isDarkMode
                            ? Colors.black.withValues(alpha: 0.3)
                            : Colors.grey.withValues(alpha: 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analyze Text Emotion',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _textController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Enter text to analyze emotions...',
                            hintStyle: GoogleFonts.inter(
                              color: isDarkMode ? Colors.white30 : Colors.grey.shade400,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.all(16),
                          ),
                          style: GoogleFonts.inter(
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isAnalyzing ? null : _analyzeText,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isAnalyzing
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Analyzing...',
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    'Analyze with AI',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Results Section
                if (_analysisResult != null) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: isDarkMode
                              ? Colors.black.withValues(alpha: 0.3)
                              : Colors.grey.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.sentiment_satisfied_alt,
                                color: _getSentimentColor(_analysisResult?['sentiment'] ?? 'neutral'),
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'AI Analysis Result',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Sentiment Display
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _getSentimentBackgroundColor(_analysisResult?['sentiment'] ?? 'neutral').withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getSentimentColor(_analysisResult?['sentiment'] ?? 'neutral'),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Sentiment',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _getSentimentColor(_analysisResult?['sentiment'] ?? 'neutral'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatSentiment(_analysisResult?['sentiment'] ?? 'neutral'),
                                  style: GoogleFonts.inter(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: _getSentimentColor(_analysisResult?['sentiment'] ?? 'neutral'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Confidence: ${( (_analysisResult?['confidence'] ?? 0.5) * 100 ).toStringAsFixed(1)}%',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Emotion Scores
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Positive',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.green,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        (_analysisResult?['positiveScore'] ?? 0.5).toStringAsFixed(2),
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Negative',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        (_analysisResult?['negativeScore'] ?? 0.5).toStringAsFixed(2),
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (_previousAnalyses.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: isDarkMode
                              ? Colors.black.withValues(alpha: 0.3)
                              : Colors.grey.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.history,
                                color: Colors.blue,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Previous Analyses',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ..._previousAnalyses.map((analysis) {
                            final timestamp = analysis['timestamp'] as Timestamp?;
                            final date = timestamp != null ? timestamp.toDate() : DateTime.now();
                            
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      analysis['text'] != null 
                                        ? '${analysis['text'].toString().substring(0, 
                                            analysis['text'].toString().length > 50 
                                              ? 50 
                                              : analysis['text'].toString().length
                                          )}...' 
                                        : '',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getSentimentColor(analysis['sentiment']?.toString() ?? '').withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: _getSentimentColor(analysis['sentiment']?.toString() ?? ''),
                                            ),
                                          ),
                                          child: Text(
                                            _formatSentiment(analysis['sentiment']?.toString() ?? ''),
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: _getSentimentColor(analysis['sentiment']?.toString() ?? ''),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Confidence: ${(_toDoubleSafe(analysis['confidence']) * 100).toStringAsFixed(0)}%',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: isDarkMode ? Colors.white60 : Colors.grey.shade500,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '\\${date.hour}:\\${date.minute.toString().padLeft(2, '0')}',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: isDarkMode ? Colors.white60 : Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

Color _getSentimentColor(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return Colors.green;
      case 'negative':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _getSentimentBackgroundColor(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return Colors.green;
      case 'negative':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _formatSentiment(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return 'Positive';
      case 'negative':
        return 'Negative';
      default:
        return 'Neutral';
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}