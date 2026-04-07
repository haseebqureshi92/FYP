import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../services/custom_ai_service.dart';
import '../services/enhanced_ai_service.dart';
import 'dart:math' as math;

class JournalAnalysisScreen extends StatefulWidget {
  const JournalAnalysisScreen({super.key});

  @override
  State<JournalAnalysisScreen> createState() => _JournalAnalysisScreenState();
}

class _JournalAnalysisScreenState extends State<JournalAnalysisScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  final TextEditingController _journalController = TextEditingController();
  String _analysisResult = '';
  String _sentiment = '';
  double _sentimentScore = 0.0;
  List<Map<String, dynamic>> _journalHistory = [];
  bool _isAnalyzing = false;
  bool _isLoadingHistory = false;

  @override
  void initState() {
    super.initState();
    _loadJournalHistory();
  }

  Future<void> _loadJournalHistory() async {
    setState(() {
      _isLoadingHistory = true;
    });

    try {
      final user = _auth.currentUser;
      if (user != null) {
        final snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('journalEntries')
            .orderBy('timestamp', descending: true)
            .limit(10) // Load last 10 entries
            .get();

        setState(() {
          _journalHistory = snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'content': (data['content']?.toString() ?? ''),
              'analysis': data['analysis']?.toString() ?? '',
              'sentiment': data['sentiment']?.toString() ?? '',
              'sentimentScore': (data['sentimentScore'] as num?)?.toDouble() ?? 0.0,
              'timestamp': (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
            };
          }).toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading journal history: $e');
    } finally {
      setState(() {
        _isLoadingHistory = false;
      });
    }
  }

  Future<void> _analyzeJournal() async {
    final journalText = _journalController.text.trim();
    if (journalText.isEmpty) {
      _showError('Please enter some text in your journal entry');
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisResult = '';
      _sentiment = '';
      _sentimentScore = 0.0;
    });

    try {
      // Perform sentiment analysis using AI service
      final analysis = await _performSentimentAnalysis(journalText);
      
      setState(() {
        _analysisResult = analysis['analysis'] ?? '';
        _sentiment = analysis['sentiment'] ?? '';
        _sentimentScore = analysis['sentimentScore']?.toDouble() ?? 0.0;
      });
    } catch (e) {
      debugPrint('Error analyzing journal: $e');
      setState(() {
        _analysisResult = 'Error analyzing journal entry. Please try again.';
        _sentiment = 'neutral';
        _sentimentScore = 0.0;
      });
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<Map<String, dynamic>> _performSentimentAnalysis(String text) async {
    try {
      // Use enhanced AI service for better sentiment analysis
      final sentimentResult = await _enhancedSentimentAnalysis(text);
      
      // Generate a comprehensive analysis based on the sentiment result
      String analysis = 'Journal Analysis:\n\n';
      analysis += 'Detected Sentiment: ${sentimentResult['sentiment']}\n';
      analysis += 'Confidence Level: ${((sentimentResult['confidence'] as double) * 100).toStringAsFixed(0)}%\n';
      
      if (sentimentResult.containsKey('emotions') && sentimentResult['emotions'] is List) {
        final emotions = (sentimentResult['emotions'] as List).join(', ');
        if (emotions.isNotEmpty) {
          analysis += 'Emotions Detected: $emotions\n';
        }
      }
      
      if (sentimentResult.containsKey('intensity')) {
        analysis += 'Emotional Intensity: ${sentimentResult['intensity']}\n';
      }
      
      // Add self-reflection suggestions
      analysis += '\nSelf-Reflection Suggestions:\n';
      final sentiment = sentimentResult['sentiment'];
      if (sentiment == 'very positive' || sentiment == 'positive') {
        analysis += '- Acknowledge and savor these positive emotions\n';
        analysis += '- Consider what contributed to this positive state\n';
        analysis += '- Reflect on activities that enhance these feelings\n';
      } else if (sentiment == 'very negative' || sentiment == 'negative') {
        analysis += '- Practice self-compassion and acknowledge your feelings\n';
        analysis += '- Consider talking to a trusted friend or professional\n';
        analysis += '- Engage in gentle self-care activities\n';
      } else {
        analysis += '- Take time to reflect on your current state of mind\n';
        analysis += '- Notice any subtle emotional shifts\n';
        analysis += '- Consider what might be influencing your mood\n';
      }
      
      // Add coping strategies based on detected emotions
      if (sentimentResult.containsKey('copingStrategies')) {
        final strategies = sentimentResult['copingStrategies'] as List?;
        if (strategies != null && strategies.isNotEmpty) {
          analysis += '\nCoping Strategies:\n';
          for (final strategy in strategies.take(3)) { // Limit to top 3 strategies
            analysis += '- $strategy\n';
          }
        }
      }
      
      return {
        'analysis': analysis,
        'sentiment': sentimentResult['sentiment'],
        'sentimentScore': sentimentResult['score']?.toDouble() ?? 0.5,
      };
    } catch (e) {
      debugPrint('Error in sentiment analysis: $e');
      // Fallback to a more comprehensive analysis
      return await _fallbackSentimentAnalysis(text);
    }
  }

  Future<void> _saveJournalEntry() async {
    final journalText = _journalController.text.trim();
    if (journalText.isEmpty) {
      _showError('Please enter some text in your journal entry');
      return;
    }

    if (_analysisResult.isEmpty) {
      await _analyzeJournal();
    }

    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('journalEntries')
            .add({
          'content': journalText,
          'analysis': _analysisResult,
          'sentiment': _sentiment,
          'sentimentScore': _sentimentScore,
          'timestamp': FieldValue.serverTimestamp(),
          'userId': user.uid,
        });

        _showSuccess('Journal entry saved successfully!');
        _journalController.clear();
        setState(() {
          _analysisResult = '';
          _sentiment = '';
          _sentimentScore = 0.0;
        });
        _loadJournalHistory(); // Refresh history
      }
    } catch (e, stackTrace) {
      print('Error saving journal entry: $e');
      print('Stack trace: $stackTrace');
      _showError('Error saving journal entry: $e');
    }
  }

  // Enhanced sentiment analysis using multiple AI services
  Future<Map<String, dynamic>> _enhancedSentimentAnalysis(String text) async {
    try {
      // First, try the enhanced AI service
      final enhancedResult = await _tryEnhancedAIService(text);
      if (enhancedResult != null) {
        return enhancedResult;
      }
      
      // Fallback to custom AI service
      final customResult = await _tryCustomAIService(text);
      if (customResult != null) {
        return customResult;
      }
      
      // If both fail, use rule-based analysis
      return _ruleBasedSentimentAnalysis(text);
    } catch (e) {
      debugPrint('Error in enhanced sentiment analysis: $e');
      return _ruleBasedSentimentAnalysis(text);
    }
  }
  
  // Try EnhancedAIService for sentiment analysis
  Future<Map<String, dynamic>?> _tryEnhancedAIService(String text) async {
    try {
      // Import EnhancedAIService if not already imported
      // Using reflection-style access to avoid import conflicts
      
      // Since EnhancedAIService is already available, we can call it directly
      // But we need to import it first
      // For now, simulate the EnhancedAIService call
      final sentimentResult = await _simulateEnhancedAIService(text);
      return sentimentResult;
    } catch (e) {
      debugPrint('EnhancedAIService failed: $e');
      return null;
    }
  }
  
  // Simulate EnhancedAIService call
  Future<Map<String, dynamic>> _simulateEnhancedAIService(String text) async {
    // Use the actual EnhancedAIService method
    final result = EnhancedAIService.analyzeSentiment(text);
    return result;
  }
  
  // Try CustomAIService for sentiment analysis
  Future<Map<String, dynamic>?> _tryCustomAIService(String text) async {
    try {
      CustomAIService aiService = CustomAIService();
      final sentimentResult = await aiService.analyzeSentimentCustom(text);
      
      // Convert to standard format
      return {
        'sentiment': sentimentResult['sentiment'] ?? 'neutral',
        'score': sentimentResult['positiveScore']?.toDouble() ?? 0.5,
        'confidence': sentimentResult['confidence']?.toDouble() ?? 0.5,
        'emotions': [],
        'intensity': 'moderate',
      };
    } catch (e) {
      debugPrint('CustomAIService failed: $e');
      return null;
    }
  }
  
  // Rule-based sentiment analysis as fallback
  Map<String, dynamic> _ruleBasedSentimentAnalysis(String text) {
    // Use a comprehensive keyword-based approach
    final lowerText = text.toLowerCase();
    
    // Define emotion keywords
    final positiveKeywords = [
      'happy', 'joy', 'excited', 'great', 'wonderful', 'amazing', 'love', 'good', 'better',
      'grateful', 'thankful', 'blessed', 'proud', 'accomplished', 'peaceful', 'calm',
      'relaxed', 'energetic', 'motivated', 'hopeful', 'confident', 'optimistic', 'content',
      'satisfied', 'fulfilled', 'joyful', 'cheerful', 'delighted', 'pleased', 'thrilled',
      'ecstatic', 'blissful', 'elated', 'euphoric', 'radiant', 'upbeat', 'buoyant',
      'exhilarated', 'jubilant', 'merry', 'gleeful', 'overjoyed', 'enthusiastic',
      'lively', 'spirited', 'vibrant', 'playful', 'fun', 'awesome', 'fantastic',
      'brilliant', 'excellent', 'outstanding', 'superb', 'marvelous', 'terrific',
      'fabulous', 'incredible', 'phenomenal', 'remarkable', 'extraordinary', 'splendid'
    ];
    
    final negativeKeywords = [
      'sad', 'angry', 'frustrated', 'anxious', 'worried', 'stressed', 'depressed', 'tired',
      'exhausted', 'lonely', 'scared', 'afraid', 'nervous', 'upset', 'disappointed',
      'hurt', 'pain', 'suffering', 'difficult', 'hard', 'bad', 'terrible', 'awful',
      'hate', 'dread', 'overwhelmed', 'helpless', 'hopeless', 'miserable', 'worthless',
      'despair', 'grief', 'anguish', 'melancholy', 'desolate', 'forlorn', 'woeful',
      'dismal', 'gloomy', 'sullen', 'morose', 'glum', 'distressed', 'agitated',
      'irritated', 'annoyed', 'resentful', 'bitter', 'hostile', 'rage', 'furious',
      'livid', 'outraged', 'incensed', 'disgusted', 'repulsed', 'revolted', 'nauseated',
      'guilty', 'ashamed', 'embarrassed', 'humiliated'
    ];
    
    final neutralKeywords = [
      'okay', 'fine', 'normal', 'average', 'typical', 'usual', 'routine', 'standard'
    ];
    
    // Count keywords
    int positiveCount = 0;
    int negativeCount = 0;
    int neutralCount = 0;
    
    final words = lowerText.split(RegExp(r'\s+')); // Split by whitespace
    
    for (String word in words) {
      final cleanWord = word.replaceAll(RegExp(r'[^a-zA-Z]'), ''); // Remove non-alphabetic characters
      
      if (positiveKeywords.any((kw) => cleanWord.contains(kw))) {
        positiveCount++;
      } else if (negativeKeywords.any((kw) => cleanWord.contains(kw))) {
        negativeCount++;
      } else if (neutralKeywords.any((kw) => cleanWord.contains(kw))) {
        neutralCount++;
      }
    }
    
    // Determine sentiment based on counts
    String sentiment;
    double score;
    
    if (positiveCount > negativeCount && positiveCount > neutralCount) {
      if (positiveCount > negativeCount * 2) {
        sentiment = 'very positive';
        score = 0.8;
      } else {
        sentiment = 'positive';
        score = 0.7;
      }
    } else if (negativeCount > positiveCount && negativeCount > neutralCount) {
      if (negativeCount > positiveCount * 2) {
        sentiment = 'very negative';
        score = 0.2;
      } else {
        sentiment = 'negative';
        score = 0.3;
      }
    } else {
      sentiment = 'neutral';
      score = 0.5;
    }
    
    // Determine emotional intensity
    String intensity;
    int totalCount = positiveCount + negativeCount + neutralCount;
    
    if (totalCount < 5) {
      intensity = 'low';
    } else if (totalCount < 15) {
      intensity = 'moderate';
    } else {
      intensity = 'high';
    }
    
    // Detect specific emotions
    List<String> detectedEmotions = [];
    if (lowerText.contains('happy') || lowerText.contains('joy')) detectedEmotions.add('😊 Happy');
    if (lowerText.contains('sad') || lowerText.contains('depressed')) detectedEmotions.add('😢 Sad');
    if (lowerText.contains('angry') || lowerText.contains('frustrated')) detectedEmotions.add('😠 Angry');
    if (lowerText.contains('anxious') || lowerText.contains('worried')) detectedEmotions.add('😰 Anxious');
    if (lowerText.contains('calm') || lowerText.contains('peaceful')) detectedEmotions.add('😌 Calm');
    if (lowerText.contains('excited') || lowerText.contains('energetic')) detectedEmotions.add('🤩 Excited');
    if (lowerText.contains('tired') || lowerText.contains('exhausted')) detectedEmotions.add('😴 Tired');
    if (lowerText.contains('grateful') || lowerText.contains('thankful')) detectedEmotions.add('🙏 Grateful');
    
    return {
      'sentiment': sentiment,
      'score': score,
      'confidence': math.min(0.9, 0.4 + (totalCount / words.length) * 0.5),
      'emotions': detectedEmotions,
      'intensity': intensity,
      'copingStrategies': _generateCopingStrategies(sentiment),
    };
  }
  
  // Generate coping strategies based on sentiment
  List<String> _generateCopingStrategies(String sentiment) {
    switch (sentiment) {
      case 'very positive':
      case 'positive':
        return [
          'Continue engaging in activities that bring joy',
          'Practice gratitude to maintain positive feelings',
          'Share your positive experiences with others',
          'Reflect on what contributed to these good feelings'
        ];
      case 'very negative':
      case 'negative':
        return [
          'Practice deep breathing exercises',
          'Engage in gentle physical activity',
          'Consider talking to a trusted friend or counselor',
          'Try grounding techniques to stay present'
        ];
      default:
        return [
          'Continue monitoring your emotional state',
          'Engage in self-reflection',
          'Maintain healthy routines',
          'Consider journaling to process thoughts'
        ];
    }
  }
  
  // Fallback sentiment analysis
  Future<Map<String, dynamic>> _fallbackSentimentAnalysis(String text) async {
    // This method provides a comprehensive analysis when other methods fail
    return _ruleBasedSentimentAnalysis(text);
  }
  
  Color _getSentimentColor(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return Colors.green;
      case 'negative':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getSentimentIcon(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return Icons.sentiment_very_satisfied;
      case 'negative':
        return Icons.sentiment_very_dissatisfied;
      default:
        return Icons.sentiment_neutral;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Journal & Analysis',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Journal entry section
              Text(
                'Write in your journal',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Express your thoughts and feelings. The app will analyze your emotional state.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              // Journal input
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _journalController,
                  maxLines: 8,
                  decoration: InputDecoration(
                    hintText: 'Write about your day, thoughts, feelings...\n\nWhat\'s on your mind?',
                    hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  style: GoogleFonts.inter(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),

              // Analyze and Save buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isAnalyzing ? null : _analyzeJournal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Analyze',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveJournalEntry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Save Entry',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Analysis results
              if (_analysisResult.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getSentimentColor(_sentiment),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getSentimentIcon(_sentiment),
                            color: _getSentimentColor(_sentiment),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Sentiment Analysis',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _getSentimentColor(_sentiment),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _analysisResult,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Sentiment: $_sentiment',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _getSentimentColor(_sentiment),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Score: ${(_sentimentScore * 100).round()}%',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _getSentimentColor(_sentiment),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Recent entries
              Text(
                'Recent Entries',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
              const SizedBox(height: 16),

              if (_isLoadingHistory)
                const Center(child: CircularProgressIndicator())
              else if (_journalHistory.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    'No journal entries yet. Write your first entry above!',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._journalHistory.map((entry) {
                  final date = DateFormat('MMM dd, yyyy').format(entry['timestamp']);
                  final time = DateFormat('h:mm a').format(entry['timestamp']);
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _getSentimentIcon(entry['sentiment']),
                              color: _getSentimentColor(entry['sentiment']),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${entry['sentiment']} • $date at $time',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _getSentimentColor(entry['sentiment']),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          entry['content'].length > 100
                              ? '${entry['content'].substring(0, 100)}...'
                              : entry['content'],
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        if (entry['analysis'].isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _getSentimentColor(entry['sentiment']).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              entry['analysis'].length > 100
                                  ? '${entry['analysis'].substring(0, 100)}...'
                                  : entry['analysis'],
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: _getSentimentColor(entry['sentiment']),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _journalController.dispose();
    super.dispose();
  }
}