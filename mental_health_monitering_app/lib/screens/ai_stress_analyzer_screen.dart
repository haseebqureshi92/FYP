import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/pro_ai_service.dart';

class AIStressAnalyzerScreen extends StatefulWidget {
  const AIStressAnalyzerScreen({super.key});

  @override
  State<AIStressAnalyzerScreen> createState() => _AIStressAnalyzerScreenState();
}

class _AIStressAnalyzerScreenState extends State<AIStressAnalyzerScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _stressInputController = TextEditingController();
  
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;
  List<Map<String, dynamic>> _pastAnalyses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPastAnalyses();
  }

  Future<void> _loadPastAnalyses() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('stressAnalyses')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      setState(() {
        _pastAnalyses = querySnapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'input': data['input'] ?? '',
            'stressLevel': data['stressLevel'] ?? 0,
            'triggers': List<String>.from(data['triggers'] ?? []),
            'recommendations': List<String>.from(data['recommendations'] ?? []),
            'timestamp': (data['timestamp'] as Timestamp).toDate(),
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error loading stress analyses: $e');
    }
  }

  Future<void> _analyzeStress() async {
    if (_stressInputController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe your stress situation'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      // Use ProAIService for enhanced stress analysis
      final analysis = await ProAIService.analyzeStress(_stressInputController.text);
      
      setState(() {
        _analysisResult = analysis;
        _isAnalyzing = false;
      });

      // Add success message to inform user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stress analysis completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }

      // Save to Firestore
      _saveAnalysisToFirestore(analysis);

      // Clear input
      _stressInputController.clear();
    } catch (e) {
      debugPrint('Error analyzing stress: $e');
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error analyzing stress: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveAnalysisToFirestore(Map<String, dynamic> analysis) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('stressAnalyses')
          .add({
        'input': _stressInputController.text.trim(),
        'stressLevel': analysis['stressLevel'] ?? 0,
        'triggers': analysis['triggers'] ?? [],
        'recommendations': analysis['recommendations'] ?? [],
        'timestamp': FieldValue.serverTimestamp(),
      });

      _loadPastAnalyses();
    } catch (e) {
      debugPrint('Error saving stress analysis: $e');
    }
  }

  Future<void> _deleteAnalysis(String analysisId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('stressAnalyses')
          .doc(analysisId)
          .delete();

      _loadPastAnalyses();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Analysis deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error deleting analysis: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting analysis: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _stressInputController.dispose();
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
                color: Colors.red.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'AI Stress Analyzer',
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
              Colors.red.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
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
                      'Describe Your Stress Situation',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade700,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _stressInputController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Tell me about what\'s causing you stress. Be as detailed as possible...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        prefixIcon: const Icon(Icons.storm, color: Colors.red),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),
                    
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isAnalyzing ? null : _analyzeStress,
                        icon: Icon(_isAnalyzing ? Icons.hourglass_empty : Icons.psychology),
                        label: Text(
                          _isAnalyzing ? 'Analyzing...' : 'Analyze Stress',
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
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
              
              // Current Analysis Result
              if (_analysisResult != null)
                _buildAnalysisResult(_analysisResult!)
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
              
              // Past Analyses
              Container(
                padding: const EdgeInsets.all(20),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _pastAnalyses.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.psychology_outlined,
                                  size: 80,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No stress analyses yet',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Start by describing your stress situation above!',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _pastAnalyses.length,
                            itemBuilder: (context, index) {
                              final analysis = _pastAnalyses[index];
                              return _buildPastAnalysisCard(analysis, index);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisResult(Map<String, dynamic> result) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.red.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.3),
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
                Icons.analytics,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Stress Analysis Result',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Stress Level Indicator
          Text(
            'Stress Level: ${result['stressLevel']?.toStringAsFixed(1) ?? 'N/A'}%',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (result['stressLevel'] ?? 0) / 100,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 12,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Triggers
          if ((result['triggers'] as List?)?.isNotEmpty == true) ...[
            Text(
              'Identified Triggers:',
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
              children: (result['triggers'] as List)
                  .map((trigger) => Chip(
                        label: Text(
                          trigger.toString(),
                          style: GoogleFonts.inter(
                            color: Colors.red.shade800,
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
          
          // ML Enhancement Info
          if (result['mlEnhanced'] == true) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.yellow[300], size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'ML-Enhanced Analysis',
                    style: GoogleFonts.inter(
                      color: Colors.yellow[300],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          
          // Recommendations
          Text(
            'AI Recommendations:',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...(result['recommendations'] as List?)
              ?.map((rec) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ', style: GoogleFonts.inter(fontSize: 14, color: Colors.white)),
                        Expanded(
                          child: Text(
                            rec.toString(),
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
              .toList() ??
              [],
          
          // Detailed Assessment
          if (result['detailedAssessment'] != null) ...[
            const SizedBox(height: 16),
            Text(
              'Detailed Assessment:',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              result['detailedAssessment'].toString(),
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: Colors.white70,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPastAnalysisCard(Map<String, dynamic> analysis, int index) {
    final date = analysis['timestamp'] as DateTime;
    final stressLevel = analysis['stressLevel'] as num? ?? 0;
    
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
                  color: _getStressLevelColor(stressLevel.toDouble()).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${stressLevel.toStringAsFixed(0)}%',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: _getStressLevelColor(stressLevel.toDouble()),
                  ),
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
                      _deleteAnalysis(analysis['id'] as String);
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
          if ((analysis['triggers'] as List?)?.isNotEmpty == true) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: (analysis['triggers'] as List)
                  .take(3)
                  .map((trigger) => Chip(
                        label: Text(
                          trigger.toString(),
                          style: GoogleFonts.inter(fontSize: 11),
                        ),
                        backgroundColor: Colors.red.shade50,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            (analysis['input'] as String).length > 100
                ? '${(analysis['input'] as String).substring(0, 100)}...'
                : analysis['input'] as String,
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

  Color _getStressLevelColor(double stressLevel) {
    if (stressLevel >= 70) return Colors.red;
    if (stressLevel >= 40) return Colors.orange;
    return Colors.green;
  }
}