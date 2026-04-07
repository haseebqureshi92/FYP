import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../services/pro_ai_service.dart';

class AIJournalAnalysisScreen extends StatefulWidget {
  const AIJournalAnalysisScreen({super.key});

  @override
  State<AIJournalAnalysisScreen> createState() => _AIJournalAnalysisScreenState();
}

class _AIJournalAnalysisScreenState extends State<AIJournalAnalysisScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _journalController = TextEditingController();
  
  List<Map<String, dynamic>> _journalEntries = [];
  Map<String, dynamic>? _currentAnalysis;
  bool _isLoading = true;
  bool _isAnalyzing = false;
  bool _showUrdu = false;

  @override
  void initState() {
    super.initState();
    _loadJournalEntries();
  }

  Future<void> _loadJournalEntries() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();

      setState(() {
        _journalEntries = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'data': doc.data(),
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_showUrdu 
                ? 'ڈیٹا لوڈ کرنے میں مسئلہ درپیش ہوا' 
                : 'Error loading data'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }



  Future<void> _analyzeJournalEntry() async {
    final text = _journalController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu 
              ? 'براہ کرم اپنی ڈائری کی اندراج کریں' 
              : 'Please enter your journal entry'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Use ProAIService for enhanced sentiment analysis
      final analysis = await ProAIService.analyzeSentiment(text);
      
      setState(() {
        _currentAnalysis = analysis;
        _isAnalyzing = false;
      });
      
      // Save to Firestore
      final user = _auth.currentUser;
      if (user != null) {
        // Create a simplified version of the analysis that's Firestore-compatible
        final simplifiedAnalysis = {
          'sentiment': analysis['sentiment'] as String? ?? 'neutral',
          'confidence': (analysis['confidence'] as num?)?.toDouble() ?? 0.0,
          'emotions': (analysis['emotions'] as List?) ?? [],
          'wordCount': (analysis['wordCount'] as num?)?.toInt() ?? 0,
          'positiveScore': (analysis['positiveScore'] as num?)?.toDouble() ?? 0.0,
          'negativeScore': (analysis['negativeScore'] as num?)?.toDouble() ?? 0.0,
          'dominantEmotion': analysis['dominantEmotion'] as String? ?? 'neutral',
          'intensity': analysis['intensity'] as String? ?? 'moderate',
        };
        
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('journalEntries')
            .add({
          'entry': text,
          'sentiment': simplifiedAnalysis,
          'timestamp': FieldValue.serverTimestamp(),
        });
        
        // Reload entries
        _loadJournalEntries();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_showUrdu 
                ? 'تحلیل کے دوران خرابی پیش آگئی' 
                : 'Error during analysis'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'AI جرنل کی تجزیہ' : 'AI Journal Analysis',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: () {
              setState(() {
                _showUrdu = !_showUrdu;
              });
            },
            tooltip: _showUrdu ? 'Show English' : 'Show Urdu',
          ),
        ],
      ),
      body: Column(
        children: [
          // Journal Entry Input
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _showUrdu ? 'اپنی ڈائری کی اندراج کریں:' : 'Enter your journal entry:',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _journalController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: _showUrdu 
                        ? 'آج میں نے کیا محسوس کیا...' 
                        : 'What did you feel today...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isAnalyzing ? null : _analyzeJournalEntry,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isAnalyzing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('تحلیل ہو رہی ہے...'),
                            ],
                          )
                        : Text(
                            _showUrdu ? 'تحلیل کریں' : 'Analyze',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          
          // Analysis Results
          if (_currentAnalysis != null)
            _buildAnalysisResults()
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.2, end: 0, duration: 600.ms),
          
          // Previous Entries
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildPreviousEntries(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisResults() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'AI کی تجزیہ' : 'AI Analysis',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Sentiment
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (_currentAnalysis!['sentimentColor'] as Color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _currentAnalysis!['sentimentColor'] as Color,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.sentiment_very_satisfied,
                    color: _currentAnalysis!['sentimentColor'] as Color,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _showUrdu ? 'جذبات:' : 'Sentiment:',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _currentAnalysis!['sentiment'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _currentAnalysis!['sentimentColor'] as Color,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  CircularPercentIndicator(
                    radius: 30,
                    lineWidth: 6,
                    percent: (_currentAnalysis!['confidence'] as double) / 100,
                    center: Text(
                      '${(_currentAnalysis!['confidence'] as double).toStringAsFixed(0)}%',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    circularStrokeCap: CircularStrokeCap.round,
                    progressColor: _currentAnalysis!['sentimentColor'] as Color,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Emotions
            Text(
              _showUrdu ? 'جذبات:' : 'Emotions:',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            if ((_currentAnalysis!['emotions'] as Map<String, int>).isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (_currentAnalysis!['emotions'] as Map<String, int>)
                    .entries
                    .map((entry) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                entry.key,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  entry.value.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ] else ...[
              Text(
                _showUrdu 
                    ? 'کوئی مخصوص جذبات شناخت نہیں ہوئے' 
                    : 'No specific emotions identified',
                style: GoogleFonts.inter(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Statistics
            Text(
              _showUrdu ? 'اعداد و شمار:' : 'Statistics:',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  _showUrdu ? 'الفاظ' : 'Words',
                  _currentAnalysis!['wordCount'].toString(),
                  Icons.text_fields,
                ),
                _buildStatItem(
                  _showUrdu ? 'مثبت' : 'Positive',
                  _currentAnalysis!['positiveKeywords'].toString(),
                  Icons.thumb_up,
                  color: Colors.green,
                ),
                _buildStatItem(
                  _showUrdu ? 'منفی' : 'Negative',
                  _currentAnalysis!['negativeKeywords'].toString(),
                  Icons.thumb_down,
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, color: color ?? Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviousEntries() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            _showUrdu ? 'پچھلی اندراجات:' : 'Previous Entries:',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_journalEntries.isEmpty) ...[
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _showUrdu 
                        ? 'ابھی تک کوئی ڈائری کی اندراجات نہیں ہیں' 
                        : 'No journal entries yet',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _journalEntries.length,
              itemBuilder: (context, index) {
                final entry = _journalEntries[index];
                final data = entry['data'] as Map<String, dynamic>;
                final timestamp = data['timestamp'] as Timestamp?;
                final dateTime = timestamp?.toDate() ?? DateTime.now();
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.book,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${dateTime.day}/${dateTime.month}/${dateTime.year}',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            if (data['sentiment'] != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getSentimentColor((data['sentiment'] as Map<String, dynamic>?)?['sentiment'] as String? ?? 'Neutral')
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  (data['sentiment'] as Map<String, dynamic>?)?['sentiment'] as String? ?? 'Neutral',
                                  style: GoogleFonts.inter(
                                    color: _getSentimentColor((data['sentiment'] as Map<String, dynamic>?)?['sentiment'] as String? ?? 'Neutral'),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data['entry'] as String,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Color _getSentimentColor(String sentiment) {
    if (sentiment == 'Positive' || sentiment == 'مثبت') {
      return Colors.green;
    } else if (sentiment == 'Negative' || sentiment == 'منفی') {
      return Colors.red;
    } else {
      return Colors.grey;
    }
  }

  @override
  void dispose() {
    _journalController.dispose();
    super.dispose();
  }
}