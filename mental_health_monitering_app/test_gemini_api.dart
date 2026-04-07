// Test file to verify Gemini API connectivity
import 'package:flutter/material.dart';
import 'package:mental_health_app/services/gemini_service.dart';
import 'package:mental_health_app/config/api_keys.dart';

void main() {
  runApp(TestApp());
}

class TestApp extends StatelessWidget {
  const TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: GeminiTestScreen(),
    );
  }
}

class GeminiTestScreen extends StatefulWidget {
  const GeminiTestScreen({super.key});

  @override
  _GeminiTestScreenState createState() => _GeminiTestScreenState();
}

class _GeminiTestScreenState extends State<GeminiTestScreen> {
  final GeminiService _geminiService = GeminiService();
  String _result = '';
  bool _isLoading = false;

  Future<void> _testGeminiConnection() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing Gemini API connection...\n';
    });

    try {
      // Check if API is configured
      bool isConfigured = _geminiService.isProperlyConfigured();
      setState(() {
        _result += 'API Configured: $isConfigured\n';
        _result += 'API Key: ${ApiKeys.geminiKey.substring(0, 10)}...\n\n';
      });

      if (!isConfigured) {
        setState(() {
          _result += '❌ API not properly configured!\n';
          _isLoading = false;
        });
        return;
      }

      // Test simple response
      setState(() {
        _result += 'Sending test request...\n';
      });

      final response = await _geminiService.getSimpleResponse('Hello, this is a test message. Please respond with a short greeting.');
      
      setState(() {
        _result += 'Response received: ${response != null}\n';
        if (response != null) {
          _result += 'Success: ${response['success']}\n';
          if (response['success'] == true) {
            _result += '✅ Gemini API is working!\n';
            _result += 'Response: ${response['response']}\n';
          } else {
            _result += '❌ Gemini API failed!\n';
            _result += 'Error: ${response['error']}\n';
          }
        } else {
          _result += '❌ No response received\n';
        }
      });
    } catch (e) {
      setState(() {
        _result += '❌ Exception occurred: $e\n';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gemini API Test')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _testGeminiConnection,
              child: _isLoading 
                ? const SizedBox(
                    width: 20, 
                    height: 20, 
                    child: CircularProgressIndicator(strokeWidth: 2)
                  )
                : const Text('Test Gemini API'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Test Results:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  _result,
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}