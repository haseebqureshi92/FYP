import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class EnhancedMeditationScreen extends StatefulWidget {
  final bool isDarkMode;
  final int initialTabIndex;

  const EnhancedMeditationScreen({
    super.key,
    this.isDarkMode = false,
    this.initialTabIndex = 0,
  });

  @override
  State<EnhancedMeditationScreen> createState() => _EnhancedMeditationScreenState();
}

class _EnhancedMeditationScreenState extends State<EnhancedMeditationScreen> {
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.initialTabIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Enhanced Meditation',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: widget.isDarkMode ? Colors.grey.shade900 : Colors.white,
      ),
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          _buildMeditationSessions(),
          _buildVideoMeditations(),
          _buildAnimationMeditations(),
          _buildMindfulnessPractices(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        onTap: (index) {
          setState(() => _currentTabIndex = index);
        },
        selectedItemColor: widget.isDarkMode ? Colors.teal.shade200 : Colors.teal,
        unselectedItemColor: widget.isDarkMode ? Colors.grey.shade400 : Colors.grey,
        backgroundColor: widget.isDarkMode ? Colors.grey.shade800 : Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            label: 'Sessions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library),
            label: 'Video',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.animation),
            label: 'Animation',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology),
            label: 'Mindful',
          ),
        ],
      ),
    );
  }

  Widget _buildMeditationSessions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          ).animate().fadeIn(delay: 100.ms, duration: 600.ms).scale(delay: 100.ms, duration: 400.ms),

          const SizedBox(height: 24),

          _buildMeditationSession('5 Min Breathing', 'Quick relaxation', Icons.timer, 5),
          _buildMeditationSession('10 Min Mindfulness', 'Deep meditation', Icons.psychology, 10),
          _buildMeditationSession('15 Min Body Scan', 'Full body relaxation', Icons.healing, 15),
          _buildMeditationSession('20 Min Sleep', 'Fall asleep easily', Icons.bedtime, 20),
          _buildMeditationSession('30 Min Loving Kindness', 'Cultivate compassion', Icons.favorite, 30),
          _buildMeditationSession('45 Min Chakra', 'Energy center balancing', Icons.auto_awesome, 45),
        ],
      ),
    );
  }

  Widget _buildVideoMeditations() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade400, Colors.orange.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.video_library, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Video Meditations',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Visual guidance for deeper practice',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 600.ms).scale(delay: 100.ms, duration: 400.ms),

          const SizedBox(height: 24),

          _buildVideoMeditationCard(
            'YouTube Guided Meditations',
            'Free meditation videos',
            Icons.play_circle,
            Colors.red,
            () => _launchUrl('https://www.youtube.com/results?search_query=guided+meditation'),
          ),
          _buildVideoMeditationCard(
            'Headspace Sessions',
            'Premium meditation app',
            Icons.play_circle,
            Colors.orange,
            () => _launchUrl('https://www.headspace.com'),
          ),
          _buildVideoMeditationCard(
            'Calm App Videos',
            'Sleep stories and meditations',
            Icons.play_circle,
            Colors.blue,
            () => _launchUrl('https://www.calm.com'),
          ),
          _buildVideoMeditationCard(
            'Insight Timer',
            'Free community meditations',
            Icons.play_circle,
            Colors.green,
            () => _launchUrl('https://insighttimer.com'),
          ),
          _buildVideoMeditationCard(
            'Nature Meditation Videos',
            'Scenic environments',
            Icons.nature,
            Colors.teal,
            () => _launchUrl('https://www.youtube.com/results?search_query=nature+meditation'),
          ),
          _buildVideoMeditationCard(
            'Breathing Exercise Videos',
            'Guided breathing techniques',
            Icons.air,
            Colors.purple,
            () => _launchUrl('https://www.youtube.com/results?search_query=guided+breathing+exercise'),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimationMeditations() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.cyan.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.animation, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Animation Meditations',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Visual animations for focus and relaxation',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 600.ms).scale(delay: 100.ms, duration: 400.ms),

          const SizedBox(height: 24),

          _buildAnimationCard(
            'Breathing Animation',
            'Visual guide for breathing rhythm',
            Icons.air,
            Colors.blue,
            () => _showAnimationDemo('breathing'),
          ),
          _buildAnimationCard(
            'Chakra Visualization',
            'Animated energy center meditation',
            Icons.auto_awesome,
            Colors.purple,
            () => _showAnimationDemo('chakra'),
          ),
          _buildAnimationCard(
            'Progressive Relaxation',
            'Animated muscle relaxation guide',
            Icons.self_improvement,
            Colors.green,
            () => _showAnimationDemo('progressive'),
          ),
          _buildAnimationCard(
            'Mindful Walking',
            'Animated walking meditation',
            Icons.directions_walk,
            Colors.orange,
            () => _showAnimationDemo('walking'),
          ),
          _buildAnimationCard(
            'Body Scan Visualization',
            'Animated body awareness guide',
            Icons.health_and_safety,
            Colors.teal,
            () => _showAnimationDemo('body_scan'),
          ),
          _buildAnimationCard(
            'Mantra Visualization',
            'Animated mantra repetition',
            Icons.psychology,
            Colors.pink,
            () => _showAnimationDemo('mantra'),
          ),
        ],
      ),
    );
  }

  Widget _buildMindfulnessPractices() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.teal.shade400],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.psychology, size: 60, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  'Mindfulness Practices',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Authentic techniques for daily life',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 600.ms).scale(delay: 100.ms, duration: 400.ms),

          const SizedBox(height: 24),

          _buildMindfulnessCard(
            'STOP Technique',
            'Stop, Take a breath, Observe, Proceed',
            Icons.pause_circle,
            Colors.green,
            () => _showMindfulnessDetail('STOP'),
          ),
          _buildMindfulnessCard(
            'RAIN Technique',
            'Recognize, Allow, Investigate, Nurture',
            Icons.water_drop,
            Colors.blue,
            () => _showMindfulnessDetail('RAIN'),
          ),
          _buildMindfulnessCard(
            '5-4-3-2-1 Technique',
            'Notice 5 things you see, 4 you hear, 3 you touch, 2 you smell, 1 you taste',
            Icons.list,
            Colors.orange,
            () => _showMindfulnessDetail('54321'),
          ),
          _buildMindfulnessCard(
            'Mindful Breathing',
            'Focus on breath sensation for 1-2 minutes',
            Icons.air,
            Colors.purple,
            () => _showMindfulnessDetail('breathing'),
          ),
          _buildMindfulnessCard(
            'Body Awareness',
            'Notice physical sensations without judgment',
            Icons.self_improvement,
            Colors.teal,
            () => _showMindfulnessDetail('body'),
          ),
          _buildMindfulnessCard(
            'Mindful Listening',
            'Fully attend to sounds around you',
            Icons.hearing,
            Colors.pink,
            () => _showMindfulnessDetail('listening'),
          ),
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
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _buildVideoMeditationCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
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
            onPressed: onTap,
            icon: Icon(Icons.open_in_browser, color: color),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _buildAnimationCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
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
            onPressed: onTap,
            icon: Icon(Icons.animation, color: color),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _buildMindfulnessCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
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
            onPressed: onTap,
            icon: Icon(Icons.info, color: color),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: 0.2, end: 0);
  }

  void _startMeditation(int minutes) {
    // Navigate to meditation timer or player
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Meditation Session'),
        content: Text('Starting $minutes minute meditation session...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showAnimationDemo(String type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Animation Demo'),
        content: Text('This would display an animated visualization for $type meditation.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showMindfulnessDetail(String technique) {
    String title = '';
    String description = '';

    switch(technique) {
      case 'STOP':
        title = 'STOP Technique';
        description = 'S - Stop what you are doing\nT - Take a breath\nO - Observe your thoughts, feelings, and surroundings\nP - Proceed with intention and awareness';
        break;
      case 'RAIN':
        title = 'RAIN Technique';
        description = 'R - Recognize what is happening\nA - Allow the experience to be there\nI - Investigate with kindness\nN - Natural awareness and non-identification';
        break;
      case '54321':
        title = '5-4-3-2-1 Grounding';
        description = 'Notice 5 things you can see\n4 things you can touch\n3 things you can hear\n2 things you can smell\n1 thing you can taste';
        break;
      case 'breathing':
        title = 'Mindful Breathing';
        description = 'Focus on the sensation of your breath\nNotice the air entering and leaving your nostrils\nFeel your chest rise and fall\nReturn to breath when mind wanders';
        break;
      case 'body':
        title = 'Body Awareness';
        description = 'Scan your body from head to toe\nNotice any tension, discomfort, or sensations\nDon\'t try to change anything\nJust observe with curiosity';
        break;
      case 'listening':
        title = 'Mindful Listening';
        description = 'Listen to sounds around you without judgment\nNotice distant and near sounds\nSimply hear without labeling as good or bad\nReturn to hearing when mind wanders';
        break;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(description),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}