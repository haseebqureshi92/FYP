import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';

class MentalHealthResourcesScreen extends StatefulWidget {
  const MentalHealthResourcesScreen({super.key});

  @override
  State<MentalHealthResourcesScreen> createState() => _MentalHealthResourcesScreenState();
}

class _MentalHealthResourcesScreenState extends State<MentalHealthResourcesScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  int? _currentlyPlaying;
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playAudio(String audioPath, int index) async {
    if (_currentlyPlaying == index && _isPlaying) {
      await _audioPlayer.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(audioPath));
      setState(() {
        _isPlaying = true;
        _currentlyPlaying = index;
      });
    }
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  List<String> get _categories => ['All', 'Breathing', 'Relaxation', 'Mindfulness', 'Therapy', 'Islamic', 'Crisis'];

  List<Map<String, dynamic>> get _allResources => [
    // Breathing Exercises
    {
      'title': '4-7-8 Breathing',
      'description': 'Inhale for 4 counts, hold for 7, exhale for 8. This technique helps reduce anxiety and promotes relaxation.',
      'audio': 'sounds/478_breathing.mp3',
      'category': 'Breathing',
      'icon': Icons.air,
      'color': Colors.blue,
    },
    {
      'title': 'Box Breathing',
      'description': 'Breathe in for 4, hold for 4, breathe out for 4, hold for 4. Great for stress management and focus.',
      'audio': 'sounds/box_breathing.mp3',
      'category': 'Breathing',
      'icon': Icons.air,
      'color': Colors.blue,
    },
    {
      'title': 'Deep Belly Breathing',
      'description': 'Focus on breathing deeply into your belly rather than your chest. Helps activate the body\'s relaxation response.',
      'audio': 'sounds/deep_breathing.mp3',
      'category': 'Breathing',
      'icon': Icons.air,
      'color': Colors.blue,
    },
    {
      'title': 'Equal Breathing',
      'description': 'Breathe in and out for equal counts. This balances the nervous system and reduces stress.',
      'audio': 'sounds/equal_breathing.mp3',
      'category': 'Breathing',
      'icon': Icons.air,
      'color': Colors.blue,
    },

    // Relaxation Techniques
    {
      'title': 'Progressive Muscle Relaxation',
      'description': 'Systematically tense and then relax different muscle groups to reduce physical tension and stress.',
      'audio': 'sounds/pmr.mp3',
      'category': 'Relaxation',
      'icon': Icons.self_improvement,
      'color': Colors.green,
    },
    {
      'title': 'Body Scan Meditation',
      'description': 'Mentally scan your body from head to toe, noticing areas of tension and consciously relaxing them.',
      'audio': 'sounds/body_scan.mp3',
      'category': 'Relaxation',
      'icon': Icons.self_improvement,
      'color': Colors.green,
    },
    {
      'title': 'Guided Imagery',
      'description': 'Use mental images to create peaceful, calming experiences that can help reduce stress and anxiety.',
      'audio': 'sounds/guided_imagery.mp3',
      'category': 'Relaxation',
      'icon': Icons.self_improvement,
      'color': Colors.green,
    },
    {
      'title': 'Autogenic Training',
      'description': 'A relaxation technique that involves repeating self-statements to relax the body and mind.',
      'audio': 'sounds/autogenic.mp3',
      'category': 'Relaxation',
      'icon': Icons.self_improvement,
      'color': Colors.green,
    },

    // Mindfulness Practices
    {
      'title': 'Mindful Breathing',
      'description': 'Focus your attention on your breath, noticing the sensation of breathing without trying to change it.',
      'audio': 'sounds/mindful_breathing.mp3',
      'category': 'Mindfulness',
      'icon': Icons.mood,
      'color': Colors.orange,
    },
    {
      'title': 'Mindful Walking',
      'description': 'Pay attention to the sensations of walking, your connection with the ground, and your surroundings.',
      'audio': 'sounds/mindful_walking.mp3',
      'category': 'Mindfulness',
      'icon': Icons.mood,
      'color': Colors.orange,
    },
    {
      'title': 'Mindful Eating',
      'description': 'Eat slowly and deliberately, paying attention to taste, texture, and smell of your food.',
      'audio': 'sounds/mindful_eating.mp3',
      'category': 'Mindfulness',
      'icon': Icons.mood,
      'color': Colors.orange,
    },
    {
      'title': 'Mindfulness of Emotions',
      'description': 'Observe your emotions without judgment, accepting them as temporary experiences.',
      'audio': 'sounds/mindful_emotions.mp3',
      'category': 'Mindfulness',
      'icon': Icons.mood,
      'color': Colors.orange,
    },

    // Cognitive Behavioral Techniques
    {
      'title': 'Thought Challenging',
      'description': 'Identify negative thoughts and challenge their validity with evidence-based reasoning.',
      'audio': 'sounds/thought_challenging.mp3',
      'category': 'Therapy',
      'icon': Icons.psychology,
      'color': Colors.teal,
    },
    {
      'title': 'Cognitive Reframing',
      'description': 'Change the way you interpret situations by looking at alternative perspectives.',
      'audio': 'sounds/cognitive_reframing.mp3',
      'category': 'Therapy',
      'icon': Icons.psychology,
      'color': Colors.teal,
    },
    {
      'title': 'Behavioral Activation',
      'description': 'Engage in activities that bring pleasure or a sense of accomplishment.',
      'audio': 'sounds/behavioral_activation.mp3',
      'category': 'Therapy',
      'icon': Icons.psychology,
      'color': Colors.teal,
    },
    {
      'title': 'Thought Records',
      'description': 'Track and analyze your thoughts to identify patterns and triggers.',
      'audio': 'sounds/thought_records.mp3',
      'category': 'Therapy',
      'icon': Icons.psychology,
      'color': Colors.teal,
    },

    // Islamic Resources
    {
      'title': 'Prayer Times',
      'description': 'Stay connected to your faith with timely prayer reminders and schedules.',
      'audio': 'sounds/prayer_times.mp3',
      'category': 'Islamic',
      'icon': Icons.auto_awesome,
      'color': Colors.green,
    },
    {
      'title': 'Dhikr (Remembrance)',
      'description': 'Regular remembrance of Allah through prescribed phrases for peace and tranquility.',
      'audio': 'sounds/dhikr.mp3',
      'category': 'Islamic',
      'icon': Icons.auto_awesome,
      'color': Colors.green,
    },
    {
      'title': 'Quran Recitation',
      'description': 'Reciting Quran with understanding brings spiritual healing and comfort.',
      'audio': 'sounds/quran_recitation.mp3',
      'category': 'Islamic',
      'icon': Icons.auto_awesome,
      'color': Colors.green,
    },
    {
      'title': 'Salah (Prayer)',
      'description': 'Regular prayers provide structure, mindfulness, and spiritual connection.',
      'audio': 'sounds/salah.mp3',
      'category': 'Islamic',
      'icon': Icons.auto_awesome,
      'color': Colors.green,
    },
    {
      'title': 'Islamic Counseling',
      'description': 'Faith-based counseling approaches that integrate Islamic values and principles.',
      'audio': 'sounds/islamic_counseling.mp3',
      'category': 'Islamic',
      'icon': Icons.auto_awesome,
      'color': Colors.green,
    },
  ];

  List<Map<String, dynamic>> get _filteredResources {
    if (_selectedCategory == 'All') {
      return _allResources;
    }
    return _allResources.where((resource) => resource['category'] == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mental Wellness Resources',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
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
        child: Column(
          children: [
            // Category Filter
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        selectedColor: Colors.purple,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? category : 'All';
                          });
                        },
                        labelStyle: TextStyle(
                          color: _selectedCategory == category ? Colors.white : Colors.black87,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            
            // Resource Counter
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${_filteredResources.length} resources',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Scrollable Resource List
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Introduction
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.purple.shade400, Colors.pink.shade400],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purple.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.health_and_safety, color: Colors.white, size: 32),
                              const SizedBox(width: 12),
                              Text(
                                'Mental Wellness Resources',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Access various mental wellness resources to support your emotional well-being. These resources include relaxation techniques, breathing exercises, mindfulness practices, and emergency support services.',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Crisis and Emergency Resources Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.warning, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Crisis & Emergency Resources',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "If you're experiencing a mental health crisis, please reach out for immediate help:",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.red.shade700,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildContactRow(
                                'National Suicide Prevention Lifeline: 988',
                                () => _launchURL('tel:988'),
                              ),
                              const SizedBox(height: 4),
                              _buildContactRow(
                                'Crisis Text Line: Text HOME to 741741',
                                () => _launchURL('sms:741741?body=HOME'),
                              ),
                              const SizedBox(height: 4),
                              _buildContactRow(
                                'SAMHSA National Helpline: 1-800-662-4357',
                                () => _launchURL('tel:1-800-662-4357'),
                              ),
                              const SizedBox(height: 4),
                              _buildContactRow(
                                'International resources: Check local services',
                                () => _launchURL('https://www.who.int/mental_health/world-health-day/en/'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Professional Resources
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.indigo.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Professional Resources',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildResourceRow(
                                'Find licensed therapists and counselors in your area',
                                () => _launchURL('https://www.psychologytoday.com/us/therapists'),
                              ),
                              const SizedBox(height: 4),
                              _buildResourceRow(
                                'Access online therapy platforms',
                                () => _launchURL('https://www.betterhelp.com'),
                              ),
                              const SizedBox(height: 4),
                              _buildResourceRow(
                                'Join support groups',
                                () => _launchURL('https://www.nami.org/Support-Education/Support-Groups'),
                              ),
                              const SizedBox(height: 4),
                              _buildResourceRow(
                                'Explore community mental health centers',
                                () => _launchURL('https://findahealthcenter.hrsa.gov'),
                              ),
                              const SizedBox(height: 4),
                              _buildResourceRow(
                                'Utilize employee assistance programs',
                                () => _launchURL('https://www.shrm.org/resourcesandtools/hr-topics/benefits/pages/employee-assistance-programs.aspx'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Resource List
                    ..._filteredResources.asMap().entries.map((entry) {
                      int index = entry.key;
                      Map<String, dynamic> resource = entry.value;
                      return _buildResourceCard(resource, index);
                    }),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactRow(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.red.shade600,
            height: 1.5,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  Widget _buildResourceRow(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.indigo.shade700,
            height: 1.5,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCard(Map<String, dynamic> resource, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (resource['color'] as Color).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(resource['icon'] as IconData, color: resource['color'] as Color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resource['title'] as String,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: resource['color'] as Color,
                    ),
                  ),
                ),
                if (resource['audio'] != null)
                  IconButton(
                    icon: Icon(
                      _currentlyPlaying == index && _isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: resource['color'] as Color,
                    ),
                    onPressed: () => _playAudio(resource['audio'] as String, index),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              resource['description'] as String,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (resource['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                resource['category'] as String,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: resource['color'] as Color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}