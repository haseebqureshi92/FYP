import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/pro_ai_service.dart';

import '../services/enhanced_ai_service.dart';
import '../theme/app_theme.dart';
import '../services/conversation_context_manager.dart';

class AIChatbotScreen extends StatefulWidget {
  const AIChatbotScreen({super.key});

  @override
  State<AIChatbotScreen> createState() => _AIChatbotScreenState();
}

class _AIChatbotScreenState extends State<AIChatbotScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;
  bool _showSuggestions = true;
  bool _showUrdu = false;
  final ConversationContextManager _contextManager = ConversationContextManager();

  @override
  void initState() {
    super.initState();
    _addBotMessage(
      "Hello! I'm your AI mental health assistant. I'm here 24/7 to provide advanced support on your wellness journey. 🤗\n\n"
      "I can help you:\n"
      "📊 Track mood patterns with advanced analytics\n"
      "📝 Journal thoughts and feelings with sentiment analysis\n"
      "🧘 Practice breathing exercises and mindfulness\n"
      "📈 View detailed progress statistics\n"
      "🤖 Get AI-powered personalized insights\n"
      "🎯 Set and track wellness goals\n"
      "🌙 Track sleep patterns\n"
      "🎧 Access meditation guides\n"
      "📚 Get mental health resources\n"
      "🧠 Analyze emotional patterns\n\n"
      "How are you feeling today?",
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addBotMessage(String message) {
    setState(() {
      _messages.add({
        'text': message,
        'isUser': false,
        'timestamp': DateTime.now(),
      });
    });
    _scrollToBottom();
  }

  void _addUserMessage(String message) async {
    setState(() {
      _messages.add({
        'text': message,
        'isUser': true,
        'timestamp': DateTime.now(),
      });
    });
    _scrollToBottom();

    // Hide suggestions after first message
    setState(() {
      _showSuggestions = false;
    });

    // Add user message to context manager
    _contextManager.addUserMessage(message);

    // Simulate bot typing
    setState(() => _isTyping = true);

    try {
      // Determine which service to use based on the message content
      String response;
      // Use ProAIService for all queries to leverage centralized context management
      response = await ProAIService.generateChatbotResponse(message);

      setState(() => _isTyping = false);
      _addBotMessage(response);
      
      // Add assistant response to context manager
      _contextManager.addAssistantMessage(response);
    } catch (e) {
      setState(() => _isTyping = false);
      String errorMessage = _showUrdu
          ? 'معذرت، مجھے آپ کا پیغام بھیجنے میں مسائل درپیش ہیں۔ براہ کرم بعد میں دوبارہ کوشش کریں۔'
          : 'Sorry, I\'m having trouble processing your message. Please try again later.';
      _addBotMessage(errorMessage);
      
      // Add error message to context manager
      _contextManager.addAssistantMessage(errorMessage);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    _addUserMessage(_messageController.text.trim());
    _messageController.clear();
  }

  void _sendSuggestion(String text) {
    _messageController.text = text;
    _sendMessage();
  }

  void _clearChat() {
    ProAIService.clearConversationHistory();
    EnhancedAIService.clearConversationHistory();
    _contextManager.clearHistory(); // Clear the centralized context
    setState(() {
      _messages.clear();
      _showSuggestions = true;
    });
    _addBotMessage(
      "Conversation reset! I've cleared our chat history. I'm here to provide advanced support on your wellness journey. 🤗\n\n"
      "How can I help you today?",
    );
  }

  void _toggleLanguage() {
    setState(() {
      _showUrdu = !_showUrdu;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color.fromARGB(255, 40, 10, 58) : const Color.fromARGB(255, 243, 223, 248),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology,
                color: AppTheme.vibrantPurple,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _showUrdu ? 'AI ذہنی صحت اسسٹنٹ' : 'AI Mental Health Assistant',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _showUrdu ? Icons.language : Icons.translate,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
            onPressed: _toggleLanguage,
            tooltip: 'Toggle language',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _clearChat,
            tooltip: 'Clear conversation',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [const Color.fromARGB(255, 40, 10, 58), Colors.grey.shade900]
                : [const Color.fromARGB(255, 243, 223, 248), Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Chat Messages
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isTyping) {
                    return _buildTypingIndicator(isDarkMode);
                  }
                  return _buildMessageBubble(_messages[index], index, isDarkMode);
                },
              ),
            ),

            // Quick Suggestions
            if (_showSuggestions)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showUrdu ? "تجاویز:" : "Quick Suggestions:",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildSuggestionChip(
                            _showUrdu ? "مجھے کیسے مدد مل سکتی ہے؟" : "How can you help me?",
                            isDarkMode),
                        _buildSuggestionChip(
                            _showUrdu ? "میں پریشان ہوں" : "I'm feeling anxious",
                            isDarkMode),
                        _buildSuggestionChip(
                            _showUrdu ? "مذاق ٹریک کریں" : "Track my mood",
                            isDarkMode),
                        _buildSuggestionChip(
                            _showUrdu ? "سانس لینے کی مشق" : "Breathing exercise",
                            isDarkMode),
                        _buildSuggestionChip(
                            _showUrdu ? "میرا مقصد دکھائیں" : "Show me my goals",
                            isDarkMode),
                        _buildSuggestionChip(
                            _showUrdu ? "میڈی ٹیشن گائیڈ" : "Meditation guide",
                            isDarkMode),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 16),

            // Input Area
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey.shade900 : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withValues(alpha: 0.3)
                        : Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: _showUrdu
                              ? 'اپنا پیغام یہاں ٹائپ کریں...'
                              : 'Type your message here...',
                          hintStyle: GoogleFonts.inter(
                            color: isDarkMode ? Colors.white54 : Colors.grey.shade400,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppTheme.vibrantPurple,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        style: GoogleFonts.inter(
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.vibrantPurple,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.vibrantPurple.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: _sendMessage,
                        icon: const Icon(Icons.send, color: Colors.white),
                        tooltip: 'Send',
                      ),
                    )
                        .animate()
                        .scale(delay: 100.ms, duration: 400.ms)
                        .fadeIn(duration: 400.ms),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
      Map<String, dynamic> message, int index, bool isDarkMode) {
    final isUser = message['isUser'] as bool;
    final text = message['text'] as String;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? (isDarkMode ? const Color.fromARGB(255, 75, 20, 105) : const Color.fromARGB(255, 179, 79, 218))
              : (isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: isUser ? const Radius.circular(18) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(18),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: isUser
                  ? Colors.white
                  : (isDarkMode ? Colors.white : Colors.black87),
              height: 1.5,
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index * 50).ms, duration: 400.ms)
        .slideX(
          begin: isUser ? 0.2 : -0.2,
          end: 0,
          delay: (index * 50).ms,
          duration: 400.ms,
        );
  }

  Widget _buildTypingIndicator(bool isDarkMode) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.zero,
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                  shape: BoxShape.circle,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scaleXY(end: 1.5, duration: 600.ms),
              const SizedBox(width: 4),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                  shape: BoxShape.circle,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scaleXY(end: 1.5, delay: 200.ms, duration: 600.ms),
              const SizedBox(width: 4),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                  shape: BoxShape.circle,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scaleXY(end: 1.5, delay: 400.ms, duration: 600.ms),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideX(begin: -0.2, end: 0, duration: 400.ms);
  }

  Widget _buildSuggestionChip(String text, bool isDarkMode) {
    return ActionChip(
      label: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      backgroundColor: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
      onPressed: () => _sendSuggestion(text),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms)
        .scale(delay: 200.ms, duration: 400.ms);
  }
}