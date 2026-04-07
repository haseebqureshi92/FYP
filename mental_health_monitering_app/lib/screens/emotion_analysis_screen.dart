import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/pro_ai_service.dart';

class EmotionAnalysisScreen extends StatefulWidget {
  const EmotionAnalysisScreen({super.key});

  @override
  State<EmotionAnalysisScreen> createState() => _EmotionAnalysisScreenState();
}

class _EmotionAnalysisScreenState extends State<EmotionAnalysisScreen> {
  final TextEditingController _textController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Map<String, dynamic>? _emotionAnalysis;
  List<Map<String, dynamic>> _moodHistory = [];
  bool _isAnalyzing = false;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _loadMoodHistory();
  }

  Future<void> _loadMoodHistory() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      setState(() {
        _moodHistory = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'mood': data['mood'] ?? 3,
            'timestamp': data['timestamp'],
            'activities': data['activities'] ?? [],
          };
        }).toList();
      });
      
      // Set mood history in the AI service
      ProAIService.setMoodHistory(_moodHistory);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _analyzeEmotions() async {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some text to analyze')),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _showResults = false;
    });

    // Simulate processing time for better UX
    await Future.delayed(const Duration(milliseconds: 800));

    // Analyze emotions using our advanced AI service
    final analysis = await ProAIService.analyzeEmotionsDeeply(
      _textController.text.trim(),
      _moodHistory,
    );

    setState(() {
      _emotionAnalysis = analysis;
      _isAnalyzing = false;
      _showResults = true;
    });

    // Add to history for context awareness
    ProAIService.addMessageToHistory('user_emotion_analysis', _textController.text.trim());
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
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
                color: isDarkMode ? Colors.purple.shade900 : Colors.purple.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology,
                color: Colors.purple,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Emotion Analysis',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _textController.clear();
                _emotionAnalysis = null;
                _showResults = false;
              });
            },
            tooltip: 'Clear analysis',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [Colors.purple.shade900, Colors.grey.shade900]
                : [Colors.purple.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section
              Text(
                'Deep Emotion Analysis',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 600.ms),
              const SizedBox(height: 8),
              Text(
                'Share your thoughts to get detailed emotional insights',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 600.ms),
              const SizedBox(height: 24),

              // Text input area
              Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Share your thoughts:',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _textController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'Describe how you\'re feeling...',
                          hintStyle: GoogleFonts.inter(
                            color: isDarkMode ? Colors.white54 : Colors.grey.shade400,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.purple,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
                        ),
                        style: GoogleFonts.inter(
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isAnalyzing ? null : _analyzeEmotions,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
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
                                  'Analyze My Emotions',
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
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 600.ms)
                  .slideY(begin: 0.1, end: 0),

              const SizedBox(height: 24),

              // Results section
              if (_showResults && _emotionAnalysis != null)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Current emotional state
                        _buildAnalysisCard(
                          context,
                          'Current Emotional State',
                          _buildCurrentEmotionContent(),
                          Icons.mood,
                          Colors.purple,
                        ),

                        const SizedBox(height: 20),

                        // Emotional categories
                        _buildAnalysisCard(
                          context,
                          'Emotional Categories',
                          _buildEmotionCategoriesContent(),
                          Icons.category,
                          Colors.indigo,
                        ),

                        const SizedBox(height: 20),

                        // Personalized recommendations
                        _buildAnalysisCard(
                          context,
                          'Personalized Recommendations',
                          _buildRecommendationsContent(),
                          Icons.lightbulb,
                          Colors.teal,
                        ),

                        const SizedBox(height: 20),

                        // Mood patterns (if available)
                        if ((_emotionAnalysis!['patterns'] as Map<String, dynamic>?)?['hasPatterns'] as bool? ?? false)
                          _buildAnalysisCard(
                            context,
                            'Your Mood Patterns',
                            _buildMoodPatternsContent(),
                            Icons.show_chart,
                            const Color.fromARGB(255, 105, 90, 68),
                          ),
                      ],
                    ),
                  ),
                ),

              // Empty state
              if (!_showResults)
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.psychology_outlined,
                            size: 80,
                            color: isDarkMode ? Colors.white38 : Colors.grey.shade400,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Share your thoughts to get detailed emotional insights',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Our AI will analyze your emotions and provide personalized recommendations',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: isDarkMode ? Colors.white54 : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisCard(
    BuildContext context,
    String title,
    Widget content,
    IconData icon,
    Color color,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 10,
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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildCurrentEmotionContent() {
    final currentAnalysis = _emotionAnalysis!['current'] as Map<String, dynamic>;
    final emotions = (currentAnalysis['emotions'] as List?)?.cast<String>() ?? [];
    final sentiment = currentAnalysis['sentiment'] as String;
    final score = currentAnalysis['score'] as double;
    final confidence = currentAnalysis['confidence'] as double;
    final intensity = currentAnalysis['intensity'] as String;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Emotion tags
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: emotions.map((emotion) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.purple.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    emotion,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Sentiment meter
        Text(
          'Emotional Sentiment',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: score,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(
              score > 0.7
                  ? Colors.green
                  : score > 0.5
                      ? Colors.lightGreen
                      : score > 0.3
                          ? Colors.orange
                          : Colors.red,
            ),
            minHeight: 12,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Negative',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white54
                    : Colors.grey.shade600,
              ),
            ),
            Text(
              sentiment.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
            Text(
              'Positive',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white54
                    : Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Additional metrics
        Row(
          children: [
            _buildMetricChip('Confidence', '${(confidence * 100).round()}%', Colors.blue),
            const SizedBox(width: 12),
            _buildMetricChip('Intensity', intensity.toUpperCase(), Colors.purple),
          ],
        ),
      ],
    );
  }

  Widget _buildEmotionCategoriesContent() {
    final currentAnalysis = _emotionAnalysis!['current'] as Map<String, dynamic>;
    final emotionCategories = currentAnalysis['emotionCategories'] as Map<String, dynamic>;

    // Filter out categories with zero scores
    final nonZeroCategories = emotionCategories.entries
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // Sort by value descending

    if (nonZeroCategories.isEmpty) {
      return Text(
        'No significant emotional categories detected.',
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white70
              : Colors.grey.shade600,
        ),
      );
    }

    return Column(
      children: nonZeroCategories.take(5).map((entry) {
        final categoryName = entry.key;
        final score = entry.value as double;
        final percentage = (score * 100).round();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _capitalize(categoryName),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  Text(
                    '$percentage%',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: score / 5.0, // Normalize to 0-1 range
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getEmotionColor(categoryName),
                  ),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecommendationsContent() {
    final recommendations = (_emotionAnalysis!['recommendations'] as List?)?.cast<String>() ?? [];

    if (recommendations.isEmpty) {
      return Text(
        'No specific recommendations at this time.',
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white70
              : Colors.grey.shade600,
        ),
      );
    }

    return Column(
      children: recommendations.asMap().entries.map((entry) {
        final index = entry.key;
        final recommendation = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  recommendation,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.5,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMoodPatternsContent() {
    final patterns = _emotionAnalysis!['patterns'] as Map<String, dynamic>;
    final bestDay = patterns['bestDay'] as String?;
    final worstDay = patterns['worstDay'] as String?;
    final bestTime = patterns['bestTime'] as String?;
    final topActivities = patterns['topActivities'] as List? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bestDay != null)
          _buildPatternItem('Best Day', bestDay, Icons.calendar_today, Colors.green),
        if (worstDay != null)
          _buildPatternItem('Challenging Day', worstDay, Icons.calendar_today, Colors.orange),
        if (bestTime != null)
          _buildPatternItem('Best Time', bestTime, Icons.access_time, Colors.blue),
        if (topActivities.isNotEmpty)
          _buildPatternItem(
            'Mood-Boosting Activities',
            topActivities.take(2).map((a) => (a as Map<String, dynamic>)['activity'] as String? ?? '').join(', '),
            Icons.local_activity,
            Colors.purple,
          ),
      ],
    );
  }

  Widget _buildPatternItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.grey.shade600,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Color _getEmotionColor(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'joy':
        return Colors.green;
      case 'sadness':
        return Colors.blue;
      case 'anger':
        return Colors.red;
      case 'anxiety':
        return Colors.orange;
      case 'fear':
        return Colors.purple;
      case 'stress':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }
}