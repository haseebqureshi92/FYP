import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../utils/error_handler.dart';

class MoodTrackingScreen extends StatefulWidget {
  const MoodTrackingScreen({super.key});

  @override
  State<MoodTrackingScreen> createState() => _MoodTrackingScreenState();
}

class _MoodTrackingScreenState extends State<MoodTrackingScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  // Mood selection variables
  int _selectedMood = 3; // Default to neutral (3 out of 5)
  final List<String> _selectedEmotions = [];
  final List<String> _selectedActivities = [];
  final List<String> _selectedTriggers = [];
  String _notes = '';
  XFile? _selectedImage;
  late TextEditingController _notesController;
  
  // Mood options with emojis, colors, and values
  final List<Map<String, dynamic>> _moodOptions = [
    {
      'name': 'Very Happy',
      'emoji': '😄',
      'color': 'green',
      'value': 5,
      'description': 'Feeling extremely positive and joyful'
    },
    {
      'name': 'Happy',
      'emoji': '😊',
      'color': 'lightGreen',
      'value': 4,
      'description': 'Feeling good and content'
    },
    {
      'name': 'Neutral',
      'emoji': '😐',
      'color': 'purple',
      'value': 3,
      'description': 'Feeling balanced and calm'
    },
    {
      'name': 'Sad',
      'emoji': '😔',
      'color': 'blue',
      'value': 2,
      'description': 'Feeling down or melancholic'
    },
    {
      'name': 'Very Sad',
      'emoji': '😢',
      'color': 'darkBlue',
      'value': 1,
      'description': 'Feeling deeply upset or distressed'
    },
  ];

  final List<Map<String, dynamic>> _emotions = [
    {'name': 'Anxious', 'icon': Icons.psychology, 'color': Colors.purple},
    {'name': 'Stressed', 'icon': Icons.warning, 'color': Colors.orange},
    {'name': 'Calm', 'icon': Icons.spa, 'color': Colors.teal},
    {'name': 'Energetic', 'icon': Icons.bolt, 'color': Colors.amber},
    {'name': 'Tired', 'icon': Icons.bedtime, 'color': Colors.indigo},
    {'name': 'Grateful', 'icon': Icons.favorite, 'color': Colors.pink},
    {'name': 'Lonely', 'icon': Icons.person_outline, 'color': Colors.grey},
    {'name': 'Excited', 'icon': Icons.celebration, 'color': Colors.deepOrange},
    {'name': 'Angry', 'icon': Icons.flash_on, 'color': Colors.red},
    {'name': 'Peaceful', 'icon': Icons.self_improvement, 'color': Colors.blue},
  ];

  final List<Map<String, dynamic>> _activities = [
    {'name': 'Exercise', 'icon': Icons.fitness_center},
    {'name': 'Work', 'icon': Icons.work},
    {'name': 'Socializing', 'icon': Icons.people},
    {'name': 'Prayer/Salah', 'icon': Icons.mosque},
    {'name': 'Quran Reading', 'icon': Icons.menu_book},
    {'name': 'Dhikr/Tasbih', 'icon': Icons.stars},
    {'name': 'Nature', 'icon': Icons.park},
    {'name': 'Learning', 'icon': Icons.school},
    {'name': 'Cooking', 'icon': Icons.restaurant},
    {'name': 'Sleep', 'icon': Icons.bedtime},
  ];

  final List<Map<String, dynamic>> _triggers = [
    {'name': 'Work Stress', 'icon': Icons.business_center},
    {'name': 'Relationship', 'icon': Icons.favorite_border},
    {'name': 'Health', 'icon': Icons.health_and_safety},
    {'name': 'Finance', 'icon': Icons.account_balance_wallet},
    {'name': 'Family', 'icon': Icons.family_restroom},
    {'name': 'Sleep Issues', 'icon': Icons.nights_stay},
    {'name': 'Social Media', 'icon': Icons.phone_android},
    {'name': 'Weather', 'icon': Icons.wb_sunny},
  ];

  bool _isSaving = false;
  List<Map<String, dynamic>> _moodHistory = [];

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: _notes);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoodHistory();
    });
  }

  Future<void> _loadMoodHistory() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('moodEntries')
            .orderBy('timestamp', descending: true)
            .limit(30) // Load last 30 days
            .get();

        setState(() {
          _moodHistory = snapshot.docs.map((doc) {
            final data = doc.data();
            int moodValue = 3; // Default value
            
            // First, try to get the 'value' field as an integer
            if (data.containsKey('value')) {
              final valueField = data['value'];
              if (valueField is int) {
                moodValue = valueField;
              } else if (valueField is num) {
                moodValue = valueField.toInt();
              } else if (valueField is String) {
                // Handle case where value is stored as string
                final parsedValue = int.tryParse(valueField);
                if (parsedValue != null) {
                  moodValue = parsedValue;
                }
              }
            }
            
            // If no value field or invalid value, try to map from mood string
            if (moodValue == 3) { // Default value
              dynamic moodDynamic = data['mood'];
              String? moodString;
              
              if (moodDynamic is String) {
                moodString = moodDynamic;
              } else if (moodDynamic is int) {
                // If mood is stored as integer, find corresponding string
                final matchedOption = _moodOptions.firstWhere(
                  (option) => option['value'] == moodDynamic,
                  orElse: () => _moodOptions[2], // Default to neutral
                );
                moodString = matchedOption['name'] as String;
                moodValue = moodDynamic;
              } else {
                moodString = moodDynamic?.toString();
              }
              
              if (moodString != null) {
                final matchedOption = _moodOptions.firstWhere(
                  (option) => option['name'] == moodString,
                  orElse: () => _moodOptions[2], // Default to neutral
                );
                moodValue = matchedOption['value'] as int;
              }
            }
            
            return {
              'id': doc.id,
              'mood': (data['mood'] is String) ? data['mood'] as String : (data['mood']?.toString() ?? 'Unknown'),
              'value': moodValue,
              'emoji': (data['emoji'] is String) ? data['emoji'] as String : (data['emoji']?.toString() ?? '😐'),
              'color': (data['color'] is String) ? data['color'] as String : (data['color']?.toString() ?? 'purple'),
              'notes': (data['notes'] is String) ? data['notes'] as String : (data['notes']?.toString() ?? ''),
              'timestamp': _getSafeTimestamp(data['timestamp']),
              'emotions': (data['emotions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
              'activities': (data['activities'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
              'triggers': (data['triggers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
            };
          }).toList();
        });
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context, showSnackBar: false); // Don't show snackbar for background loading
    }
  }

  /// Safely extracts a mood value from dynamic data, handling various types
  int _getSafeMoodValue(dynamic moodValue) {
    if (moodValue is int) {
      return moodValue;
    } else if (moodValue is num) {
      return moodValue.toInt();
    } else if (moodValue is String) {
      // Try to parse string to integer
      final parsedValue = int.tryParse(moodValue);
      return parsedValue ?? 3; // Default to neutral if parsing fails
    }
    return 3; // Default to neutral
  }

  /// Safely extracts a timestamp from dynamic data, handling various types
  DateTime _getSafeTimestamp(dynamic timestampData) {
    if (timestampData is Timestamp) {
      return timestampData.toDate();
    } else if (timestampData is DateTime) {
      return timestampData;
    } else {
      return DateTime.now(); // Default to current time if parsing fails
    }
  }

  Future<void> _logMood() async {
    print('Mood Tracking: Starting mood logging process');
    
    if (_selectedMood == 0) {
      _showError('Please select a mood before logging');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final user = _auth.currentUser;
      print('Mood Tracking: Current user: ${user?.email}, UID: ${user?.uid}');
      
      if (user != null) {
        String? imageUrl;
        if (_selectedImage != null) {
          print('Mood Tracking: Uploading image...');
          imageUrl = await _uploadImage();
          print('Mood Tracking: Image uploaded: $imageUrl');
        }

        final moodData = {
          'mood': _moodOptions[_selectedMood - 1]['name'],
          'value': _selectedMood,
          'emoji': _moodOptions[_selectedMood - 1]['emoji'],
          'color': _moodOptions[_selectedMood - 1]['color'],
          'emotions': _selectedEmotions,
          'activities': _selectedActivities,
          'triggers': _selectedTriggers,
          'notes': _notes.trim(),
          'imageUrl': imageUrl ?? '',
          'timestamp': FieldValue.serverTimestamp(),
          'userId': user.uid,
        };
        
        print('Mood Tracking: Saving mood data: ${moodData['mood']}');
        
        final docRef = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('moodEntries')
            .add(moodData);
        
        print('Mood Tracking: Successfully saved with doc ID: ${docRef.id}');

        // Clear the selection after successful logging
        setState(() {
          _selectedMood = 3;
          _selectedEmotions.clear();
          _selectedActivities.clear();
          _selectedTriggers.clear();
          _notes = '';
          _selectedImage = null;
        });
        _notesController.clear();

        _showSuccess('Mood logged successfully!');
        _loadMoodHistory(); // Refresh the history
      } else {
        print('Mood Tracking: ERROR - No authenticated user found');
        _showError('You must be logged in to save mood entries');
      }
    } catch (e, stackTrace) {
      print('Mood Tracking: ERROR saving mood entry: $e');
      print('Mood Tracking: Stack trace: $stackTrace');
      ErrorHandler.handleError(e, stackTrace, context, customMessage: 'Failed to log your mood. Error: $e');
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return null;
    
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final fileName = 'mood_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('mood_images/${user.uid}/$fileName');
      // For web compatibility, read bytes and use putData
      final bytes = await _selectedImage!.readAsBytes();
      await ref.putData(bytes);
      return await ref.getDownloadURL();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context, showSnackBar: false); // Don't show snackbar for background operation
      return null;
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    
    if (picked != null) {
      setState(() {
        _selectedImage = picked;
      });
    }
  }

  Color _getMoodColor(String? colorName) {
    switch (colorName) {
      case 'green':
        return Colors.green;
      case 'lightGreen':
        return Colors.lightGreen;
      case 'purple':
        return Colors.purple;
      case 'blue':
        return Colors.blue;
      case 'darkBlue':
        return Colors.blue.shade800;
      default:
        return Colors.purple;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Track Your Mood',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDarkMode ? Colors.white : Colors.black87,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [const Color.fromARGB(255, 40, 10, 58), Colors.grey.shade900]
                : [const Color.fromARGB(255, 243, 223, 248), Colors.white],
          ),
        ),
        child: _isSaving
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current mood selection section
                    Text(
                      'How are you feeling today? 😊',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select your current mood to track your emotional state',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Mood selection grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: _moodOptions.length,
                      itemBuilder: (context, index) {
                        final mood = _moodOptions[index];
                        final isSelected = _selectedMood == mood['value'];
                        
                        return GestureDetector(
                          onTap: () => setState(() => _selectedMood = mood['value']),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? _getMoodColor(mood['color']).withValues(alpha: 0.1)
                                  : isDarkMode ? Colors.grey.shade800 : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected 
                                    ? _getMoodColor(mood['color'])
                                    : isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isDarkMode 
                                      ? Colors.black.withValues(alpha: 0.3)
                                      : Colors.grey.withValues(alpha: 0.1),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  mood['emoji'],
                                  style: const TextStyle(fontSize: 32),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  mood['name'],
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected 
                                        ? _getMoodColor(mood['color'])
                                        : isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Mood slider (alternative input method)
                    AppTheme.buildVibrantCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mood Intensity Scale',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Low',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                'Neutral',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                'High',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _selectedMood.toDouble(),
                            min: 1,
                            max: 5,
                            divisions: 4,
                            activeColor: _getMoodColor(_moodOptions[_selectedMood - 1]['color']),
                            inactiveColor: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            label: _selectedMood.toString(),
                            onChanged: (value) {
                              setState(() {
                                _selectedMood = value.toInt();
                              });
                            },
                          ),
                          Text(
                            'Current Value: $_selectedMood/5',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _getMoodColor(_moodOptions[_selectedMood - 1]['color']),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Emotions
                    Text(
                      'What emotions are you experiencing?',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 600.ms),
                    const SizedBox(height: 12),
                    
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _emotions.map((emotion) {
                        final isSelected = _selectedEmotions.contains(emotion['name']);
                        return FilterChip(
                          selected: isSelected,
                          label: Text(emotion['name'] as String),
                          avatar: Icon(
                            emotion['icon'] as IconData,
                            size: 18,
                            color: isSelected ? Colors.white : (emotion['color'] as Color),
                          ),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedEmotions.add(emotion['name'] as String);
                              } else {
                                _selectedEmotions.remove(emotion['name']);
                              }
                            });
                          },
                          selectedColor: emotion['color'] as Color,
                          checkmarkColor: Colors.white,
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.white : (isDarkMode ? Colors.white : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms),

                    const SizedBox(height: 24),

                    // Activities
                    Text(
                      'What have you been doing?',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 500.ms, duration: 600.ms),
                    const SizedBox(height: 12),
                    
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _activities.map((activity) {
                        final isSelected = _selectedActivities.contains(activity['name']);
                        return FilterChip(
                          selected: isSelected,
                          label: Text(activity['name'] as String),
                          avatar: Icon(
                            activity['icon'] as IconData,
                            size: 18,
                            color: isSelected ? Colors.white : AppTheme.vibrantTeal,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedActivities.add(activity['name'] as String);
                              } else {
                                _selectedActivities.remove(activity['name']);
                              }
                            });
                          },
                          selectedColor: AppTheme.vibrantTeal,
                          checkmarkColor: Colors.white,
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.white : (isDarkMode ? Colors.white : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    )
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms),

                    const SizedBox(height: 24),

                    // Triggers
                    Text(
                      'Any triggers or stressors?',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 700.ms, duration: 600.ms),
                    const SizedBox(height: 12),
                    
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _triggers.map((trigger) {
                        final isSelected = _selectedTriggers.contains(trigger['name']);
                        return FilterChip(
                          selected: isSelected,
                          label: Text(trigger['name'] as String),
                          avatar: Icon(
                            trigger['icon'] as IconData,
                            size: 18,
                            color: isSelected ? Colors.white : AppTheme.vibrantOrange,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedTriggers.add(trigger['name'] as String);
                              } else {
                                _selectedTriggers.remove(trigger['name']);
                              }
                            });
                          },
                          selectedColor: AppTheme.vibrantOrange,
                          checkmarkColor: Colors.white,
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.white : (isDarkMode ? Colors.white : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    )
                        .animate()
                        .fadeIn(delay: 800.ms, duration: 600.ms),

                    const SizedBox(height: 24),

                    // Notes section
                    Text(
                      'Additional Notes (Optional)',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      onChanged: (value) {
                        setState(() {
                          _notes = value;
                        });
                        _notesController.value = TextEditingValue(
                          text: _notes,
                          selection: TextSelection.fromPosition(
                            TextPosition(offset: _notes.length),
                          ),
                        );
                      },
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'How are you feeling? What\'s on your mind?',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDarkMode ? Colors.grey.shade700 : const Color.fromARGB(255, 203, 137, 213)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDarkMode ? AppTheme.vibrantPurple : AppTheme.vibrantPurple, width: 2),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Image Attachment
                    if (_selectedImage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: FutureBuilder<Uint8List>(
                                future: _selectedImage!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    return Image.memory(
                                      snapshot.data!,
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    );
                                  } else {
                                    return const Center(child: CircularProgressIndicator());
                                  }
                                },
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: () => setState(() => _selectedImage = null),
                                icon: const Icon(Icons.close),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .scale(duration: 400.ms),

                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.add_photo_alternate),
                      label: Text(
                        _selectedImage == null ? 'Add Photo (Optional)' : 'Change Photo',
                        style: GoogleFonts.inter(),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        side: BorderSide(color: isDarkMode ? const Color.fromARGB(255, 0, 167, 128) : const Color.fromARGB(255, 0, 167, 128)),
                        foregroundColor: isDarkMode ? AppTheme.vibrantTeal : AppTheme.vibrantTeal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 1100.ms, duration: 600.ms),

                    const SizedBox(height: 24),

                    // Log mood button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _logMood,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.vibrantPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSaving
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Saving...'),
                                ],
                              )
                            : Text(
                                'Log Mood',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Recent mood history
                    if (_moodHistory.isNotEmpty) ...[
                      Text(
                        'Recent Mood History',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Mood history list
                      ..._moodHistory.take(5).map((entry) {
                        final timestampData = entry['timestamp'];
                        final timestamp = timestampData != null
                            ? (timestampData is Timestamp
                                ? timestampData.toDate()
                                : timestampData is DateTime
                                    ? timestampData
                                    : DateTime.now())
                            : DateTime.now();
                        final date = DateFormat('MMM dd, yyyy').format(timestamp);
                        final time = DateFormat('h:mm a').format(timestamp);
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: isDarkMode
                                    ? Colors.black.withValues(alpha: 0.3)
                                    : Colors.grey.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: _getMoodColor(entry['color'] as String? ?? 'purple').withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(25),
                                        border: Border.all(
                                          color: _getMoodColor(entry['color'] as String? ?? 'purple'),
                                          width: 1,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          entry['emoji'] as String? ?? '😐',
                                          style: const TextStyle(fontSize: 24),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry['mood'] as String? ?? 'Unknown',
                                            style: GoogleFonts.inter(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: _getMoodColor(entry['color'] as String? ?? 'purple'),
                                            ),
                                          ),
                                          Text(
                                            '$date at $time',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${(entry['value'] ?? 3).toString()}/5',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: _getMoodColor(entry['color'] as String? ?? 'purple'),
                                      ),
                                    ),
                                  ],
                                ),
                                if ((entry['notes'] ?? '').isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    entry['notes'] as String? ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                                if ((entry['emotions'] as List).isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 4,
                                    children: (entry['emotions'] as List)
                                        .map((emotion) => Chip(
                                              label: Text(
                                                emotion.toString(),
                                                style: GoogleFonts.inter(fontSize: 10),
                                              ),
                                              backgroundColor: const Color.fromARGB(255, 243, 223, 248),
                                              padding: EdgeInsets.zero,
                                              visualDensity: VisualDensity.compact,
                                            )).toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ],

                    // Mood trend visualization
                    if (_moodHistory.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Mood Trend',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : AppTheme.vibrantPurple,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: isDarkMode
                                  ? Colors.black.withValues(alpha: 0.3)
                                  : Colors.grey.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 1,
                              verticalInterval: 1,
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (_moodHistory.length > value.toInt()) {
                                      final index = _moodHistory.length - 1 - value.toInt();
                                      if (index >= 0 && index < _moodHistory.length) {
                                        final timestampData = _moodHistory[index]['timestamp'];
                                        final timestamp = timestampData is Timestamp 
                                            ? timestampData.toDate() 
                                            : timestampData is DateTime 
                                                ? timestampData 
                                                : DateTime.now();
                                        final date = timestamp;
                                        return SideTitleWidget(
                                          axisSide: meta.axisSide,
                                          child: Text(
                                            DateFormat('MM/dd').format(date),
                                            style: GoogleFonts.inter(
                                              fontSize: 8,
                                              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                    return SideTitleWidget(
                                      axisSide: meta.axisSide,
                                      child: const Text(''),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return SideTitleWidget(
                                      axisSide: meta.axisSide,
                                      child: Text(
                                        value.toInt().toString(),
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                        ),
                                      ),
                                    );
                                  },
                                  interval: 1,
                                ),
                              ),
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border.all(color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                            ),
                            minX: 0,
                            maxX: _moodHistory.length.toDouble() - 1,
                            minY: 0,
                            maxY: 5,
                            lineBarsData: [
                              LineChartBarData(
                                spots: List.generate(
                                  _moodHistory.length,
                                  (index) => FlSpot(
                                    index.toDouble(),
                                    _getSafeMoodValue(_moodHistory[_moodHistory.length - 1 - index]['value']).toDouble(),
                                  ),
                                ),
                                isCurved: true,
                                color: AppTheme.vibrantPurple,
                                barWidth: 2,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(
                                  show: true,
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppTheme.vibrantPurple.withValues(alpha: 0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}