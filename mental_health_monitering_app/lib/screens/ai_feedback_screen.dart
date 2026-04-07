import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AIFeedbackScreen extends StatefulWidget {
  const AIFeedbackScreen({super.key});

  @override
  State<AIFeedbackScreen> createState() => _AIFeedbackScreenState();
}

class _AIFeedbackScreenState extends State<AIFeedbackScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  final TextEditingController _feedbackController = TextEditingController();
  int _rating = 0;
  String _selectedCategory = 'General';
  bool _isLoading = false;
  bool _showUrdu = false;

  final List<String> _categories = [
    'General',
    'AI Insights',
    'Recommendations',
    'Personality Analysis',
    'Model Accuracy',
    'User Experience'
  ];

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.isEmpty && _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _showUrdu 
                ? 'براہ کرم تبصرہ درج کریں یا درجہ بندی کریں' 
                : 'Please enter feedback or provide a rating',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _firestore.collection('aiFeedback').add({
        'userId': user.uid,
        'feedback': _feedbackController.text,
        'rating': _rating,
        'category': _selectedCategory,
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': DateTime.now(),
      });

      // Clear the form
      _feedbackController.clear();
      setState(() {
        _rating = 0;
        _selectedCategory = 'General';
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _showUrdu 
                ? 'آپ کا تبصرہ کامیابی سے جمع کر لیا گیا' 
                : 'Your feedback has been submitted successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _showUrdu 
                ? 'تبصرہ جمع کروانے میں ناکامی: $e' 
                : 'Failed to submit feedback: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'AI فیڈ بیک' : 'AI Feedback',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: () {
              setState(() {
                _showUrdu = !_showUrdu;
              });
            },
            tooltip: _showUrdu ? 'Show English' : 'Show Urdu',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                _showUrdu 
                    ? 'AI بصیرتیں اور تجاویز کے بارے میں آپ کی رائے' 
                    : 'Your feedback on AI insights and recommendations',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),

              // Rating Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showUrdu ? 'AI سے متعلق درجہ بندی' : 'Rate AI Experience',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _rating = index + 1;
                            });
                          },
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _rating >= index + 1
                                  ? Colors.amber
                                  : Colors.grey.shade300,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _rating >= index + 1
                                    ? Colors.amber
                                    : Colors.grey,
                              ),
                            ),
                            child: Icon(
                              Icons.star,
                              color: _rating >= index + 1
                                  ? Colors.white
                                  : Colors.transparent,
                              size: 24,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showUrdu 
                          ? '$_rating از 5 ستارے' 
                          : '$_rating out of 5 stars',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Category Selection
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showUrdu ? 'زمرہ منتخب کریں' : 'Select Category',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: _showUrdu ? 'زمرہ' : 'Category',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      items: _categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(
                            _showUrdu 
                                ? (category == 'General' ? 'عام' : 
                                   category == 'AI Insights' ? 'AI بصیرتیں' :
                                   category == 'Recommendations' ? 'تجاویز' :
                                   category == 'Personality Analysis' ? 'شخصیت کا تجزیہ' :
                                   category == 'Model Accuracy' ? 'ماڈل کی درستی' :
                                   'صارف کا تجربہ')
                                : category,
                            style: GoogleFonts.inter(),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Feedback Text
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showUrdu ? 'اپنا تبصرہ لکھیں' : 'Write your feedback',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _feedbackController,
                      maxLines: 6,
                      decoration: InputDecoration(
                        hintText: _showUrdu 
                            ? 'AI بصیرتیں کتنی مفید تھیں؟...' 
                            : 'How helpful were the AI insights?...',
                        hintStyle: GoogleFonts.inter(color: Colors.grey[500]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _showUrdu ? 'جمع کروایا جا رہا ہے...' : 'Submitting...',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          _showUrdu ? 'تبصرہ جمع کروائیں' : 'Submit Feedback',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 24),

              // Feedback Guidelines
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
                      _showUrdu ? 'تبصرہ دینے کی ہدایات' : 'Feedback Guidelines',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showUrdu 
                          ? '• AI کی تجزیات کی درستگی کے بارے میں اپنی رائے دیں\n• تجاویز کی مفیدیت کا جائزہ لیں\n• AI ماڈل کی کارکردگی کا تجزیہ کریں\n• کوئی تجاویز یا بہتری کے لیے کہیں' 
                          : '• Share your thoughts on AI insights accuracy\n• Rate the helpfulness of recommendations\n• Assess AI model performance\n• Suggest improvements',
                      style: GoogleFonts.inter(
                        fontSize: 14,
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
}