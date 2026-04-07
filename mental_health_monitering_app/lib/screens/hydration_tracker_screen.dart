import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class HydrationTrackerScreen extends StatefulWidget {
  const HydrationTrackerScreen({super.key});

  @override
  State<HydrationTrackerScreen> createState() => _HydrationTrackerScreenState();
}

class _HydrationTrackerScreenState extends State<HydrationTrackerScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  int _waterIntake = 0; // in milliliters
  int _dailyGoal = 2000; // 2 liters default goal
  bool _showUrdu = false;
  List<Map<String, dynamic>> _hydrationHistory = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHydrationData();
    _loadUserData();
  }
  
  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        setState(() {
          _showUrdu = userData['language'] == 'urdu';
          _dailyGoal = userData['hydrationGoal'] ?? 2000; // Default to 2000ml if not set
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<void> _loadHydrationData() async {
    setState(() => _isLoading = true);
    
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Get today's date range
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // Load today's hydration data
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('hydration')
          .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
          .where('timestamp', isLessThan: endOfDay)
          .orderBy('timestamp', descending: true)
          .get();

      int totalIntake = 0;
      final history = <Map<String, dynamic>>[];
      
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final amount = data['amount'] as int? ?? 0;
        totalIntake += amount;
        history.add({
          'id': doc.id,
          'amount': amount,
          'timestamp': data['timestamp'],
          'note': data['note'] ?? '',
        });
      }

      setState(() {
        _waterIntake = totalIntake;
        _hydrationHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading hydration data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addWaterIntake(int amount, [String note = '']) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('hydration')
          .add({
        'amount': amount,
        'note': note,
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        _waterIntake += amount;
      });

      // Reload data to update history
      await _loadHydrationData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added $amount ml of water!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding water intake: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteHydrationEntry(String entryId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('hydration')
          .doc(entryId)
          .delete();

      // Reload data
      await _loadHydrationData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hydration entry deleted!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting entry: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddWaterDialog() {
    int selectedAmount = 250; // Default 250ml
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(
          _showUrdu ? 'پانی شامل کریں' : 'Add Water Intake',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _showUrdu ? 'مقدار منتخب کریں:' : 'Select amount:',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildAmountChip(100, selectedAmount, (value) => selectedAmount = value),
                  _buildAmountChip(250, selectedAmount, (value) => selectedAmount = value),
                  _buildAmountChip(500, selectedAmount, (value) => selectedAmount = value),
                  _buildAmountChip(750, selectedAmount, (value) => selectedAmount = value),
                  _buildAmountChip(1000, selectedAmount, (value) => selectedAmount = value),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                decoration: InputDecoration(
                  labelText: _showUrdu ? 'نوٹ (اختیاری)' : 'Note (optional)',
                  hintText: _showUrdu ? 'مثال کے طور پر: ورزش کے بعد، کھانے کے ساتھ' : 'e.g., After workout, With lunch',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'منسوخ کریں' : 'Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addWaterIntake(selectedAmount, noteController.text.trim());
            },
            child: Text(_showUrdu ? 'شامل کریں' : 'Add', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }
  
  void _showSettingsDialog() {
    int tempGoal = _dailyGoal;
    bool tempShowUrdu = _showUrdu;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(
          _showUrdu ? 'ترتیبات' : 'Settings',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _showUrdu ? 'روزانہ کا ہدف (ملی لیٹر میں)' : 'Daily Goal (in milliliters)',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: tempGoal.toString()),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null) {
                  tempGoal = parsed;
                }
              },
              decoration: InputDecoration(
                labelText: _showUrdu ? 'ہدف' : 'Goal',
                hintText: _showUrdu ? '2000 لکھیں' : 'Enter 2000',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text(tempShowUrdu ? 'زبان: اردو' : 'Language: English'),
              value: tempShowUrdu,
              onChanged: (value) {
                setState(() {
                  tempShowUrdu = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'منسوخ کریں' : 'Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              setState(() {
                _dailyGoal = tempGoal;
                _showUrdu = tempShowUrdu;
              });
              
              // Save settings to Firestore
              final user = _auth.currentUser;
              if (user != null) {
                try {
                  await _firestore.collection('users').doc(user.uid).update({
                    'hydrationGoal': tempGoal,
                    'language': tempShowUrdu ? 'urdu' : 'english',
                  });
                } catch (e) {
                  print('Error saving settings: $e');
                }
              }
              
              // Show confirmation
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tempShowUrdu 
                        ? 'ترتیبات کامیابی سے محفوظ ہو گئیں' 
                        : 'Settings saved successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Text(_showUrdu ? 'محفوظ کریں' : 'Save', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountChip(int amount, int selectedAmount, Function(int) onSelect) {
    final isSelected = amount == selectedAmount;
    return ChoiceChip(
      label: Text('${_showUrdu ? _getUrduNumber(amount) : '$amount'} ml'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) onSelect(amount);
      },
      selectedColor: _getWaterColor(),
      backgroundColor: Colors.grey.shade200,
      labelStyle: GoogleFonts.inter(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
  
  String _getUrduNumber(int number) {
    final urduNumbers = {'0': '٠', '1': '١', '2': '٢', '3': '٣', '4': '٤', '5': '٥', '6': '٦', '7': '٧', '8': '٨', '9': '٩'};
    return number.toString().split('').map((digit) => urduNumbers[digit] ?? digit).join('');
  }

  Color _getWaterColor() {
    return _showUrdu ? Colors.blue.shade300 : Colors.blue.shade500;
  }
  
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final percentage = _dailyGoal > 0 ? (_waterIntake / _dailyGoal * 100).clamp(0, 100) : 0;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.blue.shade900 : _getWaterColor().withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_drink,
                color: _getWaterColor(),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _showUrdu ? 'پانی کا ٹریکر' : 'Hydration Tracker',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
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
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHydrationData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [Colors.blue.shade900, Colors.grey.shade900]
                : [_getWaterColor().withOpacity(0.1), Colors.white],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Water intake visualization
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withOpacity(0.3)
                                : _getWaterColor().withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            _showUrdu ? 'آج کا پانی' : 'Today\'s Hydration',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 150,
                                height: 150,
                                child: CircularProgressIndicator(
                                  value: percentage / 100,
                                  strokeWidth: 12,
                                  backgroundColor: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    percentage >= 100 ? Colors.green : _getWaterColor(),
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$_waterIntake${_showUrdu ? _getUrduNumber(_waterIntake) : ''}ml',
                                    style: GoogleFonts.inter(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    _showUrdu ? 'کا ${_getUrduNumber(_dailyGoal)}ml میں سے' : 'of ${_dailyGoal}ml',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      color: isDarkMode ? Colors.white70 : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${percentage.round()}${_showUrdu ? _getUrduNumber(percentage.round()) : ''}%',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: percentage >= 100 ? Colors.green : _getWaterColor(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            minHeight: 10,
                            backgroundColor: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              percentage >= 100 ? Colors.green : _getWaterColor(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (percentage >= 100)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.green.shade200),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Text(
                                    _showUrdu 
                                        ? 'ہدف پورا ہو گیا! پانی پینے کے لیے بہت بڑا کام کیا!' 
                                        : 'Goal achieved! Great job staying hydrated!',
                                    style: GoogleFonts.inter(
                                      color: Colors.green.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              _showUrdu 
                                  ? 'اپنے روزانہ کے ہدف تک پہنچنے کے لیے پانی پیتے رہیں!' 
                                  : 'Keep drinking water to reach your daily goal!',
                              style: GoogleFonts.inter(
                                color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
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

                    // Quick add buttons
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withOpacity(0.3)
                                : _getWaterColor().withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showUrdu ? 'فوری اضافہ' : 'Quick Add',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildQuickAddButton(250, _showUrdu ? 'گلاس' : 'Glass'),
                              _buildQuickAddButton(500, _showUrdu ? 'بottle' : 'Bottle'),
                              _buildQuickAddButton(1000, _showUrdu ? 'بڑا' : 'Large'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: _showAddWaterDialog,
                              icon: const Icon(Icons.add, color: Colors.white),
                              label: Text(
                                _showUrdu ? 'حسب ضرورت مقدار' : 'Custom Amount',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _getWaterColor(),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0, delay: 200.ms),

                    const SizedBox(height: 24),

                    // Today's history
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withOpacity(0.3)
                                : _getWaterColor().withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showUrdu ? 'آج کا تاریخ' : 'Today\'s History',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_hydrationHistory.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.water_drop_outlined,
                                    size: 48,
                                    color: isDarkMode ? Colors.white54 : Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _showUrdu 
                                        ? 'آج کوئی پانی کی مقدار ریکارڈ نہیں کی گئی' 
                                        : 'No water intake recorded today',
                                    style: GoogleFonts.inter(
                                      color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _showUrdu 
                                        ? 'شروع کرنے کے لیے "پانی شامل کریں" دبائیں' 
                                        : 'Tap "Add Water" to get started',
                                    style: GoogleFonts.inter(
                                      color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _hydrationHistory.length,
                              separatorBuilder: (_, __) => const Divider(),
                              itemBuilder: (context, index) {
                                final entry = _hydrationHistory[index];
                                final timestamp = entry['timestamp'] as Timestamp?;
                                final dateTime = timestamp?.toDate();
                                final formattedTime = dateTime != null
                                    ? DateFormat('HH:mm').format(dateTime)
                                    : 'Unknown time';
                                
                                return ListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _getWaterColor().withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.local_drink,
                                      color: _getWaterColor(),
                                    ),
                                  ),
                                  title: Text(
                                    '${entry['amount']}${_showUrdu ? _getUrduNumber(entry['amount']) : ''} ml',
                                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(formattedTime),
                                      if (entry['note'] != null && entry['note'].toString().isNotEmpty)
                                        Text(
                                          entry['note'].toString(),
                                          style: GoogleFonts.inter(
                                            color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteHydrationEntry(entry['id']),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0, delay: 400.ms),

                    const SizedBox(height: 24),

                    // Tips section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isDarkMode
                                ? Colors.black.withOpacity(0.3)
                                : _getWaterColor().withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showUrdu ? 'پانی پینے کے مشورے' : 'Hydration Tips',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _showUrdu 
                                ? '• روزانہ 8 گلاس (2 لیٹر) پانی کا ہدف رکھیں\n'
                                  '• کھانے سے پہلے پانی پیں\n'
                                  '• دوبارہ استعمال ہونے والا پانی کا بُتل ساتھ رکھیں\n'
                                  '• لیموں یا ککڑی سے پانی کا ذائقہ بہتر کریں\n'
                                  '• ورزش کرتے وقت یا گرمی میں زیادہ پانی پیں'
                                : '• Aim for 8 glasses (2 liters) of water daily\n'
                                  '• Drink water before meals\n'
                                  '• Carry a reusable water bottle\n'
                                  '• Flavor water with lemon or cucumber\n'
                                  '• Drink more if you exercise or it\'s hot',
                            style: GoogleFonts.inter(
                              color: isDarkMode ? Colors.white70 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0, delay: 600.ms),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddWaterDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          _showUrdu ? 'پانی شامل کریں' : 'Add Water',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _getWaterColor(),
      ),
    );
  }

  Widget _buildQuickAddButton(int amount, String label) {
    return Column(
      children: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getWaterColor(),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${_showUrdu ? _getUrduNumber(amount) : amount}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          onPressed: () => _addWaterIntake(amount),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.white70 
                : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
  
  @override
  void dispose() {
    // Clean up controllers if needed
    super.dispose();
  }
}