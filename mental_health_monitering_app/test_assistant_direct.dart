// Direct test of MindMate Assistant functionality
import 'package:flutter/material.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';

void main() {
  runApp(AssistantTestApp());
}

class AssistantTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindMate Assistant Test',
      home: AssistantTestScreen(),
    );
  }
}

class AssistantTestScreen extends StatefulWidget {
  @override
  _AssistantTestScreenState createState() => _AssistantTestScreenState();
}

class _AssistantTestScreenState extends State<AssistantTestScreen> {
  final AIMidmateAssistantService _service = AIMidmateAssistantService();
  String _testResults = '';
  bool _isTesting = false;

  Future<void> _testAssistantFunctionality() async {
    setState(() {
      _isTesting = true;
      _testResults = 'Starting MindMate Assistant tests...\n\n';
    });

    try {
      // Test 1: Configuration check
      setState(() {
        _testResults += '1. Checking service configuration...\n';
      });
      
      final isConfigured = _service.isProperlyConfigured();
      setState(() {
        _testResults += '   Configured: $isConfigured\n\n';
      });

      // Test 2: Basic response generation
      setState(() {
        _testResults += '2. Testing response generation...\n';
      });
      
      final response = await _service.generateMidmateResponse(
        userMessage: 'Hello, how are you today?',
        userId: 'test-user-123',
      );
      
      setState(() {
        _testResults += '   Success: ${response['success']}\n';
        _testResults += '   Response: ${response['response']?.toString().substring(0, 100)}...\n';
        _testResults += '   Confidence: ${response['confidence']}\n';
        _testResults += '   Sources: ${response['sources']}\n\n';
      });

      // Test 3: Emotion analysis
      setState(() {
        _testResults += '3. Testing emotion analysis...\n';
      });
      
      final emotionResult = await _service.analyzeEmotions('I feel happy and excited today!');
      setState(() {
        _testResults += '   Success: ${emotionResult['success']}\n';
        if (emotionResult['success'] == true) {
          _testResults += '   Primary emotion: ${emotionResult['data']['primary_emotion']}\n';
          _testResults += '   Intensity: ${emotionResult['data']['intensity']}\n';
        }
        _testResults += '\n';
      });

      // Test 4: Stress analysis
      setState(() {
        _testResults += '4. Testing stress analysis...\n';
      });
      
      final stressResult = await _service.analyzeStress('I am feeling overwhelmed with work pressure.');
      setState(() {
        _testResults += '   Success: ${stressResult['success']}\n';
        if (stressResult['success'] == true) {
          _testResults += '   Stress level: ${stressResult['data']['stress_level']}\n';
          _testResults += '   Confidence: ${stressResult['data']['confidence']}\n';
        }
        _testResults += '\n';
      });

      // Test 5: Conversation history
      setState(() {
        _testResults += '5. Testing conversation history...\n';
      });
      
      final history = await _service.getConversationHistory('test-user-123');
      setState(() {
        _testResults += '   History items: ${history.length}\n';
        if (history.isNotEmpty) {
          _testResults += '   Latest message: ${history.first['user_message']}\n';
        }
        _testResults += '\n✅ All tests completed successfully!';
      });

    } catch (e) {
      setState(() {
        _testResults += '❌ Error occurred: $e\n';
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
        title: Text('MindMate Assistant Diagnostics'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isTesting ? null : _testAssistantFunctionality,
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
                : Text('Run MindMate Assistant Tests'),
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