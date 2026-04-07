import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/advanced_ai_service.dart';

class AIWellnessRecommendationsScreen extends StatefulWidget {
  const AIWellnessRecommendationsScreen({super.key});

  @override
  State<AIWellnessRecommendationsScreen> createState() => _AIWellnessRecommendationsScreenState();
}

class _AIWellnessRecommendationsScreenState extends State<AIWellnessRecommendationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Map<String, dynamic>? _recommendations;
  bool _isLoading = true;
  bool _showUrdu = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  // Helper method to safely convert values to numbers
  num _safeConvertToNum(dynamic value, num defaultValue) {
    if (value == null) return defaultValue;
    if (value is num) return value;
    if (value is String) {
      final parsed = num.tryParse(value);
      return parsed ?? defaultValue;
    }
    if (value is bool) return value ? 1 : 0;
    // If it's another type, try to convert it to string first then to num
    try {
      final parsed = num.tryParse(value.toString());
      return parsed ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Load mood entries
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      // Load sleep data
      final sleepSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('sleepEntries')
          .orderBy('date', descending: true)
          .limit(30)
          .get();

      // Combine all data
      final List<Map<String, dynamic>> userData = [];
      
      // Add mood data
      for (var doc in moodSnapshot.docs) {
        userData.add({
          'type': 'mood',
          'data': doc.data(),
          'timestamp': doc.data()['timestamp'],
        });
      }
      
      // Add sleep data
      for (var doc in sleepSnapshot.docs) {
        userData.add({
          'type': 'sleep',
          'data': doc.data(),
          'timestamp': doc.data()['date'],
        });
      }
      

      // Generate AI recommendations
      _generateAIRecommendations(userData);
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_showUrdu 
                ? 'ڈیٹا لوڈ کرنے میں مسئلہ درپیش ہوا' 
                : 'Error loading data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _generateAIRecommendations(List<Map<String, dynamic>> userData) {
    try {
      // Convert to the format expected by AdvancedAIService
      final List<Map<String, dynamic>> formattedData = <Map<String, dynamic>>[];
      
      for (var entry in userData) {
        final data = entry['data'] as Map<String, dynamic>?;
        if (data != null) {
          // Safely convert values to appropriate types
          final moodValue = _safeConvertToNum(data['mood'], 3);
          final sleepValue = _safeConvertToNum(data['hours'], 7);
          final stressValue = _safeConvertToNum(data['stressLevel'], 3);
          final activityValue = _safeConvertToNum(data['activityLevel'], 3);
          
          formattedData.add(<String, dynamic>{
            'mood': moodValue,
            'sleepHours': sleepValue,
            'stressLevel': stressValue,
            'activityLevel': activityValue,
            'journalEntry': data['entry'] as String? ?? '',
            'timestamp': entry['timestamp'],
          });
        }
      }

      // Generate recommendations only if we have data
      if (formattedData.isNotEmpty) {
        _recommendations = AdvancedAIService.predictMentalHealthTrends(formattedData);
      } else {
        // Set default values when no data is available
        _recommendations = {
          'prediction': _showUrdu ? 'تجزیہ کے لیے ڈیٹا کافی نہیں' : 'Not enough data for analysis',
          'confidence': 0.0,
          'riskLevel': 'unknown',
          'wellnessScore': 0.0,
          'metrics': {
            'mood': 0.0,
            'sleep': 0.0,
            'stress': 0.0,
            'activity': 0.0,
          },
          'recommendations': [
            _showUrdu ? 'اپنا موڈ، نیند، کھانے-پینے، اور سرگرمیوں کا ڈیٹا شامل کریں تاکہ ذاتی سفارشات تیار کی جا سکیں' : 'Please add mood, sleep, eating, and activity data to generate personalized recommendations',
            _showUrdu ? 'اپنا ڈیٹا شامل کرنے کے بعد صفحہ کو تازہ کریں' : 'Refresh the page after adding your data'
          ]
        };
      }
    } catch (e) {
      debugPrint('Error generating AI recommendations: $e');
      // Set default values when error occurs
      _recommendations = {
        'prediction': _showUrdu ? 'ذاتی سفارشات تیار کرنے میں نقص' : 'Failed to generate personalized recommendations',
        'confidence': 0.0,
        'riskLevel': 'unknown',
        'wellnessScore': 0.0,
        'metrics': {
          'mood': 0.0,
          'sleep': 0.0,
          'stress': 0.0,
          'activity': 0.0,
        },
        'recommendations': [
                  _showUrdu 
                    ? 'اپنا موڈ، نیند، کھانے-پینے، اور سرگرمیوں کا ڈیٹا شامل کریں تاکہ ذاتی سفارشات تیار کی جا سکیں' 
                    : 'Please add mood, sleep, eating, and activity data to generate personalized recommendations',
                  _showUrdu 
                    ? 'اپنا ڈیٹا شامل کرنے کے بعد صفحہ کو تازہ کریں' 
                    : 'Refresh the page after adding your data'
                ]
      };
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case 'low':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'high':
        return Colors.red;
      case 'critical':
        return Colors.red.shade900;
      default:
        return Colors.grey;
    }
  }

  String _getRiskLabel(String riskLevel) {
    switch (riskLevel) {
      case 'low':
        return _showUrdu ? 'کم' : 'Low';
      case 'moderate':
        return _showUrdu ? 'متوسط' : 'Moderate';
      case 'high':
        return _showUrdu ? 'زیادہ' : 'High';
      case 'critical':
        return _showUrdu ? 'ناٹق' : 'Critical';
      default:
        return _showUrdu ? 'نامعلوم' : 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'AI ذہنی صحت کی سفارشات' : 'AI Mental Wellness Recommendations',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: () {
              setState(() {
                _showUrdu = !_showUrdu;
              });
            },
            tooltip: _showUrdu ? 'Show English' : 'Show Urdu',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUserData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wellness Score Card
                    if (_recommendations != null)
                      _buildWellnessScoreCard(),

                    const SizedBox(height: 20),

                    // Recommendations Card
                    if (_recommendations != null)
                      _buildRecommendationsCard(),

                    const SizedBox(height: 20),

                    // Personalized Guidance Card
                    if (_recommendations != null)
                      _buildPersonalizedGuidanceCard(),

                    const SizedBox(height: 20),

                    // Islamic Guidance Card
                    _buildIslamicGuidanceCard()
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0, duration: 600.ms),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWellnessScoreCard() {
    // Add null check
    if (_recommendations == null) return const SizedBox.shrink();
    
    final wellnessScore = (_recommendations!['wellnessScore'] as num?)?.toDouble().clamp(0, 100) ?? 0;
    final riskLevel = _recommendations!['riskLevel'] as String? ?? 'unknown';
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'ذہنی صحت کا اسکور' : 'Mental Wellness Score',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      _getRiskColor(riskLevel),
                      _getRiskColor(riskLevel).withOpacity(0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${wellnessScore.toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: _getRiskColor(riskLevel),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showUrdu ? 'ریسک کی سطح:' : 'Risk Level:',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getRiskColor(riskLevel).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getRiskLabel(riskLevel),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getRiskColor(riskLevel),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    final recommendations = _recommendations!['recommendations'] as List<String>? ?? [];
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'ذاتی نوعیت کی سفارشات' : 'Personalized Recommendations',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (recommendations.isNotEmpty) ...[
              ...recommendations.asMap().entries.map((entry) {
                final index = entry.key;
                final recommendation = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            recommendation,
                            style: GoogleFonts.inter(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ] else ...[
              Text(
                _showUrdu 
                    ? 'کوئی سفارشات دستیاب نہیں ہیں۔' 
                    : 'No recommendations available.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalizedGuidanceCard() {
    final prediction = _recommendations!['prediction'] as String?;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'ذاتی نوعیت کی رہنمائی' : 'Personalized Guidance',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.insights, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        _showUrdu ? 'AI تجزیہ' : 'AI Analysis',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    prediction ?? (_showUrdu 
                        ? 'ڈیٹا دستیاب نہیں ہے' 
                        : 'No data available'),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIslamicGuidanceCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _showUrdu ? 'اسلامی رہنمائی' : 'Islamic Guidance',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.deepPurple.shade700.withOpacity(0.9),
                    Colors.indigo.shade800.withOpacity(0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'وَعَسَى أَن تَكْرَهُوا شَيْئًا وَهُوَ خَيْرٌ لَّكُمْ',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiriQuran(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _showUrdu
                        ? 'اور شاید تم کسی چیز کو ناپسند کرو اور وہ تمہارے لیے بہتر ہو'
                        : 'And perhaps you hate a thing and it is good for you',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Surah Al-Baqarah 2:216',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.white60,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _showUrdu
                        ? 'ذہنی صحت کے حوالے سے اللہ کی رحمت اور امید کو یاد کریں۔'
                        : 'Remember Allah\'s mercy and hope for mental wellness.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}