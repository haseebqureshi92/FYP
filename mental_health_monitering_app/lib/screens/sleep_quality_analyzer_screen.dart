import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SleepQualityAnalyzerScreen extends StatelessWidget {
  const SleepQualityAnalyzerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sleep Quality Analyzer',
          style: GoogleFonts.inter(),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Sleep Quality Analyzer Features Coming Soon'),
      ),
    );
  }
}