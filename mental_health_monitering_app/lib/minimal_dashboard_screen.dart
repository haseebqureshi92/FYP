import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class MinimalDashboardScreen extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final bool isDarkMode;

  const MinimalDashboardScreen({
    super.key,
    this.toggleTheme,
    this.isDarkMode = false,
  });

  @override
  State<MinimalDashboardScreen> createState() => _MinimalDashboardScreenState();
}

class _MinimalDashboardScreenState extends State<MinimalDashboardScreen> {
  int _currentIndex = 0;
  bool _showUrdu = false;

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  void _toggleLanguage() {
    setState(() {
      _showUrdu = !_showUrdu;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'مائنڈ میٹ ڈیش بورڈ' : 'MindMate Dashboard',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: _toggleLanguage,
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: _signOut,
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: AppTheme.errorColor),
                    const SizedBox(width: 8),
                    Text(
                      _showUrdu ? 'لاگ آؤٹ' : 'Logout',
                      style: const TextStyle(color: AppTheme.errorColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.psychology,
              size: 80,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 24),
            Text(
              _showUrdu ? 'خوش آمدید!' : 'Welcome!',
              style: GoogleFonts.inter(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _showUrdu 
                  ? 'آپ کا ذہنی صحت مانیٹر' 
                  : 'Your Mental Health Monitor',
              style: GoogleFonts.inter(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            AppTheme.buildModernButton(
              onPressed: () {
                // Placeholder for mood tracking
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _showUrdu 
                          ? 'مزاج ٹریکنگ جلد دستیاب ہوگی' 
                          : 'Mood tracking coming soon',
                    ),
                  ),
                );
              },
              text: _showUrdu ? 'مزاج ٹریک کریں' : 'Track Mood',
              icon: Icons.mood,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: _showUrdu ? 'ہوم' : 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.psychology),
            label: _showUrdu ? 'ذہنی صحت' : 'Wellness',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat),
            label: _showUrdu ? 'چیٹ' : 'Chat',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: _showUrdu ? 'ترتیبات' : 'Settings',
          ),
        ],
      ),
    );
  }
}