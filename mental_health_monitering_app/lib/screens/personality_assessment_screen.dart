import 'package:flutter/material.dart';
import '../services/personality_assessment_service.dart';
import '../services/custom_ai_service.dart';

class PersonalityAssessmentScreen extends StatefulWidget {
  const PersonalityAssessmentScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PersonalityAssessmentScreenState createState() => _PersonalityAssessmentScreenState();
}

class _PersonalityAssessmentScreenState extends State<PersonalityAssessmentScreen> {
  List<Map<String, dynamic>> _questions = [];
  List<int?> _answers = [];
  int _currentQuestionIndex = 0;
  bool _isCompleted = false;
  Map<String, dynamic>? _results;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _questions = PersonalityAssessmentService.getPersonalityQuestions();
    _answers = List<int?>.filled(_questions.length, null);
  }

  void _handleAnswerSelection(int answerIndex) {
    setState(() {
      _answers[_currentQuestionIndex] = answerIndex;
    });
  }

  void _goToNextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _scrollToTop();
    } else {
      _submitAssessment();
    }
  }

  void _goToPreviousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
      _scrollToTop();
    }
  }

  void _scrollToTop() {
    // Scroll to top of the question
    Scrollable.ensureVisible(
      GlobalKey(debugLabel: 'question_top').currentContext!,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _submitAssessment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Process responses
      final responses = <Map<String, dynamic>>[];
      
      for (int i = 0; i < _questions.length; i++) {
        final question = _questions[i];
        final answerIndex = _answers[i];
        
        if (answerIndex != null) {
          // Convert answer index to score (0-4 scale, where 0 is Strongly Disagree and 4 is Strongly Agree)
          int score = answerIndex;
          
          // If the question is reverse-scored, invert the score
          if (question['reverse'] == true) {
            score = 4 - score;
          }
          
          responses.add({
            'question_id': question['id'],
            'dimension': question['dimension'],
            'score': score,
            'raw_answer': answerIndex,
          });
        } else {
          // If no answer was given, use neutral score (2)
          responses.add({
            'question_id': question['id'],
            'dimension': question['dimension'],
            'score': 2,
            'raw_answer': 2,
          });
        }
      }

      // Calculate personality scores using our custom AI model
      final customAI = CustomAIService();
      final results = await customAI.analyzePersonalityCustom(responses);
      
      setState(() {
        _results = results;
        _isCompleted = true;
        _isLoading = false;
      });

      // Here you could save the results to Firestore
      // await PersonalityAssessmentService.savePersonalityAssessment(userId, results);
    } catch (e) {
      debugPrint('Error processing assessment: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing assessment: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Personality Assessment'),
          backgroundColor: Colors.blue,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Analyzing your responses...'),
            ],
          ),
        ),
      );
    }

    if (_isCompleted && _results != null) {
      return _buildResultsScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personality Assessment', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () {
              _showAssessmentInfo();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            // Enhanced progress indicator
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_currentQuestionIndex + 1) / _questions.length,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepPurple),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.deepPurple.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 20),
            
            // Question text
            Container(
              key: GlobalKey(debugLabel: 'question_top'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _questions[_currentQuestionIndex]['question'],
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 30),
            
            // Answer options
            ..._buildAnswerOptions(),
            
            const SizedBox(height: 30),
            
            // Navigation buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentQuestionIndex > 0)
                  ElevatedButton(
                    onPressed: _goToPreviousQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    child: const Text('Previous'),
                  )
                else
                  Container(),
                
                ElevatedButton(
                  onPressed: _answers[_currentQuestionIndex] != null ? _goToNextQuestion : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _answers[_currentQuestionIndex] != null ? Colors.blue : Colors.grey,
                  ),
                  child: Text(
                    _currentQuestionIndex == _questions.length - 1 ? 'Submit' : 'Next',
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Skip button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _answers[_currentQuestionIndex] = null;
                  });
                  _goToNextQuestion();
                },
                child: const Text('Skip this question'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnswerOptions() {
    final options = _questions[_currentQuestionIndex]['options'] as List<String>;
    final selectedAnswer = _answers[_currentQuestionIndex];
    
    return List.generate(options.length, (index) {
      final isSelected = selectedAnswer == index;
      
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: ElevatedButton(
          onPressed: () => _handleAnswerSelection(index),
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected ? Colors.blue : Colors.grey[200],
            foregroundColor: isSelected ? Colors.white : Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  options[index],
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check, color: Colors.white),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildResultsScreen() {
    if (_results == null) return Container();
    
    final openness = _results!['openness'] as double;
    final conscientiousness = _results!['conscientiousness'] as double;
    final extraversion = _results!['extraversion'] as double;
    final agreeableness = _results!['agreeableness'] as double;
    final neuroticism = _results!['neuroticism'] as double;
    
    final personalityType = _results!['personality_type'] as String;
    final personalityTraits = _results!['personality_traits'] as List<dynamic>;
    final confidence = _results!['confidence'] as double;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Results', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade50, Colors.purple.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.deepPurple.shade100),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.psychology, size: 60, color: Colors.deepPurple),
                    const SizedBox(height: 16),
                    Text(
                      'Your Personality Profile',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepPurple.shade800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Based on the Big Five Personality Model',
                      style: TextStyle(fontSize: 16, color: Colors.deepPurple.shade600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Personality type card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      // ignore: deprecated_member_use
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Personality Type',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        personalityType,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple.shade800),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Big Five traits
              const Text(
                'Big Five Personality Traits',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              
              _buildEnhancedTraitBar('Openness', openness, Colors.green),
              _buildEnhancedTraitBar('Conscientiousness', conscientiousness, Colors.blue),
              _buildEnhancedTraitBar('Extraversion', extraversion, Colors.orange),
              _buildEnhancedTraitBar('Agreeableness', agreeableness, Colors.purple),
              _buildEnhancedTraitBar('Neuroticism', neuroticism, Colors.red),
              
              const SizedBox(height: 24),
              
              // Personality traits
              const Text(
                'Key Personality Traits',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: personalityTraits.map((trait) => 
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: Colors.green, size: 16),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              trait.toString(),
                              style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).toList(),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Insights
              const Text(
                'Personal Insights',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Text(
                  PersonalityAssessmentService.generatePersonalityInsights(_results!),
                  style: TextStyle(fontSize: 16, color: Colors.blue.shade800, height: 1.5),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isCompleted = false;
                          _results = null;
                          _currentQuestionIndex = 0;
                          _answers = List<int?>.filled(_questions.length, null);
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Retake Assessment', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Share results functionality
                        _shareResults();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Share Results', style: TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildEnhancedTraitBar(String label, double value, Color color) {
    String interpretation = '';
    if (value >= 70) {
      interpretation = 'High';
    } else if (value >= 40) {
      interpretation = 'Moderate';
    } else {
      interpretation = 'Low';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              Text(
                '${value.toStringAsFixed(0)}% ($interpretation)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value / 100,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAssessmentInfo() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Personality Assessment'),
          content: const Text(
            'This 100-question personality assessment is based on the Big Five personality model (OCEAN):\n\n'
            '• Openness: How open you are to new experiences\n'
            '• Conscientiousness: How organized and goal-directed you are\n'
            '• Extraversion: How outgoing and social you are\n'
            '• Agreeableness: How cooperative and trusting you are\n'
            '• Neuroticism: How emotionally stable you are\n\n'
            'Answer each question honestly for the most accurate results.'
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _shareResults() {
    // Placeholder for sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Results sharing functionality would go here')),
    );
  }
}