import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class StressAnxietyAssessmentScreen extends StatefulWidget {
  const StressAnxietyAssessmentScreen({super.key});

  @override
  State<StressAnxietyAssessmentScreen> createState() => _StressAnxietyAssessmentScreenState();
}

class _StressAnxietyAssessmentScreenState extends State<StressAnxietyAssessmentScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  int _currentQuestionIndex = 0;
  int _totalScore = 0;
  bool _isTestCompleted = false;
  Map<String, dynamic> _assessmentResult = {};
  final List<int> _answers = [];
  bool _isLoading = false;

  // GAD-7 (Generalized Anxiety Disorder) + additional stress questions (50+ questions)
  final List<Map<String, dynamic>> _questions = [
    // GAD-7 Questions (7 questions)
    {
      'question': 'Feeling nervous, anxious, or on edge',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },
    {
      'question': 'Not being able to stop or control worrying',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },
    {
      'question': 'Worrying too much about different things',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },
    {
      'question': 'Trouble relaxing',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },
    {
      'question': 'Being so restless that it is hard to sit still',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },
    {
      'question': 'Becoming easily annoyed or irritable',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },
    {
      'question': 'Feeling afraid, as if something awful might happen',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'anxiety_symptoms'
    },

    // Additional Anxiety Questions (15 questions)
    {
      'question': 'I have difficulty concentrating because of anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'concentration'
    },
    {
      'question': 'I avoid situations that make me anxious',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'avoidance'
    },
    {
      'question': 'I feel tense and keyed up',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'physical_symptoms'
    },
    {
      'question': 'I have racing thoughts when anxious',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'cognitive_symptoms'
    },
    {
      'question': 'I have trouble sleeping due to anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'sleep_disturbance'
    },
    {
      'question': 'I feel overwhelmed by daily tasks',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'overwhelm'
    },
    {
      'question': 'I experience physical symptoms like headaches when anxious',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'physical_symptoms'
    },
    {
      'question': 'I have difficulty making decisions due to anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'decision_making'
    },
    {
      'question': 'I feel self-conscious in social situations',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'social_anxiety'
    },
    {
      'question': 'I have panic-like symptoms occasionally',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'panic_symptoms'
    },
    {
      'question': 'I feel anxious about the future',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'future_oriented'
    },
    {
      'question': 'I have muscle tension due to anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'physical_symptoms'
    },
    {
      'question': 'I avoid social gatherings due to anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'avoidance'
    },
    {
      'question': 'I feel anxious about performance at work/school',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'performance_anxiety'
    },
    {
      'question': 'I have difficulty controlling my worries',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'worry_control'
    },

    // Stress Questions (15 questions)
    {
      'question': 'I feel overwhelmed by responsibilities',
      'factor': 'stress',
      'weight': 1,
      'category': 'overwhelm'
    },
    {
      'question': 'I feel unable to control important things in my life',
      'factor': 'stress',
      'weight': 1,
      'category': 'control'
    },
    {
      'question': 'I feel nervous and stressed',
      'factor': 'stress',
      'weight': 1,
      'category': 'general_stress'
    },
    {
      'question': 'I cannot cope with all the things I have to do',
      'factor': 'stress',
      'weight': 1,
      'category': 'coping'
    },
    {
      'question': 'I find myself getting agitated',
      'factor': 'stress',
      'weight': 1,
      'category': 'irritability'
    },
    {
      'question': 'I feel that I am using a lot of nervous energy',
      'factor': 'stress',
      'weight': 1,
      'category': 'energy'
    },
    {
      'question': 'I find it hard to wind down',
      'factor': 'stress',
      'weight': 1,
      'category': 'relaxation'
    },
    {
      'question': 'I feel that everything is a struggle',
      'factor': 'stress',
      'weight': 1,
      'category': 'effort'
    },
    {
      'question': 'I find it hard to relax',
      'factor': 'stress',
      'weight': 1,
      'category': 'relaxation'
    },
    {
      'question': 'I feel I am on edge',
      'factor': 'stress',
      'weight': 1,
      'category': 'general_stress'
    },
    {
      'question': 'I feel that I cannot handle my responsibilities',
      'factor': 'stress',
      'weight': 1,
      'category': 'coping'
    },
    {
      'question': 'I feel frustrated when things do not go my way',
      'factor': 'stress',
      'weight': 1,
      'category': 'frustration'
    },
    {
      'question': 'I feel stressed about my financial situation',
      'factor': 'stress',
      'weight': 1,
      'category': 'financial_stress'
    },
    {
      'question': 'I feel stressed about my relationships',
      'factor': 'stress',
      'weight': 1,
      'category': 'relationship_stress'
    },
    {
      'question': 'I feel stressed about my health',
      'factor': 'stress',
      'weight': 1,
      'category': 'health_stress'
    },

    // Additional Anxiety Questions (15 questions)
    {
      'question': 'I worry about things that might happen',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'worry'
    },
    {
      'question': 'I feel anxious about making mistakes',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'perfectionism'
    },
    {
      'question': 'I have difficulty breathing when anxious',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'physical_symptoms'
    },
    {
      'question': 'I feel anxious about what others think of me',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'social_anxiety'
    },
    {
      'question': 'I have intrusive thoughts that cause anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'intrusive_thoughts'
    },
    {
      'question': 'I feel anxious when I have to make decisions',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'decision_making'
    },
    {
      'question': 'I feel anxious about being judged',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'social_anxiety'
    },
    {
      'question': 'I have difficulty swallowing when anxious',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'physical_symptoms'
    },
    {
      'question': 'I feel anxious about my performance',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'performance_anxiety'
    },
    {
      'question': 'I have difficulty controlling my anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'control'
    },
    {
      'question': 'I feel anxious about disappointing others',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'social_anxiety'
    },
    {
      'question': 'I have physical symptoms like sweating when anxious',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'physical_symptoms'
    },
    {
      'question': 'I feel anxious about the future',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'future_oriented'
    },
    {
      'question': 'I have difficulty concentrating due to anxiety',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'concentration'
    },
    {
      'question': 'I feel anxious about being alone',
      'factor': 'anxiety',
      'weight': 1,
      'category': 'separation_anxiety'
    },
  ];

  void _selectAnswer(int score) {
    _answers.add(score);
    _totalScore += score;
    
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _calculateAssessmentResult();
    }
  }

  Future<void> _calculateAssessmentResult() async {
    setState(() => _isLoading = true);
    
    try {
      // Calculate scores for anxiety and stress
      int anxietyScore = 0;
      int stressScore = 0;
      int anxietyCount = 0;
      int stressCount = 0;
      
      for (int i = 0; i < _questions.length; i++) {
        String factor = _questions[i]['factor'];
        int answer = _answers[i];
        
        if (factor == 'anxiety') {
          anxietyScore += answer;
          anxietyCount++;
        } else if (factor == 'stress') {
          stressScore += answer;
          stressCount++;
        }
      }
      
      // Calculate normalized scores (0-100)
      double anxietyPercentage = anxietyCount > 0 ? (anxietyScore / (anxietyCount * 4.0)) * 100 : 0;
      double stressPercentage = stressCount > 0 ? (stressScore / (stressCount * 4.0)) * 100 : 0;
      
      setState(() {
        _assessmentResult = {
          'anxietyScore': anxietyScore,
          'stressScore': stressScore,
          'anxietyPercentage': anxietyPercentage,
          'stressPercentage': stressPercentage,
          'totalScore': _totalScore,
          'overallPercentage': (_totalScore / (_questions.length * 4.0)) * 100,
        };
        _isTestCompleted = true;
        _isLoading = false;
      });

      // Save results to Firestore
      _saveResultsToFirestore();
    } catch (e) {
      debugPrint('Error calculating assessment result: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calculating results: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _saveResultsToFirestore() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('stressAnxietyAssessments')
            .add({
          'anxietyScore': _assessmentResult['anxietyScore'],
          'stressScore': _assessmentResult['stressScore'],
          'anxietyPercentage': _assessmentResult['anxietyPercentage'],
          'stressPercentage': _assessmentResult['stressPercentage'],
          'totalScore': _assessmentResult['totalScore'],
          'overallPercentage': _assessmentResult['overallPercentage'],
          'timestamp': FieldValue.serverTimestamp(),
          'totalQuestions': _questions.length,
          'completedDate': DateTime.now(),
          'rawAnswers': _answers,
        });
      }
    } catch (e) {
      debugPrint('Error saving stress anxiety assessment results: $e');
    }
  }

  void _restartTest() {
    setState(() {
      _currentQuestionIndex = 0;
      _totalScore = 0;
      _isTestCompleted = false;
      _assessmentResult = {};
      _answers.clear();
      _isLoading = false;
    });
  }

  Future<void> _generateAssessmentReport() async {
    try {
      setState(() => _isLoading = true);
      
      // Get user data
      final user = _auth.currentUser;
      String userName = 'User';
      String userEmail = '';
      
      if (user != null) {
        try {
          final userDoc = await _firestore.collection('users').doc(user.uid).get();
          if (userDoc.exists) {
            userName = userDoc.data()?['name'] ?? 'User';
            userEmail = userDoc.data()?['email'] ?? '';
          }
        } catch (e) {
          debugPrint('Error fetching user data: $e');
        }
      }

      // Create the PDF document
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Stress and Anxiety Assessment Report', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Generated on: ${DateTime.now().toString().split(' ')[0]}',
                style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text('User Information:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Name: $userName'),
              pw.Text('Email: $userEmail'),
              pw.SizedBox(height: 20),
              pw.Text('Assessment Results:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Anxiety Score: ${_assessmentResult['anxietyScore']} out of ${_getFactorCount('anxiety') * 4} (${_assessmentResult['anxietyPercentage'].toStringAsFixed(1)}%)'),
              pw.Text('Stress Score: ${_assessmentResult['stressScore']} out of ${_getFactorCount('stress') * 4} (${_assessmentResult['stressPercentage'].toStringAsFixed(1)}%)'),
              pw.Text('Total Score: ${_assessmentResult['totalScore']} out of ${_questions.length * 4} (${_assessmentResult['overallPercentage'].toStringAsFixed(1)}%)'),
              pw.SizedBox(height: 20),
              pw.Text('Interpretation:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(_getInterpretation(), style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 20),
              pw.Text('Recommendations:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              ..._getRecommendations().map((rec) => pw.Bullet(text: rec)),
              pw.SizedBox(height: 30),
              pw.Text('--- End of Report ---', 
                style: const pw.TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      );

      // Generate and open the PDF directly
      setState(() => _isLoading = false);

      // Show success message and open PDF
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Generating PDF report...'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Open the PDF directly without saving to file first
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdf.save(),
        );
      }
    } catch (e) {
      debugPrint('Error generating PDF: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int _getFactorCount(String factor) {
    return _questions.where((q) => q['factor'] == factor).length;
  }

  String _getInterpretation() {
    String interpretation = 'Your stress and anxiety assessment shows the following:\n\n';
    
    double anxietyPercentage = _assessmentResult['anxietyPercentage'];
    double stressPercentage = _assessmentResult['stressPercentage'];
    
    // Anxiety interpretation
    if (anxietyPercentage >= 75) {
      interpretation += '• High anxiety levels detected (${anxietyPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - You may be experiencing significant anxiety symptoms\n';
      interpretation += '  - Consider seeking professional help\n\n';
    } else if (anxietyPercentage >= 50) {
      interpretation += '• Moderate anxiety levels detected (${anxietyPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - You may benefit from stress management techniques\n\n';
    } else if (anxietyPercentage >= 25) {
      interpretation += '• Mild anxiety levels detected (${anxietyPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - Normal range but could benefit from relaxation techniques\n\n';
    } else {
      interpretation += '• Low anxiety levels detected (${anxietyPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - Well within normal range\n\n';
    }
    
    // Stress interpretation
    if (stressPercentage >= 75) {
      interpretation += '• High stress levels detected (${stressPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - You may be experiencing significant stress\n';
      interpretation += '  - Consider stress management strategies\n\n';
    } else if (stressPercentage >= 50) {
      interpretation += '• Moderate stress levels detected (${stressPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - You may benefit from stress reduction techniques\n\n';
    } else if (stressPercentage >= 25) {
      interpretation += '• Mild stress levels detected (${stressPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - Normal range but could benefit from stress management\n\n';
    } else {
      interpretation += '• Low stress levels detected (${stressPercentage.toStringAsFixed(1)}%)\n';
      interpretation += '  - Well within normal range\n\n';
    }
    
    return interpretation;
  }

  List<String> _getRecommendations() {
    List<String> recommendations = [];
    double anxietyPercentage = _assessmentResult['anxietyPercentage'];
    double stressPercentage = _assessmentResult['stressPercentage'];
    
    if (anxietyPercentage >= 50) {
      recommendations.add('Consider anxiety management techniques such as deep breathing exercises');
      recommendations.add('Practice mindfulness and meditation regularly');
      recommendations.add('Consider speaking with a mental health professional');
    } else {
      recommendations.add('Continue maintaining good anxiety management practices');
    }
    
    if (stressPercentage >= 50) {
      recommendations.add('Implement stress management techniques like time management');
      recommendations.add('Practice regular physical exercise');
      recommendations.add('Ensure adequate sleep and nutrition');
    } else {
      recommendations.add('Continue maintaining good stress management practices');
    }
    
    recommendations.add('Consider regular assessment to track your progress');
    recommendations.add('Explore our app\'s stress and anxiety management resources');
    
    return recommendations;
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
                color: Colors.orange.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology,
                color: Colors.orange,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Stress & Anxiety Assessment',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          if (_isTestCompleted && !_isLoading)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.orange),
              onPressed: _restartTest,
              tooltip: 'Restart Test',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade50,
              Colors.white,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Processing your stress and anxiety assessment...'),
                  ],
                ),
              )
            : _isTestCompleted
                ? _buildResultsScreen()
                : _buildQuestionScreen(),
      ),
    );
  }

  Widget _buildQuestionScreen() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress indicator
          Container(
            height: 8,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (_currentQuestionIndex + 1) / _questions.length,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          Text(
            'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _questions[_currentQuestionIndex]['question'],
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Answer options (0-4 scale)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (int i = 0; i <= 4; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectAnswer(i),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.orange.shade200,
                              ),
                            ),
                            child: Text(
                              i.toString(),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text('Not at all', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade600)),
                    Text('Several days', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade600)),
                    Text('Half the days', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade600)),
                    Text('Most days', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade600)),
                    Text('Every day', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    final anxietyPercentage = _assessmentResult['anxietyPercentage'];
    final stressPercentage = _assessmentResult['stressPercentage'];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 40,
                ),
                const SizedBox(height: 16),
                Text(
                  'Assessment Complete!',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your stress and anxiety assessment has been calculated',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 24),

          // Anxiety Score
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Anxiety Level',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${anxietyPercentage.toStringAsFixed(1)}%',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getAnxietyColor(anxietyPercentage),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: anxietyPercentage / 100,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(_getAnxietyColor(anxietyPercentage)),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Stress Score
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Stress Level',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${stressPercentage.toStringAsFixed(1)}%',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getStressColor(stressPercentage),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: stressPercentage / 100,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(_getStressColor(stressPercentage)),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Interpretation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interpretation',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _getInterpretation(),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.5,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Recommendations
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recommendations',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 12),
                ..._getRecommendations().map((rec) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• ', style: GoogleFonts.inter(fontSize: 14, color: Colors.blue)),
                      Expanded(
                        child: Text(
                          rec,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            height: 1.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _restartTest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    foregroundColor: Colors.grey.shade800,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Retake Test',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _generateAssessmentReport,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getAnxietyColor(double percentage) {
    if (percentage >= 75) return Colors.red;
    if (percentage >= 50) return Colors.orange;
    if (percentage >= 25) return Colors.yellow;
    return Colors.green;
  }

  Color _getStressColor(double percentage) {
    if (percentage >= 75) return Colors.red;
    if (percentage >= 50) return Colors.orange;
    if (percentage >= 25) return Colors.yellow;
    return Colors.green;
  }
}