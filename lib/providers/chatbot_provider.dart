import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class ChatbotProvider with ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;
  final ApiService _apiService = ApiService();

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<Map<String, dynamic>> getChatbotResponse(
    String message,
    List<Map<String, dynamic>> history,
  ) async {
    return await _apiService.getChatbotResponse(message, history);
  }

  Future<void> sendMessage(String message) async {
    // Add user message immediately
    _messages.add(
      ChatMessage(text: message, isUser: true, timestamp: DateTime.now()),
    );
    notifyListeners();

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final history = _messages.map((m) {
        return {'role': m.isUser ? 'user' : 'model', 'text': m.text};
      }).toList();
      // Remove the last message as it is the current user message
      history.removeLast();

      if (kDebugMode) debugPrint('Sending message to Gemini: $message');
      // Get AI response from Gemini
      final result = await _apiService.getChatbotResponse(message, history);
      if (kDebugMode) debugPrint('Received response from Gemini: $result');

      if (result['success']) {
        _messages.add(
          ChatMessage(
            text: result['response'],
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      } else {
        _error = result['error'];
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error in chatbot provider: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
