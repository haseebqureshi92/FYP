import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import 'breathing_exercise_screen.dart';
import 'sleep_tracker_screen.dart';


class WellnessScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const WellnessScreen({super.key, this.isDarkMode = false, this.showUrdu = false});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  int _selectedIndex = 0;
  bool _showUrdu = false;

  @override
  void initState() {
    super.initState();
    _showUrdu = widget.showUrdu;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'ویلنیس ہب' : 'Wellness Hub',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: widget.isDarkMode ? Colors.grey.shade900 : Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.isDarkMode
                ? [Colors.grey.shade900, Colors.grey.shade800, Colors.grey.shade900]
                : [Colors.teal.shade50, Colors.cyan.shade50, Colors.white],
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildWellnessHome(),
            _buildMeditationScreen(),
            _buildRelaxationScreen(),
            _buildWeightLossScreen(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        selectedItemColor: widget.isDarkMode ? Colors.teal.shade200 : Colors.teal,
        unselectedItemColor: widget.isDarkMode ? Colors.grey.shade400 : Colors.grey,
        backgroundColor: widget.isDarkMode ? Colors.grey.shade800 : Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.spa),
            label: 'Wellness',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.self_improvement),
            label: 'Meditation',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Relaxation',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monitor_weight),
            label: 'Weight Loss',
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade400, Colors.cyan.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.spa, size: 50, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Welcome to Wellness Hub',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Take care of your mind, body, and soul',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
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
          
          // Quick Actions
          Text(
            'Quick Actions',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms),
          
          const SizedBox(height: 12),
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              _buildWellnessCard(
                'Breathing',
                Icons.air,
                Colors.cyan,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BreathingExerciseScreen()),
                  );
                },
                0,
              ),
              _buildWellnessCard(
                'Sleep',
                Icons.bedtime,
                Colors.indigo,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SleepTrackerScreen(isUrdu: false)),
                  );
                },
                1,
              ),
              _buildWellnessCard(
                'Meditation',
                Icons.self_improvement,
                Colors.purple,
                () {
                  setState(() => _selectedIndex = 1);
                },
                2,
              ),
              _buildWellnessCard(
                'Relaxation',
                Icons.favorite,
                Colors.pink,
                () {
                  setState(() => _selectedIndex = 2);
                },
                3,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Daily Tips
          Text(
            'Daily Wellness Tips',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 600.ms),
          
          const SizedBox(height: 12),
          
          _buildTipCard(
            '💧 Stay Hydrated',
            'Drink at least 8 glasses of water daily to maintain optimal health.',
            Colors.blue,
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 400.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildTipCard(
            '🌿 Take Breaks',
            'Regular breaks improve productivity and reduce stress levels.',
            Colors.green,
          )
              .animate()
              .fadeIn(delay: 600.ms, duration: 400.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildTipCard(
            '☀️ Get Sunlight',
            'Spend time outdoors to get natural vitamin D and boost your mood.',
            Colors.orange,
          )
              .animate()
              .fadeIn(delay: 700.ms, duration: 400.ms)
              .slideX(begin: -0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildWellnessCard(String title, IconData icon, Color color, VoidCallback onTap, int index) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.8),
              color.withValues(alpha: 0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index * 100).ms, duration: 400.ms)
        .scale(delay: (index * 100).ms, duration: 400.ms);
  }

  Widget _buildTipCard(String title, String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lightbulb,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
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
        ],
      ),
    );
  }

  Widget _buildMeditationScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.pink.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.self_improvement, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Meditation & Mindfulness',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find peace and clarity through guided meditation',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 600.ms)
              .scale(delay: 100.ms, duration: 400.ms),
          
          const SizedBox(height: 24),
          
          _buildMeditationCard(
            '5 Minute Meditation',
            'Quick mindfulness session for busy days',
            Icons.timer,
            Colors.purple,
            5,
          ),
          _buildMeditationCard(
            '10 Minute Meditation',
            'Deeper relaxation and stress relief',
            Icons.timer_10,
            Colors.deepPurple,
            10,
          ),
          _buildMeditationCard(
            '20 Minute Meditation',
            'Extended mindfulness practice',
            Icons.access_time,
            Colors.indigo,
            20,
          ),
          _buildMeditationCard(
            'Mindfulness Timer',
            'Custom meditation timer with gentle reminders',
            Icons.hourglass_bottom,
            Colors.pink,
            0,
          ),
        ],
      ),
    );
  }

  Widget _buildMeditationCard(String title, String subtitle, IconData icon, Color color, int minutes) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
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
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.purple, size: 32),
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
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _startMeditation(minutes),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('$minutes min'),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms)
        .slideX(begin: 0.2, end: 0);
  }

  void _startMeditation(int minutes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Meditation Session', style: GoogleFonts.inter()),
        content: Text(
          'Starting $minutes minute meditation session...\n\nFind a quiet place, sit comfortably, and follow the guidance.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('🧘 Starting $minutes minute meditation...'),
                  backgroundColor: Colors.purple,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  Widget _buildRelaxationScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.pink.shade400, Colors.orange.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.favorite, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Relaxation Techniques',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Unwind and de-stress',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 600.ms)
              .scale(delay: 100.ms, duration: 400.ms),
          
          const SizedBox(height: 24),
          
          _buildRelaxationCard(
            'Nature Sounds',
            'Listen to calming nature sounds',
            Icons.forest,
            Colors.green,
          ),
          _buildRelaxationCard(
            'White Noise',
            'Block out distractions',
            Icons.graphic_eq,
            Colors.blue,
          ),
          _buildRelaxationCard(
            'ASMR',
            'Gentle sounds for relaxation',
            Icons.headphones,
            Colors.purple,
          ),
          _buildRelaxationCard(
            'Music Therapy',
            'Curated playlists for healing',
            Icons.music_note,
            Colors.deepPurple,
          ),
          _buildRelaxationCard(
            'Binaural Beats',
            'Brainwave entrainment therapy',
            Icons.waves,
            Colors.indigo,
          ),
          _buildRelaxationCard(
            'Yoga Poses',
            'Simple stretching exercises',
            Icons.fitness_center,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildRelaxationCard(String title, String subtitle, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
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
              color: color.withValues(alpha: 0.1),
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
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _playRelaxationSound(title, color),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Play'),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms)
        .slideX(begin: 0.2, end: 0);
  }

  void _playRelaxationSound(String soundType, Color color) {
    String message;
    String tip;
    
    switch(soundType) {
      case 'Nature Sounds':
        message = 'Playing forest sounds... 🌲';
        tip = 'Nature sounds can reduce stress and improve focus. Try closing your eyes and breathing deeply.';
        break;
      case 'White Noise':
        message = 'Playing white noise... 🎵';
        tip = 'White noise masks distracting sounds and can help with sleep and concentration.';
        break;
      case 'ASMR':
        message = 'Playing ASMR sounds... 👂';
        tip = 'ASMR can trigger relaxing sensations. Find a comfortable position and let the tingles wash over you.';
        break;
      case 'Music Therapy':
        message = 'Playing therapeutic music... 🎼';
        tip = 'Therapeutic music can improve mood and reduce anxiety. Focus on the melodies and let tension melt away.';
        break;
      case 'Binaural Beats':
        message = 'Playing binaural beats... 🌊';
        tip = 'Binaural beats can influence brainwaves for relaxation. Use headphones for the best experience.';
        break;
      case 'Yoga Poses':
        message = 'Showing yoga poses... 🧘';
        tip = 'Gentle stretching can release physical tension. Move slowly and breathe with each pose.';
        break;
      default:
        message = 'Playing $soundType...';
        tip = 'Relax and enjoy the experience.';
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(soundType, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.music_note, size: 50, color: color),
            const SizedBox(height: 16),
            Text(message, style: GoogleFonts.inter(fontSize: 16)),
            const SizedBox(height: 16),
            Text(tip, style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Stop', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Enjoy your $soundType session!'),
                  backgroundColor: color,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            child: Text('Continue', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  // Add BMI state variables
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  String _bmiResult = '';
  String _bmiCategory = '';
  String _bmiDescription = '';
  double _bmiValue = 0.0;

  // Method to calculate BMI
  void _calculateBMI() {
    final heightText = _heightController.text.trim();
    final weightText = _weightController.text.trim();

    if (heightText.isEmpty || weightText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'برائے کرم قد اور وزن دونوں درج کریں'
              : 'Please enter both height and weight'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final height = double.parse(heightText);
      final weight = double.parse(weightText);

      if (height <= 0 || weight <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_showUrdu
                ? 'برائے کرم درست مثبت اقدار درج کریں'
                : 'Please enter valid positive values'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // BMI formula: weight (kg) / [height (m)]²
      _bmiValue = weight / ((height / 100) * (height / 100));

      setState(() {
        _bmiResult = _bmiValue.toStringAsFixed(1);

        if (_bmiValue < 18.5) {
          _bmiCategory = _showUrdu ? "وزن کم" : "Underweight";
          _bmiDescription = _showUrdu
              ? "آپ کا وزن موزوں سے کم ہے۔ وزن میں اضافہ کے لیے غذائیت کے مشورے حاصل کریں۔"
              : "You're underweight. Consider consulting a nutritionist for weight gain advice.";
        } else if (_bmiValue < 25) {
          _bmiCategory = _showUrdu ? "وزن متناسب" : "Normal";
          _bmiDescription = _showUrdu
              ? "آپ کا وزن موزوں حدود کے اندر ہے۔ اسے برقرار رکھنے کے لیے متوازن غذا کھائیں۔"
              : "You're at a healthy weight. Maintain it with a balanced diet.";
        } else if (_bmiValue < 30) {
          _bmiCategory = _showUrdu ? "وزن زیادہ" : "Overweight";
          _bmiDescription = _showUrdu
              ? "آپ وزن میں زیادہ ہیں۔ وزن کم کرنے کے لیے غذائیت کے مشورے حاصل کریں۔"
              : "You're overweight. Consider consulting a nutritionist for weight loss advice.";
        } else {
          _bmiCategory = _showUrdu ? "شدید وزن زیادہ" : "Obese";
          _bmiDescription = _showUrdu
              ? "آپ شدید وزن میں زیادہ ہیں۔ وزن کم کرنے کے لیے فوری طبی توجہ ضروری ہے۔"
              : "You're obese. Immediate medical attention for weight loss is recommended.";
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'برائے کرم درست اعداد درج کریں'
              : 'Please enter valid numbers'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Method to get BMI color based on category
  Color _getBMIColor() {
    if (_bmiValue < 18.5) return Colors.blue;
    if (_bmiValue < 25) return Colors.green;
    if (_bmiValue < 30) return Colors.orange;
    return Colors.red;
  }

  // Method to show personalized meal plan based on BMI
  void _showPersonalizedMealPlan() {
    String planType;
    String planTitle;
    List<Map<String, String>> weeklyMeals;
    List<String> tips;

    if (_bmiValue < 18.5) {
      // Underweight - Weight gain plan
      planType = _showUrdu ? "وزن میں اضافہ کا منصوبہ" : "Weight Gain Plan";
      planTitle = _showUrdu ? "ہفتہ وار کھانے کا منصوبہ (وزن میں اضافہ)" : "Weekly Meal Plan (Weight Gain)";
      
      weeklyMeals = [
        {
          'day': _showUrdu ? 'پیر' : 'Monday',
          'meal': _showUrdu
              ? 'آلو کے ساتھ انڈے کا اوملٹ، دودھ، اور میوے'
              : 'Omelette with potatoes, milk and nuts'
        },
        {
          'day': _showUrdu ? 'منگل' : 'Tuesday',
          'meal': _showUrdu
              ? 'چکن بریسٹ، بھونے ہوئے چاول، اور آوکادو'
              : 'Chicken breast, fried rice, and avocado'
        },
        {
          'day': _showUrdu ? 'بدھ' : 'Wednesday',
          'meal': _showUrdu
              ? 'سمن، کینوا، اور میوے'
              : 'Salmon, quinoa, and nuts'
        },
        {
          'day': _showUrdu ? 'جمعرات' : 'Thursday',
          'meal': _showUrdu
              ? 'لیں بیف برجر، سویا مٹ، اور بادام'
              : 'Lean beef burger, soy milk, and almonds'
        },
        {
          'day': _showUrdu ? 'جمعہ' : 'Friday',
          'meal': _showUrdu
              ? 'پینک کی گائے کی برف، سیون مٹ، اور کشمش'
              : 'Pink cow meat, skim milk, and raisins'
        },
        {
          'day': _showUrdu ? 'ہفتہ' : 'Saturday',
          'meal': _showUrdu
              ? 'مچھلی کی کاری، بھونا چاول، اور گجر کا رس'
              : 'Fish curry, fried rice, and carrot juice'
        },
        {
          'day': _showUrdu ? 'اتوار' : 'Sunday',
          'meal': _showUrdu
              ? 'ڈال، چکن، اور میوے'
              : 'Dal, chicken, and nuts'
        },
      ];

      tips = _showUrdu
          ? [
              '• روزانہ 6-7 وقفے کھائیں',
              '• کیلوریز میں اضافہ کریں',
              '• پروٹین، کاربوہائیڈریٹس، اور صحت مند چربیاں شامل کریں',
              '• میوے اور باداموں کا استعمال کریں'
            ]
          : [
              '• Eat 6-7 meals per day',
              '• Increase caloric intake',
              '• Include proteins, carbohydrates and healthy fats',
              '• Consume nuts and dried fruits'
            ];
    } else if (_bmiValue < 25) {
      // Normal weight - Maintenance plan
      planType = _showUrdu ? "وزن کے برقرار رکھنے کا منصوبہ" : "Weight Maintenance Plan";
      planTitle = _showUrdu ? "ہفتہ وار کھانے کا منصوبہ (وزن کے برقرار رکھنا)" : "Weekly Meal Plan (Weight Maintenance)";
      
      weeklyMeals = [
        {
          'day': _showUrdu ? 'پیر' : 'Monday',
          'meal': _showUrdu
              ? 'آٹے کی روٹی، سبزیوں کا سلاد، اور دہی'
              : 'Whole wheat bread, vegetable salad, and yogurt'
        },
        {
          'day': _showUrdu ? 'منگل' : 'Tuesday',
          'meal': _showUrdu
              ? 'چکن بریسٹ، بھونے ہوئے چاول، اور سبزیوں کا سلاد'
              : 'Grilled chicken breast, brown rice, and green salad'
        },
        {
          'day': _showUrdu ? 'بدھ' : 'Wednesday',
          'meal': _showUrdu
              ? 'سمن، کینوا، اور سبزیوں کا سلاد'
              : 'Salmon, quinoa, and mixed vegetables'
        },
        {
          'day': _showUrdu ? 'جمعرات' : 'Thursday',
          'meal': _showUrdu
              ? 'دال، بھونا چاول، اور سبزیوں کا سلاد'
              : 'Lentils, brown rice, and vegetable salad'
        },
        {
          'day': _showUrdu ? 'جمعہ' : 'Friday',
          'meal': _showUrdu
              ? 'ٹوفو سٹر فرائی، سویا بین، اور سبزیوں کا سلاد'
              : 'Tofu stir fry, soy beans, and vegetable salad'
        },
        {
          'day': _showUrdu ? 'ہفتہ' : 'Saturday',
          'meal': _showUrdu
              ? 'ترکی بریسٹ، سویا مٹ، اور فل'
              : 'Turkey breast, skim milk, and fruits'
        },
        {
          'day': _showUrdu ? 'اتوار' : 'Sunday',
          'meal': _showUrdu
              ? 'لیں بیف، سبزیوں کا سلاد، اور یونانی دہی'
              : 'Lean beef, vegetable salad, and Greek yogurt'
        },
      ];

      tips = _showUrdu
          ? [
              '• روزانہ 3 وقفے کھائیں',
              '• متوازن آہار برقرار رکھیں',
              '• فائبر سے بھرپور کھانے کھائیں',
              '• پانی کی کافی مقدار پیئے'
            ]
          : [
              '• Eat 3 balanced meals per day',
              '• Maintain a balanced diet',
              '• Eat fiber-rich foods',
              '• Drink plenty of water'
            ];
    } else {
      // Overweight/Obese - Weight loss plan
      planType = _showUrdu ? "وزن کم کرنے کا منصوبہ" : "Weight Loss Plan";
      planTitle = _showUrdu ? "ہفتہ وار کھانے کا منصوبہ (وزن کم کرنا)" : "Weekly Meal Plan (Weight Loss)";
      
      weeklyMeals = [
        {
          'day': _showUrdu ? 'پیر' : 'Monday',
          'meal': _showUrdu
              ? 'آٹے کی روٹی، سبزیوں کا سلاد، اور دہی'
              : 'Whole wheat bread, vegetable salad, and yogurt'
        },
        {
          'day': _showUrdu ? 'منگل' : 'Tuesday',
          'meal': _showUrdu
              ? 'چکن بریسٹ، کینوا، اور سبزیوں کا سلاد'
              : 'Grilled chicken breast, quinoa, and green salad'
        },
        {
          'day': _showUrdu ? 'بدھ' : 'Wednesday',
          'meal': _showUrdu
              ? 'سمن، سبزیوں کا سلاد، اور سویا مٹ'
              : 'Salmon, vegetable salad, and skim milk'
        },
        {
          'day': _showUrdu ? 'جمعرات' : 'Thursday',
          'meal': _showUrdu
              ? 'دال، سبزیوں کا سلاد، اور یونانی دہی'
              : 'Lentils, vegetable salad, and Greek yogurt'
        },
        {
          'day': _showUrdu ? 'جمعہ' : 'Friday',
          'meal': _showUrdu
              ? 'ٹوفو سٹر فرائی، سبزیوں کا سلاد، اور سویا مٹ'
              : 'Tofu stir fry, vegetable salad, and skim milk'
        },
        {
          'day': _showUrdu ? 'ہفتہ' : 'Saturday',
          'meal': _showUrdu
              ? 'ترکی بریسٹ، سبزیوں کا سلاد، اور فل'
              : 'Turkey breast, vegetable salad, and fruits'
        },
        {
          'day': _showUrdu ? 'اتوار' : 'Sunday',
          'meal': _showUrdu
              ? 'لیں بیف، سبزیوں کا سلاد، اور سویا مٹ'
              : 'Lean beef, vegetable salad, and skim milk'
        },
      ];

      tips = _showUrdu
          ? [
              '• روزانہ 3 وقفے کھائیں',
              '• کیلوریز میں کمی کریں',
              '• پروسیس شدہ کھانے سے گریز کریں',
              '• فائبر سے بھرپور کھانے کھائیں'
            ]
          : [
              '• Eat 3 meals per day',
              '• Reduce caloric intake',
              '• Avoid processed foods',
              '• Eat fiber-rich foods'
            ];
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _showUrdu ? 'کھانے کا منصوبہ' : 'Meal Planning',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                planTitle,
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                planType,
                style: GoogleFonts.inter(fontSize: 14, color: _getBMIColor()),
              ),
              const SizedBox(height: 16),
              ...weeklyMeals
                  .map((meal) => _buildMealPlanItem(meal['day']!, meal['meal']!))
                  ,
              const SizedBox(height: 16),
              Text(
                _showUrdu ? 'تجاویز:' : 'Tips:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...tips.map((tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      tip,
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'بند کریں' : 'Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_showUrdu
                      ? 'کھانے کا منصوبہ آپ کے کیلنڈر میں محفوظ ہو گیا!'
                      : 'Meal plan saved to your calendar!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(_showUrdu ? 'منصوبہ محفوظ کریں' : 'Save Plan'),
          ),
        ],
      ),
    );
  }

  // Helper method to build meal plan items
  Widget _buildMealPlanItem(String day, String meal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            day,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              meal,
              style: GoogleFonts.inter(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  // Method to build the Weight Loss Screen with personalized features
  Widget _buildWeightLossScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.pink.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.monitor_weight, size: 50, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  _showUrdu ? 'وزن کم کرنے کا مرکز' : 'Weight Loss Hub',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _showUrdu
                      ? 'اپنے وزن کم کرنے کے مقصدات کو حاصل کرنے کے لیے ہمارے ٹولز استعمال کریں'
                      : 'Use our tools to achieve your weight loss goals',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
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
          
          // BMI Calculator Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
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
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.calculate, color: Colors.blue, size: 24),
                    )
                        .animate()
                        .shake(delay: 200.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      _showUrdu ? 'BMI کیلکولیٹر' : 'BMI Calculator',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  _showUrdu
                      ? 'اپنا قد اور وزن درج کریں تاکہ ہم آپ کے لیے ذاتی نوعیت کا منصوبہ بنائیں'
                      : 'Enter your height and weight to get a personalized plan',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms),
                
                const SizedBox(height: 16),
                
                // Height Input
                TextField(
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _showUrdu ? 'قد (سینٹی میٹر میں)' : 'Height (in centimeters)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 600.ms),
                
                const SizedBox(height: 12),
                
                // Weight Input
                TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _showUrdu ? 'وزن (کلوگرام میں)' : 'Weight (in kilograms)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms),
                
                const SizedBox(height: 16),
                
                // Calculate Button
                ElevatedButton(
                  onPressed: _calculateBMI,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _showUrdu ? 'BMI کیلکولیشن کریں' : 'Calculate BMI',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 600.ms)
                    .scale(delay: 700.ms, duration: 400.ms, curve: Curves.elasticOut),
                
                // Results section (only shown when BMI is calculated)
                if (_bmiResult.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _getBMIColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _getBMIColor(), width: 2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'BMI: $_bmiResult',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _getBMIColor(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _bmiCategory,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getBMIColor(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _bmiDescription,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: _getBMIColor(),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms).scale(delay: 300.ms),
                  
                  const SizedBox(height: 16),
                  
                  // Personalized Plan Button
                  ElevatedButton(
                    onPressed: _showPersonalizedMealPlan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getBMIColor(),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _showUrdu ? 'ذاتی کھانے کا منصوبہ دیکھیں' : 'View Personalized Plan',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .move(delay: 200.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Progress Tracking Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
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
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.show_chart, color: Colors.purple, size: 24),
                    )
                        .animate()
                        .shake(delay: 250.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      _showUrdu ? 'پیشرفت کی ٹریکنگ' : 'Progress Tracking',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 350.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  _showUrdu
                      ? 'اپنی پیشرفت کو چارٹس اور اعدادوشمار کے ساتھ ٹریک کریں'
                      : 'Track your progress with charts and statistics',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 450.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Implement progress tracking
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_showUrdu
                            ? 'پیشرفت کی ٹریکنگ جلد ہی دستیاب ہوگی!'
                            : 'Progress tracking coming soon!'),
                        backgroundColor: Colors.purple,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _showUrdu ? 'پیشرفت دیکھیں' : 'View Progress',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 550.ms, duration: 600.ms)
                    .scale(delay: 550.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 250.ms, duration: 600.ms)
              .move(delay: 250.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Hydration Tracker Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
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
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.cyan.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.local_drink, color: Colors.cyan, size: 24),
                    )
                        .animate()
                        .shake(delay: 300.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      _showUrdu ? 'ہائیڈریشن ٹریکر' : 'Hydration Tracker',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  _showUrdu
                      ? 'اپنے روزانہ پانی کی کھپت کو ٹریک کریں تاکہ آپ ہائیڈریٹ رہیں'
                      : 'Track your daily water intake to stay hydrated',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Implement hydration tracker
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_showUrdu
                            ? 'ہائیڈریشن ٹریکر جلد ہی دستیاب ہوگا!'
                            : 'Hydration tracker coming soon!'),
                        backgroundColor: Colors.cyan,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _showUrdu ? 'پانی کی کھپت ٹریک کریں' : 'Track Water Intake',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms)
                    .scale(delay: 600.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 600.ms)
              .move(delay: 300.ms, duration: 500.ms, begin: const Offset(0, 20)),
        ],
      ),
    );
  }
}
