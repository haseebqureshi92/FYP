// Simple test to verify MindMate Assistant with updated Gemini model
import 'package:flutter/material.dart';
import 'package:mental_health_app/services/ai_midmate_assistant_service.dart';

void main() {
  runApp(SimpleAssistantTest());
}

class SimpleAssistantTest extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Assistant Test',
      home: TestScreen(),
    );
  }
}

class TestScreen extends StatefulWidget {
  @override
  _TestScreenState createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final AIMidmateAssistantService _service = AIMidmateAssistantService();
  String _testResult = '';
  bool _isTesting = false;

  Future<void> _testAssistant() async {
    setState(() {
      _isTesting = true;
      _testResult = 'Testing MindMate Assistant with updated Gemini model...\n\n';
    });

    try {
      // Test configuration
      setState(() {
        _testResult += '1. Checking service configuration...\n';
      });
      
      final isConfigured = _service.isProperlyConfigured();
      setState(() {
        _testResult += '   Configured: $isConfigured\n\n';
      });

      if (!isConfigured) {
        setState(() {
          _testResult += '❌ Service not properly configured!\n';
        });
        return;
      }

      // Test simple response
      setState(() {
        _testResult += '2. Testing response generation...\n';
        _testResult += '   Sending: "Hello, how are you today?"\n';
      });
      
      final startTime = DateTime.now();
      final response = await _service.generateMidmateResponse(
        userMessage: 'Hello, how are you today?',
        userId: 'simple-test-user',
      );
      final endTime = DateTime.now();
      
      final duration = endTime.difference(startTime);
      
      setState(() {
        _testResult += '   Time taken: ${duration.inMilliseconds}ms\n';
        _testResult += '   Success: ${response['success']}\n';
        if (response['success'] == true) {
          _testResult += '   ✅ Response generated successfully!\n';
          _testResult += '   Response preview: ${response['response']?.toString().substring(0, 150)}...\n';
        } else {
          _testResult += '   ❌ Response failed!\n';
          _testResult += '   Error: ${response['error']}\n';
        }
        _testResult += '\n';
      });

      // Test emotion analysis
      setState(() {
        _testResult += '3. Testing emotion analysis...\n';
      });
      
      final emotionResult = await _service.analyzeEmotions('I feel happy and excited today!');
      setState(() {
        _testResult += '   Success: ${emotionResult['success']}\n';
        if (emotionResult['success'] == true) {
          _testResult += '   ✅ Emotion analysis successful!\n';
          _testResult += '   Primary emotion: ${emotionResult['data']['primary_emotion']}\n';
        } else {
          _testResult += '   ⚠️ Using fallback emotion analysis\n';
        }
        _testResult += '\n';
      });

      setState(() {
        _testResult += '🎉 Test completed!\n';
        _testResult += 'If you see ✅ marks above, the assistant is working properly.';
      });

    } catch (e) {
      setState(() {
        _testResult += '❌ Test failed with error: $e\n';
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
        title: Text('Simple Assistant Test'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isTesting ? null : _testAssistant,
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
                : Text('Test Assistant'),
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
                    _testResult,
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