import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'breathing_exercise_screen.dart';
import 'meditation_screen.dart';


class StressManagementScreen extends StatefulWidget {
  const StressManagementScreen({super.key});

  @override
  State<StressManagementScreen> createState() => _StressManagementScreenState();
}

class _StressManagementScreenState extends State<StressManagementScreen> {
  bool _showUrdu = false;
  
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'تناؤ کا نظم' : 'Stress Management',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: () {
              setState(() {
                _showUrdu = !_showUrdu;
              });
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [Colors.red.shade900, Colors.grey.shade900]
                : [Colors.red.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Introduction
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.red.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _showUrdu
                          ? 'تناؤ کا انتظام'
                          : 'Stress Management',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.red.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showUrdu
                          ? 'تناؤ کو مؤثر طریقے سے کم کرنے اور اس کا مقابلہ کرنے کے لیے مختلف حکمت عملیاں اور مشقیں سیکھیں۔'
                          : 'Learn various strategies and exercises to effectively reduce and cope with stress.',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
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

              // Quick Stress Relief Techniques
              Text(
                _showUrdu
                    ? 'فوری تناؤ کی آسودگی کی تکنیکیں'
                    : 'Quick Stress Relief Techniques',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              _buildTechniqueCard(
                context,
                _showUrdu
                    ? 'سانس لینے کی مشقیں'
                    : 'Breathing Exercises',
                _showUrdu
                    ? 'تناؤ کو کم کرنے کے لیے سانس لینے کی مددگار تکنیکیں'
                    : 'Helpful breathing techniques to reduce stress',
                Icons.air_outlined,
                Colors.blue,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BreathingExerciseScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildTechniqueCard(
                context,
                _showUrdu
                    ? 'میڈی ٹیشن'
                    : 'Meditation',
                _showUrdu
                    ? 'ذہن کو پرسکون کرنے اور توجہ مرکوز کرنے کے لیے میڈی ٹیشن کی مشقیں'
                    : 'Meditation exercises to calm the mind and focus',
                Icons.self_improvement,
                Colors.green,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MeditationScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildTechniqueCard(
                context,
                _showUrdu
                    ? 'تناؤ کم کرنے والی تکنیکیں'
                    : 'Stress-Relief Techniques',
                _showUrdu
                    ? 'تناؤ کو کم کرنے کے لیے مؤثر حکمت عملیاں'
                    : 'Effective strategies to reduce stress',
                Icons.psychology,
                Colors.orange,
                () {
                  _showStressReliefOptions();
                },
              ),
              const SizedBox(height: 24),

              // Stress Management Tips
              Text(
                _showUrdu
                    ? 'تناؤ کے انتظام کے مشورے'
                    : 'Stress Management Tips',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              _buildTipCard(
                context,
                _showUrdu
                    ? '• روزانہ کی بنیاد پر ورزش کریں'
                    : '• Exercise regularly on a daily basis',
                Icons.directions_run,
                Colors.blue,
              ),
              const SizedBox(height: 12),
              _buildTipCard(
                context,
                _showUrdu
                    ? '• اچھی نیند کا خیال رکھیں'
                    : '• Maintain good sleep hygiene',
                Icons.bed,
                Colors.green,
              ),
              const SizedBox(height: 12),
              _buildTipCard(
                context,
                _showUrdu
                    ? '• وقت کے انتظام پر کام کریں'
                    : '• Work on time management',
                Icons.schedule,
                Colors.orange,
              ),
              const SizedBox(height: 12),
              _buildTipCard(
                context,
                _showUrdu
                    ? '• اپنے مقاصد کو حقیقت پسندانہ رکھیں'
                    : '• Keep your goals realistic',
                Icons.flag,
                Colors.purple,
              ),
              const SizedBox(height: 12),
              _buildTipCard(
                context,
                _showUrdu
                    ? '• اپنے آپ کو دوسروں سے مت موازنہ کریں'
                    : "• Don't compare yourself to others",
                Icons.sentiment_satisfied,
                Colors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTechniqueCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey.shade800 : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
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
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade600),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildTipCard(
    BuildContext context,
    String tip,
    IconData icon,
    Color color,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.3)
                : color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0);
  }

  void _showStressReliefOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(
          _showUrdu
              ? 'تناؤ کم کرنے کی حکمت عملیاں'
              : 'Stress Relief Strategies',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStrategyItem(
                _showUrdu
                    ? '• گہری سانس لیں: 4-7-8 کی تکنیک کا استعمال کریں'
                    : '• Deep breathing: Use the 4-7-8 technique',
                Icons.air,
              ),
              const SizedBox(height: 12),
              _buildStrategyItem(
                _showUrdu
                    ? '• 10 منٹ کی میڈی ٹیشن'
                    : '• 10-minute meditation',
                Icons.self_improvement,
              ),
              const SizedBox(height: 12),
              _buildStrategyItem(
                _showUrdu
                    ? '• موسیقی سنیں یا قدرت کی آوازیں'
                    : '• Listen to music or nature sounds',
                Icons.music_note,
              ),
              const SizedBox(height: 12),
              _buildStrategyItem(
                _showUrdu
                    ? '• کھل کر سانس لیں اور چلیں'
                    : '• Take a walk outdoors',
                Icons.nature,
              ),
              const SizedBox(height: 12),
              _buildStrategyItem(
                _showUrdu
                    ? '• ایک گری ڈائری لکھیں'
                    : '• Write a gratitude diary',
                Icons.book,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'بند کریں' : 'Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStrategyItem(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(fontSize: 14),
          ),
        ),
      ],
    );
  }
}