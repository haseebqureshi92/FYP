
/// A centralized conversation context manager that maintains conversation history
/// across different AI services to ensure consistent context awareness
class ConversationContextManager {
  static final ConversationContextManager _instance = ConversationContextManager._internal();
  factory ConversationContextManager() => _instance;
  ConversationContextManager._internal();

  /// Maximum number of conversation turns to retain
  static const int _maxHistoryLength = 50;

  /// List of conversation messages with role and content
  final List<Map<String, dynamic>> _conversationHistory = [];

  /// Add a message to the conversation history
  void addMessage(String role, String content) {
    _conversationHistory.add({
      'role': role,
      'content': content,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });

    // Keep only the most recent messages to manage memory
    if (_conversationHistory.length > _maxHistoryLength) {
      _conversationHistory.removeRange(0, _conversationHistory.length - _maxHistoryLength);
    }
  }

  /// Add a user message to the conversation history
  void addUserMessage(String content) {
    addMessage('user', content);
  }

  /// Add an assistant message to the conversation history
  void addAssistantMessage(String content) {
    addMessage('assistant', content);
  }

  /// Get the formatted conversation history for AI models
  List<Map<String, String>> getFormattedHistory() {
    return _conversationHistory.map((msg) => {
      'role': msg['role'] as String,
      'content': msg['content'] as String,
    }).toList();
  }

  /// Get the last N messages from conversation history
  List<Map<String, String>> getLastNMessages(int n) {
    final history = getFormattedHistory();
    if (history.length <= n) {
      return history;
    }
    return history.sublist(history.length - n);
  }

  /// Get the last user message
  String? getLastUserMessage() {
    for (int i = _conversationHistory.length - 1; i >= 0; i--) {
      final msg = _conversationHistory[i];
      if (msg['role'] == 'user') {
        return msg['content'];
      }
    }
    return null;
  }

  /// Get the last assistant message
  String? getLastAssistantMessage() {
    for (int i = _conversationHistory.length - 1; i >= 0; i--) {
      final msg = _conversationHistory[i];
      if (msg['role'] == 'assistant') {
        return msg['content'];
      }
    }
    return null;
  }

  /// Get conversation context as a formatted string
  String getConversationContext([int maxMessages = 15]) {
    final history = getFormattedHistory();
    final startIndex = history.length > maxMessages ? history.length - maxMessages : 0;
    
    final context = StringBuffer();
    for (int i = startIndex; i < history.length; i++) {
      final msg = history[i];
      context.writeln('${(msg["role"] ?? "user").toString().toUpperCase()}: ${msg["content"] ?? ""}');
    }
    
    return context.toString();
  }

  /// Clear the conversation history
  void clearHistory() {
    _conversationHistory.clear();
  }

  /// Get the number of messages in the conversation
  int get messageCount => _conversationHistory.length;

  /// Get conversation summary
  Map<String, dynamic> getConversationSummary() {
    int userMessageCount = 0;
    int assistantMessageCount = 0;
    DateTime? firstMessageTime;
    DateTime? lastMessageTime;

    for (final msg in _conversationHistory) {
      if (msg['role'] == 'user') {
        userMessageCount++;
      } else if (msg['role'] == 'assistant') {
        assistantMessageCount++;
      }

      final timestamp = DateTime.fromMillisecondsSinceEpoch(msg['timestamp']);
      if (firstMessageTime == null || timestamp.isBefore(firstMessageTime)) {
        firstMessageTime = timestamp;
      }
      if (lastMessageTime == null || timestamp.isAfter(lastMessageTime)) {
        lastMessageTime = timestamp;
      }
    }

    return {
      'total_messages': _conversationHistory.length,
      'user_messages': userMessageCount,
      'assistant_messages': assistantMessageCount,
      'first_message_time': firstMessageTime,
      'last_message_time': lastMessageTime,
      'duration_minutes': firstMessageTime != null && lastMessageTime != null
          ? lastMessageTime.difference(firstMessageTime).inMinutes
          : 0,
    };
  }

  /// Get recent conversation themes based on keywords
  List<String> getConversationThemes([int maxMessages = 20]) {
    final history = getFormattedHistory();
    final startIndex = history.length > maxMessages ? history.length - maxMessages : 0;
    
    final themes = <String>{};
    final commonKeywords = {
      'mood', 'feelings', 'anxiety', 'stress', 'depression', 'happy', 'sad',
      'sleep', 'exercise', 'meditation', 'therapy', 'breathing',
      'journal', 'goals', 'relationships', 'work', 'family', 'friends'
    };

    for (int i = startIndex; i < history.length; i++) {
      final content = (history[i]['content'] ?? '').toLowerCase();
      for (final keyword in commonKeywords) {
        if (content.contains(keyword)) {
          themes.add(keyword);
        }
      }
    }

    return themes.toList();
  }
}