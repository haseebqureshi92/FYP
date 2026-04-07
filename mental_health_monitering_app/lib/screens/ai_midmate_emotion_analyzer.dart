// ai_midmate_emotion_analyzer.dart
// Emotion analysis component for the AI Midmate Assistant

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';

class AIMidmateEmotionAnalyzer extends StatefulWidget {
  const AIMidmateEmotionAnalyzer({super.key});

  @override
  _AIMidmateEmotionAnalyzerState createState() => _AIMidmateEmotionAnalyzerState();
}

class _AIMidmateEmotionAnalyzerState extends State<AIMidmateEmotionAnalyzer> {
  final TextEditingController _inputController = TextEditingController();
  final AIMidmateAssistantService _assistantService = AIMidmateAssistantService();
  
  Map<String, dynamic>? _analysisResult;
  bool _isLoading = false;
  String _error = '';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _analyzeEmotion() async {
    final input = _inputController.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = '';
      _analysisResult = null;
    });

    try {
      final result = await _assistantService.analyzeEmotions(input);
      
      if (result['success']) {
        setState(() {
          _analysisResult = result['data'];
        });
      } else {
        setState(() {
          _error = result['error'] ?? 'Failed to analyze emotions';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error analyzing emotions: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Emotion Analyzer',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF64B5F6),
                      Color(0xFF2196F3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emotion Analysis',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Share how you\'re feeling and get AI-powered insights about your emotional state',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, end: 0),

              const SizedBox(height: 24),

              // Input area
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _inputController,
                        decoration: const InputDecoration(
                          labelText: 'Describe how you\'re feeling...',
                          border: InputBorder.none,
                          hintText: 'e.g., "I\'ve been feeling overwhelmed and anxious lately"',
                        ),
                        maxLines: 4,
                        minLines: 3,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _analyzeEmotion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2196F3),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text('Analyze Emotions'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Results section
              if (_error.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red[600]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _error,
                          style: GoogleFonts.inter(color: Colors.red[700]),
                        ),
                      ),
                    ],
                  ),
                )
              else if (_analysisResult != null)
                _buildAnalysisResults()
              else if (!_isLoading)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.psychology_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Enter your thoughts above to analyze your emotions',
                          style: GoogleFonts.inter(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisResults() {
    if (_analysisResult == null) return const SizedBox();

    final primaryEmotion = _analysisResult!['primary_emotion'] ?? 'neutral';
    final intensity = (_analysisResult!['intensity'] ?? 5).toDouble();
    final confidence = (_analysisResult!['confidence'] ?? 6).toDouble();
    final secondaryEmotions = List<String>.from(_analysisResult!['secondary_emotions'] ?? []);
    final triggers = List<String>.from(_analysisResult!['triggers'] ?? []);
    final recommendations = List<String>.from(_analysisResult!['recommendations'] ?? []);

    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Primary emotion card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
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
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _getEmotionColor(primaryEmotion),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Icon(
                            _getEmotionIcon(primaryEmotion),
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Primary Emotion',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                _formatEmotionName(primaryEmotion),
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getEmotionColor(primaryEmotion).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${intensity.toInt()}/10',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: _getEmotionColor(primaryEmotion),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: intensity / 10,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(_getEmotionColor(primaryEmotion)),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0),

            const SizedBox(height: 16),

            // Secondary emotions
            if (secondaryEmotions.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Secondary Emotions',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: secondaryEmotions.map((emotion) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getEmotionColor(emotion).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _getEmotionColor(emotion),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              _formatEmotionName(emotion),
                              style: GoogleFonts.inter(
                                color: _getEmotionColor(emotion),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),

            const SizedBox(height: 16),

            // Triggers
            if (triggers.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identified Triggers',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...triggers.map((trigger) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 8),
                            decoration: const BoxDecoration(
                              color: Color(0xFF2196F3),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              trigger,
                              style: GoogleFonts.inter(
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, end: 0),

            const SizedBox(height: 16),

            // Recommendations
            if (recommendations.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Supportive Recommendations',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...recommendations.map((recommendation) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF50).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF4CAF50),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 12,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                recommendation,
                                style: GoogleFonts.inter(
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1, end: 0),

            const SizedBox(height: 16),

            // Confidence indicator
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Analysis Confidence',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: confidence >= 7
                                ? const Color(0xFF4CAF50).withOpacity(0.1)
                                : confidence >= 5
                                    ? const Color(0xFFFF9800).withOpacity(0.1)
                                    : const Color(0xFFF44336).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${confidence.toInt()}/10',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: confidence >= 7
                                  ? const Color(0xFF4CAF50)
                                  : confidence >= 5
                                      ? const Color(0xFFFF9800)
                                      : const Color(0xFFF44336),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: confidence / 10,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        confidence >= 7
                            ? const Color(0xFF4CAF50)
                            : confidence >= 5
                                ? const Color(0xFFFF9800)
                                : const Color(0xFFF44336),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 700.ms).slideY(begin: -0.1, end: 0),
          ],
        ),
      ),
    );
  }

  Color _getEmotionColor(String emotion) {
    final lowerEmotion = emotion.toLowerCase();
    if (lowerEmotion.contains('happy') || lowerEmotion.contains('joy') || 
        lowerEmotion.contains('excit') || lowerEmotion.contains('love')) {
      return const Color(0xFF4CAF50); // Green for positive
    } else if (lowerEmotion.contains('sad') || lowerEmotion.contains('depress') || 
               lowerEmotion.contains('miserabl') || lowerEmotion.contains('gloom')) {
      return const Color(0xFF2196F3); // Blue for sad
    } else if (lowerEmotion.contains('angry') || lowerEmotion.contains('mad') || 
               lowerEmotion.contains('furiou') || lowerEmotion.contains('rage')) {
      return const Color(0xFFF44336); // Red for anger
    } else if (lowerEmotion.contains('anxious') || lowerEmotion.contains('stresse') || 
               lowerEmotion.contains('worri') || lowerEmotion.contains('nervous')) {
      return const Color(0xFFFF9800); // Orange for anxiety
    } else if (lowerEmotion.contains('calm') || lowerEmotion.contains('peace') || 
               lowerEmotion.contains('relax') || lowerEmotion.contains('seren')) {
      return const Color(0xFF9C27B0); // Purple for calm
    } else {
      return const Color(0xFF607D8B); // Grey for neutral
    }
  }

  IconData _getEmotionIcon(String emotion) {
    final lowerEmotion = emotion.toLowerCase();
    if (lowerEmotion.contains('happy') || lowerEmotion.contains('joy') || 
        lowerEmotion.contains('excit') || lowerEmotion.contains('love')) {
      return Icons.sentiment_very_satisfied;
    } else if (lowerEmotion.contains('sad') || lowerEmotion.contains('depress') || 
               lowerEmotion.contains('miserabl') || lowerEmotion.contains('gloom')) {
      return Icons.sentiment_very_dissatisfied;
    } else if (lowerEmotion.contains('angry') || lowerEmotion.contains('mad') || 
               lowerEmotion.contains('furiou') || lowerEmotion.contains('rage')) {
      return Icons.sentiment_very_dissatisfied;
    } else if (lowerEmotion.contains('anxious') || lowerEmotion.contains('stresse') || 
               lowerEmotion.contains('worri') || lowerEmotion.contains('nervous')) {
      return Icons.sentiment_neutral;
    } else if (lowerEmotion.contains('calm') || lowerEmotion.contains('peace') || 
               lowerEmotion.contains('relax') || lowerEmotion.contains('seren')) {
      return Icons.sentiment_satisfied;
    } else {
      return Icons.psychology;
    }
  }

  String _formatEmotionName(String emotion) {
    return emotion
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}