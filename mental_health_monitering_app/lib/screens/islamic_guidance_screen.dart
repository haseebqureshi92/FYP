import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/enhanced_ai_service.dart';
import '../services/prayer_times_service.dart';

class IslamicGuidanceScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const IslamicGuidanceScreen({
    super.key,
    this.isDarkMode = false,
    this.showUrdu = false,
  });

  @override
  State<IslamicGuidanceScreen> createState() => _IslamicGuidanceScreenState();
}

class _IslamicGuidanceScreenState extends State<IslamicGuidanceScreen> with SingleTickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  bool _isLoading = false;
  Map<String, dynamic>? _dailyReminders;
  Map<String, dynamic>? _dhikrRecommendations;
  Map<String, dynamic>? _aiGuidance;
  final TextEditingController _situationController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadIslamicData();
  }

  @override
  void dispose() {
    _situationController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _loadIslamicData() async {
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
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).collection('islamic_data').add({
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

  Future<void> _generateAIGuidance() async {
    if (_situationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.showUrdu ? 'براہ کرم اپنی صورتحال درج کریں' : 'Please enter your situation')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final guidance = await EnhancedAIService.generateIslamicCounseling(
        _situationController.text.trim(),
        user?.uid,
      );

      setState(() {
        _aiGuidance = guidance;
      });

      // Save to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).collection('islamic_guidance').add({
        'situation': _situationController.text.trim(),
        'guidance': guidance,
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
          widget.showUrdu ? 'اسلامی رہنمائی' : 'Islamic Guidance',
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
      body: Column(
        children: [
          // Tab Bar
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.green,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.green,
              tabs: [
                Tab(text: widget.showUrdu ? 'رہنمائی' : 'Guidance'),
                Tab(text: widget.showUrdu ? 'اوقات نماز' : 'Prayer Times'),
                Tab(text: widget.showUrdu ? 'ذکر' : 'Dhikr'),
              ],
            ),
          ),
          
          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildGuidanceTab(),
                _buildPrayerTimesTab(),
                _buildDhikrTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidanceTab() {
    return SingleChildScrollView(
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
                    Colors.green.withValues(alpha: 0.8),
                    Colors.teal.withValues(alpha: 0.9),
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
                          Icons.mosque,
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
                                  widget.showUrdu ? 'آپ کی مدد کے لیے یہاں ہیں' : 'Here to help you',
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
                        ? 'اپنی ذہنی صحت کے معاملات کے لیے قرآن اور حدیث کی روشنی میں AI رہنمائی حاصل کریں'
                        : 'Get AI guidance based on Quran and Hadith for your mental health concerns',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),

            const SizedBox(height: 24),

            // Input Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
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
                  Text(
                    widget.showUrdu ? 'اپنی صورتحال درج کریں' : 'Describe Your Situation',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.headlineSmall?.color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _situationController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: widget.showUrdu 
                          ? 'مثال: مجھے اضطراب ہو رہا ہے، میرا مزاج خراب ہو گیا ہے، یا میں تکلیف محسوس کر رہا ہوں...'
                          : 'Example: I\'m feeling anxious, depressed, or going through difficulties...',
                      hintStyle: GoogleFonts.inter(color: Colors.grey[500]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.green, width: 2),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                    ),
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _generateAIGuidance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.auto_fix_high, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  widget.showUrdu ? 'AI رہنمائی حاصل کریں' : 'Get AI Guidance',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideY(begin: 0.2, end: 0),

            const SizedBox(height: 24),

            // AI Guidance Result
            if (_aiGuidance != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.1),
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
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Colors.blue,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          widget.showUrdu ? 'AI کی طرف سے رہنمائی' : 'AI Generated Guidance',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Relevant Quranic Verse
                    if (_aiGuidance!['verse'] != null)
                      _buildGuidanceSection(
                        widget.showUrdu ? 'متعلقہ قرآنی آیت' : 'Relevant Quranic Verse',
                        Icons.menu_book,
                        Colors.green,
                        _aiGuidance!['verse']['text'] ?? '',
                        _aiGuidance!['verse']['translation'] ?? '',
                        _aiGuidance!['verse']['reference'] ?? '',
                      ),
                    
                    const SizedBox(height: 16),
                    
                    // Relevant Hadith
                    if (_aiGuidance!['hadith'] != null)
                      _buildGuidanceSection(
                        widget.showUrdu ? 'متعلقہ حدیث' : 'Relevant Hadith',
                        Icons.library_books,
                        Colors.orange,
                        _aiGuidance!['hadith']['text'] ?? '',
                        _aiGuidance!['hadith']['translation'] ?? '',
                        _aiGuidance!['hadith']['reference'] ?? '',
                      ),
                    
                    const SizedBox(height: 16),
                    
                    // Practical Advice
                    if (_aiGuidance!['practical_advice'] != null)
                      _buildAdviceSection(
                        widget.showUrdu ? 'عملی مشورہ' : 'Practical Advice',
                        _aiGuidance!['practical_advice'],
                      ),
                    
                    const SizedBox(height: 16),
                    
                    // Duas and Supplications
                    if (_aiGuidance!['duas'] != null && (_aiGuidance!['duas'] as List).isNotEmpty)
                      _buildDuasSection(_aiGuidance!['duas']),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 800.ms).slideY(begin: 0.3, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerTimesTab() {
    return SingleChildScrollView(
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
                    Colors.blue.shade700.withValues(alpha: 0.8),
                    Colors.indigo.shade700.withValues(alpha: 0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.3),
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
                          Icons.schedule,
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
                              widget.showUrdu ? 'روزانہ کی اوقات' : 'Daily Schedule',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.showUrdu ? 'اوقات نماز اور دیگر اوقات' : 'Prayer times and other schedules',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.showUrdu
                        ? 'اپنے مقام کے مطابق نماز کے اوقات'
                        : 'Prayer times according to your location',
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
                        _loadIslamicData();
                      }
                    },
                    child: Text(
                      DateFormat('MMM dd, yyyy').format(_selectedDate),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // Prayer Times
            if (_dailyReminders != null && _dailyReminders!['prayer_times'] != null)
              _buildPrayerTimesContent(_dailyReminders!['prayer_times'])
            else if (!_isLoading)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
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
                  children: [
                    Icon(Icons.schedule, size: 60, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      widget.showUrdu ? 'اوقات نماز دستیاب نہیں' : 'Prayer times not available',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey.shade600,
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

  Widget _buildDhikrTab() {
    return SingleChildScrollView(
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
                          Icons.volunteer_activism,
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
                              widget.showUrdu ? 'ذکر و اذکار' : 'Dhikr & Remembrances',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.showUrdu ? 'روزانہ کے ذکر کی تجویز' : 'Daily dhikr recommendations',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.showUrdu
                        ? 'ذکر الہی کے لیے تجویز کردہ اذکار'
                        : 'Recommended remembrances for spiritual well-being',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),

            const SizedBox(height: 24),

            // Dhikr Recommendations
            if (_dhikrRecommendations != null)
              _buildDhikrContent(_dhikrRecommendations!)
            else if (!_isLoading)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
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
                  children: [
                    Icon(Icons.volunteer_activism, size: 60, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      widget.showUrdu ? 'ذکر کی تجویز دستیاب نہیں' : 'Dhikr recommendations not available',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Daily Reminders
            if (_dailyReminders != null)
              _buildRemindersCard(
                widget.showUrdu ? 'روزانہ کی یاد دہانیاں' : 'Daily Reminders',
                Icons.notifications,
                Colors.green,
                _buildDailyRemindersContent(_dailyReminders!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidanceSection(String title, IconData icon, Color color, String text, String translation, String reference) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (text.isNotEmpty)
            Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.right,
            ),
          if (translation.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                translation,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[700],
                ),
              ),
            ),
          if (reference.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '($reference)',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAdviceSection(String title, List<String> adviceList) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...adviceList.asMap().entries.map((entry) {
            int index = entry.key;
            String advice = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      advice,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDuasSection(List<dynamic> duas) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.volunteer_activism, color: Colors.purple, size: 20),
              const SizedBox(width: 8),
              Text(
                widget.showUrdu ? 'دعاوں کا مجموعہ' : 'Collection of Duas',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...duas.map((dua) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dua['arabic'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dua['translation'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[700],
                      ),
                    ),
                    if (dua['when_to_say'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${widget.showUrdu ? 'وقت:' : 'When:'} ${dua['when_to_say']}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.purple,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesContent(Map<String, dynamic> prayerTimes) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.showUrdu ? 'نماز کے اوقات' : 'Prayer Times',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.headlineSmall?.color,
            ),
          ),
          const SizedBox(height: 16),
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
      ),
    );
  }

  Widget _buildDhikrContent(Map<String, dynamic> dhikrRecs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.showUrdu ? 'ذکر کی تجویز' : 'Dhikr Recommendations',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.headlineSmall?.color,
            ),
          ),
          const SizedBox(height: 16),
          if (dhikrRecs['recommended_dhikr'] != null)
            _buildDhikrItem(dhikrRecs['recommended_dhikr']),
          if (dhikrRecs['counters'] != null)
            _buildCounterItems(dhikrRecs['counters']),
        ],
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