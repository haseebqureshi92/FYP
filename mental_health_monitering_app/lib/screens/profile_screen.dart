import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  String? _email;
  String? _photoUrl;
  XFile? _newImage;
  bool _isLoading = true;
  bool _isSaving = false;
  
  // Stats
  int _totalMoodEntries = 0;
  int _journalEntries = 0;
  int _assessmentsCompleted = 0;
  int _currentStreak = 0;
  double _averageMood = 0.0;
  List<String> _achievements = [];
  
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _loadUserProfile();
    _loadUserStats();
    _animationController.forward();
  }

  Future<void> _loadUserStats() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Load mood entries
      final moodSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('moodEntries')
          .get();
      
      _totalMoodEntries = moodSnapshot.docs.length;
      
      if (moodSnapshot.docs.isNotEmpty) {
        final moods = moodSnapshot.docs.map((doc) {
          final moodValue = doc.data()['mood'];
          if (moodValue is int) return moodValue;
          if (moodValue is String) {
            // Convert string mood to integer
            final normalized = moodValue.toLowerCase().trim();
            switch (normalized) {
              case 'very sad':
              case 'verysad':
                return 1;
              case 'sad':
                return 2;
              case 'neutral':
              case 'average':
                return 3;
              case 'happy':
                return 4;
              case 'very happy':
              case 'veryhappy':
                return 5;
              default:
                // Try to parse as a number if it's a numeric string
                final parsed = int.tryParse(normalized);
                return parsed ?? 3; // Default to neutral
            }
          }
          if (moodValue is num) return moodValue.toInt();
          return 3; // Default to neutral
        }).toList();
        _averageMood = moods.reduce((a, b) => a + b) / moods.length;
      }

      // Journal entries are not loaded since journal feature is removed
      _journalEntries = 0;

      // Load assessments
      final assessmentSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('assessments')
          .get();
      _assessmentsCompleted = assessmentSnapshot.docs.length;

      // Calculate streak
      _currentStreak = await _calculateStreak(user.uid);
      
      // Calculate achievements
      _achievements = _calculateAchievements();

      setState(() {});
    } catch (e) {
      // Stats loading failed, continue anyway
    }
  }

  Future<int> _calculateStreak(String userId) async {
    try {
      final moodDocs = await _firestore
          .collection('users')
          .doc(userId)
          .collection('moodEntries')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      if (moodDocs.docs.isEmpty) return 0;

      int streak = 0;
      DateTime? lastDate;
      
      for (var doc in moodDocs.docs) {
        final timestamp = doc.data()['timestamp'] as Timestamp?;
        if (timestamp == null) continue;
        
        final date = timestamp.toDate();
        final dateOnly = DateTime(date.year, date.month, date.day);
        
        if (lastDate == null) {
          lastDate = dateOnly;
          streak = 1;
        } else {
          final diff = lastDate.difference(dateOnly).inDays;
          if (diff == 1) {
            streak++;
            lastDate = dateOnly;
          } else if (diff > 1) {
            break;
          }
        }
      }
      
      return streak;
    } catch (e) {
      return 0;
    }
  }

  List<String> _calculateAchievements() {
    List<String> achievements = [];
    
    if (_currentStreak >= 7) achievements.add('Week Warrior');
    if (_currentStreak >= 30) achievements.add('Monthly Master');
    if (_totalMoodEntries >= 10) achievements.add('Mood Tracker');
    if (_totalMoodEntries >= 50) achievements.add('Mood Expert');
    if (_assessmentsCompleted >= 3) achievements.add('Self-Aware');
    if (_currentStreak >= 14) achievements.add('Consistency Champion');
    if (_totalMoodEntries >= 100) achievements.add('Mood Master');
    if (_averageMood >= 4.0) achievements.add('Happiness Hero');
    
    return achievements;
  }

  Future<void> _loadUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        _nameController.text = userDoc['name'] ?? '';
        _phoneController.text = userDoc['phone'] ?? '';
        _bioController.text = userDoc['bio'] ?? '';
        _photoUrl = userDoc['photoUrl'];
      } else {
        // Create user document if it doesn't exist
        await _firestore.collection('users').doc(user.uid).set({
          'name': '',
          'email': user.email,
          'phone': '',
          'bio': '',
          'photoUrl': '',
          'createdAt': DateTime.now(),
          'updatedAt': DateTime.now(),
        });
      }

      setState(() {
        _email = user.email;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _email = user.email;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    
    if (picked != null) {
      setState(() {
        _newImage = picked;
      });
    }
  }

  Future<String> _uploadImage(XFile imageFile) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final ref = _storage.ref().child('profile_images/${user.uid}.jpg');
    final bytes = await imageFile.readAsBytes();
    await ref.putData(bytes);
    return await ref.getDownloadURL();
  }

  Future<void> _saveProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      String? photoUrl = _photoUrl;
      
      // Upload new image if selected
      if (_newImage != null) {
        photoUrl = await _uploadImage(_newImage!);
      }

      // Update user document
      await _firestore.collection('users').doc(user.uid).set({
        'name': _nameController.text.trim(),
        'email': _email,
        'phone': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
        'photoUrl': photoUrl ?? '',
        'updatedAt': DateTime.now(),
      }, SetOptions(merge: true));

      setState(() {
        _photoUrl = photoUrl;
        _newImage = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        // Return result to indicate profile was updated
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _auth.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'My Profile',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal.shade50,
              Colors.cyan.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Profile Picture with Animation
              Stack(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Colors.teal.shade400, Colors.cyan.shade400],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.withValues(alpha: 0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: FutureBuilder<Uint8List>(
                        future: _newImage!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return CircleAvatar(
                              radius: 70,
                              backgroundColor: Colors.white,
                              backgroundImage: MemoryImage(snapshot.data!),
                            );
                          } else {
                            return const CircleAvatar(
                              radius: 70,
                              backgroundColor: Colors.grey,
                              child: Icon(Icons.person, size: 50, color: Colors.white),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.teal.shade400, Colors.cyan.shade400],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        onPressed: _pickImage,
                      ),
                    ),
                  ),
                ],
              )
                  .animate()
                  .scale(delay: 100.ms, duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 600.ms),
              
              const SizedBox(height: 16),
              
              // User Name
              Text(
                _nameController.text.isEmpty ? 'Your Name' : _nameController.text,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 600.ms)
                  .slideY(begin: -0.2, end: 0),
              
              const SizedBox(height: 4),
              
              Text(
                _email ?? '',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              )
                  .animate()
                  .fadeIn(delay: 250.ms, duration: 600.ms),
              
              const SizedBox(height: 24),
              
              // Stats Cards
              Text(
                'Your Wellness Journey 📊',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 600.ms),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Mood Entries',
                      _totalMoodEntries.toString(),
                      Icons.mood,
                      Colors.blue,
                      0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Streak',
                      '$_currentStreak days',
                      Icons.local_fire_department,
                      Colors.orange,
                      1,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Journal',
                      _journalEntries.toString(),
                      Icons.book,
                      Colors.purple,
                      2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Assessments',
                      _assessmentsCompleted.toString(),
                      Icons.assignment_turned_in,
                      Colors.green,
                      3,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Average Mood Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.teal.shade400, Colors.cyan.shade400],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircularPercentIndicator(
                      radius: 40,
                      lineWidth: 8,
                      percent: _averageMood / 5.0,
                      center: Text(
                        _averageMood.toStringAsFixed(1),
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      progressColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Average Mood',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getMoodDescription(_averageMood),
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 600.ms)
                  .slideY(begin: 0.2, end: 0),
              
              const SizedBox(height: 24),
              
              // Achievements
              if (_achievements.isNotEmpty)
                Text(
                  'Achievements 🏆',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms),
              
              if (_achievements.isNotEmpty)
                const SizedBox(height: 12),
              
              if (_achievements.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _achievements.map((achievement) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber.shade400, Colors.orange.shade400],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.emoji_events, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            achievement,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 600.ms),
              
              if (_achievements.isNotEmpty)
                const SizedBox(height: 24),
              
              // Edit Profile Section
              Text(
                'Edit Profile ✏️',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              )
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 600.ms),
              
              const SizedBox(height: 16),

            // Email (read-only)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.email_outlined, color: Colors.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _email ?? 'Not set',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Name Field
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline, color: Colors.teal),
                hintText: 'Enter your full name',
              ),
            ),
            const SizedBox(height: 20),

            // Phone Field
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined, color: Colors.teal),
                hintText: 'Enter your phone number',
              ),
            ),
            const SizedBox(height: 20),

            // Bio Field
            TextField(
              controller: _bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Bio',
                prefixIcon: Icon(Icons.description_outlined, color: Colors.teal),
                hintText: 'Tell us about yourself',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 30),

            // Save Button
            _isSaving
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Changes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
            const SizedBox(height: 16),

            // Logout Button
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            // Developer Credit
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.teal.shade400,
                    Colors.cyan.shade400,
                    Colors.blue.shade400,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.code,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Developed by',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Haseeb Ahmad Qureshi',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Final Year AI Engineering Project',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: (400 + index * 50).ms, duration: 600.ms)
        .scale(delay: (400 + index * 50).ms, duration: 400.ms);
  }

  String _getMoodDescription(double mood) {
    if (mood >= 4.5) return 'Excellent! 😄';
    if (mood >= 3.5) return 'Good 😊';
    if (mood >= 2.5) return 'Okay 😐';
    if (mood >= 1.5) return 'Not Great 🙁';
    return 'Needs Attention 😢';
  }
}
