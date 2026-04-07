import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/pro_ai_service.dart';

class AIEmotionPredictorScreen extends StatefulWidget {
  const AIEmotionPredictorScreen({super.key});

  @override
  State<AIEmotionPredictorScreen> createState() => _AIEmotionPredictorScreenState();
}

class _AIEmotionPredictorScreenState extends State<AIEmotionPredictorScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _situationController = TextEditingController();
  
  bool _isPredicting = false;
  Map<String, dynamic>? _predictionResult;
  List<Map<String, dynamic>> _pastPredictions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPastPredictions();
  }

  Future<void> _loadPastPredictions() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('emotionPredictions')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      setState(() {
        _pastPredictions = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'situation': data['situation'] ?? '',
            'predictedEmotion': data['predictedEmotion'] ?? '',
            'confidence': data['confidence'] ?? 0,
            'relatedEmotions': List<String>.from(data['relatedEmotions'] ?? []),
            'copingStrategies': List<String>.from(data['copingStrategies'] ?? []),
            'intensity': data['intensity'] ?? 'moderate',
            'subcategories': List<String>.from(data['subcategories'] ?? []),
            'insights': data['insights'] ?? '',
            'contextualFactors': Map<String, dynamic>.from(data['contextualFactors'] ?? {}),
            'timestamp': (data['timestamp'] as Timestamp).toDate(),
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error loading emotion predictions: $e');
    }
  }

  Future<void> _predictEmotion() async {
    if (_situationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe a situation'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isPredicting = true);

    try {
      // Use ProAIService for emotion prediction
      final prediction = await ProAIService.predictEmotion(_situationController.text);
      
      setState(() {
        _predictionResult = prediction;
        _isPredicting = false;
      });

      // Save to Firestore
      _savePredictionToFirestore(prediction);

      // Clear input
      _situationController.clear();
    } catch (e) {
      debugPrint('Error predicting emotion: $e');
      setState(() => _isPredicting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error predicting emotion: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _savePredictionToFirestore(Map<String, dynamic> prediction) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('emotionPredictions')
          .add({
        'situation': _situationController.text.trim(),
        'predictedEmotion': prediction['predictedEmotion'] ?? '',
        'confidence': prediction['confidence'] ?? 0,
        'relatedEmotions': prediction['relatedEmotions'] ?? [],
        'copingStrategies': prediction['copingStrategies'] ?? [],
        'intensity': prediction['intensity'] ?? 'moderate',
        'subcategories': prediction['subcategories'] ?? [],
        'insights': prediction['insights'] ?? '',
        'contextualFactors': prediction['contextualFactors'] ?? {},
        'timestamp': FieldValue.serverTimestamp(),
      });

      _loadPastPredictions();
    } catch (e) {
      debugPrint('Error saving emotion prediction: $e');
    }
  }

  Future<void> _deletePrediction(String predictionId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('emotionPredictions')
          .doc(predictionId)
          .delete();

      _loadPastPredictions();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Prediction deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error deleting prediction: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting prediction: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _situationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mood,
                color: Colors.blue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Emotion Predictor',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Input Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Describe a Situation',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _situationController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Describe a recent situation or upcoming event...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      prefixIcon: const Icon(Icons.question_answer, color: Colors.blue),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 600.ms)
                      .slideY(begin: 0.2, end: 0),
                  
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isPredicting ? null : _predictEmotion,
                      icon: Icon(_isPredicting ? Icons.hourglass_empty : Icons.psychology),
                      label: Text(
                        _isPredicting ? 'Predicting...' : 'Predict Emotion',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 600.ms)
                      .scale(delay: 300.ms, duration: 400.ms),
                ],
              ),
            ),
            
            // Current Prediction Result
            if (_predictionResult != null)
              _buildPredictionResult(_predictionResult!)
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
            
            // Past Predictions
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _pastPredictions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.mood_outlined,
                                size: 80,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No emotion predictions yet',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start by describing a situation above!',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _pastPredictions.length,
                          itemBuilder: (context, index) {
                            final prediction = _pastPredictions[index];
                            return _buildPastPredictionCard(prediction, index);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionResult(Map<String, dynamic> result) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.psychology,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'AI Emotional Analysis',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Predicted Emotion
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              (result['predictedEmotion'] as String?)?.toString() ?? 'Unknown',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Intensity Level
          if (result['intensity'] != null) ...[
            Row(
              children: [
                const Icon(Icons.brightness_6, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Emotional Intensity: ',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  (result['intensity'] as String?)?.toString() ?? '',
                  style: GoogleFonts.inter(
                    color: Colors.yellow,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          
          // Confidence Level
          Text(
            'AI Confidence: ${(result['confidence'] ?? 0).toStringAsFixed(1)}%',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (result['confidence'] ?? 0) / 100,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Subcategories
          if ((result['subcategories'] as List?)?.isNotEmpty == true) ...[
            Text(
              'Emotional Subcategories:',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ((result['subcategories'] as List?)?.take(5) ?? []) // Limit to first 5 subcategories
                  .map((subcategory) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          subcategory.toString(),
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],
          
          // Professional Insights
          if (result['insights'] != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.amber.shade300, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Professional Insight',
                        style: GoogleFonts.inter(
                          color: Colors.amber.shade300,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (result['insights'] as String?)?.toString() ?? '',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // Related Emotions
          if ((result['relatedEmotions'] as List?)?.isNotEmpty == true) ...[
            Text(
              'Related Emotions:',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ((result['relatedEmotions'] as List?)?.take(5) ?? []) // Limit to first 5 related emotions
                  .map((emotion) => Chip(
                        label: Text(
                          emotion.toString(),
                          style: GoogleFonts.inter(
                            color: Colors.blue.shade800,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],
          
          // Coping Strategies
          Text(
            'Recommended Coping Strategies:',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...((result['copingStrategies'] as List?)?.take(4) ?? []).map((strategy) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 6, right: 8),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            strategy.toString(),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
        ],
      ),
    );
  }

  Widget _buildPastPredictionCard(Map<String, dynamic> prediction, int index) {
    final date = prediction['timestamp'] as DateTime;
    final confidence = prediction['confidence'] as num? ?? 0;
    final emotion = prediction['predictedEmotion'] as String? ?? '';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getEmotionColor(emotion).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  emotion,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: _getEmotionColor(emotion),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${confidence.toStringAsFixed(0)}%',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              PopupMenuButton(
                icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    child: Row(
                      children: [
                        const Icon(Icons.delete, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text('Delete', style: GoogleFonts.inter()),
                      ],
                    ),
                    onTap: () async {
                      await Future.delayed(const Duration(milliseconds: 100));
                      _deletePrediction(prediction['id'] as String);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${date.day}/${date.month}/${date.year} • ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          if ((prediction['relatedEmotions'] as List?)?.isNotEmpty == true) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ((prediction['relatedEmotions'] as List?)?.take(3) ?? []).map((related) => Chip(
                        label: Text(
                          related.toString(),
                          style: GoogleFonts.inter(fontSize: 11),
                        ),
                        backgroundColor: Colors.blue.shade50,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            (prediction['situation'] as String).length > 100
                ? '${(prediction['situation'] as String).substring(0, 100)}...'
                : prediction['situation'] as String,
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: (index * 100).ms, duration: 600.ms)
        .slideX(begin: 0.2, end: 0);
  }

  Color _getEmotionColor(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
      case 'joy':
      case 'excited':
        return Colors.green;
      case 'sad':
      case 'depressed':
        return Colors.blue;
      case 'angry':
      case 'frustrated':
        return Colors.red;
      case 'anxious':
      case 'worried':
        return Colors.orange;
      case 'calm':
      case 'peaceful':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}