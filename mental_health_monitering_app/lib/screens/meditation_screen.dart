import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late Animation<double> _breathAnimation;
  bool _isPlaying = false;
  int _currentSession = 0;
  Duration _currentTime = Duration.zero;
  final Duration _totalDuration = Duration.zero;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Professional, evidence-based therapeutic meditation approaches
  final List<Map<String, dynamic>> _sessions = [
    {
      'title': 'Cognitive Restructuring Practice',
      'description': 'Clinically-proven CBT technique to identify and challenge negative thought patterns',
      'duration': '10:00',
      'color': Colors.blue,
      'icon': Icons.psychology,
      'benefits': ['Reduces negative thinking', 'Improves cognitive flexibility', 'Builds emotional resilience'],
      'instructions': 'Identify negative thoughts, examine evidence for and against them, and develop balanced alternatives.',
    },
    {
      'title': 'Dialectical Behavior Therapy (DBT) Skills',
      'description': 'Evidence-based DBT technique combining mindfulness with distress tolerance',
      'duration': '12:00',
      'color': Colors.purple,
      'icon': Icons.balance,
      'benefits': ['Increases emotional regulation', 'Reduces impulsive behaviors', 'Improves distress tolerance'],
      'instructions': 'Practice mindfulness of emotions while using distress tolerance skills like TIPP and ACCEPTS.',
    },
    {
      'title': 'Mindfulness-Based Stress Reduction (MBSR)',
      'description': 'Research-validated 8-week program technique for comprehensive stress management',
      'duration': '15:00',
      'color': Colors.green,
      'icon': Icons.spa,
      'benefits': ['Reduces chronic stress', 'Improves emotional regulation', 'Enhances overall wellbeing'],
      'instructions': 'Practice body scanning, mindful breathing, and non-judgmental awareness of present moment experiences.',
    },
    {
      'title': 'Acceptance and Commitment Therapy (ACT)',
      'description': 'Therapist-approved technique for psychological flexibility and value-based living',
      'duration': '11:00',
      'color': Colors.orange,
      'icon': Icons.check_circle_outline,
      'benefits': ['Increases psychological flexibility', 'Reduces experiential avoidance', 'Aligns actions with personal values'],
      'instructions': 'Practice accepting difficult emotions while clarifying personal values and committing to value-based actions.',
    },
    {
      'title': 'Trauma-Informed Mindfulness',
      'description': 'Clinically-safe mindfulness practice designed for trauma survivors',
      'duration': '8:00',
      'color': Colors.indigo,
      'icon': Icons.shield,
      'benefits': ['Reduces trauma symptoms', 'Increases present-moment awareness', 'Builds emotional safety'],
      'instructions': 'Focus on safe, grounding sensations while maintaining awareness of present moment without traumatic triggers.',
    },
    {
      'title': 'Compassion-Focused Therapy (CFT)',
      'description': 'Evidence-based approach to develop self-compassion and reduce shame',
      'duration': '10:00',
      'color': Colors.pink,
      'icon': Icons.favorite,
      'benefits': ['Reduces self-criticism', 'Increases self-compassion', 'Improves emotional regulation'],
      'instructions': 'Practice compassionate imagery and self-kindness exercises to develop a compassionate inner voice.',
    },
    {
      'title': 'Interpersonal Mindfulness',
      'description': 'Therapist-developed technique to improve relationships through mindful awareness',
      'duration': '9:00',
      'color': Colors.teal,
      'icon': Icons.people,
      'benefits': ['Improves relationship quality', 'Enhances empathy', 'Reduces interpersonal conflict'],
      'instructions': 'Practice mindful listening, non-judgmental awareness of others, and compassionate communication skills.',
    },
    {
      'title': 'Metacognitive Awareness Training',
      'description': 'Clinically-proven technique to reduce worry and rumination',
      'duration': '7:00',
      'color': Colors.deepPurple,
      'icon': Icons.insights,
      'benefits': ['Reduces rumination', 'Decreases worry cycles', 'Improves cognitive flexibility'],
      'instructions': 'Observe thinking patterns without getting caught in them, practice detached awareness of mental processes.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _breathAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _breathController.repeat(reverse: true);
    } else {
      _breathController.stop();
    }
  }

  void _selectSession(int index) {
    setState(() {
      _currentSession = index;
      _isPlaying = false;
      _currentTime = Duration.zero;
    });
    _breathController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final session = _sessions[_currentSession];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: session['color'].withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                session['icon'],
                color: session['color'],
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Meditation Guide',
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
            colors: [
              session['color'].shade50,
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Breathing visualization
            Container(
              height: 250,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _isPlaying ? 'Breathe In...' : 'Ready to Begin',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: session['color'],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: GestureDetector(
                      onTap: _togglePlayPause,
                      child: AnimatedBuilder(
                        animation: _breathAnimation,
                        builder: (context, child) {
                          return Container(
                            width: 150 * _breathAnimation.value,
                            height: 150 * _breathAnimation.value,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: session['color'].withOpacity(0.2),
                              border: Border.all(
                                color: session['color'],
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                size: 50,
                                color: session['color'],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    session['title'],
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: session['color'],
                    ),
                  ),
                  Text(
                    session['duration'],
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            // Session progress
            if (_isPlaying)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LinearProgressIndicator(
                  value: _currentTime.inSeconds /
                      (_totalDuration.inSeconds > 0
                          ? _totalDuration.inSeconds
                          : 1),
                  backgroundColor: Colors.grey.shade200,
                  color: session['color'],
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

            const SizedBox(height: 20),

            // Session selector
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _sessions.length,
                itemBuilder: (context, index) {
                  final item = _sessions[index];
                  final isSelected = index == _currentSession;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? item['color'].shade50
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: isSelected
                          ? Border.all(
                              color: item['color'],
                              width: 2,
                            )
                          : null,
                    ),
                    child: InkWell(
                      onTap: () => _selectSession(index),
                      child: ExpansionTile(
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: item['color'].withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item['icon'],
                            color: item['color'],
                          ),
                        ),
                        title: Text(
                          item['title'],
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? item['color']
                                : Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          item['description'],
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: isSelected
                                ? item['color'].shade700
                                : Colors.grey.shade600,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: item['color'].withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item['duration'],
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: item['color'],
                            ),
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Benefits:',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: item['color'],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...item['benefits'].map((benefit) => Padding(
                                  padding: const EdgeInsets.only(left: 16.0, bottom: 4.0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle, size: 14, color: item['color']),
                                      const SizedBox(width: 8),
                                      Text(
                                        benefit,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                                const SizedBox(height: 12),
                                Text(
                                  'Instructions:',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: item['color'],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.only(left: 16.0),
                                  child: Text(
                                    item['instructions'],
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: (index * 50).ms, duration: 400.ms)
                      .slideX(
                        begin: index % 2 == 0 ? 0.2 : -0.2,
                        end: 0,
                      );
                },
              ),
            ),

            // Play/Pause button
            Container(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: _togglePlayPause,
                style: ElevatedButton.styleFrom(
                  backgroundColor: session['color'],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    const SizedBox(width: 12),
                    Text(
                      _isPlaying ? 'Pause Session' : 'Start Session',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}