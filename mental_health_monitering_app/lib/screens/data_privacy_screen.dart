import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class DataPrivacyScreen extends StatefulWidget {
  const DataPrivacyScreen({super.key});

  @override
  State<DataPrivacyScreen> createState() => _DataPrivacyScreenState();
}

class _DataPrivacyScreenState extends State<DataPrivacyScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        title: Text(
          'Data Privacy',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Privacy Matters',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.headlineMedium?.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Learn how we protect and handle your mental health data',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 32),
              
              // Privacy Policy Section
              _buildPrivacySection(
                icon: Icons.lock,
                title: 'Data Encryption',
                content: 'All your mental health data is encrypted both in transit and at rest. '
                    'We use industry-standard encryption protocols to ensure your data remains private and secure.',
              ),
              const SizedBox(height: 16),
              
              _buildPrivacySection(
                icon: Icons.privacy_tip,
                title: 'Data Ownership',
                content: 'You own your data. We never sell, rent, or share your personal information '
                    'with third parties for commercial purposes. Your data is used solely to provide '
                    'you with mental health insights and support.',
              ),
              const SizedBox(height: 16),
              
              _buildPrivacySection(
                icon: Icons.visibility_off,
                title: 'Anonymous Analytics',
                content: 'We may collect anonymous, aggregated data for research purposes to improve '
                    'our services. This data does not contain personally identifiable information '
                    'and cannot be traced back to you.',
              ),
              const SizedBox(height: 16),
              
              _buildPrivacySection(
                icon: Icons.cloud,
                title: 'Cloud Security',
                content: 'Your data is stored securely in compliance with international security '
                    'standards. We regularly audit our systems to ensure the highest level of '
                    'security and protection.',
              ),
              const SizedBox(height: 16),
              
              _buildPrivacySection(
                icon: Icons.delete,
                title: 'Data Deletion',
                content: 'You can request deletion of your data at any time. When you delete your '
                    'account, all your personal data will be permanently removed from our systems '
                    'within 30 days.',
              ),
              const SizedBox(height: 16),
              
              _buildPrivacySection(
                icon: Icons.share,
                title: 'Data Sharing',
                content: 'We never share your personal mental health data with anyone without '
                    'your explicit consent. You have full control over what data you choose to '
                    'share, if any.',
              ),
              const SizedBox(height: 16),
              
              _buildPrivacySection(
                icon: Icons.info,
                title: 'Your Rights',
                content: 'You have the right to access, modify, or delete your data at any time. '
                    'You can also request a copy of all your data in a portable format.',
              ),
              const SizedBox(height: 32),
              
              // Data Control Options
              Text(
                'Your Data Controls',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.headlineSmall?.color,
                ),
              ),
              const SizedBox(height: 16),
              
              _buildControlOption(
                icon: Icons.visibility,
                title: 'View My Data',
                description: 'See all the data we have collected about you',
                onTap: () {},
              ),
              const SizedBox(height: 12),
              
              
              
              _buildControlOption(
                icon: Icons.delete_forever,
                title: 'Delete My Account',
                description: 'Permanently delete your account and all associated data',
                onTap: () {
                  _showDeleteAccountDialog();
                },
                isDangerous: true,
              ),
              const SizedBox(height: 32),
              
              // Information Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need Help?',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Contact our privacy team at privacy@mindmate.com for any questions '
                      'about how we handle your data.',
                      style: GoogleFonts.inter(
                        color: Colors.blue.shade700,
                        height: 1.5,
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

  Widget _buildPrivacySection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlOption({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
    bool isDangerous = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDangerous ? Colors.red.shade200 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDangerous 
                    ? Colors.red.shade50 
                    : AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isDangerous ? Colors.red : AppTheme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDangerous 
                          ? Colors.red 
                          : Theme.of(context).textTheme.titleMedium?.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Account',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete your account? This action is permanent and cannot be undone. '
          'All your data will be permanently removed from our servers.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: AppTheme.primaryColor),
            ),
          ),
          TextButton(
            onPressed: () {
              // Actually delete account would go here
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion request submitted. Contact support for assistance.'),
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.inter(),
            ),
          ),
        ],
      ),
    );
  }
}