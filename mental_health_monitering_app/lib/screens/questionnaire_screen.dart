import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  int _currentQuestion = -1; // Start at -1 to show scale selection
  Map<int, int> _answers = {};
  bool _isCompleted = false;
  String _selectedScale = 'PHQ-9'; // PHQ-9, GAD-7, or General
  Map<String, dynamic> _assessmentResults = {};

  // PHQ-9 (Patient Health Questionnaire - Depression)
  final List<Map<String, dynamic>> _phq9Questions = [
    {
      'question': 'Little interest or pleasure in doing things',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Feeling down, depressed, or hopeless',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Trouble falling or staying asleep, or sleeping too much',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Feeling tired or having little energy',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Poor appetite or overeating',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Feeling bad about yourself or that you are a failure',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Trouble concentrating on things',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Moving or speaking slowly, or being fidgety/restless',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Thoughts that you would be better off dead, or hurting yourself',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
  ];

  // GAD-7 (Generalized Anxiety Disorder)
  final List<Map<String, dynamic>> _gad7Questions = [
    {
      'question': 'Feeling nervous, anxious, or on edge',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Not being able to stop or control worrying',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Worrying too much about different things',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Trouble relaxing',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Being so restless that it is hard to sit still',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Becoming easily annoyed or irritable',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
    {
      'question': 'Feeling afraid, as if something awful might happen',
      'options': ['Not at all', 'Several days', 'More than half the days', 'Nearly every day'],
    },
  ];

  // General Wellness Assessment
  final List<Map<String, dynamic>> _generalQuestions = [
    {
      'question': 'How often do you feel overwhelmed by daily tasks?',
      'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'],
    },
    {
      'question': 'How would you rate your stress levels?',
      'options': ['Very Low', 'Low', 'Moderate', 'High', 'Very High'],
    },
    {
      'question': 'How satisfied are you with your sleep quality?',
      'options': ['Very Satisfied', 'Satisfied', 'Neutral', 'Unsatisfied', 'Very Unsatisfied'],
    },
    {
      'question': 'How often do you engage in physical activity?',
      'options': ['Daily', '3-4 times/week', '1-2 times/week', 'Rarely', 'Never'],
    },
    {
      'question': 'How connected do you feel to others?',
      'options': ['Very Connected', 'Connected', 'Neutral', 'Disconnected', 'Very Disconnected'],
    },
    {
      'question': 'How would you rate your overall mood?',
      'options': ['Excellent', 'Good', 'Neutral', 'Poor', 'Very Poor'],
    },
    {
      'question': 'How often do you practice self-care activities?',
      'options': ['Daily', '3-4 times/week', '1-2 times/week', 'Rarely', 'Never'],
    },
    {
      'question': 'How well do you manage your emotions?',
      'options': ['Very Well', 'Well', 'Neutral', 'Poorly', 'Very Poorly'],
    },
    {
      'question': 'How optimistic are you about the future?',
      'options': ['Very Optimistic', 'Optimistic', 'Neutral', 'Pessimistic', 'Very Pessimistic'],
    },
  ];

  List<Map<String, dynamic>> get _questions {
    switch (_selectedScale) {
      case 'PHQ-9':
        return _phq9Questions;
      case 'GAD-7':
        return _gad7Questions;
      default:
        return _generalQuestions;
    }
  }

  void _selectAnswer(int answerIndex) {
    setState(() {
      _answers[_currentQuestion] = answerIndex;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
        });
      } else {
        _completeQuestionnaire();
      }
    });
  }

  Future<void> _completeQuestionnaire() async {
    final user = _auth.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: User not logged in'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Validate all questions are answered
    for (int i = 0; i < _questions.length; i++) {
      if (!_answers.containsKey(i)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please answer all questions (Question ${i + 1} not answered)'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
    }

    // Calculate total score
    int totalScore = 0;
    for (int i = 0; i < _questions.length; i++) {
      totalScore += (_answers[i] ?? 0);
    }

    Map<String, dynamic> results;
    
    try {
      if (_selectedScale == 'PHQ-9') {
        results = _calculatePHQ9Results(totalScore);
      } else if (_selectedScale == 'GAD-7') {
        results = _calculateGAD7Results(totalScore);
      } else {
        results = _calculateGeneralResults(totalScore);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error calculating results: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      // Convert answers map to a Firestore-friendly format
      final answersMap = <String, dynamic>{};
      _answers.forEach((key, value) {
        answersMap[key.toString()] = value;
      });

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('assessments')
          .add({
        'score': totalScore,
        'scale': _selectedScale,
        'severity': results['severity'],
        'category': results['category'],
        'answers': answersMap,
        'timestamp': FieldValue.serverTimestamp(),
        'recommendations': results['recommendations'],
      });

      if (mounted) {
        setState(() {
          _isCompleted = true;
          _assessmentResults = results;
          _assessmentResults['score'] = totalScore;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assessment completed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving assessment: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Map<String, dynamic> _calculatePHQ9Results(int score) {
    String severity;
    String category;
    List<String> recommendations;

    if (score >= 20) {
      severity = 'Severe Depression';
      category = 'severe';
      recommendations = [
        '🏥 Immediate professional help recommended',
        '📞 Consider contacting a crisis hotline',
        '👨‍⚕️ Schedule an appointment with a psychiatrist',
        '💊 Medication evaluation may be beneficial',
        '🤝 Reach out to trusted friends or family',
      ];
    } else if (score >= 15) {
      severity = 'Moderately Severe Depression';
      category = 'moderately-severe';
      recommendations = [
        '👨‍⚕️ Professional mental health evaluation recommended',
        '💬 Consider therapy or counseling',
        '📝 Continue using journaling features',
        '🧘 Practice daily mindfulness and meditation',
        '👥 Connect with support groups',
      ];
    } else if (score >= 10) {
      severity = 'Moderate Depression';
      category = 'moderate';
      recommendations = [
        '💬 Consider speaking with a therapist',
        '📝 Regular journaling can help',
        '🏃 Increase physical activity',
        '😴 Maintain healthy sleep schedule',
        '🧘 Use our breathing and meditation features',
      ];
    } else if (score >= 5) {
      severity = 'Mild Depression';
      category = 'mild';
      recommendations = [
        '📊 Monitor your symptoms regularly',
        '🏃 Regular exercise can help improve mood',
        '📝 Keep journaling your thoughts',
        '😴 Prioritize quality sleep',
        '🤝 Stay socially connected',
      ];
    } else {
      severity = 'Minimal or No Depression';
      category = 'minimal';
      recommendations = [
        '✅ Great! Keep maintaining healthy habits',
        '🏃 Continue regular physical activity',
        '🧘 Practice preventive wellness',
        '📊 Regular self-assessments are beneficial',
        '💪 Build resilience through our app features',
      ];
    }

    return {
      'severity': severity,
      'category': category,
      'recommendations': recommendations,
    };
  }

  Map<String, dynamic> _calculateGAD7Results(int score) {
    String severity;
    String category;
    List<String> recommendations;

    if (score >= 15) {
      severity = 'Severe Anxiety';
      category = 'severe';
      recommendations = [
        '🏥 Professional evaluation highly recommended',
        '💬 Consider cognitive behavioral therapy (CBT)',
        '🧘 Practice breathing exercises multiple times daily',
        '📱 Use our crisis support resources',
        '👨‍⚕️ Discuss treatment options with a doctor',
      ];
    } else if (score >= 10) {
      severity = 'Moderate Anxiety';
      category = 'moderate';
      recommendations = [
        '💬 Therapy can be very beneficial',
        '🧘 Daily meditation and mindfulness practice',
        '📝 Journal your anxiety triggers',
        '🏃 Regular exercise reduces anxiety',
        '☕ Limit caffeine and alcohol',
      ];
    } else if (score >= 5) {
      severity = 'Mild Anxiety';
      category = 'mild';
      recommendations = [
        '🧘 Practice relaxation techniques',
        '📊 Track anxiety patterns in our app',
        '🏃 Regular physical activity helps',
        '😴 Maintain consistent sleep schedule',
        '🌿 Try our wellness exercises',
      ];
    } else {
      severity = 'Minimal Anxiety';
      category = 'minimal';
      recommendations = [
        '✅ Excellent! Keep up healthy practices',
        '🧘 Continue stress management techniques',
        '💪 Build coping skills',
        '📊 Regular monitoring is good practice',
        '🌟 Share your strategies with others',
      ];
    }

    return {
      'severity': severity,
      'category': category,
      'recommendations': recommendations,
    };
  }

  Map<String, dynamic> _calculateGeneralResults(int score) {
    final averageScore = score / _questions.length;
    String severity;
    String category;
    List<String> recommendations;

    if (averageScore >= 4) {
      severity = 'Excellent Wellness';
      category = 'excellent';
      recommendations = [
        '✅ Outstanding! Keep up the great work',
        '💪 Maintain your healthy habits',
        '🌟 You\'re a role model for wellness',
        '📊 Continue regular self-assessment',
        '🤝 Support others on their wellness journey',
      ];
    } else if (averageScore >= 3) {
      severity = 'Good Wellness';
      category = 'good';
      recommendations = [
        '👍 You\'re doing well!',
        '🏃 Incorporate more self-care activities',
        '📝 Continue journaling',
        '🧘 Try meditation for stress relief',
        '😴 Optimize your sleep routine',
      ];
    } else if (averageScore >= 2) {
      severity = 'Moderate Wellness';
      category = 'moderate';
      recommendations = [
        '💪 Room for improvement',
        '🧘 Try breathing exercises daily',
        '📝 Use journaling feature regularly',
        '🏃 Increase physical activity',
        '💬 Consider talking to someone',
      ];
    } else {
      severity = 'Needs Attention';
      category = 'attention';
      recommendations = [
        '🏥 Professional support recommended',
        '💬 Speak with a mental health professional',
        '📱 Use app features daily',
        '🤝 Reach out to support network',
        '📊 Track your progress closely',
      ];
    }

    return {
      'severity': severity,
      'category': category,
      'recommendations': recommendations,
    };
  }

  void _resetQuestionnaire() {
    setState(() {
      _currentQuestion = 0;
      _answers = {};
      _isCompleted = false;
      _assessmentResults = {};
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isCompleted ? 'Assessment Results' : 'Mental Health Assessment',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.indigo.shade50,
              Colors.purple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: _isCompleted
            ? _buildResultsScreen()
            : (_currentQuestion == -1 ? _buildScaleSelection() : _buildQuestionScreen()),
      ),
    );
  }

  Widget _buildScaleSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade400, Colors.purple.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.psychology, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Choose Assessment Type',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Select a clinically validated assessment scale',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 600.ms)
              .scale(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: 32),
          _buildScaleCard(
            'PHQ-9',
            'Depression Screening',
            'Patient Health Questionnaire (9 questions)',
            Icons.sentiment_very_dissatisfied,
            Colors.blue,
            0,
          ),
          _buildScaleCard(
            'GAD-7',
            'Anxiety Assessment',
            'Generalized Anxiety Disorder scale (7 questions)',
            Icons.psychology_outlined,
            Colors.orange,
            1,
          ),
          _buildScaleCard(
            'General',
            'General Wellness',
            'Overall mental health and wellness check (9 questions)',
            Icons.favorite,
            Colors.teal,
            2,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'These assessments are screening tools and do not replace professional diagnosis.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 600.ms),
        ],
      ),
    );
  }

  Widget _buildScaleCard(String scale, String title, String description, IconData icon, Color color, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedScale = scale;
              _currentQuestion = 0;
              _answers = {};
            });
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (200 + index * 100).ms, duration: 600.ms)
        .slideX(begin: 0.3, end: 0);
  }

  Widget _buildQuestionScreen() {
    final progress = (_currentQuestion + 1) / _questions.length;

    return Column(
      children: [
        // Progress Bar
        Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentQuestion + 1}/${_questions.length}',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),

        // Question Card
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo.shade400, Colors.purple.shade400],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.indigo.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.quiz,
                        size: 50,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _questions[_currentQuestion]['question'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 100.ms, duration: 600.ms)
                    .scale(delay: 100.ms, duration: 400.ms),

                const SizedBox(height: 24),

                // Options
                ...List.generate(
                  (_questions[_currentQuestion]['options'] as List).length,
                  (index) {
                    return _buildOptionButton(
                      (_questions[_currentQuestion]['options'] as List)[index] as String,
                      index,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton(String option, int index) {
    final isSelected = _answers[_currentQuestion] == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: () => _selectAnswer(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.indigo : Colors.white,
          foregroundColor: isSelected ? Colors.white : Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isSelected ? Colors.indigo : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          elevation: isSelected ? 4 : 1,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? Colors.white : Colors.grey.shade200,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.indigo, size: 16)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                option,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (200 + index * 100).ms, duration: 400.ms)
        .slideX(begin: 0.2, end: 0);
  }

  Widget _buildResultsScreen() {
    final score = _assessmentResults['score'] ?? 0;
    final severity = _assessmentResults['severity'] ?? 'Unknown';
    final category = _assessmentResults['category'] ?? 'unknown';
    final recommendations = (_assessmentResults['recommendations'] as List?)?.cast<String>() ?? [];
    
    MaterialColor levelColor;
    IconData resultIcon;

    switch (category) {
      case 'severe':
      case 'moderately-severe':
        levelColor = Colors.red;
        resultIcon = Icons.warning;
        break;
      case 'moderate':
        levelColor = Colors.orange;
        resultIcon = Icons.info;
        break;
      case 'mild':
        levelColor = Colors.amber;
        resultIcon = Icons.notifications;
        break;
      case 'minimal':
      case 'good':
      case 'excellent':
        levelColor = Colors.green;
        resultIcon = Icons.check_circle;
        break;
      default:
        levelColor = Colors.grey;
        resultIcon = Icons.help;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [levelColor.shade400, levelColor.shade600],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: levelColor.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              resultIcon,
              size: 80,
              color: Colors.white,
            ),
          )
              .animate()
              .scale(delay: 100.ms, duration: 600.ms, curve: Curves.elasticOut)
              .fadeIn(duration: 600.ms),

          const SizedBox(height: 32),

          Text(
            'Assessment Complete!',
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .slideY(begin: -0.3, end: 0),

          const SizedBox(height: 8),
          
          Text(
            '$_selectedScale Scale',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          )
              .animate()
              .fadeIn(delay: 250.ms, duration: 600.ms),

          const SizedBox(height: 24),

          // Score Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Your Score',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$score / ${_questions.length * 3}',
                  style: GoogleFonts.inter(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: levelColor,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: levelColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: levelColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    severity,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: levelColor,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 600.ms)
              .scale(delay: 300.ms, duration: 400.ms),

          const SizedBox(height: 24),

          // Recommendations Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.amber, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Recommendations',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...recommendations.map((rec) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '•',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          color: levelColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          rec,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 24),

          // Crisis Support (if severe)
          if (category == 'severe' || category == 'moderately-severe')
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200, width: 2),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.emergency, color: Colors.red.shade700, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Crisis Resources',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '🇵🇰 Pakistan Crisis Hotlines:\n\n1122 - National Emergency Services\n1166 - Helpline / PIMS Islamabad\n0800-85095 - Umang Mental Health Helpline\n\nDr. Adnan Zaib (Pharmacist)\nEmail: adnanzeb751@gmail.com',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.red.shade900,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 450.ms, duration: 600.ms)
                .shake(delay: 500.ms, duration: 800.ms),

          if (category == 'severe' || category == 'moderately-severe')
            const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _currentQuestion = -1;
                        _answers = {};
                        _isCompleted = false;
                        _assessmentResults = {};
                      });
                    },
                    icon: const Icon(Icons.change_circle),
                    label: Text(
                      'New Test',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.indigo,
                      side: const BorderSide(color: Colors.indigo, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _resetQuestionnaire,
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      'Retake',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                  ),
                ),
              ),
            ],
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 600.ms)
              .scale(delay: 500.ms, duration: 400.ms),
        ],
      ),
    );
  }
}

