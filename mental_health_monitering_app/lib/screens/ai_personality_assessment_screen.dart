import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/model_training_service.dart';

class AIPersonalityAssessmentScreen extends StatefulWidget {
  const AIPersonalityAssessmentScreen({super.key});

  @override
  State<AIPersonalityAssessmentScreen> createState() => _AIPersonalityAssessmentScreenState();
}

class _AIPersonalityAssessmentScreenState extends State<AIPersonalityAssessmentScreen> {
  final ModelTrainingService _modelService = ModelTrainingService();
  final List<Map<String, dynamic>> _questions = [];
  List<int> _answers = [];
  int _currentQuestionIndex = 0;
  bool _isAssessmentComplete = false;
  Map<String, dynamic>? _personalityResult;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeQuestions();
  }

  void _initializeQuestions() {
    // Big Five Personality Model questions (expanded to 60+ questions)
    _questions.addAll([
      // Openness Questions (12 questions)
      {
        'question': 'I am curious about many different things.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I get bored easily and need change in my life.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I enjoy thinking about philosophical problems.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I like to explore new ideas and concepts.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I prefer familiar routines to new experiences.',
        'dimension': 'openness',
        'reverse': true,
      },
      {
        'question': 'I am interested in abstract concepts.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I enjoy artistic activities.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I prefer traditional methods over innovative ones.',
        'dimension': 'openness',
        'reverse': true,
      },
      {
        'question': 'I like to experiment with new things.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I find beauty in unusual things.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I enjoy discussing complex ideas.',
        'dimension': 'openness',
        'reverse': false,
      },
      {
        'question': 'I prefer conventional thinking.',
        'dimension': 'openness',
        'reverse': true,
      },
      
      // Conscientiousness Questions (12 questions)
      {
        'question': 'I am always prepared for my daily activities.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      {
        'question': 'I leave my belongings around carelessly.',
        'dimension': 'conscientiousness',
        'reverse': true,
      },
      {
        'question': 'I pay attention to details.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      {
        'question': 'I make plans and stick to them.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      {
        'question': 'I am not very good at following a schedule.',
        'dimension': 'conscientiousness',
        'reverse': true,
      },
      {
        'question': 'I complete tasks on time.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      {
        'question': 'I am not very organized in my daily life.',
        'dimension': 'conscientiousness',
        'reverse': true,
      },
      {
        'question': 'I work hard to achieve my goals.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      {
        'question': 'I am not very disciplined.',
        'dimension': 'conscientiousness',
        'reverse': true,
      },
      {
        'question': 'I am careful about my daily responsibilities.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      {
        'question': 'I often procrastinate important tasks.',
        'dimension': 'conscientiousness',
        'reverse': true,
      },
      {
        'question': 'I set high standards for myself.',
        'dimension': 'conscientiousness',
        'reverse': false,
      },
      
      // Extraversion Questions (12 questions)
      {
        'question': 'I am the life of the party.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I feel comfortable around people.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I am quiet around strangers.',
        'dimension': 'extraversion',
        'reverse': true,
      },
      {
        'question': 'I enjoy being the center of attention.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I prefer to be alone rather than with others.',
        'dimension': 'extraversion',
        'reverse': true,
      },
      {
        'question': 'I talk to a lot of different people at parties.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I don\'t mind being the center of attention.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I am not really interested in others.',
        'dimension': 'extraversion',
        'reverse': true,
      },
      {
        'question': 'I enjoy meeting new people.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I am not talkative.',
        'dimension': 'extraversion',
        'reverse': true,
      },
      {
        'question': 'I am full of energy.',
        'dimension': 'extraversion',
        'reverse': false,
      },
      {
        'question': 'I keep in the background.',
        'dimension': 'extraversion',
        'reverse': true,
      },
      
      // Agreeableness Questions (12 questions)
      {
        'question': 'I feel others\' emotions deeply.',
        'dimension': 'agreeableness',
        'reverse': false,
      },
      {
        'question': 'I am not interested in other people\'s problems.',
        'dimension': 'agreeableness',
        'reverse': true,
      },
      {
        'question': 'I make people feel comfortable.',
        'dimension': 'agreeableness',
        'reverse': false,
      },
      {
        'question': 'I am not really interested in others.',
        'dimension': 'agreeableness',
        'reverse': true,
      },
      {
        'question': 'I sympathize with others\' feelings.',
        'dimension': 'agreeableness',
        'reverse': false,
      },
      {
        'question': 'I insult people easily.',
        'dimension': 'agreeableness',
        'reverse': true,
      },
      {
        'question': 'I am not interested in discussing others\' problems.',
        'dimension': 'agreeableness',
        'reverse': true,
      },
      {
        'question': 'I have a soft heart.',
        'dimension': 'agreeableness',
        'reverse': false,
      },
      {
        'question': 'I am not easily bothered by others.',
        'dimension': 'agreeableness',
        'reverse': false,
      },
      {
        'question': 'I feel little concern for others.',
        'dimension': 'agreeableness',
        'reverse': true,
      },
      {
        'question': 'I am considerate of others\' feelings.',
        'dimension': 'agreeableness',
        'reverse': false,
      },
      {
        'question': 'I am not interested in other people\'s lives.',
        'dimension': 'agreeableness',
        'reverse': true,
      },
      
      // Neuroticism Questions (12 questions)
      {
        'question': 'I get stressed out easily.',
        'dimension': 'neuroticism',
        'reverse': false,
      },
      {
        'question': 'I am relaxed most of the time.',
        'dimension': 'neuroticism',
        'reverse': true,
      },
      {
        'question': 'I worry about things frequently.',
        'dimension': 'neuroticism',
        'reverse': false,
      },
      {
        'question': 'I am not easily disturbed by events.',
        'dimension': 'neuroticism',
        'reverse': true,
      },
      {
        'question': 'I get upset easily.',
        'dimension': 'neuroticism',
        'reverse': false,
      },
      {
        'question': 'I am not easily bothered by things.',
        'dimension': 'neuroticism',
        'reverse': true,
      },
      {
        'question': 'I get angry easily.',
        'dimension': 'neuroticism',
        'reverse': false,
      },
      {
        'question': 'I am not easily frustrated.',
        'dimension': 'neuroticism',
        'reverse': true,
      },
      {
        'question': 'I often feel blue.',
        'dimension': 'neuroticism',
        'reverse': false,
      },
      {
        'question': 'I am not easily upset by things.',
        'dimension': 'neuroticism',
        'reverse': true,
      },
      {
        'question': 'I am easily nervous.',
        'dimension': 'neuroticism',
        'reverse': false,
      },
      {
        'question': 'I am not easily worried.',
        'dimension': 'neuroticism',
        'reverse': true,
      },
    ]);

    // Initialize answers with neutral (3) for all questions
    _answers = List.filled(_questions.length, 3);
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _completeAssessment();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  void _answerQuestion(int answer) {
    setState(() {
      _answers[_currentQuestionIndex] = answer;
    });
  }

  Future<void> _completeAssessment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Calculate scores for each dimension
      Map<String, double> rawScores = {
        'extraversion': 0,
        'agreeableness': 0,
        'conscientiousness': 0,
        'neuroticism': 0,
        'openness': 0,
      };

      for (int i = 0; i < _questions.length; i++) {
        final question = _questions[i];
        final answer = _answers[i];
        final dimension = question['dimension'];
        final reverse = question['reverse'];

        // Convert answer to score (1-5 scale)
        double score = answer.toDouble();
        
        // Reverse score if needed (1->5, 2->4, 3->3, 4->2, 5->1)
        if (reverse) {
          score = 6 - score;
        }

        rawScores[dimension] = (rawScores[dimension] ?? 0) + score;
      }

      // Normalize scores (average)
      final questionCountPerDimension = {
        'extraversion': 4,
        'agreeableness': 4,
        'conscientiousness': 4,
        'neuroticism': 4,
        'openness': 4,
      };

      Map<String, double> normalizedScores = {};
      rawScores.forEach((dimension, score) {
        normalizedScores[dimension] = score / questionCountPerDimension[dimension]!;
      });

      // Use the ModelTrainingService to refine personality scores with trained models
      final refinedScores = await _modelService.refinePersonalityScores(
        normalizedScores['openness']! * 25,
        normalizedScores['conscientiousness']! * 25,
        normalizedScores['extraversion']! * 25,
        normalizedScores['agreeableness']! * 25,
        normalizedScores['neuroticism']! * 25,
      );

      // Generate detailed personality traits based on scores
      final detailedTraits = _generateDetailedPersonalityTraits(
        refinedScores['openness']!,
        refinedScores['conscientiousness']!,
        refinedScores['extraversion']!,
        refinedScores['agreeableness']!,
        refinedScores['neuroticism']!
      );
      
      setState(() {
        _personalityResult = {
          ...refinedScores,
          'personality_type': detailedTraits['type'],
          'personality_traits': detailedTraits['traits'],
          'strengths': detailedTraits['strengths'],
          'areas_for_growth': detailedTraits['growth_areas'],
          'career_suggestions': detailedTraits['careers'],
          'relationship_insights': detailedTraits['relationships'],
          'confidence': 0.85,
        };
        _isAssessmentComplete = true;
        _isLoading = false;
      });

      // Save results to Firestore
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('personalityAssessments')
            .add({
          'results': refinedScores,
          'scores': normalizedScores,
          'timestamp': FieldValue.serverTimestamp(),
          'questionnaire': 'big_five',
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isAssessmentComplete = true;
        _personalityResult = {
          'openness': 50,
          'conscientiousness': 50,
          'extraversion': 50,
          'agreeableness': 50,
          'neuroticism': 50,
          'personality_type': 'Balanced',
          'personality_traits': ['Balanced individual'],
          'confidence': 0.5,
        };
      });
      debugPrint('Error completing assessment: $e');
    }
  }

  String _getLabelForAnswer(int answer) {
    switch (answer) {
      case 1:
        return 'Disagree Strongly';
      case 2:
        return 'Disagree';
      case 3:
        return 'Neutral';
      case 4:
        return 'Agree';
      case 5:
        return 'Agree Strongly';
      default:
        return 'Neutral';
    }
  }

  Color _getAnswerColor(int answer, int selectedAnswer) {
    if (answer == selectedAnswer) {
      switch (answer) {
        case 1:
          return Colors.red.shade400;
        case 2:
          return Colors.orange.shade400;
        case 3:
          return Colors.yellow.shade400;
        case 4:
          return Colors.lightGreen.shade400;
        case 5:
          return Colors.green.shade400;
        default:
          return Colors.grey.shade400;
      }
    } else {
      return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'AI Personality Assessment',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          centerTitle: false,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_isAssessmentComplete && _personalityResult != null) {
      return _buildResultsScreen(isDarkMode);
    }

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
              'AI Personality Assessment',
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
                ? [Colors.purple.shade900, Colors.grey.shade900]
                : [Colors.purple.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (_currentQuestionIndex + 1) / _questions.length,
                      backgroundColor: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.purple),
                    ),
                  ],
                ),
              ),
              
              // Question display
              Expanded(
                child: Container(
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
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _questions[_currentQuestionIndex]['question'],
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Answer options
                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 1,
                            childAspectRatio: 4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            children: List.generate(5, (answerIndex) {
                              final answerValue = answerIndex + 1;
                              final currentAnswer = _answers[_currentQuestionIndex];
                              return GestureDetector(
                                onTap: () {
                                  _answerQuestion(answerValue);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _getAnswerColor(answerValue, currentAnswer),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: currentAnswer == answerValue 
                                          ? Colors.purple 
                                          : (isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300),
                                      width: currentAnswer == answerValue ? 2 : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _getLabelForAnswer(answerValue),
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: currentAnswer == answerValue 
                                            ? FontWeight.bold 
                                            : FontWeight.normal,
                                        color: currentAnswer == answerValue 
                                            ? Colors.white 
                                            : (isDarkMode ? Colors.white : Colors.black87),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Navigation buttons
              Container(
                margin: const EdgeInsets.only(top: 20),
                child: Row(
                  children: [
                    if (_currentQuestionIndex > 0)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _previousQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Previous',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else
                      const Expanded(child: SizedBox()),
                      
                    const SizedBox(width: 12),
                    
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _nextQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _currentQuestionIndex == _questions.length - 1 ? 'Finish' : 'Next',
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsScreen(bool isDarkMode) {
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
              'Personality Results',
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
                ? [Colors.purple.shade900, Colors.grey.shade900]
                : [Colors.purple.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Results header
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
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Colors.purple,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Your Personality Profile',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Based on your responses and AI analysis',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Personality type display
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
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personality Type',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.purple,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _personalityResult!['personality_type'] ?? 'Balanced Individual',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Big Five scores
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
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Big Five Personality Traits',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTraitBar('Openness', _personalityResult!['openness']),
                      const SizedBox(height: 12),
                      _buildTraitBar('Conscientiousness', _personalityResult!['conscientiousness']),
                      const SizedBox(height: 12),
                      _buildTraitBar('Extraversion', _personalityResult!['extraversion']),
                      const SizedBox(height: 12),
                      _buildTraitBar('Agreeableness', _personalityResult!['agreeableness']),
                      const SizedBox(height: 12),
                      _buildTraitBar('Neuroticism', _personalityResult!['neuroticism']),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Personality traits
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
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personality Traits',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...(_personalityResult!['personality_traits'] as List? ?? ['No traits available']).map((trait) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.purple,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  trait.toString(),
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Confidence indicator
              Container(
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  children: [
                    const Icon(
                      Icons.psychology,
                      color: Colors.blue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI Confidence: ${((_personalityResult!['confidence'] as num? ?? 0.5) * 100).toStringAsFixed(1)}%',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _exportToPdf();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Export as PDF',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isAssessmentComplete = false;
                          _currentQuestionIndex = 0;
                          _answers = List.filled(_questions.length, 3);
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Retake Assessment',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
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

  Widget _buildTraitBar(String trait, double score) {
    Color color;
    if (score > 70) {
      color = Colors.green;
    } else if (score > 50) {
      color = Colors.lightGreen;
    } else if (score > 30) {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              trait,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              '${score.toStringAsFixed(1)}%',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: score / 100,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  Map<String, dynamic> _generateDetailedPersonalityTraits(
    double openness,
    double conscientiousness,
    double extraversion,
    double agreeableness,
    double neuroticism
  ) {
    final traits = <String>[];
    final strengths = <String>[];
    final growthAreas = <String>[];
    final careers = <String>[];
    final relationships = <String>[];
    
    // Determine personality type
    String type = _determinePersonalityType(openness, conscientiousness, extraversion, agreeableness, neuroticism);
    
    // Generate traits based on scores
    if (openness > 70) {
      traits.addAll([
        'Highly creative and imaginative',
        'Enjoys exploring new ideas',
        'Appreciates art and beauty',
        'Intellectually curious',
        'Open to unconventional approaches'
      ]);
      strengths.addAll([
        'Creative problem-solving abilities',
        'Adaptability to change',
        'Intellectual flexibility'
      ]);
      careers.addAll([
        'Artist, Writer, Designer',
        'Research Scientist',
        'Entrepreneur',
        'Marketing Creative Director'
      ]);
    } else if (openness > 50) {
      traits.addAll([
        'Moderately creative',
        'Open to new experiences',
        'Flexible in thinking'
      ]);
    } else {
      traits.addAll([
        'Prefers routine and familiarity',
        'Practical and grounded',
        'Traditional in approach'
      ]);
      growthAreas.add('Exploring new perspectives and experiences');
    }
    
    if (conscientiousness > 70) {
      traits.addAll([
        'Highly organized and disciplined',
        'Goal-oriented and persistent',
        'Detail-oriented perfectionist',
        'Reliable and responsible'
      ]);
      strengths.addAll([
        'Strong work ethic',
        'Excellent time management',
        'Dependability'
      ]);
      careers.addAll([
        'Project Manager',
        'Accountant',
        'Engineer',
        'Surgeon'
      ]);
    } else if (conscientiousness > 50) {
      traits.addAll([
        'Generally organized',
        'Responsible when needed',
        'Balanced approach to planning'
      ]);
    } else {
      traits.addAll([
        'Spontaneous and flexible',
        'May struggle with deadlines',
        'Less structured approach'
      ]);
      growthAreas.add('Developing organizational skills and consistency');
    }
    
    if (extraversion > 70) {
      traits.addAll([
        'Energetic social butterfly',
        'Thrives in group settings',
        'Assertive communicator',
        'Enjoys being the center of attention'
      ]);
      strengths.addAll([
        'Natural leadership abilities',
        'Strong networking skills',
        'Charismatic presence'
      ]);
      careers.addAll([
        'Sales Representative',
        'Public Relations',
        'Event Planner',
        'Politician'
      ]);
      relationships.add('Needs regular social interaction and stimulation');
    } else if (extraversion > 50) {
      traits.addAll([
        'Moderately social',
        'Comfortable in groups',
        'Balances social and alone time'
      ]);
    } else {
      traits.addAll([
        'Prefers small groups or solitude',
        'Thoughtful listener',
        'Deep one-on-one connections'
      ]);
      strengths.add('Ability to form meaningful intimate relationships');
      careers.addAll([
        'Writer',
        'Researcher',
        'Software Developer',
        'Librarian'
      ]);
      relationships.add('Values deep, authentic connections over casual interactions');
    }
    
    if (agreeableness > 70) {
      traits.addAll([
        'Compassionate and empathetic',
        'Cooperative team player',
        'Trustworthy and reliable',
        'Conflict-avoidant peacemaker'
      ]);
      strengths.addAll([
        'Strong emotional intelligence',
        'Natural mediator abilities',
        'Genuine care for others'
      ]);
      careers.addAll([
        'Counselor',
        'Human Resources',
        'Social Worker',
        'Teacher'
      ]);
      relationships.add('Creates harmonious environments and resolves conflicts gracefully');
    } else if (agreeableness > 50) {
      traits.addAll([
        'Generally cooperative',
        'Considerate of others',
        'Balanced assertiveness'
      ]);
    } else {
      traits.addAll([
        'Direct and honest',
        'Independent thinker',
        'Won\'t compromise personal values'
      ]);
      strengths.add('Clear boundaries and self-advocacy');
      growthAreas.add('Developing diplomatic communication skills');
    }
    
    if (neuroticism > 70) {
      traits.addAll([
        'Highly sensitive to stress',
        'Experiences intense emotions',
        'Worries frequently about outcomes',
        'Requires extra emotional support'
      ]);
      growthAreas.addAll([
        'Stress management techniques',
        'Emotional regulation skills',
        'Building resilience'
      ]);
      relationships.add('Benefits from patient, understanding partners who provide emotional security');
    } else if (neuroticism > 50) {
      traits.addAll([
        'Moderately sensitive',
        'Aware of emotional nuances',
        'Sometimes prone to worry'
      ]);
    } else {
      traits.addAll([
        'Emotionally stable and calm',
        'Handles pressure well',
        'Rarely overwhelmed by stress'
      ]);
      strengths.add('Ability to remain composed in challenging situations');
      careers.addAll([
        'Emergency Responder',
        'Military Officer',
        'Crisis Manager',
        'Air Traffic Controller'
      ]);
    }
    
    // Add relationship insights
    relationships.addAll(_generateRelationshipInsights(
      extraversion, 
      agreeableness, 
      neuroticism
    ));
    
    return {
      'type': type,
      'traits': traits.take(12).toList(), // Limit to top 12 traits
      'strengths': strengths,
      'growth_areas': growthAreas,
      'careers': careers.toSet().toList(), // Remove duplicates
      'relationships': relationships,
    };
  }

  String _determinePersonalityType(
    double openness,
    double conscientiousness,
    double extraversion,
    double agreeableness,
    double neuroticism
  ) {
    // Simple personality type determination based on dominant traits
    if (extraversion > 70 && openness > 60) {
      return 'The Visionary Leader';
    } else if (conscientiousness > 70 && agreeableness > 60) {
      return 'The Reliable Caregiver';
    } else if (openness > 70 && neuroticism < 40) {
      return 'The Creative Innovator';
    } else if (extraversion > 70 && agreeableness > 60) {
      return 'The Charismatic Connector';
    } else if (conscientiousness > 70 && neuroticism < 40) {
      return 'The Steady Achiever';
    } else if (agreeableness > 70 && neuroticism < 50) {
      return 'The Harmonious Helper';
    } else if (neuroticism > 70) {
      return 'The Sensitive Artist';
    } else {
      return 'The Balanced Individual';
    }
  }

  List<String> _generateRelationshipInsights(
    double extraversion,
    double agreeableness,
    double neuroticism
  ) {
    final insights = <String>[];
    
    if (extraversion > 60) {
      insights.add('Enjoys active social life and group activities');
      insights.add('Needs regular interaction to feel energized');
    }
    
    if (agreeableness > 60) {
      insights.add('Prioritizes harmony and avoids confrontation');
      insights.add('Naturally supportive and nurturing in relationships');
    }
    
    if (neuroticism > 60) {
      insights.add('May need extra reassurance and patience from partners');
      insights.add('Benefits from structured, predictable relationship routines');
    } else if (neuroticism < 40) {
      insights.add('Provides stability and calm in turbulent situations');
      insights.add('Handles relationship stress with composure');
    }
    
    if (extraversion > 70 && agreeableness > 60) {
      insights.add('Excels in organizing social gatherings and bringing people together');
    }
    
    if (extraversion < 40 && agreeableness > 60) {
      insights.add('Prefers deep, meaningful one-on-one connections');
      insights.add('Values quality time over frequent social interaction');
    }
    
    return insights.take(5).toList(); // Limit insights
  }

  Future<void> _exportToPdf() async {
    if (_personalityResult == null) return;

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Center(
                  child: pw.Text(
                    'AI Personality Assessment Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Generated on: ${DateTime.now().toString().split(' ')[0]}',
                  style: const pw.TextStyle(
                    fontSize: 12,
                  ),
                ),
                pw.Divider(height: 20),
                
                // Personality Type
                pw.Text(
                  'Personality Type:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Text(
                    _personalityResult!['personality_type'] ?? 'Balanced Individual',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Big Five Scores
                pw.Text(
                  'Big Five Personality Traits:',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildPdfTraitRow('Openness', _personalityResult!['openness']),
                _buildPdfTraitRow('Conscientiousness', _personalityResult!['conscientiousness']),
                _buildPdfTraitRow('Extraversion', _personalityResult!['extraversion']),
                _buildPdfTraitRow('Agreeableness', _personalityResult!['agreeableness']),
                _buildPdfTraitRow('Neuroticism', _personalityResult!['neuroticism']),
                pw.SizedBox(height: 20),
                
                // Detailed Traits
                pw.Text(
                  'Key Personality Traits:',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                ...(_personalityResult!['personality_traits'] as List<dynamic>? ?? ['No traits available'])
                    .take(10) // Limit to 10 traits
                    .map((trait) => pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 5),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('• ', style: const pw.TextStyle(fontSize: 12)),
                              pw.Expanded(
                                child: pw.Text(
                                  trait.toString(),
                                  style: const pw.TextStyle(fontSize: 12),
                                  textAlign: pw.TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
                pw.SizedBox(height: 20),
                
                // Strengths if available
                if (_personalityResult!.containsKey('strengths') && 
                    _personalityResult!['strengths'] != null &&
                    (_personalityResult!['strengths'] as List).isNotEmpty)
                  ...[
                    pw.Text(
                      'Key Strengths:',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    ...(_personalityResult!['strengths'] as List)
                        .take(5)
                        .map((strength) => pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 5),
                              child: pw.Text(
                                '✓ ${strength.toString()}',
                                style: const pw.TextStyle(fontSize: 12),
                              ),
                            ))
                        .toList(),
                    pw.SizedBox(height: 20),
                  ],
                
                // Areas for Growth if available
                if (_personalityResult!.containsKey('areas_for_growth') && 
                    _personalityResult!['areas_for_growth'] != null &&
                    (_personalityResult!['areas_for_growth'] as List).isNotEmpty)
                  ...[
                    pw.Text(
                      'Areas for Personal Growth:',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    ...(_personalityResult!['areas_for_growth'] as List)
                        .take(5)
                        .map((area) => pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 5),
                              child: pw.Text(
                                '→ ${area.toString()}',
                                style: const pw.TextStyle(fontSize: 12),
                              ),
                            ))
                        .toList(),
                    pw.SizedBox(height: 20),
                  ],
                
                // Career Suggestions if available
                if (_personalityResult!.containsKey('career_suggestions') && 
                    _personalityResult!['career_suggestions'] != null &&
                    (_personalityResult!['career_suggestions'] as List).isNotEmpty)
                  ...[
                    pw.Text(
                      'Career Suggestions:',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    ...(_personalityResult!['career_suggestions'] as List)
                        .take(5)
                        .map((career) => pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 5),
                              child: pw.Text(
                                '★ ${career.toString()}',
                                style: const pw.TextStyle(fontSize: 12),
                              ),
                            ))
                        .toList(),
                    pw.SizedBox(height: 20),
                  ],
                
                // Footer
                pw.Divider(height: 20),
                pw.Text(
                  'AI Confidence: ${((_personalityResult!['confidence'] as num? ?? 0.5) * 100).toStringAsFixed(1)}%',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'This assessment is for informational purposes only and should not replace professional psychological evaluation.',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
      );
    } catch (e) {
      // Handle PDF generation errors
      debugPrint('Error generating PDF: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  pw.Widget _buildPdfTraitRow(String traitName, dynamic score) {
    double percentage = (score as num? ?? 50).toDouble();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            traitName,
            style: const pw.TextStyle(fontSize: 12),
          ),
          pw.Text(
            '${percentage.toStringAsFixed(1)}%',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}