// chat_screen.dart
// Chat screen for the psychiatric AI assistant

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mental_health_app/services/gemini_service.dart';
import 'package:mental_health_app/models/psych_models.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GeminiService _geminiService = GeminiService();
  
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isListening = false;
  
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    setState(() {});
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isLoading) return;

    // Add user message
    final userMessage = ChatMessage(
      role: 'user',
      text: message,
    );
    
    setState(() {
      _messages.add(userMessage);
      _messageController.clear();
      _isLoading = true;
    });

    _scrollToBottom();

    // Get AI response
    try {
      final response = await _geminiService.getSimpleResponse(message);
      
      final aiMessage = ChatMessage(
        role: 'assistant',
        text: (response != null && response['success'] == true) 
          ? response['response'] as String 
          : response?['error'] ?? 'I couldn\'t process that message. Could you try rephrasing?',
      );

      setState(() {
        _messages.add(aiMessage);
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      final errorMessage = ChatMessage(
        role: 'assistant',
        text: 'Sorry, I encountered an error. Please try again.',
      );

      setState(() {
        _messages.add(errorMessage);
        _isLoading = false;
      });
    }
  }

  void _startListening() async {
    if (!_speechEnabled) return;

    setState(() {
      _isListening = true;
    });

    await _speechToText.listen(
      onResult: (result) {
        setState(() {
          _messageController.text = result.recognizedWords;
        });
      },
    );
  }

  void _stopListening() {
    _speechToText.stop();
    setState(() {
      _isListening = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AI Midmate Assistant',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF4F46E5), // Indigo
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: _buildPsychiatricHubDrawer(),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC), // Slate 50
          ),
          child: Column(
            children: [
              // Chat messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return _buildMessageBubble(message);
                  },
                ),
              ),
              
              // Loading indicator
              if (_isLoading)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'AI Midmate is thinking...',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF4F46E5),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Input area
              _buildInputArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.role == 'user';
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: isUser ? const Color(0xFF4F46E5) : Colors.white, // Indigo for user, white for AI
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: isUser ? const Radius.circular(18) : const Radius.circular(4),
              bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(18),
            ),
            border: !isUser 
                ? Border.all(color: const Color(0xFF64748B)) // Slate border for AI messages
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: GoogleFonts.inter(
                  color: isUser ? Colors.white : Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  TimeFormatter.formatTime(message.timestamp),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isUser ? Colors.white70 : Colors.grey[500],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Voice input button
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _isListening ? const Color(0xFFFF4444) : const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              onPressed: _speechEnabled ? (_isListening ? _stopListening : _startListening) : null,
              icon: Icon(
                _isListening ? Icons.mic_off : Icons.mic,
                color: Colors.white,
                size: 20,
              ),
              tooltip: _isListening ? 'Stop Listening' : 'Voice Input',
            ),
          ),
          const SizedBox(width: 12),
          
          // Text input
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Send button
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5), // Indigo
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              onPressed: _isLoading ? null : _sendMessage,
              icon: const Icon(
                Icons.send,
                color: Colors.white,
                size: 20,
              ),
              tooltip: 'Send',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPsychiatricHubDrawer() {
    return Drawer(
      child: Container(
        color: const Color(0xFFF8FAFC), // Slate 50
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF4F46E5), // Indigo
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Psychiatric Hub',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Educational Resources',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.psychology, color: Color(0xFF4F46E5)),
              title: Text(
                'CBT Explained',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Cognitive Behavioral Therapy basics',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                // Navigate to CBT information
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_fix_high, color: Color(0xFF4F46E5)),
              title: Text(
                'Mindfulness',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Mindfulness and meditation techniques',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                // Navigate to mindfulness information
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.science, color: Color(0xFF4F46E5)),
              title: Text(
                'Cognitive Distortions',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Common thinking errors',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                // Navigate to cognitive distortions information
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.health_and_safety, color: Color(0xFF4F46E5)),
              title: Text(
                'Stress Management',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Techniques to reduce stress',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                // Navigate to stress management information
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_hospital, color: Color(0xFF4F46E5)),
              title: Text(
                'Crisis Resources',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Emergency contacts and support',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                // Navigate to crisis resources
                Navigator.pop(context);
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About AI Midmate',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your AI-powered psychiatric assistant designed to provide evidence-based support and education.',
                    style: GoogleFonts.inter(fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}