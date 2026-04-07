import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


// Class to hold BMI record data
class BMIRecord {
  final double bmi;
  final String category;
  final DateTime timestamp;
  
  BMIRecord({
    required this.bmi,
    required this.category,
    required this.timestamp,
  });
}

class BMICalculatorScreen extends StatefulWidget {
  final bool isDarkMode;
  final bool showUrdu;

  const BMICalculatorScreen({
    super.key,
    this.isDarkMode = false,
    this.showUrdu = false,
  });

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _bmiResult = '';
  String _bmiCategory = '';
  String _bmiDescription = '';
  double _bmiValue = 0.0;
  bool _showUrdu = false;
  
  // Additional health metrics
  double _bmrValue = 0.0;
  double _idealWeightMin = 0.0;
  double _idealWeightMax = 0.0;
  double _bodyFatPercentage = 0.0;
  String _gender = 'male'; // Default gender
  int _age = 25; // Default age
  
  // BMI history data
  List<BMIRecord> _bmiHistory = [];
  bool _isLoadingHistory = false;

  @override
  void initState() {
    super.initState();
    _showUrdu = widget.showUrdu;
    _loadBMIHistory();
  }
  
  // Load BMI history from Firestore
  Future<void> _loadBMIHistory() async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    setState(() {
      _isLoadingHistory = true;
    });
    
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bmiRecords')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();
          
      _bmiHistory = snapshot.docs.map((doc) {
        return BMIRecord(
          bmi: doc['bmi'],
          category: doc['category'],
          timestamp: (doc['timestamp'] as Timestamp).toDate(),
        );
      }).toList();
      
      // Reverse to show oldest first for chart
      _bmiHistory = _bmiHistory.reversed.toList();
    } catch (e) {
      debugPrint('Error loading BMI history: $e');
    } finally {
      setState(() {
        _isLoadingHistory = false;
      });
    }
  }

  void _toggleLanguage() {
    setState(() {
      _showUrdu = !_showUrdu;
    });
  }
  
  void _showAdditionalHealthMetrics() {
    // Calculate additional metrics
    _calculateAdditionalMetrics();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(
          _showUrdu ? 'صحت کے اضافی میٹرکس' : 'Additional Health Metrics',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMetricCard(
                _showUrdu ? 'BMR (میٹابولزم کی شرح)' : 'BMR (Basal Metabolic Rate)',
                '${_bmrValue.toStringAsFixed(0)} ${_showUrdu ? 'کیلوریز فی دن' : 'calories/day'}',
                Icons.local_fire_department,
                Colors.orange,
              ),
              const SizedBox(height: 12),
              _buildMetricCard(
                _showUrdu ? 'م ideal وزن کی حد' : 'Ideal Weight Range',
                '${_idealWeightMin.toStringAsFixed(1)} - ${_idealWeightMax.toStringAsFixed(1)} kg',
                Icons.scale,
                Colors.blue,
              ),
              const SizedBox(height: 12),
              _buildMetricCard(
                _showUrdu ? 'جسم کی چربی کا تناسب' : 'Body Fat Percentage',
                '${_bodyFatPercentage.toStringAsFixed(1)}%',
                Icons.monitor_weight,
                Colors.green,
              ),
              const SizedBox(height: 16),
              Text(
                _showUrdu ? 'صحت کے مشورے:' : 'Health Recommendations:',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              ..._getHealthRecommendations().map((rec) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.fiber_manual_record, size: 8, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec,
                        style: GoogleFonts.inter(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'بند کریں' : 'Close'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _calculateAdditionalMetrics() {
    final heightInMeters = double.tryParse(_heightController.text.trim()) ?? 0.0;
    final weight = double.tryParse(_weightController.text.trim()) ?? 0.0;
    
    if (heightInMeters <= 0 || weight <= 0) return;
    
    // Calculate BMR (Basal Metabolic Rate) using Mifflin-St Jeor Equation
    if (_gender == 'male') {
      _bmrValue = (10 * weight) + (6.25 * heightInMeters) - (5 * _age) + 5;
    } else {
      _bmrValue = (10 * weight) + (6.25 * heightInMeters) - (5 * _age) - 161;
    }
    
    // Calculate ideal weight range (BMI 18.5 - 24.9)
    final minHeight = 18.5 * (heightInMeters / 100) * (heightInMeters / 100);
    final maxHeight = 24.9 * (heightInMeters / 100) * (heightInMeters / 100);
    _idealWeightMin = minHeight;
    _idealWeightMax = maxHeight;
    
    // Estimate body fat percentage (simple estimation)
    if (_gender == 'male') {
      _bodyFatPercentage = (1.20 * _bmiValue) + (0.23 * _age) - 16.2;
    } else {
      _bodyFatPercentage = (1.20 * _bmiValue) + (0.23 * _age) - 5.4;
    }
    
    // Ensure body fat percentage is positive
    if (_bodyFatPercentage < 0) _bodyFatPercentage = 10.0;
  }
  
  List<String> _getHealthRecommendations() {
    List<String> recommendations = [];
    
    if (_bmiValue < 18.5) {
      recommendations.add(_showUrdu 
          ? 'کم وزن کے لیے: پروٹین اور کیلوری سے بھرپور کھانے کھائیں'
          : 'For underweight: Eat protein and calorie-rich foods');
      recommendations.add(_showUrdu 
          ? 'روزانہ 5-6 چھوٹے کھانے کھائیں'
          : 'Eat 5-6 small meals daily');
      recommendations.add(_showUrdu 
          ? 'وزن اٹھانے کی مشقیں کریں'
          : 'Perform strength training exercises');
    } else if (_bmiValue >= 18.5 && _bmiValue < 25) {
      recommendations.add(_showUrdu 
          ? 'صحت مند وزن کو برقرار رکھنے کے لیے متوازن خوراک کھائیں'
          : 'Maintain balanced diet for healthy weight');
      recommendations.add(_showUrdu 
          ? 'ہفتے میں کم از کم 150 منٹ ایروبک مشق کریں'
          : 'Exercise at least 150 minutes aerobic activity per week');
      recommendations.add(_showUrdu 
          ? 'کم سے کم 8 glasses پانی روزانہ پیئیں'
          : 'Drink at least 8 glasses of water daily');
    } else if (_bmiValue >= 25 && _bmiValue < 30) {
      recommendations.add(_showUrdu 
          ? 'وزن کم کرنے کے لیے کیلوری کی کمی کریں'
          : 'Reduce calories to lose weight');
      recommendations.add(_showUrdu 
          ? 'ہر دن 30 منٹ کی مشق کریں'
          : 'Exercise 30 minutes daily');
      recommendations.add(_showUrdu 
          ? 'صحت مند کھانے کھائیں اور عملداری کریں'
          : 'Eat healthy foods and stay active');
    } else {
      recommendations.add(_showUrdu 
          ? 'وزن کم کرنے کے لیے ماہر کی مشاورت کریں'
          : 'Consult expert for weight loss');
      recommendations.add(_showUrdu 
          ? 'ڈاکٹر کی نگرانی میں وزن کم کریں'
          : 'Lose weight under doctor supervision');
      recommendations.add(_showUrdu 
          ? 'صحت مند کھانے اور مشق کا معمول بنائیں'
          : 'Establish healthy eating and exercise routine');
    }
    
    return recommendations;
  }

  void _calculateBMI() {
    final heightText = _heightController.text.trim();
    final weightText = _weightController.text.trim();

    if (heightText.isEmpty || weightText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'برائے کرم قد اور وزن دونوں درج کریں'
              : 'Please enter both height and weight'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final height = double.parse(heightText);
      final weight = double.parse(weightText);

      if (height <= 0 || weight <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_showUrdu
                ? 'برائے کرم درست م-positive اقدار درج کریں'
                : 'Please enter valid positive values'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // BMI formula: weight (kg) / [height (m)]²
      _bmiValue = weight / ((height / 100) * (height / 100));

      setState(() {
        _bmiResult = _bmiValue.toStringAsFixed(1);

        if (_bmiValue < 18.5) {
          _bmiCategory = _showUrdu ? "وزن کم" : "Underweight";
          _bmiDescription = _showUrdu
              ? "آپ کا وزن موزوں سے کم ہے۔ وزن میں اضافہ کے لیے غذائیت کے مشورے حاصل کریں۔"
              : "You're underweight. Consider consulting a nutritionist for weight gain advice.";
        } else if (_bmiValue < 25) {
          _bmiCategory = _showUrdu ? "وزن متناسب" : "Normal";
          _bmiDescription = _showUrdu
              ? "آپ کا وزن موزوں حدود کے اندر ہے۔ اسے برقرار رکھنے کے لیے متوازن غذا کھائیں۔"
              : "You're at a healthy weight. Maintain it with a balanced diet.";
        } else if (_bmiValue < 30) {
          _bmiCategory = _showUrdu ? "وزن زیادہ" : "Overweight";
          _bmiDescription = _showUrdu
              ? "آپ وزن میں زیادہ ہیں۔ وزن کم کرنے کے لیے غذائیت کے مشورے حاصل کریں۔"
              : "You're overweight. Consider consulting a nutritionist for weight loss advice.";
        } else {
          _bmiCategory = _showUrdu ? "شدید وزن زیادہ" : "Obese";
          _bmiDescription = _showUrdu
              ? "آپ شدید وزن میں زیادہ ہیں۔ وزن کم کرنے کے لیے فوری طبی توجہ ضروری ہے۔"
              : "You're obese. Immediate medical attention for weight loss is recommended.";
        }
      });

      // Save BMI data to Firebase
      _saveBMIData(_bmiValue, _bmiCategory);
      
      // Reload history to include the new record
      _loadBMIHistory();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showUrdu
              ? 'برائے کرم درست اعداد درج کریں'
              : 'Please enter valid numbers'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getBMIColor() {
    if (_bmiValue < 18.5) return Colors.blue;
    if (_bmiValue < 25) return Colors.green;
    if (_bmiValue < 30) return Colors.orange;
    return Colors.red;
  }

  Future<void> _saveBMIData(double bmiValue, String category) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).collection('bmiRecords').add({
        'bmi': bmiValue,
        'category': category,
        'height': double.tryParse(_heightController.text.trim()),
        'weight': double.tryParse(_weightController.text.trim()),
        'age': _age,
        'gender': _gender,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Silently ignore errors for now
    }
  }

  void _showPersonalizedPlan() {
    String planType;
    String planTitle;
    List<Map<String, String>> weeklyMeals;
    List<String> tips;

    if (_bmiValue < 18.5) {
      // Underweight - Weight gain plan
      planType = _showUrdu ? "وزن میں اضافہ کا منصوبہ" : "Weight Gain Plan";
      planTitle = _showUrdu ? "ہفتہ وار کھانے کا منصوبہ (وزن میں اضافہ)" : "Weekly Meal Plan (Weight Gain)";
      
      weeklyMeals = [
        {
          'day': _showUrdu ? 'پیر' : 'Monday',
          'meal': _showUrdu
              ? 'آلو کے ساتھ انڈے کا اوملٹ، دودھ، اور میوے'
              : 'Omelette with potatoes, milk, and nuts'
        },
        {
          'day': _showUrdu ? 'منگل' : 'Tuesday',
          'meal': _showUrdu
              ? 'چکن بریسٹ، بھونے ہوئے چاول، اور آوکادو'
              : 'Chicken breast, fried rice, and avocado'
        },
        {
          'day': _showUrdu ? 'بدھ' : 'Wednesday',
          'meal': _showUrdu
              ? 'سمن، کینوا، اور میوے'
              : 'Salmon, quinoa, and nuts'
        },
        {
          'day': _showUrdu ? 'جمعرات' : 'Thursday',
          'meal': _showUrdu
              ? 'لیں بیف برجر، سویا مٹ، اور بادام'
              : 'Lean beef burger, soy milk, and almonds'
        },
        {
          'day': _showUrdu ? 'جمعہ' : 'Friday',
          'meal': _showUrdu
              ? 'پینک کی گائے کی برف، سیون مٹ، اور کشمش'
              : 'Pink cow meat, skim milk, and raisins'
        },
        {
          'day': _showUrdu ? 'ہفتہ' : 'Saturday',
          'meal': _showUrdu
              ? 'مچھلی کی کاری، بھونا چاول، اور گجر کا رس'
              : 'Fish curry, fried rice, and carrot juice'
        },
        {
          'day': _showUrdu ? 'اتوار' : 'Sunday',
          'meal': _showUrdu
              ? 'ڈال، چکن، اور میوے'
              : 'Dal, chicken, and nuts'
        },
      ];

      tips = _showUrdu
          ? [
              '• روزانہ 6-7 وقفے کھائیں',
              '• کیلوریز میں اضافہ کریں',
              '• پروٹین، کاربوہائیڈریٹس، اور صحت مند چربیاں شامل کریں',
              '• میوے اور باداموں کا استعمال کریں'
            ]
          : [
              '• Eat 6-7 meals per day',
              '• Increase caloric intake',
              '• Include proteins, carbohydrates, and healthy fats',
              '• Consume nuts and dried fruits'
            ];
    } else if (_bmiValue < 25) {
      // Normal weight - Maintenance plan
      planType = _showUrdu ? "وزن کے برقرار رکھنے کا منصوبہ" : "Weight Maintenance Plan";
      planTitle = _showUrdu ? "ہفتہ وار کھانے کا منصوبہ (وزن کے برقرار رکھنا)" : "Weekly Meal Plan (Weight Maintenance)";
      
      weeklyMeals = [
        {
          'day': _showUrdu ? 'پیر' : 'Monday',
          'meal': _showUrdu
              ? 'آٹے کی روٹی، سبزیوں کا سلاد، اور دہی'
              : 'Whole wheat bread, vegetable salad, and yogurt'
        },
        {
          'day': _showUrdu ? 'منگل' : 'Tuesday',
          'meal': _showUrdu
              ? 'چکن بریسٹ، بھونے ہوئے چاول، اور سبزیوں کا سلاد'
              : 'Grilled chicken breast, brown rice, and green salad'
        },
        {
          'day': _showUrdu ? 'بدھ' : 'Wednesday',
          'meal': _showUrdu
              ? 'سمن، کینوا، اور سبزیوں کا سلاد'
              : 'Salmon, quinoa, and mixed vegetables'
        },
        {
          'day': _showUrdu ? 'جمعرات' : 'Thursday',
          'meal': _showUrdu
              ? 'دال، بھونا چاول، اور سبزیوں کا سلاد'
              : 'Lentils, brown rice, and vegetable salad'
        },
        {
          'day': _showUrdu ? 'جمعہ' : 'Friday',
          'meal': _showUrdu
              ? 'ٹوفو سٹر فرائی، سویا بین، اور سبزیوں کا سلاد'
              : 'Tofu stir fry, soy beans, and vegetable salad'
        },
        {
          'day': _showUrdu ? 'ہفتہ' : 'Saturday',
          'meal': _showUrdu
              ? 'ترکی بریسٹ، سویا مٹ، اور فل'
              : 'Turkey breast, skim milk, and fruits'
        },
        {
          'day': _showUrdu ? 'اتوار' : 'Sunday',
          'meal': _showUrdu
              ? 'لیں بیف، سبزیوں کا سلاد، اور یونانی دہی'
              : 'Lean beef, vegetable salad, and Greek yogurt'
        },
      ];

      tips = _showUrdu
          ? [
              '• روزانہ 3 وقفے کھائیں',
              '• متوازن آہار برقرار رکھیں',
              '• فائبر سے بھرپور کھانے کھائیں',
              '• پانی کی کافی مقدار پیئے'
            ]
          : [
              '• Eat 3 balanced meals per day',
              '• Maintain a balanced diet',
              '• Eat fiber-rich foods',
              '• Drink plenty of water'
            ];
    } else {
      // Overweight/Obese - Weight loss plan
      planType = _showUrdu ? "وزن کم کرنے کا منصوبہ" : "Weight Loss Plan";
      planTitle = _showUrdu ? "ہفتہ وار کھانے کا منصوبہ (وزن کم کرنا)" : "Weekly Meal Plan (Weight Loss)";
      
      weeklyMeals = [
        {
          'day': _showUrdu ? 'پیر' : 'Monday',
          'meal': _showUrdu
              ? 'آٹے کی روٹی، سبزیوں کا سلاد، اور دہی'
              : 'Whole wheat bread, vegetable salad, and yogurt'
        },
        {
          'day': _showUrdu ? 'منگل' : 'Tuesday',
          'meal': _showUrdu
              ? 'چکن بریسٹ، کینوا، اور سبزیوں کا سلاد'
              : 'Grilled chicken breast, quinoa, and green salad'
        },
        {
          'day': _showUrdu ? 'بدھ' : 'Wednesday',
          'meal': _showUrdu
              ? 'سمن، سبزیوں کا سلاد، اور سویا مٹ'
              : 'Salmon, vegetable salad, and skim milk'
        },
        {
          'day': _showUrdu ? 'جمعرات' : 'Thursday',
          'meal': _showUrdu
              ? 'دال، سبزیوں کا سلاد، اور یونانی دہی'
              : 'Lentils, vegetable salad, and Greek yogurt'
        },
        {
          'day': _showUrdu ? 'جمعہ' : 'Friday',
          'meal': _showUrdu
              ? 'ٹوفو سٹر فرائی، سبزیوں کا سلاد، اور سویا مٹ'
              : 'Tofu stir fry, vegetable salad, and skim milk'
        },
        {
          'day': _showUrdu ? 'ہفتہ' : 'Saturday',
          'meal': _showUrdu
              ? 'ترکی بریسٹ، سبزیوں کا سلاد، اور فل'
              : 'Turkey breast, vegetable salad, and fruits'
        },
        {
          'day': _showUrdu ? 'اتوار' : 'Sunday',
          'meal': _showUrdu
              ? 'لیں بیف، سبزیوں کا سلاد، اور سویا مٹ'
              : 'Lean beef, vegetable salad, and skim milk'
        },
      ];

      tips = _showUrdu
          ? [
              '• روزانہ 3 وقفے کھائیں',
              '• کیلوریز میں کمی کریں',
              '• پروسیس شدہ کھانے سے گریز کریں',
              '• فائبر سے بھرپور کھانے کھائیں'
            ]
          : [
              '• Eat 3 meals per day',
              '• Reduce caloric intake',
              '• Avoid processed foods',
              '• Eat fiber-rich foods'
            ];
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _showUrdu ? 'کھانے کا منصوبہ' : 'Meal Planning',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                planTitle,
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                planType,
                style: GoogleFonts.inter(fontSize: 14, color: _getBMIColor()),
              ),
              const SizedBox(height: 16),
              ...weeklyMeals
                  .map((meal) => _buildMealPlanItem(meal['day']!, meal['meal']!))
                  ,
              const SizedBox(height: 16),
              Text(
                _showUrdu ? 'تجاویز:' : 'Tips:',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...tips.map((tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      tip,
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_showUrdu ? 'بند کریں' : 'Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_showUrdu
                      ? 'کھانے کا منصوبہ آپ کے کیلنڈر میں محفوظ ہو گیا!'
                      : 'Meal plan saved to your calendar!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(_showUrdu ? 'منصوبہ محفوظ کریں' : 'Save Plan'),
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlanItem(String day, String meal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            day,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              meal,
              style: GoogleFonts.inter(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUrdu ? 'وزن کیلکولیٹر' : 'BMI Calculator',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_showUrdu ? Icons.language : Icons.translate),
            onPressed: _toggleLanguage,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gender and Age inputs
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: InputDecoration(
                        labelText: _showUrdu ? 'صنف' : 'Gender',
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'male',
                          child: Text(_showUrdu ? 'مرد' : 'Male'),
                        ),
                        DropdownMenuItem(
                          value: 'female',
                          child: Text(_showUrdu ? 'عورت' : 'Female'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _gender = value;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(text: _age.toString()),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _showUrdu ? 'عمر' : 'Age',
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        final parsed = int.tryParse(value);
                        if (parsed != null) {
                          setState(() {
                            _age = parsed;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Height and Weight inputs
              TextField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _showUrdu ? 'قد (سینٹی میٹر میں)' : 'Height (in centimeters)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _showUrdu ? 'وزن (کلوگرام میں)' : 'Weight (in kilograms)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Calculate button
              ElevatedButton(
                onPressed: _calculateBMI,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  _showUrdu ? 'وزن کیلکولیشن کریں' : 'Calculate BMI',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),

              // Results section
              if (_bmiResult.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _getBMIColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _getBMIColor(), width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _showUrdu ? 'اشاریہ' : 'INDEX',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _getBMIColor(),
                        ),
                      ),
                      Text(
                        'BMI: $_bmiResult',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: _getBMIColor(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _bmiCategory,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _getBMIColor(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _bmiDescription,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: _getBMIColor(),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms).scale(delay: 300.ms),
                
                const SizedBox(height: 16),
                
                // Additional metrics button
                ElevatedButton(
                  onPressed: _showAdditionalHealthMetrics,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _showUrdu ? 'صحت کے اضافی میٹرکس' : 'Additional Health Metrics',
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Personalized plan button
                ElevatedButton(
                  onPressed: _showPersonalizedPlan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getBMIColor(),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _showUrdu ? 'ذاتی کھانے کا منصوبہ دیکھیں' : 'View Personalized Plan',
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // BMI History Chart
                if (_bmiHistory.isNotEmpty && !_isLoadingHistory)
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showUrdu ? 'BMI کی تاریخ' : 'BMI History',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _bmiHistory.length,
                              itemBuilder: (context, index) {
                                final record = _bmiHistory[index];
                                final dateStr = '${record.timestamp.day}/${record.timestamp.month}';
                                
                                return Container(
                                  width: 60,
                                  margin: const EdgeInsets.only(right: 8),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Container(
                                          alignment: Alignment.bottomCenter,
                                          child: Container(
                                            width: 30,
                                            height: (record.bmi - 15) * 4, // Scale the BMI to fit in container
                                            color: _getBMIColor().withOpacity(0.6),
                                          ),
                                        ),
                                      ),
                                      const Spacer(flex: 1),
                                      Text(
                                        record.bmi.toStringAsFixed(1),
                                        style: GoogleFonts.inter(fontSize: 10),
                                        textAlign: TextAlign.center,
                                      ),
                                      Text(
                                        dateStr,
                                        style: GoogleFonts.inter(fontSize: 10),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                
                if (_isLoadingHistory)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}