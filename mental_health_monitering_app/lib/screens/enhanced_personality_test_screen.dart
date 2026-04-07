import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/custom_ai_service.dart';
import '../services/pro_ai_service.dart';

class EnhancedPersonalityTestScreen extends StatefulWidget {
  const EnhancedPersonalityTestScreen({super.key});

  @override
  State<EnhancedPersonalityTestScreen> createState() => _EnhancedPersonalityTestScreenState();
}

class _EnhancedPersonalityTestScreenState extends State<EnhancedPersonalityTestScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  int _currentQuestionIndex = 0;
  int _totalScore = 0;
  bool _isTestCompleted = false;
  Map<String, dynamic> _personalityResult = {};
  final List<int> _answers = [];
  String? _selectedGoal;
  bool _isLoading = false;
  
  // Enhanced personality test questions with 50+ questions covering additional dimensions
  final List<Map<String, dynamic>> _questions = [
    // Introversion/Extroversion (12 questions)
    {
      'question': 'I prefer to spend time alone rather than in large groups.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'social_interaction'
    },
    {
      'question': 'I enjoy meeting new people and making friends easily.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'social_interaction'
    },
    {
      'question': 'I feel energized after spending time with others.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'energy_source'
    },
    {
      'question': 'I need time alone to recharge after social events.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'energy_source'
    },
    {
      'question': 'I prefer small gatherings over large parties.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'social_preference'
    },
    {
      'question': 'I feel comfortable speaking up in group discussions.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'communication'
    },
    {
      'question': 'I enjoy working in teams.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'collaboration'
    },
    {
      'question': 'I prefer one-on-one conversations to group conversations.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'communication_style'
    },
    {
      'question': 'I often initiate conversations with strangers.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'social_initiative'
    },
    {
      'question': 'I feel drained after attending social events.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'social_energy'
    },
    {
      'question': 'I seek out social situations and gatherings.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'social_motivation'
    },
    {
      'question': 'I prefer to observe rather than participate in group activities.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'participation_style'
    },
    
    // Conscientiousness (12 questions)
    {
      'question': 'I like to plan my activities in advance rather than being spontaneous.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'planning'
    },
    {
      'question': 'I often change my mind and prefer flexibility over routine.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'flexibility'
    },
    {
      'question': 'I am organized and pay attention to details.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'organization'
    },
    {
      'question': 'I prefer to go with the flow rather than having strict schedules.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'structure_preference'
    },
    {
      'question': 'I complete tasks well before their deadline.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'deadline_management'
    },
    {
      'question': 'I often procrastinate on important tasks.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'procrastination'
    },
    {
      'question': 'I keep my workspace clean and organized.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'environment_organization'
    },
    {
      'question': 'I frequently change my plans.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'plan_adherence'
    },
    {
      'question': 'I pay attention to deadlines and follow through on commitments.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'commitment_followthrough'
    },
    {
      'question': 'I prefer to work in a flexible, unstructured environment.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'work_environment'
    },
    {
      'question': 'I set specific goals and work systematically to achieve them.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'goal_setting'
    },
    {
      'question': 'I tend to be disorganized and messy.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'organization_level'
    },
    
    // Neuroticism (12 questions)
    {
      'question': 'I tend to feel anxious or worried about various things.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'anxiety'
    },
    {
      'question': 'I stay calm and composed even in stressful situations.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'stress_tolerance'
    },
    {
      'question': 'I worry about things that might go wrong.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'worry_tendency'
    },
    {
      'question': 'I rarely feel nervous or tense.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'emotional_stability'
    },
    {
      'question': 'I often feel overwhelmed by daily responsibilities.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'overwhelm_susceptibility'
    },
    {
      'question': 'I handle stress well and rarely feel emotionally overwhelmed.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'stress_management'
    },
    {
      'question': 'I experience mood swings frequently.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'emotional_volatility'
    },
    {
      'question': 'I maintain emotional stability during challenging times.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'emotional_resilience'
    },
    {
      'question': 'I often feel insecure about my abilities.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'self_confidence'
    },
    {
      'question': 'I have a positive outlook even during difficult times.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'optimism'
    },
    {
      'question': 'I get upset easily by minor frustrations.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'frustration_tolerance'
    },
    {
      'question': 'I bounce back quickly from disappointments.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'resilience'
    },
    
    // Openness (12 questions)
    {
      'question': 'I enjoy trying new activities and experiences.',
      'factor': 'openness',
      'weight': 1,
      'category': 'novelty_seeking'
    },
    {
      'question': 'I prefer familiar routines and traditional approaches.',
      'factor': 'openness',
      'weight': -1,
      'category': 'tradition_preference'
    },
    {
      'question': 'I am curious about art, culture, and abstract ideas.',
      'factor': 'openness',
      'weight': 1,
      'category': 'intellectual_curiosity'
    },
    {
      'question': 'I prefer practical and concrete information over abstract concepts.',
      'factor': 'openness',
      'weight': -1,
      'category': 'practicality'
    },
    {
      'question': 'I enjoy creative activities like art, music, or writing.',
      'factor': 'openness',
      'weight': 1,
      'category': 'creativity'
    },
    {
      'question': 'I prefer conventional approaches to problem-solving.',
      'factor': 'openness',
      'weight': -1,
      'category': 'problem_solving_approach'
    },
    {
      'question': 'I appreciate unconventional or experimental ideas.',
      'factor': 'openness',
      'weight': 1,
      'category': 'innovation_appreciation'
    },
    {
      'question': 'I prefer traditional values and approaches.',
      'factor': 'openness',
      'weight': -1,
      'category': 'traditional_values'
    },
    {
      'question': 'I enjoy exploring different perspectives and worldviews.',
      'factor': 'openness',
      'weight': 1,
      'category': 'perspective_exploration'
    },
    {
      'question': 'I prefer to stick with what I know works.',
      'factor': 'openness',
      'weight': -1,
      'category': 'comfort_zone'
    },
    {
      'question': 'I seek out intellectually stimulating conversations.',
      'factor': 'openness',
      'weight': 1,
      'category': 'intellectual_engagement'
    },
    {
      'question': 'I prefer straightforward, clear-cut solutions.',
      'factor': 'openness',
      'weight': -1,
      'category': 'solution_complexity'
    },
    
    // Agreeableness (12 questions)
    {
      'question': 'I am empathetic and considerate of others\' feelings.',
      'factor': 'agreeableness',
      'weight': 1,
      'category': 'empathy'
    },
    {
      'question': 'I prioritize my own interests and goals over others\' needs.',
      'factor': 'agreeableness',
      'weight': -1,
      'category': 'self_interest'
    },
    {
      'question': 'I am trusting and believe the best in people.',
      'factor': 'agreeableness',
      'weight': 1,
      'category': 'trust'
    },
    {
      'question': 'I am skeptical of others\' intentions.',
      'factor': 'agreeableness',
      'weight': -1,
      'category': 'skepticism'
    },
    {
      'question': 'I cooperate with others even when I disagree.',
      'factor': 'agreeableness',
      'weight': 1,
      'category': 'cooperation'
    },
    {
      'question': 'I stand my ground when I believe I\'m right.',
      'factor': 'agreeableness',
      'weight': -1,
      'category': 'assertiveness'
    },
    {
      'question': 'I put others\' needs before my own.',
      'factor': 'agreeableness',
      'weight': 1,
      'category': 'altruism'
    },
    {
      'question': 'I expect others to put my needs first.',
      'factor': 'agreeableness',
      'weight': -1,
      'category': 'expectation_of_others'
    },
    {
      'question': 'I feel compassion for those who are less fortunate.',
      'factor': 'agreeableness',
      'weight': 1,
      'category': 'compassion'
    },
    {
      'question': 'I believe people should look out for themselves first.',
      'factor': 'agreeableness',
      'weight': -1,
      'category': 'individualism'
    },
    {
      'question': 'I forgive others easily when they wrong me.',
      'factor': 'agreeableness',
      'weight': 1,
      'category': 'forgiveness'
    },
    {
      'question': 'I hold grudges and remember past wrongs.',
      'factor': 'agreeableness',
      'weight': -1,
      'category': 'resentment'
    },
    
    // Additional Introversion/Extroversion questions (4 more)
    {
      'question': 'I enjoy being the center of attention at social events.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'social_attention'
    },
    {
      'question': 'I prefer to listen rather than speak in conversations.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'communication_style'
    },
    {
      'question': 'I feel energized after attending parties or social gatherings.',
      'factor': 'extroversion',
      'weight': 1,
      'category': 'social_energy'
    },
    {
      'question': 'I often feel drained in large groups and need alone time afterward.',
      'factor': 'introversion',
      'weight': 1,
      'category': 'social_recovery'
    },
    
    // Additional Conscientiousness questions (4 more)
    {
      'question': 'I create detailed plans and stick to them consistently.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'planning_consistency'
    },
    {
      'question': 'I often start projects but struggle to finish them.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'completion_tendency'
    },
    {
      'question': 'I prefer to work in a highly structured and predictable environment.',
      'factor': 'conscientiousness',
      'weight': 1,
      'category': 'structure_preference'
    },
    {
      'question': 'I often make decisions impulsively without much planning.',
      'factor': 'conscientiousness',
      'weight': -1,
      'category': 'impulse_control'
    },
    
    // Additional Neuroticism questions (4 more)
    {
      'question': 'I often feel overwhelmed by everyday tasks and responsibilities.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'overwhelm_frequency'
    },
    {
      'question': 'I remain calm and collected even in high-pressure situations.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'pressure_tolerance'
    },
    {
      'question': 'I frequently worry about things that haven\'t happened yet.',
      'factor': 'neuroticism',
      'weight': 1,
      'category': 'anticipatory_worry'
    },
    {
      'question': 'I have a stable mood and rarely experience extreme emotional reactions.',
      'factor': 'neuroticism',
      'weight': -1,
      'category': 'emotional_stability'
    },
    
    // Additional Openness questions (4 more)
    {
      'question': 'I actively seek out new experiences and adventures.',
      'factor': 'openness',
      'weight': 1,
      'category': 'adventure_seeking'
    },
    {
      'question': 'I prefer to rely on established methods rather than experimenting.',
      'factor': 'openness',
      'weight': -1,
      'category': 'innovation_avoidance'
    },
    {
      'question': 'I enjoy philosophical discussions about abstract concepts.',
      'factor': 'openness',
      'weight': 1,
      'category': 'abstract_thinking'
    },
    {
      'question': 'I find comfort in familiar routines and resist change.',
      'factor': 'openness',
      'weight': -1,
      'category': 'change_resistance'
    }
  ];

  final Map<String, String> _factorDescriptions = {
    'introversion': 'Introversion/Extroversion',
    'extroversion': 'Introversion/Extroversion',
    'conscientiousness': 'Conscientiousness',
    'neuroticism': 'Neuroticism',
    'openness': 'Openness to Experience',
    'agreeableness': 'Agreeableness',
  };

  void _selectAnswer(int score) {
    _answers.add(score);
    _totalScore += score;
    
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _calculatePersonalityResult();
    }
  }

  Future<void> _calculatePersonalityResult() async {
    setState(() => _isLoading = true);
    
    try {
      // Calculate scores for each Big Five personality factor
      Map<String, int> factorScores = {
        'introversion': 0,
        'extroversion': 0,
        'conscientiousness': 0,
        'neuroticism': 0,
        'openness': 0,
        'agreeableness': 0,
      };

      for (int i = 0; i < _questions.length; i++) {
        String factor = _questions[i]['factor'];
        int weight = _questions[i]['weight'];
        int answer = _answers[i];
        
        if (weight == 1) {
          factorScores[factor] = (factorScores[factor] ?? 0) + answer;
        } else {
          factorScores[factor] = (factorScores[factor] ?? 0) + (5 - answer);
        }
      }

      // Normalize scores (each factor can have max of questions_per_factor * 4 points)
      Map<String, double> normalizedScores = {};
      factorScores.forEach((key, value) {
        normalizedScores[key] = (value / (_getQuestionCountByFactor(key) * 4.0)) * 100;
      });
      
      // Prepare responses for AI analysis
      List<Map<String, dynamic>> responses = [];
      normalizedScores.forEach((dimension, score) {
        responses.add({
          'dimension': dimension,
          'score': score,
        });
      });
      
      // Use CustomAIService to analyze personality with dataset-trained models
      CustomAIService aiService = CustomAIService();
      Map<String, dynamic> aiAnalysis = await aiService.analyzePersonalityCustom(responses);
      
      setState(() {
        _personalityResult = {
          'scores': aiAnalysis, // Use AI-refined scores
          'overall': _totalScore / (_questions.length * 4) * 100,
          'aiAnalysis': aiAnalysis, // Store full AI analysis
        };
        _isTestCompleted = true;
        _isLoading = false;
      });

      // Save results to Firestore
      _saveResultsToFirestore(aiAnalysis);
    } catch (e) {
      debugPrint('Error calculating personality result: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error calculating results: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  int _getQuestionCountByFactor(String factor) {
    return _questions.where((q) => q['factor'] == factor).length;
  }

  Future<void> _saveResultsToFirestore(Map<String, dynamic> scores) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('personalityTests')
            .add({
          'scores': scores,
          'overallScore': _personalityResult['overall'],
          'timestamp': FieldValue.serverTimestamp(),
          'totalQuestions': _questions.length,
          'completedDate': DateTime.now(),
          'rawAnswers': _answers,
          'questions': _questions.map((q) => {
            'question': q['question'],
            'factor': q['factor'],
            'category': q['category'],
          }).toList(),
        });
      }
    } catch (e) {
      debugPrint('Error saving personality test results: $e');
    }
  }

  void _restartTest() {
    setState(() {
      _currentQuestionIndex = 0;
      _totalScore = 0;
      _isTestCompleted = false;
      _personalityResult = {};
      _answers.clear();
      _isLoading = false;
    });
  }
  
  // Generate AI insights based on current answers
  Future<void> _generateAIInsights() async {
    if (_answers.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please answer at least one question to generate AI insights'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }
    
    try {
      setState(() => _isLoading = true);
      
      // Calculate temporary scores based on current answers
      Map<String, int> factorScores = {
        'introversion': 0,
        'extroversion': 0,
        'conscientiousness': 0,
        'neuroticism': 0,
        'openness': 0,
        'agreeableness': 0,
      };
      
      for (int i = 0; i < _answers.length; i++) {
        if (i >= _questions.length) break; // Safety check
        String factor = _questions[i]['factor'];
        int weight = _questions[i]['weight'];
        int answer = _answers[i];
        
        if (weight == 1) {
          factorScores[factor] = (factorScores[factor] ?? 0) + answer;
        } else {
          factorScores[factor] = (factorScores[factor] ?? 0) + (5 - answer);
        }
      }
      
      // Normalize scores
      Map<String, double> normalizedScores = {};
      factorScores.forEach((key, value) {
        // Calculate based on number of questions answered for this factor
        int questionCount = 0;
        for (int i = 0; i < _answers.length; i++) {
          if (i >= _questions.length) break;
          if (_questions[i]['factor'] == key) questionCount++;
        }
        normalizedScores[key] = questionCount > 0 ? (value / (questionCount * 4)) * 100 : 50.0;
      });
      
      // Use ProAIService for enhanced AI insights
      String insights = await ProAIService.generatePersonalityInsights(normalizedScores, _answers.length, _questions.length);
      
      setState(() => _isLoading = false);
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.purple),
                SizedBox(width: 8),
                Text('AI Insights'),
              ],
            ),
            content: SingleChildScrollView(
              child: Text(insights),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      debugPrint('Error generating AI insights: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error generating AI insights. Using general recommendations.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _generatePersonalityReport() async {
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

      // Generate all AI-enhanced content first
      final aiInterpretation = await _getAIInterpretation();
      final aiRecommendations = await _getAIRecommendations();
      final aiPatternAnalysis = await _getAIPatternRecognition();
      final aiPersonalitySummary = await _getAIPersonalitySummary();
      
      // Create the PDF document
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Enhanced Personality Assessment Report', 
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
              pw.Text('Personality Assessment Results:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Big Five Personality Traits:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('• Openness: ${_personalityResult['scores']['openness']?.toStringAsFixed(1)}%'),
              pw.Text('• Conscientiousness: ${_personalityResult['scores']['conscientiousness']?.toStringAsFixed(1)}%'),
              pw.Text('• Extraversion: ${_personalityResult['scores']['extraversion']?.toStringAsFixed(1)}%'),
              pw.Text('• Agreeableness: ${_personalityResult['scores']['agreeableness']?.toStringAsFixed(1)}%'),
              pw.Text('• Neuroticism: ${_personalityResult['scores']['neuroticism']?.toStringAsFixed(1)}%'),
              pw.SizedBox(height: 20),
              pw.Text('Personality Type: ${_personalityResult['scores']['personality_type']}', 
                style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text('Interpretation:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(aiInterpretation, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 20),
              pw.Text('AI Pattern Recognition:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(aiPatternAnalysis, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 20),
              pw.Text('Personality Summary:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(aiPersonalitySummary, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 20),
              pw.Text('Recommendations:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              ...aiRecommendations.map((rec) => pw.Bullet(text: rec)),
              pw.SizedBox(height: 30),
              pw.Text('--- End of Report ---', 
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
            ],
          ),
        ),
      );

      // For web compatibility, we'll just show the PDF preview
      // The Printing package handles web preview automatically

      setState(() => _isLoading = false);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF report generated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Open the PDF
        await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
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

  String _getPersonalityInterpretation() {
    String interpretation = 'Your personality assessment shows the following characteristics:\n\n';
    
    final scores = _personalityResult['scores'];
    
    // Openness
    if (scores['openness'] >= 70) {
      interpretation += '• You are highly open to new experiences, ideas, and creative pursuits.\n';
    } else if (scores['openness'] >= 40) {
      interpretation += '• You have moderate openness to new experiences.\n';
    } else {
      interpretation += '• You prefer familiar routines and concrete approaches over abstract concepts.\n';
    }
    
    // Conscientiousness
    if (scores['conscientiousness'] >= 70) {
      interpretation += '• You are highly conscientious - organized, reliable, and goal-oriented.\n';
    } else if (scores['conscientiousness'] >= 40) {
      interpretation += '• You have moderate conscientiousness - balanced between organization and flexibility.\n';
    } else {
      interpretation += '• You prefer spontaneity and flexibility over strict organization and planning.\n';
    }
    
    // Extraversion
    if (scores['extraversion'] >= 70) {
      interpretation += '• You show strong tendencies toward extroversion - you gain energy from social interactions and group activities.\n';
    } else if (scores['extraversion'] >= 40) {
      interpretation += '• You have balanced tendencies between introversion and extroversion.\n';
    } else {
      interpretation += '• You show strong tendencies toward introversion - you prefer solitary activities and may feel drained by social interaction.\n';
    }
    
    // Agreeableness
    if (scores['agreeableness'] >= 70) {
      interpretation += '• You are highly agreeable - cooperative, trusting, and empathetic.\n';
    } else if (scores['agreeableness'] >= 40) {
      interpretation += '• You have balanced agreeableness with consideration for others.\n';
    } else {
      interpretation += '• You prioritize your own interests and may be more skeptical of others.\n';
    }
    
    // Neuroticism
    if (scores['neuroticism'] >= 70) {
      interpretation += '• You may experience higher levels of emotional instability and stress response.\n';
    } else if (scores['neuroticism'] >= 40) {
      interpretation += '• You have moderate emotional stability with typical stress responses.\n';
    } else {
      interpretation += '• You show high emotional stability and resilience to stress.\n';
    }
    
    return interpretation;
  }

  List<String> _getRecommendations() {
    List<String> recommendations = [];
    final scores = _personalityResult['scores'];
    
    // Based on personality traits, provide recommendations
    if (scores['neuroticism'] >= 60) {
      recommendations.add('Consider stress management techniques and mindfulness practices');
    }
    
    if (scores['conscientiousness'] >= 70) {
      recommendations.add('Your organizational skills are a strength - use them for goal achievement');
    } else {
      recommendations.add('Try implementing small organizational habits to improve productivity');
    }
    
    if (scores['openness'] >= 70) {
      recommendations.add('Your creativity and curiosity are assets - explore new hobbies and experiences');
    }
    
    if (scores['extraversion'] >= 70) {
      recommendations.add('Social connections contribute to your wellbeing - maintain regular interactions');
    } else {
      recommendations.add('Honor your need for alone time and quiet reflection');
    }
    
    recommendations.add('Remember that personality is just one aspect of who you are - continue to grow and develop');
    recommendations.add('Consider discussing your results with a mental health professional for deeper insights');
    
    return recommendations;
  }
  
  // Enhanced AI-powered recommendations using ProAIService
  Future<List<String>> _getAIRecommendations() async {
    try {
      final scores = _personalityResult['scores'];
      
      // Use ProAIService for more sophisticated recommendations
      List<String> aiRecommendations = await ProAIService.generatePersonalityRecommendations(scores);
      
      return aiRecommendations;
    } catch (e) {
      debugPrint('Error generating AI recommendations: $e');
      return _getRecommendations();
    }
  }
  
  // Build goal chip widget
  Widget _buildGoalChip(String label, String icon) {
    IconData iconData = _getIconData(icon);
    bool isSelected = _selectedGoal == label.toLowerCase();
    
    return ChoiceChip(
      label: Text(label),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey.shade700,
      ),
      avatar: Icon(
        iconData,
        size: 16,
        color: isSelected ? Colors.white : Colors.grey,
      ),
      selected: isSelected,
      selectedColor: Colors.purple,
      onSelected: (selected) {
        setState(() {
          _selectedGoal = selected ? label.toLowerCase() : null;
        });
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? Colors.purple : Colors.grey.shade300,
        ),
      ),
    );
  }
  
  // Helper method to get icon data based on string
  IconData _getIconData(String iconString) {
    switch (iconString) {
      case 'work':
        return Icons.work;
      case 'favorite':
        return Icons.favorite;
      case 'star':
        return Icons.star;
      case 'health_and_safety':
        return Icons.health_and_safety;
      default:
        return Icons.flag;
    }
  }
  
  // Enhanced interpretation using Custom AI
  Future<String> _getAIInterpretation() async {
    try {
      // Use the existing interpretation method since we're using custom AI
      return _getPersonalityInterpretation();
    } catch (e) {
      debugPrint('Error generating AI interpretation: $e');
      return _getPersonalityInterpretation();
    }
  }
  
  // AI-powered pattern recognition in personality scores
  Future<String> _getAIPatternRecognition() async {
    try {
      final scores = _personalityResult['scores'];
      
      // Identify unique patterns in the scores
      List<String> traits = ['openness', 'conscientiousness', 'extraversion', 'agreeableness', 'neuroticism'];
      List<double> values = [
        scores['openness'] ?? 0,
        scores['conscientiousness'] ?? 0,
        scores['extraversion'] ?? 0,
        scores['agreeableness'] ?? 0,
        scores['neuroticism'] ?? 0,
      ];
      
      // Find highest and lowest scores
      double maxScore = values.reduce((a, b) => a > b ? a : b);
      double minScore = values.reduce((a, b) => a < b ? a : b);
      int maxIndex = values.indexOf(maxScore);
      int minIndex = values.indexOf(minScore);
      
      // Generate pattern analysis using custom logic
      String patternAnalysis = 'Pattern Analysis:\n\n';
      patternAnalysis += 'Your highest trait is ${traits[maxIndex]} at ${(maxScore).toStringAsFixed(1)}%. ';
      patternAnalysis += 'This indicates strong ${_getTraitDescription(traits[maxIndex])}.\n\n';
      patternAnalysis += 'Your lowest trait is ${traits[minIndex]} at ${(minScore).toStringAsFixed(1)}%. ';
      patternAnalysis += 'This suggests less emphasis on ${_getTraitDescription(traits[minIndex])}.\n\n';
      patternAnalysis += 'The combination of these traits creates a unique personality profile. ';
      patternAnalysis += 'Your ${traits[maxIndex]} and ${traits[minIndex]} traits may interact in interesting ways, ';
      patternAnalysis += 'influencing how you approach different situations.';
      
      return patternAnalysis;
    } catch (e) {
      debugPrint('Error generating AI pattern recognition: $e');
      return 'Could not analyze personality patterns. Your results show a unique combination of traits.';
    }
  }
  
  // Helper method to get trait descriptions
  String _getTraitDescription(String trait) {
    switch (trait) {
      case 'openness':
        return 'curiosity, creativity, and openness to new experiences';
      case 'conscientiousness':
        return 'organization, reliability, and goal-orientation';
      case 'extraversion':
        return 'energy from social interactions and group activities';
      case 'agreeableness':
        return 'cooperation, empathy, and trust in relationships';
      case 'neuroticism':
        return 'emotional sensitivity and stress response';
      default:
        return 'the trait in question';
    }
  }
  
  // AI-powered personality summary with career and relationship insights
  Future<String> _getAIPersonalitySummary() async {
    try {
      final scores = _personalityResult['scores'];
      
      // Generate custom personality summary
      String summary = '## Personality Summary\n\n';
      
      summary += '**Career Insights:** Based on your personality profile, careers that align with your traits include: ';
      if (scores['openness'] >= 70) {
        summary += 'Creative fields, Research, Innovation roles. ';
      }
      if (scores['conscientiousness'] >= 70) {
        summary += 'Project Management, Accounting, Quality Assurance. ';
      }
      if (scores['extraversion'] >= 70) {
        summary += 'Sales, Leadership, Public Relations. ';
      }
      if (scores['agreeableness'] >= 70) {
        summary += 'Counseling, Team-based roles, Customer Service. ';
      }
      if (scores['neuroticism'] <= 30) {
        summary += 'High-stress environments you can handle well. ';
      }
      summary += '\n\n';
      
      summary += '**Relationships:** Your communication style is characterized by ';
      if (scores['agreeableness'] >= 70) {
        summary += 'high empathy and cooperation. ';
      } else {
        summary += 'directness and honesty. ';
      }
      if (scores['extraversion'] >= 70) {
        summary += 'You likely prefer open and frequent communication. ';
      } else {
        summary += 'You may prefer deeper, more meaningful one-on-one interactions. ';
      }
      summary += '\n\n';
      
      summary += '**Growth Areas:** Opportunities for personal development include: ';
      if (scores['neuroticism'] >= 70) {
        summary += 'Stress management and emotional regulation. ';
      }
      if (scores['openness'] <= 30) {
        summary += 'Exploring new experiences and perspectives. ';
      }
      if (scores['conscientiousness'] <= 30) {
        summary += 'Developing organizational skills and goal-setting. ';
      }
      summary += '\n\n';
      
      summary += '**Challenges:** Understanding your personality can help you navigate areas like ';
      if (scores['neuroticism'] >= 70) {
        summary += 'emotional sensitivity in high-stress situations. ';
      }
      if (scores['introversion'] >= 70 && scores['extraversion'] < 30) {
        summary += 'networking and large group interactions. ';
      }
      summary += 'Remember that personality traits exist on a spectrum and can be developed over time.';
      
      return summary;
    } catch (e) {
      debugPrint('Error generating AI personality summary: $e');
      // Return a basic summary if there's an error
      return '''
      ## Personality Summary
      
      Based on your responses, here's an overview of your personality:
      
      **Career Insights:** Consider careers that align with your personality traits.
      **Relationships:** You may have specific communication styles that work best for you.
      **Growth Areas:** Everyone has opportunities for personal development.
      **Challenges:** Understanding your personality can help you navigate challenges better.
      ''';
    }
  }
  
  // AI-powered comparison with ideal personality for specific goals
  Future<String> _getAIComparison(String goal) async {
    try {
      final scores = _personalityResult['scores'];
      
      // Generate custom comparison based on goal and personality scores
      String comparison = 'Personality-Goal Alignment for $goal:\n\n';
      
      comparison += 'Your strengths that align with $goal:\n';
      if (scores['conscientiousness'] >= 70) {
        comparison += '• Your high conscientiousness (${scores['conscientiousness'].toStringAsFixed(1)}%) suggests strong discipline and goal-orientation.\n';
      }
      if (scores['openness'] >= 70) {
        comparison += '• Your high openness (${scores['openness'].toStringAsFixed(1)}%) suggests creativity and adaptability.\n';
      }
      if (scores['agreeableness'] >= 70) {
        comparison += '• Your high agreeableness (${scores['agreeableness'].toStringAsFixed(1)}%) suggests good collaboration skills.\n';
      }
      if (scores['extraversion'] >= 70) {
        comparison += '• Your high extraversion (${scores['extraversion'].toStringAsFixed(1)}%) suggests good networking abilities.\n';
      }
      if (scores['neuroticism'] <= 30) {
        comparison += '• Your emotional stability (${(100 - scores['neuroticism']).toStringAsFixed(1)}%) suggests resilience under pressure.\n';
      }
      
      comparison += '\nAreas to consider for $goal:\n';
      if (scores['conscientiousness'] <= 30) {
        comparison += '• Consider developing more structured approaches to goal-setting.\n';
      }
      if (scores['neuroticism'] >= 70) {
        comparison += '• Managing stress and emotional responses may be important.\n';
      }
      if (scores['openness'] <= 30) {
        comparison += '• Be open to new approaches that may help achieve your goal.\n';
      }
      
      comparison += '\nLeverage your personality traits to work toward $goal by building on your natural tendencies and addressing potential challenges.';
      
      return comparison;
    } catch (e) {
      debugPrint('Error generating AI comparison: $e');
      return 'Could not generate comparison for $goal. Please try again later.';
    }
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
                color: Colors.purple.shade100,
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
              'Enhanced Personality Assessment',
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
              icon: const Icon(Icons.refresh, color: Colors.purple),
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
              Colors.purple.shade50,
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
                    Text('Processing your personality assessment...'),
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
                  color: Colors.purple,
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
                
                // Answer options (1-5 scale)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (int i = 1; i <= 5; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectAnswer(i),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.purple.shade200,
                              ),
                            ),
                            child: Text(
                              i.toString(),
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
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
                    Text('Strongly Disagree', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                    Text('Disagree', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                    Text('Neutral', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                    Text('Agree', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                    Text('Strongly Agree', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // AI Insights Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generateAIInsights,
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: const Text('Get AI Insights', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    final scores = _personalityResult['scores'];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.purple.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withValues(alpha: 0.3),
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
                  'Your enhanced personality profile has been calculated',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Personality Type: ${scores['personality_type']}',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 24),

          // Personality scores
          Text(
            'Your Personality Traits',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          ...scores.entries.where((entry) => 
            ['openness', 'conscientiousness', 'extraversion', 'agreeableness', 'neuroticism']
            .contains(entry.key)).map((entry) {
            String factor = entry.key;
            double score = entry.value;
            String label = _factorDescriptions[factor] ?? factor;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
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
                        label,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${score.toStringAsFixed(1)}%',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: score / 100,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.purple),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),

          const SizedBox(height: 24),

          // Interpretation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interpretation',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: _getAIInterpretation(),
                  builder: (context, snapshot) {
                    String interpretation = snapshot.data ?? _getPersonalityInterpretation();
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text(
                        'Analyzing your personality traits...',
                        style: TextStyle(color: Colors.grey),
                      );
                    }
                    return Text(
                      interpretation,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.grey.shade700,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // AI-Powered Personality Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology_alt, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'AI Personality Summary',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: _getAIPersonalitySummary(),
                  builder: (context, snapshot) {
                    String summary = snapshot.data ?? 'Analyzing your personality...';
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text(
                        'Generating comprehensive personality summary...',
                        style: TextStyle(color: Colors.grey),
                      );
                    }
                    return Text(
                      summary,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.grey.shade700,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Goal Comparison Section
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
                Row(
                  children: [
                    const Icon(Icons.flag, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Goal Alignment',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'How does your personality align with your goals?',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildGoalChip('Career Success', 'work'),
                    _buildGoalChip('Relationships', 'favorite'),
                    _buildGoalChip('Personal Growth', 'star'),
                    _buildGoalChip('Stress Management', 'health_and_safety'),
                  ],
                ),
                if (_selectedGoal != null) ...[
                  const SizedBox(height: 12),
                  FutureBuilder<String>(
                    future: _getAIComparison(_selectedGoal!),
                    builder: (context, snapshot) {
                      String comparison = snapshot.data ?? 'Analyzing...';
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Text(
                          'Analyzing how your personality aligns with your goal...',
                          style: TextStyle(color: Colors.grey),
                        );
                      }
                      return Text(
                        comparison,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.grey.shade700,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // AI Pattern Recognition
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Colors.purple, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'AI Pattern Recognition',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: _getAIPatternRecognition(),
                  builder: (context, snapshot) {
                    String patternAnalysis = snapshot.data ?? 'Analyzing patterns in your personality...';
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text(
                        'Identifying unique personality patterns...',
                        style: TextStyle(color: Colors.grey),
                      );
                    }
                    return Text(
                      patternAnalysis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.grey.shade700,
                      ),
                    );
                  },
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
                FutureBuilder<List<String>>(
                  future: _getAIRecommendations(),
                  builder: (context, snapshot) {
                    List<String> recommendations = snapshot.data ?? _getRecommendations();
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Generating personalized recommendations...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    return Column(
                      children: recommendations.map((rec) => Padding(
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
                      )).toList(),
                    );
                  },
                ),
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
                  onPressed: _generatePersonalityReport,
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
}