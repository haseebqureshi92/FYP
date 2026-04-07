import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/enhanced_ai_service.dart';

class AIIslamicGuidanceScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const AIIslamicGuidanceScreen({
    super.key,
    this.isDarkMode = false,
    this.showUrdu = false,
  });

  @override
  State<AIIslamicGuidanceScreen> createState() => _AIIslamicGuidanceScreenState();
}

class _AIIslamicGuidanceScreenState extends State<AIIslamicGuidanceScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  bool _isLoading = false;
  Map<String, dynamic>? _aiGuidance;
  final TextEditingController _situationController = TextEditingController();

  @override
  void dispose() {
    _situationController.dispose();
    super.dispose();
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
          widget.showUrdu ? 'AI عربی رہنمائی' : 'AI Islamic Guidance',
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
      body: SingleChildScrollView(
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

              const SizedBox(height: 24),

              // Islamic Mental Health Resources
              Container(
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
                      widget.showUrdu ? 'اسلامی ذہنی صحت کے وسائل' : 'Islamic Mental Health Resources',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.headlineSmall?.color,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildScenarioChip(
                          widget.showUrdu ? 'اضطراب' : 'Anxiety',
                          'I feel overwhelmed and anxious about my future',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'دکھ' : 'Sadness',
                          'I\'m feeling sad and hopeless lately',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'غصہ' : 'Anger',
                          'I struggle with controlling my anger',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'تنہائی' : 'Loneliness',
                          'I feel lonely and disconnected from others',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'ذہنی دباؤ' : 'Stress',
                          'Work and life stress is affecting my mental health',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'اعتماد' : 'Trust Issues',
                          'I have difficulty trusting people and forming relationships',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'نیند' : 'Sleep Issues',
                          'I have trouble sleeping and find it hard to rest',
                        ),
                        _buildScenarioChip(
                          widget.showUrdu ? 'خود اعتمادی' : 'Self-Doubt',
                          'I constantly doubt myself and my abilities',
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms, duration: 600.ms).slideY(begin: 0.2, end: 0),
                            
              const SizedBox(height: 24),
                            
              // Islamic Wisdom Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.1),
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
                            color: Colors.amber.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Colors.amber,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          widget.showUrdu ? 'اسلامی حکمت' : 'Islamic Wisdom',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildIslamicWisdomCard(
                      widget.showUrdu ? 'دعا کی اہمیت' : 'Importance of Dua',
                      widget.showUrdu 
                          ? '"آپ اس کے سوا کسی اور کو نہ پکاریں، وہ اللہ کے سوا کچھ نہیں ہے"' 
                          : '"Call upon Me; I will respond to you" (Quran 40:60)',
                      Colors.purple,
                    ),
                    const SizedBox(height: 12),
                    _buildIslamicWisdomCard(
                      widget.showUrdu ? 'صبر کی تلقین' : 'Teaching of Patience',
                      widget.showUrdu 
                          ? '"ہمیشہ اللہ کے ساتھ صبر کرو اور اللہ کے ساتھ نماز قائم کرو"' 
                          : '"And seek help through patience and prayer" (Quran 2:45)',
                      Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    _buildIslamicWisdomCard(
                      widget.showUrdu ? 'امن کا پیغام' : 'Message of Peace',
                      widget.showUrdu 
                          ? '"میں نے اپنے بندوں کو حکم دیا کہ وہ صرف ایک ہی چیز کی عبادت کریں"' 
                          : '"Indeed, the believers are those whose hearts are assured when Allah is mentioned" (Quran 8:10)',
                      Colors.blue,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms, duration: 600.ms).slideY(begin: 0.2, end: 0),
            ],
          ),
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

  Widget _buildScenarioChip(String label, String text) {
    return ActionChip(
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: Colors.purple.withValues(alpha: 0.1),
      onPressed: () {
        _situationController.text = text;
      },
    );
  }

  Widget _buildIslamicWisdomCard(String title, String content, Color color) {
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
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ],
      ),
    );
  }
}