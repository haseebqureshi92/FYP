import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/enhanced_ai_service.dart';
import '../services/prayer_times_service.dart';

class AIIslamicRemindersScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const AIIslamicRemindersScreen({
    super.key,
    this.isDarkMode = false,
    this.showUrdu = false,
  });

  @override
  State<AIIslamicRemindersScreen> createState() => _AIIslamicRemindersScreenState();
}

class _AIIslamicRemindersScreenState extends State<AIIslamicRemindersScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  bool _isLoading = false;
  Map<String, dynamic>? _dailyReminders;
  Map<String, dynamic>? _dhikrRecommendations;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadIslamicReminders();
  }

  Future<void> _loadIslamicReminders() async {
    setState(() {
      _isLoading = true;
    });
  
    try {
      // Load daily reminders
      final reminders = await EnhancedAIService.generateIslamicDailyReminders(
        user?.uid,
        _selectedDate,
      );
  
      // Load dhikr recommendations
      final dhikrRecs = await EnhancedAIService.generateDhikrRecommendations(
        user?.uid,
      );
  
      // Load location-specific prayer times
      final prayerTimes = await PrayerTimesService.getPrayerTimesForCurrentLocation(
        date: _selectedDate,
      );
  
      setState(() {
        _dailyReminders = reminders;
        _dhikrRecommendations = dhikrRecs;
        // Add prayer times to daily reminders
        if (_dailyReminders != null && prayerTimes != null) {
          _dailyReminders!['prayer_times'] = prayerTimes;
        } else if (_dailyReminders == null && prayerTimes != null) {
          _dailyReminders = {'prayer_times': prayerTimes};
        }
      });
  
      // Save to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).collection('islamic_reminders').add({
        'date': _selectedDate,
        'reminders': reminders,
        'dhikr_recommendations': dhikrRecs,
        'prayer_times': prayerTimes,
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
          widget.showUrdu ? 'AI اسلامی یاد دہانیاں' : 'AI Islamic Reminders',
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
                            Colors.green.shade700.withValues(alpha: 0.8),
                            Colors.teal.shade700.withValues(alpha: 0.9),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.3),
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
                                  Icons.notifications_active,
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
                                          widget.showUrdu ? 'آپ کی مدد کے لیے یہاں ہیں' : 'Here to remind you',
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
                                ? 'AI کی طرف سے اسلامی یاد دہانیاں اور ذکر کی تجویز'
                                : 'Islamic reminders and dhikr recommendations powered by AI',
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
                                _loadIslamicReminders();
                              }
                            },
                            child: Text(
                              DateFormat('MMM dd, yyyy').format(_selectedDate),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

                    const SizedBox(height: 24),

                    // Daily Reminders
                    if (_dailyReminders != null)
                      _buildRemindersCard(
                        widget.showUrdu ? 'روزانہ کی یاد دہانیاں' : 'Daily Reminders',
                        Icons.notifications,
                        Colors.green,
                        _buildDailyRemindersContent(_dailyReminders!),
                      ),

                    const SizedBox(height: 16),

                    // Dhikr Recommendations
                    if (_dhikrRecommendations != null)
                      _buildRemindersCard(
                        widget.showUrdu ? 'ذکر کی تجویز' : 'Dhikr Recommendations',
                        Icons.volunteer_activism,
                        Colors.teal,
                        _buildDhikrContent(_dhikrRecommendations!),
                      ),

                    const SizedBox(height: 16),

                    // Prayer Times (if available)
                    if (_dailyReminders?['prayer_times'] != null)
                      _buildRemindersCard(
                        widget.showUrdu ? 'نماز کے اوقات' : 'Prayer Times',
                        Icons.schedule,
                        Colors.blue,
                        _buildPrayerTimesContent(_dailyReminders!['prayer_times']),
                      ),

                    const SizedBox(height: 24),

                    // Refresh Button
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _loadIslamicReminders,
                        icon: const Icon(Icons.refresh),
                        label: Text(widget.showUrdu ? 'تجدید کریں' : 'Refresh Reminders'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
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

  Widget _buildRemindersCard(String title, IconData icon, Color color, Widget content) {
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

  Widget _buildDailyRemindersContent(Map<String, dynamic> reminders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reminders['quran_reminder'] != null)
          _buildReminderItem(
            Icons.menu_book,
            Colors.green,
            widget.showUrdu ? 'قرآن کا مطالعہ' : 'Quran Recitation',
            reminders['quran_reminder'],
          ),
        if (reminders['dhikr_reminder'] != null)
          _buildReminderItem(
            Icons.volunteer_activism,
            Colors.teal,
            widget.showUrdu ? 'ذکر الہی' : 'Dhikr Reminder',
            reminders['dhikr_reminder'],
          ),
        if (reminders['charity_reminder'] != null)
          _buildReminderItem(
            Icons.volunteer_activism,
            Colors.purple,
            widget.showUrdu ? 'چیریٹی' : 'Charity Reminder',
            reminders['charity_reminder'],
          ),
        if (reminders['fasting_reminder'] != null)
          _buildReminderItem(
            Icons.local_dining,
            Colors.orange,
            widget.showUrdu ? 'روزہ' : 'Fasting Reminder',
            reminders['fasting_reminder'],
          ),
      ],
    );
  }

  Widget _buildDhikrContent(Map<String, dynamic> dhikrRecs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dhikrRecs['recommended_dhikr'] != null)
          _buildDhikrItem(dhikrRecs['recommended_dhikr']),
        if (dhikrRecs['counters'] != null)
          _buildCounterItems(dhikrRecs['counters']),
      ],
    );
  }

  Widget _buildPrayerTimesContent(Map<String, dynamic> prayerTimes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (prayerTimes['fajr'] != null)
          _buildTimeItem(Icons.nightlight_round, Colors.blue, 'Fajr', prayerTimes['fajr']),
        if (prayerTimes['sunrise'] != null)
          _buildTimeItem(Icons.wb_sunny, Colors.orange, 'Sunrise', prayerTimes['sunrise']),
        if (prayerTimes['dhuhr'] != null)
          _buildTimeItem(Icons.sunny, Colors.amber, 'Dhuhr', prayerTimes['dhuhr']),
        if (prayerTimes['asr'] != null)
          _buildTimeItem(Icons.beach_access, Colors.brown, 'Asr', prayerTimes['asr']),
        if (prayerTimes['maghrib'] != null)
          _buildTimeItem(Icons.nights_stay, Colors.purple, 'Maghrib', prayerTimes['maghrib']),
        if (prayerTimes['isha'] != null)
          _buildTimeItem(Icons.nightlife, Colors.indigo, 'Isha', prayerTimes['isha']),
      ],
    );
  }

  Widget _buildReminderItem(IconData icon, Color color, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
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
  }

  Widget _buildDhikrItem(Map<String, dynamic> dhikr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dhikr['arabic'] ?? '',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 8),
            Text(
              dhikr['translation'] ?? '',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.showUrdu ? 'تعداد:' : 'Count:'} ${dhikr['recommended_count'] ?? ''}',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterItems(List<dynamic> counters) {
    return Column(
      children: counters.map((counter) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.teal.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.repeat, color: Colors.teal, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    counter['name'] ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    counter['count'].toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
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

  Widget _buildTimeItem(IconData icon, Color color, String name, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Text(
              time,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}