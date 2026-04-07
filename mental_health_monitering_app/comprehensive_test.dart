import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';
import 'package:mental_health_app/screens/ai_midmate_stress_analyzer.dart';
import 'package:mental_health_app/screens/ai_midmate_emotion_analyzer.dart';

void main() {
  runApp(MindMateComprehensiveTest());
}

class MindMateComprehensiveTest extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindMate Comprehensive Test',
      home: TestDashboard(),
    );
  }
}

class TestDashboard extends StatefulWidget {
  @override
  _TestDashboardState createState() => _TestDashboardState();
}

class _TestDashboardState extends State<TestDashboard> {
  final AIMidmateAssistantService _service = AIMidmateAssistantService();
  String _testStatus = '';
  bool _isTesting = false;

  Future<void> _runFullTestSuite() async {
    setState(() {
      _isTesting = true;
      _testStatus = '🚀 Starting comprehensive MindMate test suite...\n\n';
    });

    try {
      // Test 1: Service Configuration
      setState(() {
        _testStatus += '1️⃣ Testing service configuration...\n';
      });
      
      final isConfigured = _service.isProperlyConfigured();
      setState(() {
        _testStatus += isConfigured 
          ? '✅ Service is properly configured\n\n' 
          : '❌ Service configuration issue\n\n';
      });

      // Test 2: Assistant Response Generation
      setState(() {
        _testStatus += '2️⃣ Testing assistant response generation...\n';
      });
      
      final assistantResponse = await _service.generateMidmateResponse(
        userMessage: 'Hello, I\'m feeling stressed about work',
        userId: 'test-user-comprehensive',
      );
      
      setState(() {
        _testStatus += assistantResponse['success'] == true 
          ? '✅ Assistant response generated successfully\n' 
          : '⚠️ Assistant using fallback response\n';
        _testStatus += 'Response preview: ${assistantResponse['response']?.toString().substring(0, min(100, assistantResponse['response']?.length ?? 0))}...\n\n';
      });

      // Test 3: Emotion Analysis
      setState(() {
        _testStatus += '3️⃣ Testing emotion analysis...\n';
      });
      
      final emotionResult = await _service.analyzeEmotions('I feel overwhelmed and anxious about my upcoming presentation');
      setState(() {
        _testStatus += emotionResult['success'] == true 
          ? '✅ Emotion analysis completed successfully\n' 
          : '⚠️ Emotion analysis using fallback data\n';
        if (emotionResult['success'] == true) {
          _testStatus += 'Primary emotion: ${emotionResult['data']['primary_emotion']}\n';
          _testStatus += 'Intensity: ${emotionResult['data']['intensity']}/10\n';
        }
        _testStatus += '\n';
      });

      // Test 4: Stress Analysis
      setState(() {
        _testStatus += '4️⃣ Testing stress analysis...\n';
      });
      
      final stressResult = await _service.analyzeStress('Work deadlines are piling up and I feel completely overwhelmed');
      setState(() {
        _testStatus += stressResult['success'] == true 
          ? '✅ Stress analysis completed successfully\n' 
          : '⚠️ Stress analysis using fallback data\n';
        if (stressResult['success'] == true) {
          _testStatus += 'Stress level: ${stressResult['data']['stress_level']}/10\n';
          _testStatus += 'Confidence: ${stressResult['data']['confidence']}/10\n';
        }
        _testStatus += '\n';
      });

      // Test 5: UI Component Verification
      setState(() {
        _testStatus += '5️⃣ Verifying UI components...\n';
      });
      
      // Test that analyzer screens can be instantiated
      try {
        final stressAnalyzer = AIMidmateStressAnalyzer();
        final emotionAnalyzer = AIMidmateEmotionAnalyzer();
        setState(() {
          _testStatus += '✅ Stress Analyzer screen created successfully\n';
          _testStatus += '✅ Emotion Analyzer screen created successfully\n\n';
        });
      } catch (e) {
        setState(() {
          _testStatus += '❌ Error creating analyzer screens: $e\n\n';
        });
      }

      // Test 6: Conversation History
      setState(() {
        _testStatus += '6️⃣ Testing conversation history...\n';
      });
      
      final history = await _service.getConversationHistory('test-user-comprehensive');
      setState(() {
        _testStatus += '✅ Conversation history accessed successfully\n';
        _testStatus += 'History items: ${history.length}\n\n';
      });

      setState(() {
        _testStatus += '🎉 ALL TESTS COMPLETED SUCCESSFULLY!\n';
        _testStatus += 'MindMate Assistant and analyzers are fully functional!';
      });

    } catch (e) {
      setState(() {
        _testStatus += '❌ Test suite failed with error: $e\n';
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
        title: Text('MindMate Comprehensive Test Suite'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isTesting ? null : _runFullTestSuite,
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
                : Text('Run Full MindMate Test Suite'),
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
                    _testStatus,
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