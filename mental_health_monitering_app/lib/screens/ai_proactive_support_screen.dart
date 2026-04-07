import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/enhanced_ai_service.dart';

class AIProactiveSupportScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const AIProactiveSupportScreen({
    super.key,
    this.isDarkMode = false,
    this.showUrdu = false,
  });

  @override
  State<AIProactiveSupportScreen> createState() => _AIProactiveSupportScreenState();
}

class _AIProactiveSupportScreenState extends State<AIProactiveSupportScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  bool _isLoading = false;
  Map<String, dynamic>? _proactiveInsights;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadProactiveInsights();
  }

  Future<void> _loadProactiveInsights() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final insights = await EnhancedAIService.generateProactiveMentalHealthSupport(
        user?.uid,
        _selectedDate,
      );

      setState(() {
        _proactiveInsights = insights;
      });

      // Save to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).collection('proactive_support').add({
        'date': _selectedDate,
        'insights': insights,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.showUrdu ? 'خرابی:' : 'Error:'} $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        title: Text(
          widget.showUrdu ? 'AI تنہائی کی حمایت' : 'AI Proactive Support',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).appBarTheme.foregroundColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.indigo.withValues(alpha: 0.8),
                            Colors.purple.withValues(alpha: 0.9),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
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
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.support_agent,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.showUrdu ? 'AI معاونت' : 'AI Assistance',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          widget.showUrdu ? 'آپ کی مدد کے لیے یہاں ہیں' : 'Here to support you',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.showUrdu
                                ? 'AI کی طرف سے پیشگی ذہنی صحت کی حمایت اور مشورہ'
                                : 'Proactive mental health support and guidance powered by AI',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),

                    const SizedBox(height: 24),

                    // Date Selector
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.showUrdu ? 'تاریخ منتخب کریں' : 'Select Date',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).textTheme.headlineSmall?.color,
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                                lastDate: DateTime.now().add(const Duration(days: 30)),
                              );
                              if (picked != null && picked != _selectedDate) {
                                setState(() {
                                  _selectedDate = picked;
                                });
                                _loadProactiveInsights();
                              }
                            },
                            child: Text(
                              DateFormat('MMM dd, yyyy').format(_selectedDate),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.indigo,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

                    const SizedBox(height: 24),

                    // Mood Prediction
                    if (_proactiveInsights?['mood_prediction'] != null)
                      _buildInsightCard(
                        widget.showUrdu ? 'مزاج کی پیشن گوئی' : 'Mood Prediction',
                        Icons.psychology,
                        Colors.orange,
                        _buildMoodPredictionContent(_proactiveInsights!['mood_prediction']),
                      ),

                    const SizedBox(height: 16),

                    // Potential Triggers
                    if (_proactiveInsights?['potential_triggers'] != null)
                      _buildInsightCard(
                        widget.showUrdu ? 'ممکنہ ٹرگرز' : 'Potential Triggers',
                        Icons.warning_amber,
                        Colors.red,
                        _buildTriggersContent(_proactiveInsights!['potential_triggers']),
                      ),

                    const SizedBox(height: 16),

                    // Preventive Recommendations
                    if (_proactiveInsights?['preventive_recommendations'] != null)
                      _buildInsightCard(
                        widget.showUrdu ? 'روک تھام کے مشورے' : 'Preventive Recommendations',
                        Icons.shield,
                        Colors.green,
                        _buildRecommendationsContent(_proactiveInsights!['preventive_recommendations']),
                      ),

                    const SizedBox(height: 16),

                    // Self-Care Reminders
                    if (_proactiveInsights?['self_care_reminders'] != null)
                      _buildInsightCard(
                        widget.showUrdu ? 'خود دیکھ بھال کی یاد دہانی' : 'Self-Care Reminders',
                        Icons.favorite,
                        Colors.pink,
                        _buildRemindersContent(_proactiveInsights!['self_care_reminders']),
                      ),

                    const SizedBox(height: 16),

                    // Social Connection Suggestions
                    if (_proactiveInsights?['social_suggestions'] != null)
                      _buildInsightCard(
                        widget.showUrdu ? 'سوشل رابطوں کی تجویز' : 'Social Connection Suggestions',
                        Icons.group,
                        Colors.blue,
                        _buildSocialSuggestionsContent(_proactiveInsights!['social_suggestions']),
                      ),

                    const SizedBox(height: 24),

                    // Refresh Button
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _loadProactiveInsights,
                        icon: const Icon(Icons.refresh),
                        label: Text(widget.showUrdu ? 'تجدید کریں' : 'Refresh Insights'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInsightCard(String title, IconData icon, Color color, Widget content) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.headlineSmall?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildMoodPredictionContent(Map<String, dynamic> prediction) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${widget.showUrdu ? 'پیشن گوئی:' : 'Prediction:'} ${prediction['predicted_mood'] ?? 'N/A'}',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.orange,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          prediction['explanation'] ?? '',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        if (prediction['confidence'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(
              value: (prediction['confidence'] as num).toDouble() / 100,
              backgroundColor: Colors.grey.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
            ),
          ),
      ],
    );
  }

  Widget _buildTriggersContent(List<dynamic> triggers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: triggers.map((trigger) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trigger['trigger'] ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                if (trigger['probability'] != null)
                  Text(
                    '${trigger['probability']}%',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecommendationsContent(List<dynamic> recommendations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: recommendations.asMap().entries.map((entry) {
        int index = entry.key;
        var rec = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rec['title'] ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rec['description'] ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRemindersContent(List<dynamic> reminders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: reminders.map((reminder) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.pink.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.pink.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.alarm, color: Colors.pink, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reminder['reminder'] ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                if (reminder['time'] != null)
                  Text(
                    reminder['time'],
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.pink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSocialSuggestionsContent(List<dynamic> suggestions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: suggestions.map((suggestion) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.group, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    suggestion['suggestion'] ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                if (suggestion['urgency'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: suggestion['urgency'] == 'high' ? Colors.red : 
                              suggestion['urgency'] == 'medium' ? Colors.orange : Colors.green,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      suggestion['urgency'] == 'high' ? (widget.showUrdu ? 'اعلی' : 'High') :
                              suggestion['urgency'] == 'medium' ? (widget.showUrdu ? 'درمیانہ' : 'Medium') : 
                              (widget.showUrdu ? 'کم' : 'Low'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}