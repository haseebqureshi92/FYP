// Diagnostic test for Gemini API connectivity and model availability
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(GeminiDiagnosticApp());
}

class GeminiDiagnosticApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini API Diagnostic',
      home: GeminiDiagnosticScreen(),
    );
  }
}

class GeminiDiagnosticScreen extends StatefulWidget {
  @override
  _GeminiDiagnosticScreenState createState() => _GeminiDiagnosticScreenState();
}

class _GeminiDiagnosticScreenState extends State<GeminiDiagnosticScreen> {
  String _diagnosticResults = '';
  bool _isRunning = false;
  
  static const String apiKey = 'AIzaSyA0Kz5-N6y9kKXcAPtBNPpoUHRoV6brqS8';
  static const String baseUrl = 'https://generativelanguage.googleapis.com/v1';

  Future<void> _runFullDiagnostic() async {
    setState(() {
      _isRunning = true;
      _diagnosticResults = '🔍 Starting Gemini API Diagnostic...\n\n';
    });

    try {
      // Test 1: List available models
      await _testModelListing();
      
      // Test 2: Test specific model availability
      await _testModelAvailability();
      
      // Test 3: Test actual API call with simple prompt
      await _testActualAPICall();
      
      setState(() {
        _diagnosticResults += '\n✅ Diagnostic complete!';
      });
      
    } catch (e) {
      setState(() {
        _diagnosticResults += '\n❌ Diagnostic failed: $e';
      });
    } finally {
      setState(() {
        _isRunning = false;
      });
    }
  }

  Future<void> _testModelListing() async {
    setState(() {
      _diagnosticResults += '1️⃣ Testing model listing...\n';
    });
    
    try {
      final url = '$baseUrl/models?key=$apiKey';
      final response = await http.get(Uri.parse(url));
      
      setState(() {
        _diagnosticResults += '   Status: ${response.statusCode}\n';
        _diagnosticResults += '   Response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...\n';
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['models'] != null) {
            final modelNames = (data['models'] as List)
                .map((model) => model['name'].toString())
                .toList();
            _diagnosticResults += '   Available models: ${modelNames.take(5).join(', ')}\n';
          }
        }
        _diagnosticResults += '\n';
      });
    } catch (e) {
      setState(() {
        _diagnosticResults += '   ❌ Error: $e\n\n';
      });
    }
  }

  Future<void> _testModelAvailability() async {
    setState(() {
      _diagnosticResults += '2️⃣ Testing specific model availability...\n';
    });
    
    final modelsToTest = ['gemini-pro', 'gemini-1.5-pro', 'gemini-1.5-flash', 'gemini-ultra'];
    
    for (final model in modelsToTest) {
      try {
        final url = '$baseUrl/models/$model?key=$apiKey';
        final response = await http.get(Uri.parse(url));
        
        setState(() {
          _diagnosticResults += '   $model: ${response.statusCode == 200 ? '✅ Available' : '❌ Not available (${response.statusCode})'}\n';
        });
      } catch (e) {
        setState(() {
          _diagnosticResults += '   $model: ❌ Error ($e)\n';
        });
      }
    }
    setState(() {
      _diagnosticResults += '\n';
    });
  }

  Future<void> _testActualAPICall() async {
    setState(() {
      _diagnosticResults += '3️⃣ Testing actual API call...\n';
    });
    
    // Try with the working model first
    final workingModels = ['gemini-1.5-flash', 'gemini-1.5-pro', 'gemini-pro'];
    
    for (final model in workingModels) {
      try {
        setState(() {
          _diagnosticResults += '   Trying model: $model\n';
        });
        
        final url = '$baseUrl/models/$model:generateContent?key=$apiKey';
        final requestBody = {
          'contents': [
            {
              'parts': [
                {'text': 'Hello, this is a test. Please respond with "Test successful!"'}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 100,
          }
        };

        final response = await http.post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        );

        setState(() {
          _diagnosticResults += '   Status: ${response.statusCode}\n';
          _diagnosticResults += '   Response body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...\n';
        });

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['candidates'] != null && data['candidates'].length > 0) {
            final text = data['candidates'][0]['content']['parts'][0]['text'];
            setState(() {
              _diagnosticResults += '   ✅ SUCCESS! Response: $text\n';
              _diagnosticResults += '   Recommended model: $model\n\n';
            });
            return; // Exit early on success
          }
        }
      } catch (e) {
        setState(() {
          _diagnosticResults += '   ❌ Error with $model: $e\n';
        });
      }
    }
    
    setState(() {
      _diagnosticResults += '   ❌ All models failed\n\n';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gemini API Diagnostic Tool'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isRunning ? null : _runFullDiagnostic,
              child: _isRunning 
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text('Running Diagnostic...'),
                    ],
                  )
                : Text('Run Full Diagnostic'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Diagnostic Results:',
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
                    _diagnosticResults,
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