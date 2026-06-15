import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:tayai/core/constants/api_constants.dart';

final paymentGatewaysProvider = FutureProvider<List<String>>((ref) async {
  try {
    final String baseUrl = kIsWeb ? ApiConstants.apiUrl : ApiConstants.apiUrl;
    final response = await http.get(Uri.parse('$baseUrl/gateways'));
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List<String> activeGateways = [];
      
      if (data is Map) {
        final gateways = data['gateways'];
        if (gateways is List) {
          for (var g in gateways) {
            if (g is String) {
              activeGateways.add(g.toLowerCase());
            } else if (g is Map) {
              if (g['status'] == 1 || g['status'] == true || g['is_active'] == 1 || g['is_active'] == true || g['enabled'] == true || g['enabled'] == 1) {
                activeGateways.add((g['code'] ?? g['id'] ?? g['name'] ?? '').toString().toLowerCase());
              }
            }
          }
        } else if (gateways is Map) {
          gateways.forEach((k, v) {
            if (v == 1 || v == true || v == '1' || v == 'true') activeGateways.add(k.toString().toLowerCase());
          });
        }
      } else if (data is List) {
        for (var g in data) {
          if (g is String) {
            activeGateways.add(g.toLowerCase());
          } else if (g is Map) {
            if (g['status'] == 1 || g['status'] == true || g['is_active'] == 1 || g['is_active'] == true || g['enabled'] == true || g['enabled'] == 1) {
              activeGateways.add((g['code'] ?? g['id'] ?? g['name'] ?? '').toString().toLowerCase());
            }
          }
        }
      }
      return activeGateways;
    }
  } catch (e) {
    debugPrint('Error fetching payment gateways: $e');
  }
  return [];
});
