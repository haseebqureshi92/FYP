import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SocialConnectionAnalyzerScreen extends StatelessWidget {
  const SocialConnectionAnalyzerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Social Connection Analyzer',
          style: GoogleFonts.inter(),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Social Connection Analyzer Features Coming Soon'),
      ),
    );
  }
}