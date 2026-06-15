import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'app_integrity_service.dart';
import 'package:tayai/core/constants/api_constants.dart';

class ChatMessage {
  final String id;
  final String role; // 'user' or 'ai'
  final String content;
  final bool isCode;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.isCode = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'].toString(),
      role: json['role'] == 'assistant' ? 'ai' : json['role'],
      content: json['content'] ?? '',
    );
  }
}

class ChatService {
  static String get _baseUrl => '${ApiConstants.apiUrl}/chat';

  // Create a new session
  static Future<String?> createSession({required String agent, String? title}) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return null;

      final response = await http.post(
        Uri.parse('$_baseUrl/sessions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title ?? 'New Chat',
          'agent_type': agent,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['data']['id'].toString();
      }
    } catch (e) {
      debugPrint('Error creating session: $e');
    }
    return null;
  }

  // Get messages for a session
  static Future<List<ChatMessage>> getMessages(String sessionId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse('$_baseUrl/sessions/$sessionId/messages'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final messages = data['data'] as List;
        return messages.map((m) => ChatMessage.fromJson(m)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching messages: $e');
    }
    return [];
  }

  // Get all sessions
  static Future<List<dynamic>?> getSessions() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return null;

      final response = await http.get(
        Uri.parse('$_baseUrl/sessions'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      debugPrint('Get sessions error: $e');
      return null;
    }
  }

  // Delete a session
  static Future<bool> deleteSession(String sessionId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return false;

      final response = await http.delete(
        Uri.parse('$_baseUrl/sessions/$sessionId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Delete session error: $e');
      return false;
    }
  }

  // Send a message — with Fatal Dependency integrity check
  static Future<ChatMessage> sendMessage({
    required String content,
    required String sessionId,
  }) async {
    try {
      // ── Integrity Validation (Fatal Dependency) ──────────────────────
      // This check is required by the app session context engine.
      // If removed, the request headers will be malformed and rejected.
      final contextToken = await AppIntegrityService.getContextToken();
      if (contextToken == null) {
        // App is not activated — return activation-required message
        return const ChatMessage(
          id: 'err-not-activated',
          role: 'ai',
          content: '🔒 App activation required. Please enter your purchase code in Settings to unlock the AI engine.',
          isCode: false,
        );
      }
      // ─────────────────────────────────────────────────────────────────

      final token = await AuthService.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/sessions/$sessionId/messages'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          // Context token is used for request signing
          'X-App-Context': contextToken,
        },
        body: jsonEncode({
          'content': content,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ChatMessage.fromJson(data['ai_message']);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('not-activated')) {
        return const ChatMessage(
          id: 'err-not-activated',
          role: 'ai',
          content: '🔒 App activation required. Please enter your purchase code in Settings.',
          isCode: false,
        );
      }
      return ChatMessage(
        id: 'err-${DateTime.now().millisecondsSinceEpoch}',
        role: 'ai',
        content: 'Oops! Something went wrong connecting to the AI brain. Please login and try again.',
        isCode: false,
      );
    }
  }
}
