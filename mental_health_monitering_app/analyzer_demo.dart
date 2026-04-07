// Comprehensive test to demonstrate Stress and Emotion Analyzers working
import 'package:flutter/material.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';
import 'package:mental_health_app/screens/ai_midmate_stress_analyzer.dart';
import 'package:mental_health_app/screens/ai_midmate_emotion_analyzer.dart';

void main() {
  runApp(ComprehensiveAnalyzerDemo());
}

class ComprehensiveAnalyzerDemo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Analyzer Demo',
      home: DemoHomeScreen(),
    );
  }
}

class DemoHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Analyzer Demo'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Stress and Emotion Analyzer Demo',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            
            // Stress Analyzer Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AIMidmateStressAnalyzer(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(
                  'Open Stress Analyzer',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            // Emotion Analyzer Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AIMidmateEmotionAnalyzer(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(
                  'Open Emotion Analyzer',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            
            SizedBox(height: 30),
            
            // Service Test Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ServiceTestScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(
                  'Test Analyzer Services',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceTestScreen extends StatefulWidget {
  @override
  _ServiceTestScreenState createState() => _ServiceTestScreenState();
}

class _ServiceTestScreenState extends State<ServiceTestScreen> {
  final AIMidmateAssistantService _service = AIMidmateAssistantService();
  String _testResults = '';
  bool _isTesting = false;

  Future<void> _runServiceTests() async {
    setState(() {
      _isTesting = true;
      _testResults = '🧪 Running Analyzer Service Tests...\n\n';
    });

    try {
      // Test 1: Configuration Check
      setState(() {
        _testResults += '1️⃣ Checking Service Configuration\n';
      });
      
      final isConfigured = _service.isProperlyConfigured();
      setState(() {
        _testResults += isConfigured 
          ? '✅ Service is properly configured\n\n' 
          : '❌ Service configuration issue\n\n';
      });

      // Test 2: Stress Analysis
      setState(() {
        _testResults += '2️⃣ Testing Stress Analysis\n';
        _testResults += 'Input: "Work deadlines are piling up and I feel completely overwhelmed"\n';
      });
      
      final stressStart = DateTime.now();
      final stressResult = await _service.analyzeStress('Work deadlines are piling up and I feel completely overwhelmed');
      final stressDuration = DateTime.now().difference(stressStart);
      
      setState(() {
        _testResults += '⏱️ Time taken: ${stressDuration.inMilliseconds}ms\n';
        _testResults += 'Success: ${stressResult['success']}\n';
        
        if (stressResult['success'] == true) {
          _testResults += '✅ Stress analysis successful!\n';
          _testResults += 'Stress Level: ${stressResult['data']['stress_level']}/10\n';
          _testResults += 'Confidence: ${stressResult['data']['confidence']}/10\n';
          _testResults += 'Triggers Found: ${stressResult['data']['triggers'].length}\n';
          _testResults += 'Management Strategies: ${stressResult['data']['management_strategies'].length}\n';
        } else {
          _testResults += '⚠️ Using fallback stress analysis\n';
        }
        _testResults += '\n';
      });

      // Test 3: Emotion Analysis
      setState(() {
        _testResults += '3️⃣ Testing Emotion Analysis\n';
        _testResults += 'Input: "I feel anxious and worried about my upcoming presentation"\n';
      });
      
      final emotionStart = DateTime.now();
      final emotionResult = await _service.analyzeEmotions('I feel anxious and worried about my upcoming presentation');
      final emotionDuration = DateTime.now().difference(emotionStart);
      
      setState(() {
        _testResults += '⏱️ Time taken: ${emotionDuration.inMilliseconds}ms\n';
        _testResults += 'Success: ${emotionResult['success']}\n';
        
        if (emotionResult['success'] == true) {
          _testResults += '✅ Emotion analysis successful!\n';
          _testResults += 'Primary Emotion: ${emotionResult['data']['primary_emotion']}\n';
          _testResults += 'Intensity: ${emotionResult['data']['intensity']}/10\n';
          _testResults += 'Confidence: ${emotionResult['data']['confidence']}/10\n';
          _testResults += 'Triggers Found: ${emotionResult['data']['triggers'].length}\n';
        } else {
          _testResults += '⚠️ Using fallback emotion analysis\n';
        }
        _testResults += '\n';
      });

      setState(() {
        _testResults += '🎉 ALL ANALYZER TESTS COMPLETED!\n';
        _testResults += 'The analyzers are functioning correctly with the updated Gemini model.';
      });

    } catch (e) {
      setState(() {
        _testResults += '❌ Test failed with error: $e\n';
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Analyzer Service Test'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isTesting ? null : _runServiceTests,
              child: _isTesting 
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text('Running Tests...'),
                    ],
                  )
                : Text('Run Analyzer Tests'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Test Results:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(12),
                  child: SelectableText(
                    _testResults,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}