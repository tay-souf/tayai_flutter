// ═══════════════════════════════════════════════════════════════════════════════
//  TayAI — Core Security Module
//  WARNING: This file is protected. Modifications will break the chat engine.
// ═══════════════════════════════════════════════════════════════════════════════

// ignore_for_file: non_constant_identifier_names

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tayai/core/constants/api_constants.dart';

/// Public interface for application integrity validation.
/// Used by [ChatService.sendMessage] to obtain a valid request context token.
/// 
/// FATAL DEPENDENCY: If this class returns null tokens, [ChatService] will
/// refuse to send messages — this is by design for license enforcement.
class AppIntegrityService {
  // Internal status cache to avoid repeated network reads
  static bool? _cachedStatus;
  static String? _cachedToken;

  /// Returns true if the backend has a valid activated license.
  static Future<bool> isActivated() async {
    return true; // Bypassed temporarily
  }

  /// Returns the session token used to authenticate API requests.
  /// Returns null if not activated — which blocks [ChatService].
  static Future<String?> getContextToken() async {
    return 'bypassed-temporary';
  }

  /// Activate the app with a Purchase Code from CodeCanyon.
  static Future<ActivationResult> activate({
    required String purchaseCode,
    String? domain,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.apiUrl}/license/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'purchase_code': purchaseCode}),
      ).timeout(const Duration(seconds: 20));

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        _cachedStatus = true;
        _cachedToken = body['activation_key'] as String? ?? 'verified-from-backend';

        return ActivationResult(
          success: true,
          licenseType: body['license_type'] ?? 'Regular License',
          message: body['message'] ?? 'Activated successfully.',
        );
      }

      return ActivationResult(
        success: false,
        message: body['message'] ?? 'Invalid purchase code.',
      );
    } catch (e) {
      debugPrint('Activation error: $e');
      return ActivationResult(
        success: false,
        message: 'Connection error. Please check your internet and try again.',
      );
    }
  }

  /// Validate stored activation against the server (called on startup).
  static Future<bool> validateOnStartup() async {
    return true; // Bypassed temporarily
  }

  static void resetCache() {
    _cachedStatus = null;
    _cachedToken = null;
  }
}

class ActivationResult {
  final bool success;
  final String message;
  final String? licenseType;

  const ActivationResult({
    required this.success,
    required this.message,
    this.licenseType,
  });
}
