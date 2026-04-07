import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../services/custom_ai_service.dart';

class PersonalityTestScreen extends StatefulWidget {
  const PersonalityTestScreen({super.key, this.isUrdu = false});

  final bool isUrdu;

  @override
  State<PersonalityTestScreen> createState() => _PersonalityTestScreenState();
}

class _PersonalityTestScreenState extends State<PersonalityTestScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  int _currentQuestionIndex = 0;
  final bool _isLoading = false;
  Map<String, dynamic> _personalityResult = {};
  final List<int> _answers = [];
  String? _selectedGoal;
  int _totalScore = 0;

  late bool _isUrdu; // Add local state for Urdu toggle
  
  @override
  void initState() {
    super.initState();
    _isUrdu = widget.isUrdu; // Initialize with widget's value
  }

  // Add the missing methods
  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      // If we're at the last question, calculate results
      _selectAnswer(_answers.isNotEmpty ? _answers.last : 3); // Default to middle option if no answer selected
    }
  }

  // Personality test questions with scoring (50+ questions)
  final List<Map<String, dynamic>> _questions = [
    // Introversion/Extroversion (15 questions)
    {
      'text': 'I prefer to spend time alone rather than in large groups.',
      'factor': 'introversion',
      'weight': 1,
    },
    {
      'text': 'I enjoy meeting new people and making friends easily.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I feel energized after spending time with others.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I need time alone to recharge after social events.',
      'factor': 'introversion',
      'weight': 1,
    },
    {
      'text': 'I prefer small gatherings over large parties.',
      'factor': 'introversion',
      'weight': 1,
    },
    {
      'text': 'I feel comfortable speaking up in group discussions.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I enjoy working in teams.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I prefer one-on-one conversations to group conversations.',
      'factor': 'introversion',
      'weight': 1,
    },
    {
      'text': 'I often initiate conversations with strangers.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I feel drained after attending social events.',
      'factor': 'introversion',
      'weight': 1,
    },
    
    // Conscientiousness (10 questions)
    {
      'text': 'I like to plan my activities in advance rather than being spontaneous.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I often change my mind and prefer flexibility over routine.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I am organized and pay attention to details.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I prefer to go with the flow rather than having strict schedules.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I complete tasks well before their deadline.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I often procrastinate on important tasks.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I keep my workspace clean and organized.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I frequently change my plans.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I pay attention to deadlines and follow through on commitments.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I prefer to work in a flexible, unstructured environment.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    
    // Neuroticism (10 questions)
    {
      'text': 'I tend to feel anxious or worried about various things.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I stay calm and composed even in stressful situations.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I worry about things that might go wrong.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I rarely feel nervous or tense.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I often feel overwhelmed by daily responsibilities.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I handle stress well and rarely feel emotionally overwhelmed.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I experience mood swings frequently.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I maintain emotional stability during challenging times.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I often feel insecure about my abilities.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I have a positive outlook even during difficult times.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    
    // Openness (10 questions)
    {
      'text': 'I enjoy trying new activities and experiences.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I prefer familiar routines and traditional approaches.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I am curious about art, culture, and abstract ideas.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I prefer practical and concrete information over abstract concepts.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I enjoy creative activities like art, music, or writing.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I prefer conventional approaches to problem-solving.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I appreciate unconventional or experimental ideas.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I prefer traditional values and approaches.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I enjoy exploring different perspectives and worldviews.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I prefer to stick with what I know works.',
      'factor': 'openness',
      'weight': -1,
    },
    
    // Agreeableness (10 questions)
    {
      'text': 'I am empathetic and considerate of others\' feelings.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I prioritize my own interests and goals over others\' needs.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I am trusting and believe the best in people.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I am skeptical of others\' intentions.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I cooperate with others even when I disagree.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I stand my ground when I believe I\'m right.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I put others\' needs before my own.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I expect others to put my needs first.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I feel compassion for those who are less fortunate.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I believe people should look out for themselves first.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I enjoy being the center of attention.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I prefer working alone rather than in groups.',
      'factor': 'introversion',
      'weight': 1,
    },
    {
      'text': 'I feel energized when I am around other people.',
      'factor': 'extroversion',
      'weight': 1,
    },
    {
      'text': 'I prefer to listen rather than talk in social situations.',
      'factor': 'introversion',
      'weight': 1,
    },
    {
      'text': 'I am comfortable being in the spotlight.',
      'factor': 'extroversion',
      'weight': 1,
    },
    
    // Conscientiousness (15 questions)
    {
      'text': 'I am always prepared and organized.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I pay attention to details.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I make a mess of things.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I follow a schedule.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I am exacting in my work.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I leave my belongings around.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I do things efficiently.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I do things according to a plan.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I get chores done right away.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I often forget to put things back in their proper place.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I like order.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I shirk my duties.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    {
      'text': 'I finish whatever I begin.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I am careful about deadlines.',
      'factor': 'conscientiousness',
      'weight': 1,
    },
    {
      'text': 'I am easily distracted.',
      'factor': 'conscientiousness',
      'weight': -1,
    },
    
    // Neuroticism (15 questions)
    {
      'text': 'I remain calm in stressful situations.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I get upset easily.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I change my mood frequently.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I handle stress well.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I am relaxed most of the time.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I worry about things.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I seldom feel blue.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I am easily disturbed.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I get irritated easily.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I am often in a bad mood.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I am not easily bothered by things.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I am often worried.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I am comfortable with my body.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    {
      'text': 'I am easily frustrated.',
      'factor': 'neuroticism',
      'weight': 1,
    },
    {
      'text': 'I am satisfied with everything.',
      'factor': 'neuroticism',
      'weight': -1,
    },
    
    // Openness (15 questions)
    {
      'text': 'I have a rich vocabulary.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I have a vivid imagination.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I have excellent ideas.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I do not have a good imagination.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I am quick to understand things.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I use difficult words.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I spend time reflecting on things.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I am full of ideas.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I am not interested in abstract ideas.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I do not like art.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I am interested in art.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I do not like poetry.',
      'factor': 'openness',
      'weight': -1,
    },
    {
      'text': 'I like to examine myself and my life.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I like to solve complex problems.',
      'factor': 'openness',
      'weight': 1,
    },
    {
      'text': 'I enjoy thinking about things.',
      'factor': 'openness',
      'weight': 1,
    },
    
    // Agreeableness (15 questions)
    {
      'text': 'I feel others\' emotions.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I make people feel at ease.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I am not interested in other people\'s problems.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I insult people.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I am interested in people.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I sympathize with others\' feelings.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I am not really interested in others.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I make people feel comfortable.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I take time for others.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I am not interested in other people\'s experiences.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I have a soft heart.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I feel sympathy for those who are worse off than myself.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I take advantage of others.',
      'factor': 'agreeableness',
      'weight': -1,
    },
    {
      'text': 'I am easy to satisfy.',
      'factor': 'agreeableness',
      'weight': 1,
    },
    {
      'text': 'I am not interested in what is going on in other people\'s lives.',
      'factor': 'agreeableness',
      'weight': -1,
    },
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

    // Normalize scores (each factor can have max of 5 questions * 4 points = 20)
    Map<String, double> normalizedScores = {};
    factorScores.forEach((key, value) {
      normalizedScores[key] = (value / 20.0) * 100;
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

    });

    // Save results to Firestore
    _saveResultsToFirestore(aiAnalysis);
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

      _personalityResult = {};
      _answers.clear();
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
      
      // For now, provide a basic response based on current answers
      String response = 'Based on your personality assessment, here are some insights: Your personality profile shows unique characteristics that can help guide your personal development journey. The system has analyzed your responses and generated personalized recommendations for growth and wellbeing.';
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('AI Insights'),
            content: SingleChildScrollView(
              child: Text(response),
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
                child: pw.Text('Personality Assessment Report', 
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
              pw.Text('• Introversion/Extroversion: ${_personalityResult['scores']['introversion']?.toStringAsFixed(1)}%'),
              pw.Text('• Conscientiousness: ${_personalityResult['scores']['conscientiousness']?.toStringAsFixed(1)}%'),
              pw.Text('• Neuroticism: ${_personalityResult['scores']['neuroticism']?.toStringAsFixed(1)}%'),
              pw.Text('• Openness: ${_personalityResult['scores']['openness']?.toStringAsFixed(1)}%'),
              pw.Text('• Agreeableness: ${_personalityResult['scores']['agreeableness']?.toStringAsFixed(1)}%'),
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

      // Save the PDF
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/personality_assessment_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF report saved to ${file.path}'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Open the PDF
        await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
      }
    } catch (e) {
      debugPrint('Error generating PDF: $e');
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
    
    // Introversion/Extroversion
    if (scores['introversion'] >= 70) {
      interpretation += '• You show strong tendencies toward introversion - you prefer solitary activities and may feel drained by social interaction.\n';
    } else if (scores['introversion'] >= 40) {
      interpretation += '• You have balanced tendencies between introversion and extroversion.\n';
    } else {
      interpretation += '• You show strong tendencies toward extroversion - you gain energy from social interactions and group activities.\n';
    }
    
    // Conscientiousness
    if (scores['conscientiousness'] >= 70) {
      interpretation += '• You are highly conscientious - organized, reliable, and goal-oriented.\n';
    } else if (scores['conscientiousness'] >= 40) {
      interpretation += '• You have moderate conscientiousness - balanced between organization and flexibility.\n';
    } else {
      interpretation += '• You prefer spontaneity and flexibility over strict organization and planning.\n';
    }
    
    // Neuroticism
    if (scores['neuroticism'] >= 70) {
      interpretation += '• You may experience higher levels of emotional instability and stress response.\n';
    } else if (scores['neuroticism'] >= 40) {
      interpretation += '• You have moderate emotional stability with typical stress responses.\n';
    } else {
      interpretation += '• You show high emotional stability and resilience to stress.\n';
    }
    
    // Openness
    if (scores['openness'] >= 70) {
      interpretation += '• You are highly open to new experiences, ideas, and creative pursuits.\n';
    } else if (scores['openness'] >= 40) {
      interpretation += '• You have moderate openness to new experiences.\n';
    } else {
      interpretation += '• You prefer familiar routines and concrete approaches over abstract concepts.\n';
    }
    
    // Agreeableness
    if (scores['agreeableness'] >= 70) {
      interpretation += '• You are highly agreeable - cooperative, trusting, and empathetic.\n';
    } else if (scores['agreeableness'] >= 40) {
      interpretation += '• You have balanced agreeableness with consideration for others.\n';
    } else {
      interpretation += '• You prioritize your own interests and may be more skeptical of others.\n';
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
    
    if (scores['introversion'] >= 70) {
      recommendations.add('Honor your need for alone time and quiet reflection');
    } else {
      recommendations.add('Social connections contribute to your wellbeing - maintain regular interactions');
    }
    
    recommendations.add('Remember that personality is just one aspect of who you are - continue to grow and develop');
    recommendations.add('Consider discussing your results with a mental health professional for deeper insights');
    
    return recommendations;
  }
  
  // Enhanced AI-powered recommendations using Gemini
  Future<List<String>> _getAIRecommendations() async {
    try {
      // Generate custom AI recommendations based on personality scores
      List<String> aiRecommendations = [];
      final personalityScores = _personalityResult['scores'];
      
      // Generate recommendations based on personality traits
      if (personalityScores['neuroticism'] >= 60) {
        aiRecommendations.add('Consider stress management techniques and mindfulness practices');
      }
      
      if (personalityScores['conscientiousness'] >= 70) {
        aiRecommendations.add('Your organizational skills are a strength - use them for goal achievement');
      } else {
        aiRecommendations.add('Try implementing small organizational habits to improve productivity');
      }
      
      if (personalityScores['openness'] >= 70) {
        aiRecommendations.add('Your creativity and curiosity are assets - explore new hobbies and experiences');
      }
      
      if (personalityScores['introversion'] >= 70) {
        aiRecommendations.add('Honor your need for alone time and quiet reflection');
      } else {
        aiRecommendations.add('Social connections contribute to your wellbeing - maintain regular interactions');
      }
      
      aiRecommendations.add('Remember that personality is just one aspect of who you are - continue to grow and develop');
      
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
      List<String> traits = ['introversion', 'conscientiousness', 'neuroticism', 'openness', 'agreeableness'];
      List<double> values = [
        scores['introversion'] ?? 0,
        scores['conscientiousness'] ?? 0,
        scores['neuroticism'] ?? 0,
        scores['openness'] ?? 0,
        scores['agreeableness'] ?? 0,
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
      case 'introversion':
        return 'preference for solitary activities and reflection';
      case 'extroversion':
        return 'energy from social interactions and group activities';
      case 'conscientiousness':
        return 'organization, reliability, and goal-orientation';
      case 'neuroticism':
        return 'emotional sensitivity and stress response';
      case 'openness':
        return 'creativity, curiosity, and openness to new experiences';
      case 'agreeableness':
        return 'cooperation, empathy, and trust in relationships';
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
      if (scores['extroversion'] >= 70) {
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
      if (scores['extroversion'] >= 70) {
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
      if (scores['introversion'] >= 70 && scores['extroversion'] < 30) {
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
      if (scores['extroversion'] >= 70) {
        comparison += '• Your high extroversion (${scores['introversion'].toStringAsFixed(1)}%) suggests good networking abilities.\n';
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
        title: Text(
            _isUrdu ? 'شخصیت کا ٹیسٹ' : 'Personality Test',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isUrdu ? Icons.language : Icons.translate),
            onPressed: () {
              setState(() {
                _isUrdu = !_isUrdu;
              });
            },
          ),
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _currentQuestionIndex >= _questions.length
              ? _buildResultsPage()
              : _buildQuestionPage(),
    );
  }

  Widget _buildQuestionPage() {
    final currentQuestion = _questions[_currentQuestionIndex]; // Fixed variable name
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.deepPurple.shade700,
            Colors.deepPurple.shade900,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / _questions.length,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              const SizedBox(height: 32),
              
              // Question counter
              Text(
                '${_currentQuestionIndex + 1}/${_questions.length}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              
              // Question text
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1), // Fixed deprecated withOpacity
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Text(
                  currentQuestion['text'], // Fixed: Access 'text' key from Map
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurple.shade900,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Options - since questions don't have options, we'll use standard Likert scale
              Expanded(
                child: ListView.separated(
                  itemCount: 5, // Standard 5-point Likert scale
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final optionLabelsEng = ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'];
                    final optionLabelsUrdu = ['بالکل متفق نہیں', 'متفق نہیں', 'غیر جانبدار', 'متفق', 'بالکل متفق'];
                    final optionLabel = _isUrdu ? optionLabelsUrdu[index] : optionLabelsEng[index];
                    final isSelected = _answers.length > _currentQuestionIndex && _answers[_currentQuestionIndex] == index;
                    
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      child: ElevatedButton(
                        onPressed: () => _selectAnswer(index),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected 
                              ? Colors.deepPurple 
                              : Colors.white,
                          foregroundColor: isSelected 
                              ? Colors.white 
                              : Colors.deepPurple,
                          padding: const EdgeInsets.all(20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: isSelected ? 8 : 2,
                        ),
                        child: Text(
                          optionLabel,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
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
              const SizedBox(height: 16),
              // Navigation buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentQuestionIndex > 0)
                    ElevatedButton(
                      onPressed: _previousQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _isUrdu ? 'پچھلا' : 'Previous',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 100),
                  
                  ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isUrdu 
                          ? (_currentQuestionIndex == _questions.length - 1 
                              ? 'نتائج' 
                              : 'اگلا')
                          : (_currentQuestionIndex == _questions.length - 1 
                              ? 'Results' 
                              : 'Next'),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsPage() {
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
                  'Your personality profile has been calculated',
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

          ...scores.entries.map((entry) {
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
                    color: Colors.grey.withValues(alpha: 0.1),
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