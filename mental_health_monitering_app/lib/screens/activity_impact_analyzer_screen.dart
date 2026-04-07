import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ActivityImpactAnalyzerScreen extends StatefulWidget {
  const ActivityImpactAnalyzerScreen({super.key});

  @override
  State<ActivityImpactAnalyzerScreen> createState() => _ActivityImpactAnalyzerScreenState();
}

class _ActivityImpactAnalyzerScreenState extends State<ActivityImpactAnalyzerScreen> {
  // Sample data representing activities and their impact on mood
  final List<Map<String, dynamic>> _activityImpacts = [
    {'activity': 'Exercise', 'positiveImpact': 85, 'negativeImpact': 15, 'neutralImpact': 0},
    {'activity': 'Meditation', 'positiveImpact': 90, 'negativeImpact': 5, 'neutralImpact': 5},
    {'activity': 'Socializing', 'positiveImpact': 75, 'negativeImpact': 10, 'neutralImpact': 15},
    {'activity': 'Reading', 'positiveImpact': 70, 'negativeImpact': 5, 'neutralImpact': 25},
    {'activity': 'Gaming', 'positiveImpact': 60, 'negativeImpact': 20, 'neutralImpact': 20},
    {'activity': 'Work', 'positiveImpact': 40, 'negativeImpact': 45, 'neutralImpact': 15},
    {'activity': 'Sleep', 'positiveImpact': 80, 'negativeImpact': 5, 'neutralImpact': 15},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Activity Impact Analyzer',
          style: GoogleFonts.inter(),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How Activities Affect Your Mood',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'See which activities positively or negatively impact your wellbeing',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: _activityImpacts.length,
                itemBuilder: (context, index) {
                  final activity = _activityImpacts[index];
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                activity['activity'],
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getActivityColor(activity['positiveImpact']),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${activity['positiveImpact']}% Positive',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildImpactBar('Positive', activity['positiveImpact'], Colors.green.shade400),
                              _buildImpactBar('Neutral', activity['neutralImpact'], Colors.blue.shade400),
                              _buildImpactBar('Negative', activity['negativeImpact'], Colors.red.shade400),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Recommendation: ${_getRecommendation(activity['positiveImpact'])}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImpactBar(String label, int percentage, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$percentage%',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage / 100.0,
            minHeight: 10,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Color _getActivityColor(int positiveImpact) {
    if (positiveImpact >= 80) {
      return Colors.green;
    } else if (positiveImpact >= 60) {
      return Colors.blue;
    } else if (positiveImpact >= 40) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  String _getRecommendation(int positiveImpact) {
    if (positiveImpact >= 80) {
      return 'Great activity! Continue doing this regularly.';
    } else if (positiveImpact >= 60) {
      return 'Good activity. Try to incorporate it more often.';
    } else if (positiveImpact >= 40) {
      return 'Moderate impact. Consider doing this in moderation.';
    } else {
      return 'Consider reducing time spent on this activity.';
    }
  }
}