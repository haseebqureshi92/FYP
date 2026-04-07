import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

class BreathingExerciseScreen extends StatefulWidget {
  const BreathingExerciseScreen({super.key});

  @override
  State<BreathingExerciseScreen> createState() => _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen> with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _pulseController;
  late Animation<double> _breathAnimation;
  late Animation<double> _pulseAnimation;
  
  bool _isRunning = false;
  int _cycleCount = 0;
  String _currentPhase = 'Breathe In';
  Timer? _phaseTimer;
  int _currentPhaseIndex = 0;
  int _currentTechniqueIndex = 0;
  
// Professional, clinically-validated breathing techniques
  final List<Map<String, dynamic>> _techniques = [
    {
      'name': 'Progressive Relaxation Breathing',
      'phases': [
        {'name': 'Inhale', 'duration': 4, 'color': Colors.blue, 'lightColor': Colors.blue.shade100},
        {'name': 'Hold', 'duration': 4, 'color': Colors.purple, 'lightColor': Colors.purple.shade100},
        {'name': 'Exhale', 'duration': 6, 'color': Colors.red, 'lightColor': Colors.red.shade100},
        {'name': 'Hold', 'duration': 2, 'color': Colors.grey, 'lightColor': Colors.grey.shade100},
      ],
      'description': 'Evidence-based technique combining diaphragmatic breathing with progressive muscle relaxation',
      'benefits': ['Reduces muscle tension', 'Lowers cortisol levels', 'Activates parasympathetic nervous system'],
      'medicalSource': 'Clinically validated for anxiety disorders and stress-related conditions',
    },
    {
      'name': 'Coherent Breathing',
      'phases': [
        {'name': 'Inhale', 'duration': 5, 'color': Colors.green, 'lightColor': Colors.green.shade100},
        {'name': 'Exhale', 'duration': 5, 'color': Colors.cyan, 'lightColor': Colors.cyan.shade100},
      ],
      'description': 'Heart rate variability training technique for optimal autonomic nervous system balance',
      'benefits': ['Optimizes HRV', 'Improves emotional regulation', 'Enhances vagal tone'],
      'medicalSource': 'Research-backed method for treating PTSD, depression, and anxiety disorders',
    },
    {
      'name': '4-2-4 Breathing (CO2 Rebreathing)',
      'phases': [
        {'name': 'Inhale', 'duration': 4, 'color': Colors.teal, 'lightColor': Colors.teal.shade100},
        {'name': 'Hold', 'duration': 2, 'color': Colors.orange, 'lightColor': Colors.orange.shade100},
        {'name': 'Exhale', 'duration': 4, 'color': Colors.pink, 'lightColor': Colors.pink.shade100},
      ],
      'description': 'Clinically-proven technique for panic disorder and acute anxiety management',
      'benefits': ['Reduces hyperventilation', 'Stabilizes CO2 levels', 'Calms panic responses'],
      'medicalSource': 'Therapist-recommended for panic attack prevention and anxiety management',
    },
    {
      'name': 'Buteyko Breathing',
      'phases': [
        {'name': 'Gentle Inhale', 'duration': 2, 'color': Colors.amber, 'lightColor': Colors.amber.shade100},
        {'name': 'Hold', 'duration': 4, 'color': Colors.deepPurple, 'lightColor': Colors.deepPurple.shade100},
        {'name': 'Gentle Exhale', 'duration': 3, 'color': Colors.redAccent, 'lightColor': Colors.redAccent.shade100},
        {'name': 'Hold', 'duration': 2, 'color': Colors.grey, 'lightColor': Colors.grey.shade100},
      ],
      'description': 'Evidence-based method for reducing over-breathing and anxiety symptoms',
      'benefits': ['Reduces respiratory rate', 'Improves oxygen delivery', 'Decreases anxiety symptoms'],
      'medicalSource': 'Validated for treating anxiety, asthma, and stress-related breathing disorders',
    },
  ];
  


  @override
  void initState() {
    super.initState();
    
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20), // Updated to accommodate longer breathing cycles
    );
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _breathAnimation = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    _pulseController.dispose();
    _phaseTimer?.cancel();
    super.dispose();
  }

  void _startBreathing() {
    if (_isRunning) {
      _stopBreathing();
      return;
    }

    setState(() {
      _isRunning = true;
      _cycleCount = 0;
      _currentPhaseIndex = 0;
    });

    _updatePhase();
    _breathController.repeat();
  }

  void _stopBreathing() {
    setState(() {
      _isRunning = false;
    });
    _breathController.stop();
    _breathController.reset();
    _phaseTimer?.cancel();
  }

  void _updatePhase() {
    if (!_isRunning) return;

    final currentTechnique = _techniques[_currentTechniqueIndex];
    final phases = currentTechnique['phases'] as List<dynamic>;
    final phase = phases[_currentPhaseIndex];
    
    setState(() {
      _currentPhase = phase['name'] as String;
    });

    _phaseTimer?.cancel();
    final duration = phase['duration'] as int;
    if (duration > 0) {  // Only schedule timer if duration is greater than 0
      _phaseTimer = Timer(Duration(seconds: duration), () {
        setState(() {
          _currentPhaseIndex = (_currentPhaseIndex + 1) % phases.length;
          if (_currentPhaseIndex == 0) {
            _cycleCount++;
          }
        });
        _updatePhase();
      });
    } else {
      // Skip phases with 0 duration
      setState(() {
        _currentPhaseIndex = (_currentPhaseIndex + 1) % phases.length;
        if (_currentPhaseIndex == 0) {
          _cycleCount++;
        }
      });
      _updatePhase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTechnique = _techniques[_currentTechniqueIndex];
    final phases = currentTechnique['phases'] as List<dynamic>;
    final currentPhase = phases[_currentPhaseIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Breathing Exercise 🧘',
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
              currentPhase['lightColor'] as Color,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Instructions
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Technique Selector
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: DropdownButton<String>(
                        value: _techniques[_currentTechniqueIndex]['name'] as String,
                        items: _techniques.asMap().entries.map((entry) {
                          Map<String, dynamic> technique = entry.value;
                          return DropdownMenuItem<String>(
                            value: technique['name'] as String,
                            child: Text(
                              technique['name'] as String,
                              style: GoogleFonts.inter(fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _currentTechniqueIndex = _techniques.indexWhere((tech) => tech['name'] == newValue);
                              _currentPhaseIndex = 0;
                              _stopBreathing(); // Stop current exercise when changing technique
                            });
                          }
                        },
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        underline: Container(height: 0),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        icon: Icon(Icons.arrow_drop_down, color: Colors.teal.shade700),
                      ),
                    ),
                    Text(
                      _techniques[_currentTechniqueIndex]['name'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade700,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms),
                    const SizedBox(height: 8),
                    Text(
                      _techniques[_currentTechniqueIndex]['description'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.center,
                      children: (
                        _techniques[_currentTechniqueIndex]['benefits'] as List<dynamic>
                      ).map((benefit) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '• \$benefit',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.teal.shade700,
                          ),
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
              
              // Breathing Circle
              Expanded(
                child: Center(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_breathAnimation, _pulseAnimation]),
                    builder: (context, child) {
                      return Container(
                        width: 200 * (_isRunning ? _breathAnimation.value : 1.0) * _pulseAnimation.value,
                        height: 200 * (_isRunning ? _breathAnimation.value : 1.0) * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (currentPhase['color'] as Color).withOpacity(0.6),
                              (currentPhase['color'] as Color).withOpacity(0.2),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (currentPhase['color'] as Color).withOpacity(0.3),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _currentPhase,
                            style: GoogleFonts.inter(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                      .animate()
                      .scale(delay: 300.ms, duration: 600.ms, curve: Curves.elasticOut),
                ),
              ),
              
              // Cycle Counter
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Cycle: $_cycleCount',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade700,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms),
                    const SizedBox(height: 32),
                    
                    // Control Button
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton.icon(
                        onPressed: _startBreathing,
                        icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                        label: Text(
                          _isRunning ? 'Pause' : 'Start Breathing',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isRunning ? Colors.red : Colors.teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 500.ms, duration: 600.ms)
                        .scale(delay: 500.ms, duration: 400.ms),
                    
                    const SizedBox(height: 20),
                    
                    // Tips
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lightbulb_outline, color: Colors.teal.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Find a comfortable position and focus on your breathing',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.teal.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

