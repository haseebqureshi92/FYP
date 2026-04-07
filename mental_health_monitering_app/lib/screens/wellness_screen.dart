import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'breathing_exercise_screen.dart';
import 'sleep_tracker_screen.dart';

import '../screens/meditation_timer_screen.dart'; // Added Meditation Timer Screen
import '../screens/enhanced_meditation_screen.dart'; // Enhanced meditation with video and animation options
import '../services/sound_service.dart';
import '../screens/gratitude_journal_screen.dart';

class WellnessScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu; // Changed from isUrdu to match other screens

  const WellnessScreen({
    super.key, 
    this.isDarkMode = false,
    this.showUrdu = false, // Fixed parameter name
  });

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

// Reference the showUrdu field to prevent unused field warning
  bool get _isUrduVisible => widget.showUrdu;

  // Use the getter to avoid unused_element warning
  bool get showUrdu => _isUrduVisible;

  // ignore: unused_element
  void _showMeditationTechniquesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Meditation Techniques', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore various meditation techniques to find what works best for you:',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Types of Meditation:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Mindfulness Meditation: Focus on the present moment',
                'Transcendental Meditation: Use of mantras for deep relaxation',
                'Loving-Kindness Meditation: Cultivate compassion for self and others',
                'Body Scan Meditation: Focus attention on different parts of the body',
                'Breath Awareness Meditation: Concentrate on breathing patterns',
                'Walking Meditation: Mindful movement and awareness',
                'Visualization Meditation: Create peaceful mental images',
                'Chakra Meditation: Focus on energy centers in the body'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Getting Started Tips:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Start with just 5-10 minutes per day',
                'Choose a quiet, comfortable space',
                'Sit in a comfortable position with spine straight',
                'Focus on your breath as an anchor',
                'Don\'t judge your thoughts, just observe them',
                'Be patient with yourself as it takes practice'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Remember: Consistency is more important than duration. Regular short sessions are better than occasional long ones.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.blue.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showMindfulnessTechniquesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mindfulness Techniques', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Practical mindfulness techniques you can incorporate into daily life:',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Authentic Mindfulness Practices:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Mindful Breathing: Focus on breath sensation for 1-2 minutes',
                'Body Awareness: Notice physical sensations without judgment',
                'Mindful Listening: Fully attend to sounds around you',
                'Mindful Eating: Pay attention to taste, texture, and smell',
                'Walking Mindfulness: Feel contact of feet with ground',
                'Five Senses Check: Notice 5 things you see, 4 you hear, 3 you touch, 2 you smell, 1 you taste',
                'STOP Technique: Stop, Take a breath, Observe, Proceed',
                'RAIN Technique: Recognize, Allow, Investigate, Nurture'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Daily Applications:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Mindful Morning Routine: Start day with intention',
                'Mindful Transitions: Between tasks, take 3 conscious breaths',
                'Mindful Communication: Listen fully without planning response',
                'Mindful Work Breaks: Brief awareness exercises between tasks',
                'Mindful Evening Reflection: Review day without judgment'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Remember: Mindfulness is about presence, not perfection. Start with small moments throughout the day.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.green.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  void _showVideoMeditationOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Video Meditation Options', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Video-based meditation resources:',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ...[
                'YouTube Guided Meditations',
                'Headspace App Videos',
                'Calm App Sessions',
                'Insight Timer Community Classes',
                'Tibetan Singing Bowls Visualizations',
                'Nature Scene Meditations',
                'Breathing Exercise Videos',
                'Progressive Muscle Relaxation Videos'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tip: Choose videos with gentle guidance and minimal distraction for best results.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.purple.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  void _showAnimationMeditationOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Animation-Based Meditation', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Animated guided meditation resources:',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ...[
                'Breathing Animation Guides',
                'Chakra Visualization Animations',
                'Progressive Relaxation Animations',
                'Mindful Movement Demonstrations',
                'Body Scan Visualization Animations',
                'Mantra Repetition Animations',
                'Energy Flow Visualizations',
                'Mindfulness Bell Animations'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tip: Animated guides can help visualize meditation concepts and maintain focus.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.orange.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showCBTTechniqueDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cognitive Behavioral Therapy (CBT)', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CBT is a form of psychotherapy that helps you identify and change negative thought patterns and behaviors. It\'s evidence-based and effective for treating depression, anxiety, and many other mental health conditions.',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Core Principles:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Thoughts, feelings, and behaviors are interconnected',
                'Negative thoughts can lead to emotional distress and problematic behaviors',
                'Changing thought patterns can improve emotions and behaviors',
                'Focus on present situations rather than past events',
                'Develop practical coping strategies'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Common CBT Techniques:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Cognitive Restructuring: Identifying and challenging negative thoughts',
                'Thought Records: Writing down thoughts to examine them objectively',
                'Behavioral Experiments: Testing beliefs through real-world experiments',
                'Activity Scheduling: Planning pleasant activities to improve mood',
                'Problem-Solving Skills: Breaking down problems into manageable parts'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Remember: CBT is most effective when practiced regularly and ideally with guidance from a qualified therapist.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.blue.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showDBTTechniqueDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Dialectical Behavior Therapy (DBT)', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DBT is a type of cognitive behavioral therapy that emphasizes the psychosocial aspects of treatment. It focuses on teaching behavioral skills to help people increase mindfulness, tolerate distress, regulate emotions, and improve relationships.',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Core Modules:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Mindfulness: Being present in the moment',
                'Distress Tolerance: Accepting reality during crisis',
                'Emotion Regulation: Managing and changing intense emotions',
                'Interpersonal Effectiveness: Maintaining relationships and self-respect'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'DBT Skills:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Wise Mind: Balancing rational and emotional mind',
                'DEAR MAN: Getting what you want while maintaining relationships',
                'TIPP: Changing body chemistry to regulate emotions',
                'ACCEPTS: Coping with painful situations',
                'IMPROVE: Making bad moments better'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Remember: DBT skills take practice. Start with one module and gradually incorporate others into your routine.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.orange.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  void _showMindfulnessTechniqueDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mindfulness Techniques', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mindfulness is the practice of bringing one\'s attention to the present moment without judgment. It has roots in Buddhist meditation but is widely used in secular contexts for stress reduction and mental health improvement.',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Benefits of Mindfulness:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Reduces stress and anxiety',
                'Improves emotional regulation',
                'Enhances focus and concentration',
                'Increases self-awareness',
                'Promotes overall well-being'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Mindfulness Practices:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Body Scan: Mentally scanning your body for sensations',
                'Breathing Meditation: Focusing on breath awareness',
                'Walking Meditation: Mindful movement',
                'Mindful Eating: Paying attention to taste, texture, and smell',
                'Loving-Kindness: Cultivating compassion for self and others'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Beginner Tips:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Start with just 5 minutes a day',
                'Be patient with yourself when your mind wanders',
                'Notice thoughts without judging them',
                'Focus on the present moment',
                'Practice regularly for best results'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Remember: Mindfulness is a skill that develops with practice. Don\'t expect perfection right away.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.green.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showGratitudeTechniqueDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Gratitude Practices', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gratitude is the practice of recognizing and appreciating the positive aspects of life. Research shows that regular gratitude practice can improve mental health, increase happiness, and strengthen relationships.',
                style: GoogleFonts.inter(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Benefits of Gratitude:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Increases positive emotions',
                'Improves sleep quality',
                'Strengthens relationships',
                'Boosts resilience',
                'Reduces symptoms of depression and anxiety'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Gratitude Techniques:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Gratitude Journal: Writing down 3-5 things you\'re grateful for daily',
                'Gratitude Letters: Writing to someone who\'s impacted your life',
                'Mental Noting: Silently acknowledging things you appreciate',
                'Gratitude Visits: Sharing appreciation with others',
                'Gratitude Meditation: Focusing on feelings of thankfulness'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Text(
                'Getting Started:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...[
                'Choose a consistent time for practice',
                'Start with simple things like food, shelter, or friends',
                'Be specific rather than general',
                'Focus on the feelings of appreciation',
                'Try different techniques to find what works for you'].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item, style: GoogleFonts.inter())),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Remember: Consistency matters more than perfection. Even small gratitude practices can have significant benefits.',
                  style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.amber.shade800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showMealPlanningDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Meal Planning', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weekly Meal Plan',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildMealPlanItem('Monday', 'Grilled chicken salad with olive oil dressing'),
              _buildMealPlanItem('Tuesday', 'Quinoa bowl with roasted vegetables'),
              _buildMealPlanItem('Wednesday', 'Salmon with steamed broccoli and brown rice'),
              _buildMealPlanItem('Thursday', 'Turkey and avocado wrap with whole wheat tortilla'),
              _buildMealPlanItem('Friday', 'Vegetable stir-fry with tofu and brown rice'),
              _buildMealPlanItem('Saturday', 'Greek yogurt with berries and almonds'),
              _buildMealPlanItem('Sunday', 'Lean beef stir-fry with mixed vegetables'),
              const SizedBox(height: 16),
              Text(
                'Tips:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '• Drink 8 glasses of water daily\n• Include protein in every meal\n• Eat plenty of fiber-rich vegetables\n• Avoid processed foods and sugary drinks',
                style: GoogleFonts.inter(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Meal plan saved to your calendar!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text('Save Plan', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlanItem(String day, String meal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day,
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.teal),
          ),
          Text(
            meal,
            style: GoogleFonts.inter(fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _showProgressTrackingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Progress Tracking', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weight Loss Progress',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildProgressItem('Week 1', '85.5 kg', 'Start weight'),
              _buildProgressItem('Week 2', '84.2 kg', '-1.3 kg'),
              _buildProgressItem('Week 3', '83.7 kg', '-0.5 kg'),
              _buildProgressItem('Week 4', '82.9 kg', '-0.8 kg'),
              const SizedBox(height: 16),
              Text(
                'Statistics:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '• Total weight lost: 2.6 kg\n• Average weekly loss: 0.65 kg\n• Goal: 10 kg\n• Estimated completion: 8 weeks',
                style: GoogleFonts.inter(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Progress report exported to PDF!'),
                  backgroundColor: Colors.purple,
                ),
              );
            },
            child: Text('Export Report', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showHydrationTrackerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hydration Tracker', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Water Intake',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildHydrationItem('Morning', '2 glasses', '✓ Completed'),
              _buildHydrationItem('Mid-morning', '1 glass', '✓ Completed'),
              _buildHydrationItem('Lunch', '1 glass', '✓ Completed'),
              _buildHydrationItem('Afternoon', '1 glass', '○ Pending'),
              _buildHydrationItem('Evening', '2 glasses', '○ Pending'),
              _buildHydrationItem('Before bed', '1 glass', '○ Pending'),
              const SizedBox(height: 16),
              Text(
                'Tips:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '• Aim for 8 glasses (2 liters) daily\n• Drink water before meals\n• Carry a water bottle with you\n• Flavor water with lemon or cucumber',
                style: GoogleFonts.inter(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Water intake logged successfully!'),
                  backgroundColor: Colors.cyan,
                ),
              );
            },
            child: Text('Log Intake', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressItem(String week, String weight, String change) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                week,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.purple),
              ),
              Text(
                weight,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text(
            change,
            style: GoogleFonts.inter(fontSize: 12, color: change.startsWith('-') || change.contains('kg') ? Colors.green : Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildHydrationItem(String time, String amount, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                time,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.cyan),
              ),
              Text(
                amount,
                style: GoogleFonts.inter(),
              ),
            ],
          ),
          Text(
            status,
            style: GoogleFonts.inter(fontSize: 12, color: status.contains('✓') ? Colors.green : Colors.grey),
          ),
        ],
      ),
    );
  }

  void _playRelaxationSound(String soundType, Color color) {
    String message;
    String tip;
    String soundName;
    
    switch(soundType) {
      case 'Nature Sounds':
        message = 'Playing forest sounds... 🌲';
        tip = 'Nature sounds can reduce stress and improve focus. Try closing your eyes and breathing deeply.';
        soundName = 'nature_forest';
        break;
      case 'White Noise':
        message = 'Playing white noise... 🎵';
        tip = 'White noise masks distracting sounds and can help with sleep and concentration.';
        soundName = 'white_noise';
        break;
      case 'ASMR':
        message = 'Playing ASMR sounds... 👂';
        tip = 'ASMR can trigger relaxing sensations. Find a comfortable position and let the tingles wash over you.';
        soundName = 'white_noise'; // Using white noise as placeholder
        break;
      case 'Music Therapy':
        message = 'Playing therapeutic music... 🎼';
        tip = 'Therapeutic music can improve mood and reduce anxiety. Focus on the melodies and let tension melt away.';
        soundName = 'nature_forest'; // Using nature sounds as placeholder
        break;
      case 'Binaural Beats':
        message = 'Playing binaural beats... 🌊';
        tip = 'Binaural beats can influence brainwaves for relaxation. Use headphones for the best experience.';
        soundName = 'binaural_beats';
        break;
      case 'Yoga Poses':
        message = 'Showing yoga poses... 🧘';
        tip = 'Gentle stretching can release physical tension. Move slowly and breathe with each pose.';
        soundName = 'breathing_in'; // Using breathing sound as placeholder
        break;
      default:
        message = 'Playing $soundType...';
        tip = 'Relax and enjoy the experience.';
        soundName = 'nature_forest';
    }
    
    // Play the sound
    SoundService.playSound(soundName);
    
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
            onPressed: () {
              SoundService.stopSound();
              Navigator.pop(context);
            },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Wellness Hub 🧘',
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
          
          const SizedBox(height: 24),
          
          // Professional Wellness Techniques
          Text(
            'Professional Wellness Techniques',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          )
              .animate()
              .fadeIn(delay: 150.ms, duration: 600.ms),
          
          const SizedBox(height: 12),
          
          // Professional techniques grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              _buildWellnessCard(
                'CBT',
                Icons.psychology,
                Colors.deepPurple,
                () {
                  _showCBTTechniqueDialog();
                },
                0,
              ),
              _buildWellnessCard(
                'DBT',
                Icons.waving_hand,
                Colors.orange,
                () {
                  _showDBTTechniqueDialog();
                },
                1,
              ),
              _buildWellnessCard(
                'Mindfulness',
                Icons.self_improvement,
                Colors.green,
                () {
                  _showMindfulnessTechniquesDialog();
                },
                2,
              ),
              _buildWellnessCard(
                'Meditation',
                Icons.auto_awesome,
                Colors.blue,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EnhancedMeditationScreen()),
                  );
                },
                8,
              ),
              _buildWellnessCard(
                'Gratitude',
                Icons.volunteer_activism,
                Colors.amber,
                () {
                  _showGratitudeTechniqueDialog();
                },
                3,
              ),
            ],
          ),
          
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
                4,
              ),
              _buildWellnessCard(
                'Sleep',
                Icons.bedtime,
                Colors.indigo,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SleepTrackerScreen(isUrdu: widget.showUrdu)),
                  );
                },
                5,
              ),
              _buildWellnessCard(
                'Meditation',
                Icons.self_improvement,
                Colors.purple,
                () {
                  setState(() => _selectedIndex = 1);
                },
                6,
              ),
              _buildWellnessCard(
                'Relaxation',
                Icons.favorite,
                Colors.pink,
                () {
                  setState(() => _selectedIndex = 2);
                },
                7,
              ),
              _buildWellnessCard(
                'Video Meds',
                Icons.video_library,
                Colors.teal,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EnhancedMeditationScreen(initialTabIndex: 1)),
                  );
                },
                9,
              ),
              _buildWellnessCard(
                'Animations',
                Icons.animation,
                Colors.amber,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EnhancedMeditationScreen(initialTabIndex: 2)),
                  );
                },
                10,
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

  Widget _buildWellnessCard(
    String title,
    IconData icon,
    MaterialColor color,
    VoidCallback onTap,
    int index,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.shade400,
              color.shade600,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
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
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (300 + index * 100).ms, duration: 400.ms)
        .scale(delay: (300 + index * 100).ms, duration: 400.ms);
  }

  Widget _buildTipCard(String title, String content, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(width: 4, color: color),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.5,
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
                colors: [Colors.purple.shade400, Colors.indigo.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.self_improvement, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Guided Meditation',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find peace and calm your mind',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 600.ms)
              .scale(delay: 100.ms, duration: 400.ms),
          
          const SizedBox(height: 24),
          
          _buildMeditationSession('5 Min Breathing', 'Quick relaxation', Icons.timer, 5),
          _buildMeditationSession('10 Min Mindfulness', 'Deep meditation', Icons.psychology, 10),
          _buildMeditationSession('15 Min Body Scan', 'Full body relaxation', Icons.healing, 15),
          _buildMeditationSession('20 Min Sleep', 'Fall asleep easily', Icons.bedtime, 20),
          
          const SizedBox(height: 24),
          
          // Add Mindfulness Timer Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade400, Colors.purple.shade400],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.timer, size: 50, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Mindfulness Timer',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Practice mindful meditation with our timer',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Removed mindfulness timer navigation
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Start Practicing',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 600.ms)
              .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildMeditationSession(String title, String subtitle, IconData icon, int minutes) {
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MeditationTimerScreen(minutes: minutes),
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
                    color: Colors.white.withOpacity(0.9),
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
          
          // Add Gratitude Journal Card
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
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.volunteer_activism, color: Colors.orange, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Gratitude Journal',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Cultivate gratitude by writing down things you appreciate in your life.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GratitudeJournalScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Start Practicing',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 800.ms, duration: 600.ms)
              .slideY(begin: 0.2, end: 0),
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
          IconButton(
            onPressed: () {
              _playRelaxationSound(title, color);
            },
            icon: Icon(Icons.play_circle, color: color, size: 36),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms)
        .slideX(begin: 0.2, end: 0);
  }

  Widget _buildWeightLossScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Header with enhanced animation
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade400, Colors.pink.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.monitor_weight, size: 60, color: Colors.white)
                    .animate()
                    .shake(delay: 100.ms, duration: 500.ms, hz: 3),
                const SizedBox(height: 16),
                Text(
                  'Weight Loss Hub',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 600.ms)
                    .slideY(begin: -0.3, end: 0),
                const SizedBox(height: 8),
                Text(
                  'Healthy strategies for sustainable weight management',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 600.ms)
                    .slideY(begin: -0.2, end: 0),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 600.ms)
              .scale(delay: 100.ms, duration: 400.ms),
          
          const SizedBox(height: 24),
          
          // Weight Calculator Card with enhanced animation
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
                        .shake(delay: 100.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'BMI Calculator',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                _buildCalculatorForm(),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .move(delay: 200.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Meal Planning Card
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
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.restaurant, color: Colors.green, size: 24),
                    )
                        .animate()
                        .shake(delay: 300.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Meal Planning',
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
                  'Plan your meals for the week with healthy recipes',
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
                    _showMealPlanningDialog();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'View Meal Plans',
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
                        .shake(delay: 350.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Progress Tracking',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 450.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Track your weight loss journey with charts and statistics',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 550.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    _showProgressTrackingDialog();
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
                    'View Progress',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 650.ms, duration: 600.ms)
                    .scale(delay: 650.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 350.ms, duration: 600.ms)
              .move(delay: 350.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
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
                        .shake(delay: 400.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Hydration Tracker',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 500.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Track your daily water intake to stay hydrated',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    _showHydrationTrackerDialog();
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
                    'Track Water Intake',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 600.ms)
                    .scale(delay: 700.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 600.ms)
              .move(delay: 400.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Calorie Tracker Card with enhanced animation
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
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.restaurant_menu, color: Colors.orange, size: 24),
                    )
                        .animate()
                        .shake(delay: 450.ms, duration: 600.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Calorie Tracker',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 550.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Track your daily calorie intake to stay within your goals',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 650.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Implement calorie tracker
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Calorie tracker coming soon!'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Open Calorie Tracker',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 750.ms, duration: 600.ms)
                    .scale(delay: 750.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 450.ms, duration: 600.ms)
              .move(delay: 450.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Workout Planner Card with enhanced animation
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
                      child: const Icon(Icons.fitness_center, color: Colors.purple, size: 24),
                    )
                        .animate()
                        .shake(delay: 500.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Workout Planner',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Create personalized workout plans based on your fitness level',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Implement workout planner
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Workout planner coming soon!'),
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
                    'Create Workout Plan',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 600.ms)
                    .scale(delay: 800.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 600.ms)
              .move(delay: 500.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Weight Loss Challenges Card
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
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.flag, color: Colors.red, size: 24),
                    )
                        .animate()
                        .shake(delay: 550.ms, duration: 800.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Weight Loss Challenges',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 650.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Join fun challenges to stay motivated on your weight loss journey',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 750.ms, duration: 600.ms),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Implement weight loss challenges
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Weight loss challenges coming soon!'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Join Challenges',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 850.ms, duration: 600.ms)
                    .scale(delay: 850.ms, duration: 400.ms, curve: Curves.elasticOut),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 550.ms, duration: 600.ms)
              .move(delay: 550.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Weight Loss Strategies with enhanced animations
          Text(
            'Effective Weight Loss Strategies',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          )
              .animate()
              .fadeIn(delay: 600.ms, duration: 600.ms)
              .slideX(begin: -0.3, end: 0),
          
          const SizedBox(height: 12),
          
          _buildStrategyCard(
            'Balanced Nutrition',
            'Focus on whole foods, lean proteins, and plenty of vegetables',
            Icons.restaurant,
            Colors.green,
          )
              .animate()
              .fadeIn(delay: 650.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Regular Exercise',
            'Combine cardio and strength training for optimal results',
            Icons.fitness_center,
            Colors.orange,
          )
              .animate()
              .fadeIn(delay: 700.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Adequate Sleep',
            '7-9 hours of quality sleep supports metabolism',
            Icons.bedtime,
            Colors.purple,
          )
              .animate()
              .fadeIn(delay: 750.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Stay Hydrated',
            'Drink water before meals to help with satiety',
            Icons.local_drink,
            Colors.blue,
          )
              .animate()
              .fadeIn(delay: 800.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Mindful Eating',
            'Eat slowly and pay attention to hunger cues',
            Icons.psychology,
            Colors.teal,
          )
              .animate()
              .fadeIn(delay: 850.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Portion Control',
            'Use smaller plates and measure servings to avoid overeating',
            Icons.scale,
            Colors.red,
          )
              .animate()
              .fadeIn(delay: 900.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Consistency',
            'Stick to your plan even on weekends for lasting results',
            Icons.event_repeat,
            Colors.indigo,
          )
              .animate()
              .fadeIn(delay: 950.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Community Support',
            'Join groups and share your journey with others',
            Icons.people,
            Colors.pink,
          )
              .animate()
              .fadeIn(delay: 1000.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Mindset Shift',
            'Focus on health and energy rather than just weight',
            Icons.psychology,
            Colors.deepOrange,
          )
              .animate()
              .fadeIn(delay: 1050.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildStrategyCard(
            'Track Progress',
            'Use measurements, photos, and how you feel as indicators',
            Icons.camera_alt,
            Colors.lightBlue,
          )
              .animate()
              .fadeIn(delay: 1100.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          const SizedBox(height: 24),
          
          // Weight Progress Chart
          _buildWeightProgressChart()
              .animate()
              .fadeIn(delay: 1150.ms, duration: 600.ms)
              .move(delay: 1150.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Weekly Goals Card with enhanced animation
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
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.checklist, color: Colors.green, size: 24),
                    )
                        .animate()
                        .shake(delay: 1200.ms, duration: 1000.ms, hz: 2),
                    const SizedBox(width: 12),
                    Text(
                      'Weekly Goals',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 1300.ms, duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Set achievable weekly targets to stay motivated',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1400.ms, duration: 600.ms),
                const SizedBox(height: 16),
                _buildGoalItem('Drink 8 glasses of water daily', true)
                    .animate()
                    .fadeIn(delay: 1500.ms, duration: 600.ms),
                _buildGoalItem('Walk 10,000 steps per day', false)
                    .animate()
                    .fadeIn(delay: 1600.ms, duration: 600.ms),
                _buildGoalItem('Include protein in every meal', true)
                    .animate()
                    .fadeIn(delay: 1700.ms, duration: 600.ms),
                _buildGoalItem('Limit processed foods', false)
                    .animate()
                    .fadeIn(delay: 1800.ms, duration: 600.ms),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 1200.ms, duration: 600.ms)
              .move(delay: 1200.ms, duration: 500.ms, begin: const Offset(0, 20)),
          
          const SizedBox(height: 24),
          
          // Tips Section with enhanced animation
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.shade400, Colors.orange.shade400],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.lightbulb, color: Colors.white, size: 32)
                    .animate()
                    .shake(delay: 1900.ms, duration: 2000.ms, hz: 1),
                const SizedBox(height: 12),
                Text(
                  'Pro Tip',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 2000.ms, duration: 600.ms),
                const SizedBox(height: 8),
                Text(
                  'Sustainable weight loss is about 1-2 pounds per week. Focus on building healthy habits rather than quick fixes.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 2100.ms, duration: 600.ms),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 1900.ms, duration: 600.ms)
              .scale(delay: 1900.ms, duration: 800.ms, curve: Curves.elasticOut),
          
          const SizedBox(height: 24),
          
          // Healthy Recipes Section
          Text(
            'Healthy Recipes',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          )
              .animate()
              .fadeIn(delay: 2200.ms, duration: 600.ms)
              .slideX(begin: -0.3, end: 0),
          
          const SizedBox(height: 12),
          
          _buildRecipeCard(
            'Quinoa Salad',
            'High protein, low calorie salad with fresh vegetables',
            Icons.restaurant,
            Colors.green,
          )
              .animate()
              .fadeIn(delay: 2250.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildRecipeCard(
            'Grilled Chicken',
            'Lean protein with herbs and spices',
            Icons.restaurant,
            Colors.orange,
          )
              .animate()
              .fadeIn(delay: 2300.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
          
          _buildRecipeCard(
            'Berry Smoothie',
            'Antioxidant-rich smoothie with low-fat yogurt',
            Icons.local_drink,
            Colors.purple,
          )
              .animate()
              .fadeIn(delay: 2350.ms, duration: 600.ms)
              .slideX(begin: -0.2, end: 0),
        ],
      ),
    );
  }

  // Add state variables for the calculator
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  String _bmiResult = '';
  String _bmiCategory = '';

  Widget _buildCalculatorForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Height Input
        Text(
          'Height (cm)',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _heightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter your height',
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
        const SizedBox(height: 16),
        
        // Weight Input
        Text(
          'Weight (kg)',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter your weight',
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
        const SizedBox(height: 20),
        
        // Calculate Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _calculateBMI,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Calculate BMI',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        
        // Results Display
        if (_bmiResult.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              children: [
                Text(
                  'Your BMI: $_bmiResult',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _bmiCategory,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _calculateBMI() {
    final heightText = _heightController.text.trim();
    final weightText = _weightController.text.trim();
    
    if (heightText.isEmpty || weightText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both height and weight'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    try {
      final height = double.parse(heightText) / 100; // Convert cm to meters
      final weight = double.parse(weightText);
      
      if (height <= 0 || weight <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid positive values'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      final bmi = weight / (height * height);
      setState(() {
        _bmiResult = bmi.toStringAsFixed(1);
        _bmiCategory = _getBMICategory(bmi);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid numbers'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  String _getBMICategory(double bmi) {
    if (bmi < 18.5) {
      return 'Underweight - Consider consulting a nutritionist';
    } else if (bmi < 25) {
      return 'Normal weight - Great job maintaining a healthy weight!';
    } else if (bmi < 30) {
      return 'Overweight - Focus on healthy eating and exercise';
    } else {
      return 'Obese - Consider consulting a healthcare professional';
    }
  }

  Widget _buildStrategyCard(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(width: 4, color: color)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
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
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 100.ms, duration: 400.ms);
  }

  Widget _buildGoalItem(String text, bool completed) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: completed ? Colors.green : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: completed
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: completed ? Colors.black87 : Colors.grey.shade600,
                decoration: completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCard(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(width: 4, color: color)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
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
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 100.ms, duration: 400.ms);
  }

  // Simple weight progress chart data
  List<Map<String, dynamic>> _getWeightProgressData() {
    return [
      {'week': 'Week 1', 'weight': 75.5},
      {'week': 'Week 2', 'weight': 74.8},
      {'week': 'Week 3', 'weight': 74.2},
      {'week': 'Week 4', 'weight': 73.6},
      {'week': 'Week 5', 'weight': 73.1},
      {'week': 'Week 6', 'weight': 72.7},
      {'week': 'Week 7', 'weight': 72.3},
      {'week': 'Week 8', 'weight': 71.9},
    ];
  }

  Widget _buildWeightProgressChart() {
    final data = _getWeightProgressData();
    if (data.isEmpty) return const SizedBox.shrink();

    // Find min and max weights for scaling
    final weights = data.map((d) => d['weight'] as double).toList();
    final minWeight = weights.reduce(math.min);
    final maxWeight = weights.reduce(math.max);
    final range = maxWeight - minWeight;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weight Progress',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // Using range in the layout to prevent unused variable warning
          if (range >= 0) // Always true, just to use the variable
          Expanded(
            child: CustomPaint(
              painter: WeightProgressPainter(data, minWeight, maxWeight),
              size: const Size(double.infinity, 150),
            ),
          ),
        ],
      ),
    );
  }
  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
}  
}  



class WeightProgressPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final double minWeight;
  final double maxWeight;

  WeightProgressPainter(this.data, this.minWeight, this.maxWeight);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..color = Colors.blue;


    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final pointPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    // Calculate range for scaling the chart
    final chartRange = maxWeight - minWeight;
    const padding = 20.0;
    final chartWidth = size.width - 2 * padding;
    final chartHeight = size.height - 2 * padding;

    // Draw grid lines and labels
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = padding + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );

      // Draw weight labels
      final weightValue = maxWeight - (chartRange / 4) * i;
      textPainter.text = TextSpan(
        text: '${weightValue.toStringAsFixed(1)} kg',
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(0, y - 6),
      );
    }

    // Calculate points
    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = padding + (chartWidth / (data.length - 1)) * i;
      final weight = data[i]['weight'] as double;
      final y = padding + chartHeight - ((weight - minWeight) / chartRange) * chartHeight;
      points.add(Offset(x, y));
    }

    // Draw line
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }

    // Draw points
    for (final point in points) {
      canvas.drawCircle(point, 6, pointPaint);
    }

    // Draw week labels
    for (int i = 0; i < data.length; i++) {
      final x = padding + (chartWidth / (data.length - 1)) * i;
      final week = data[i]['week'] as String;

      textPainter.text = TextSpan(
        text: week,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - padding + 5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
