import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

class MeditationTimerScreen extends StatefulWidget {
  final int minutes;
  
  const MeditationTimerScreen({
    super.key,
    required this.minutes,
  });

  @override
  State<MeditationTimerScreen> createState() => _MeditationTimerScreenState();
}

class _MeditationTimerScreenState extends State<MeditationTimerScreen>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late Animation<double> _breathAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  bool _isRunning = false;
  bool _isPaused = false;
  Duration _elapsedTime = Duration.zero;
  late Duration _totalTime;
  Timer? _timer;
  
  final List<String> _phases = [
    'Breathe In...',
    'Hold...',
    'Breathe Out...',
    'Hold...',
  ];
  int _currentPhase = 0;
  
  @override
  void initState() {
    super.initState();
    _totalTime = Duration(minutes: widget.minutes);
    
    // Breathing animation controller
    _breathController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _breathAnimation = Tween<double>(begin: 1.0, end: 1.8).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
    
    // Pulse animation controller for meditation circle
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    _pulseController.dispose();
    super.dispose();
  }
  
  void _startTimer() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });
    
    _breathController.repeat(reverse: true);
    _pulseController.repeat(reverse: true);
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _elapsedTime += const Duration(seconds: 1);
          
          // Update breathing phase every 4 seconds
          if (_elapsedTime.inSeconds % 4 == 0) {
            _currentPhase = (_currentPhase + 1) % _phases.length;
          }
        });
        
        // Check if meditation is complete
        if (_elapsedTime >= _totalTime) {
          _completeMeditation();
        }
      }
    });
  }
  
  void _pauseTimer() {
    setState(() {
      _isPaused = true;
    });
    _breathController.stop();
    _pulseController.stop();
  }
  
  void _resumeTimer() {
    setState(() {
      _isPaused = false;
    });
    _breathController.repeat(reverse: true);
    _pulseController.repeat(reverse: true);
  }
  
  void _stopTimer() {
    _timer?.cancel();
    _breathController.stop();
    _pulseController.stop();
    
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _elapsedTime = Duration.zero;
      _currentPhase = 0;
    });
  }
  
  void _completeMeditation() {
    _timer?.cancel();
    _breathController.stop();
    _pulseController.stop();
    
    setState(() {
      _isRunning = false;
      _elapsedTime = _totalTime;
    });
    
    // Show completion dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Icon(Icons.self_improvement, size: 50, color: Colors.green),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Meditation Complete!',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Congratulations on completing your ${widget.minutes}-minute meditation session.',
              style: GoogleFonts.inter(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Icon(Icons.check_circle, size: 60, color: Colors.green),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Return to previous screen
            },
            child: Text('Done', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }
  
  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return '$twoDigitMinutes:$twoDigitSeconds';
  }
  
  double _getProgress() {
    return _elapsedTime.inSeconds / _totalTime.inSeconds;
  }
  
  @override
  Widget build(BuildContext context) {
    final remainingTime = _totalTime - _elapsedTime;
    final progress = _getProgress();
    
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
                Icons.timer,
                color: Colors.purple,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${widget.minutes} Minute Meditation',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          if (_isRunning && !_isPaused)
            IconButton(
              icon: const Icon(Icons.pause, color: Colors.orange),
              onPressed: _pauseTimer,
              tooltip: 'Pause',
            ),
          if (_isRunning && _isPaused)
            IconButton(
              icon: const Icon(Icons.play_arrow, color: Colors.green),
              onPressed: _resumeTimer,
              tooltip: 'Resume',
            ),
          if (_isRunning)
            IconButton(
              icon: const Icon(Icons.stop, color: Colors.red),
              onPressed: _stopTimer,
              tooltip: 'Stop',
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
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Time display
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _isRunning 
                          ? (_isPaused ? 'PAUSED' : _phases[_currentPhase])
                          : 'READY TO BEGIN',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _isPaused ? Colors.orange : Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AnimatedBuilder(
                      animation: _breathAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _breathAnimation.value,
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.purple.withOpacity(0.1),
                              border: Border.all(
                                color: Colors.purple,
                                width: 3,
                              ),
                            ),
                            child: Center(
                              child: AnimatedBuilder(
                                animation: _pulseAnimation,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _pulseAnimation.value,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _isRunning 
                                              ? (_isPaused ? Icons.pause : Icons.self_improvement)
                                              : Icons.play_arrow,
                                          size: 50,
                                          color: Colors.purple,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _formatTime(remainingTime),
                                          style: GoogleFonts.inter(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.purple,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 600.ms)
                  .scale(delay: 100.ms, duration: 400.ms),
              
              const SizedBox(height: 30),
              
              // Progress bar
              if (_isRunning)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey.shade200,
                        color: progress >= 0.7 ? Colors.green : Colors.purple,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(progress * 100).toStringAsFixed(1)}% Complete',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 400.ms),
              
              const SizedBox(height: 30),
              
              // Instructions
              Container(
                padding: const EdgeInsets.all(20),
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
                    Text(
                      'Meditation Instructions',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '• Find a quiet, comfortable place to sit\n'
                      '• Keep your spine straight but relaxed\n'
                      '• Close your eyes gently\n'
                      '• Focus on your natural breathing\n'
                      '• When your mind wanders, gently bring attention back to breath',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.6,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),
              
              const Spacer(),
              
              // Control buttons
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    if (!_isRunning)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _startTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.play_arrow, size: 24),
                              const SizedBox(width: 12),
                              Text(
                                'Start Meditation',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_isPaused)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _resumeTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.play_arrow, size: 24),
                              const SizedBox(width: 12),
                              Text(
                                'Resume',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _pauseTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.pause, size: 24),
                              const SizedBox(width: 12),
                              Text(
                                'Pause',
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
              )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 400.ms)
                  .slideY(begin: 0.3, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}