// Test to verify Stress and Emotion Analyzers are working
import 'package:flutter/material.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';

void main() {
  runApp(AnalyzerTestApp());
}

class AnalyzerTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Analyzer Test',
      home: AnalyzerTestScreen(),
    );
  }
}

class AnalyzerTestScreen extends StatefulWidget {
  @override
  _AnalyzerTestScreenState createState() => _AnalyzerTestScreenState();
}

class _AnalyzerTestScreenState extends State<AnalyzerTestScreen> {
  final AIMidmateAssistantService _service = AIMidmateAssistantService();
  String _testResults = '';
  bool _isTesting = false;

  Future<void> _testAnalyzers() async {
    setState(() {
      _isTesting = true;
      _testResults = 'Testing Stress and Emotion Analyzers...\n\n';
    });

    try {
      // Test Stress Analysis
      setState(() {
        _testResults += '1. Testing Stress Analysis...\n';
        _testResults += '   Input: "I am feeling overwhelmed with work deadlines"\n';
      });
      
      final stressResult = await _service.analyzeStress('I am feeling overwhelmed with work deadlines');
      
      setState(() {
        _testResults += '   Success: ${stressResult['success']}\n';
        if (stressResult['success'] == true) {
          _testResults += '   ✅ Stress analysis successful!\n';
          _testResults += '   Stress level: ${stressResult['data']['stress_level']}\n';
          _testResults += '   Confidence: ${stressResult['data']['confidence']}\n';
          _testResults += '   Triggers: ${stressResult['data']['triggers'].length} found\n';
        } else {
          _testResults += '   ⚠️ Using fallback stress analysis\n';
        }
        _testResults += '\n';
      });

      // Test Emotion Analysis
      setState(() {
        _testResults += '2. Testing Emotion Analysis...\n';
        _testResults += '   Input: "I feel anxious and worried about my presentation tomorrow"\n';
      });
      
      final emotionResult = await _service.analyzeEmotions('I feel anxious and worried about my presentation tomorrow');
      
      setState(() {
        _testResults += '   Success: ${emotionResult['success']}\n';
        if (emotionResult['success'] == true) {
          _testResults += '   ✅ Emotion analysis successful!\n';
          _testResults += '   Primary emotion: ${emotionResult['data']['primary_emotion']}\n';
          _testResults += '   Intensity: ${emotionResult['data']['intensity']}\n';
          _testResults += '   Triggers: ${emotionResult['data']['triggers'].length} found\n';
        } else {
          _testResults += '   ⚠️ Using fallback emotion analysis\n';
        }
        _testResults += '\n';
      });

      setState(() {
        _testResults += '🎉 Analyzer tests completed!\n';
        _testResults += 'If you see ✅ marks above, the analyzers are working properly.';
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
        title: Text('Analyzer Test'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isTesting ? null : _testAnalyzers,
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
                      Text('Testing...'),
                    ],
                  )
                : Text('Test Analyzers'),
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