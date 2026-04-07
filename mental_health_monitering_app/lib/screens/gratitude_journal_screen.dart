import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';
import '../services/pro_ai_service.dart';

class GratitudeJournalScreen extends StatefulWidget {
  const GratitudeJournalScreen({super.key});

  @override
  State<GratitudeJournalScreen> createState() => _GratitudeJournalScreenState();
}

class _GratitudeJournalScreenState extends State<GratitudeJournalScreen> {
  final TextEditingController _journalController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  
  List<Map<String, dynamic>> _journalEntries = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _sentimentAnalysis;
  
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
          final data = doc.data();
          return {
            'id': doc.id,
            'content': data['content'] ?? '',
            'timestamp': (data['timestamp'] as Timestamp).toDate(),
            'sentiment': data['sentiment'] ?? {},
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _analyzeSentiment() async {
    if (_journalController.text.isEmpty) return;

    setState(() => _isAnalyzing = true);
    
    try {
      // Use ProAIService for more accurate sentiment analysis
      final analysis = await ProAIService.analyzeSentiment(_journalController.text);
      
      setState(() {
        _sentimentAnalysis = analysis;
        _isAnalyzing = false;
      });
    } catch (e) {
      debugPrint('Error analyzing sentiment: $e');
      setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _saveJournalEntry() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      // Analyze sentiment before saving
      final analysis = await ProAIService.analyzeSentiment(_journalController.text);

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .add({
        'content': _journalController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
        'sentiment': analysis,
      });

      _journalController.clear();
      setState(() {
        _sentimentAnalysis = null;
        _isSaving = false;
      });

      _loadJournalEntries();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ Journal entry saved!'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _journalController.dispose();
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
                color: isDarkMode ? const Color.fromARGB(255, 64, 40, 0) : const Color.fromARGB(255, 255, 243, 224),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_note,
                color: AppTheme.vibrantOrange,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Journal & Gratitude',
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
                ? [const Color.fromARGB(255, 64, 40, 0), Colors.grey.shade900]
                : [const Color.fromARGB(255, 255, 248, 225), Colors.white],
          ),
        ),
        child: Column(
          children: [
            // New Entry Section
            AppTheme.buildVibrantCard(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Inspirational quote
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: isDarkMode ? const Color.fromARGB(255, 64, 40, 0) : const Color.fromARGB(255, 255, 248, 225),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color.fromARGB(255, 255, 183, 77)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: Color.fromARGB(255, 255, 111, 0), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '"Gratitude turns what we have into enough."',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: isDarkMode ? const Color.fromARGB(255, 255, 207, 130) : const Color.fromARGB(255, 255, 111, 0),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'What\'s on your mind today?',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : const Color.fromARGB(255, 255, 111, 0),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 600.ms),
                    const SizedBox(height: 8),
                    Text(
                      'Reflect on your thoughts, feelings, or things you\'re grateful for',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _journalController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Write about your thoughts, emotions, or what you\'re grateful for...',
                        hintStyle: GoogleFonts.inter(
                          color: isDarkMode ? Colors.white54 : Colors.grey.shade400,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppTheme.vibrantOrange,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
                        prefixIcon: const Icon(Icons.edit_note, color: AppTheme.vibrantOrange),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please share your thoughts';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          // Debounce the analysis to avoid too many calls
                          Future.delayed(const Duration(milliseconds: 500), () {
                            if (_journalController.text == value) {
                              _analyzeSentiment();
                            }
                          });
                        } else {
                          setState(() => _sentimentAnalysis = null);
                        }
                      },
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),
                    
                    // Sentiment Analysis Display
                    if (_isAnalyzing)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Analyzing sentiment...',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (_sentimentAnalysis != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getSentimentColor(_sentimentAnalysis!['sentiment'] as String).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getSentimentColor(_sentimentAnalysis!['sentiment'] as String).withValues(alpha: 0.3)
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _getSentimentEmoji(_sentimentAnalysis!['sentiment'] as String),
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sentiment: ${_sentimentAnalysis!['sentiment'].toString().toUpperCase()}',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                      color: _getSentimentColor(_sentimentAnalysis!['sentiment'] as String),
                                    ),
                                  ),
                                  if (_getListFromDynamic(_sentimentAnalysis!['emotions']).isNotEmpty)
                                    Text(
                                      _getListFromDynamic(_sentimentAnalysis!['emotions']).join(', '),
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .scale(delay: 100.ms, duration: 400.ms)
                          .fadeIn(duration: 400.ms),
                    ],
                    
                    const SizedBox(height: 16),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveJournalEntry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.vibrantOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        child: _isSaving
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Saving...'),
                                ],
                              )
                            : Text(
                                'Save Entry',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: -0.2, end: 0),
            
            const SizedBox(height: 20),
            
            // Previous Entries
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _journalEntries.isEmpty
                      ? _buildEmptyState()
                      : _buildEntriesList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.edit_note_outlined,
            size: 80,
            color: Color.fromARGB(255, 255, 191, 0),
          ),
          const SizedBox(height: 20),
          Text(
            'No journal entries yet',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Start by writing down your thoughts or things you\'re grateful for',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEntriesList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _journalEntries.length,
      itemBuilder: (context, index) {
        final entry = _journalEntries[index];
        final formattedDate = DateFormat('MMM dd, yyyy').format(entry['timestamp']);
        final sentiment = entry['sentiment'] as Map<String, dynamic>?;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.grey.shade800 
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black.withValues(alpha: 0.3)
                    : Colors.grey.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      sentiment != null ? Icons.sentiment_satisfied : Icons.edit_note,
                      color: sentiment != null ? _getSentimentColor(sentiment['sentiment'] as String) : AppTheme.vibrantOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formattedDate,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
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
                            _deleteJournalEntry(entry['id'] as String);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  entry['content'],
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                if (sentiment != null && _getListFromDynamic(sentiment['emotions']).isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _getListFromDynamic(sentiment['emotions'])
                        .map((emotion) => Chip(
                              label: Text(
                                emotion.toString(),
                                style: GoogleFonts.inter(fontSize: 11),
                              ),
                              backgroundColor: const Color.fromARGB(255, 255, 248, 225),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(delay: (index * 100).ms, duration: 400.ms)
            .slideY(begin: 0.2, end: 0, delay: (index * 100).ms);
      },
    );
  }

  Future<void> _deleteJournalEntry(String entryId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('journalEntries')
          .doc(entryId)
          .delete();

      _loadJournalEntries();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ Journal entry deleted'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error deleting journal entry: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting entry: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Color _getSentimentColor(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'very positive':
      case 'positive':
        return AppTheme.vibrantGreen;
      case 'very negative':
      case 'negative':
        return AppTheme.errorColor;
      case 'neutral':
        return AppTheme.warningColor;
      default:
        return Colors.grey;
    }
  }

  String _getSentimentEmoji(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'very positive':
      case 'positive':
        return '😊';
      case 'very negative':
      case 'negative':
        return '😔';
      case 'neutral':
        return '😐';
      default:
        return '🤔';
    }
  }

  // Helper method to safely convert dynamic data to List
  List<dynamic> _getListFromDynamic(dynamic data) {
    if (data is List) {
      return data;
    } else if (data is Map) {
      // Convert map values to a list
      return data.values.toList();
    } else {
      // Return empty list if data is neither List nor Map
      return [];
    }
  }
}