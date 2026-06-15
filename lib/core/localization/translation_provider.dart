import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tayai/core/constants/api_constants.dart';

final currentLanguageProvider = StateProvider<String>((ref) => 'en');

final translationProvider = FutureProvider<Map<String, String>>((ref) async {
  final langCode = ref.watch(currentLanguageProvider);
  final prefs = await SharedPreferences.getInstance();
  
  // 1. Try fetching from API
  try {
    final String baseUrl = kIsWeb ? ApiConstants.baseUrl : ApiConstants.baseUrl;
    final response = await http.get(Uri.parse('\$baseUrl/api/translations/\$langCode'));
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final Map<String, dynamic> rawTranslations = data['translations'];
        final Map<String, String> translations = rawTranslations.map((k, v) => MapEntry(k, v.toString()));
        
        // Save to cache
        await prefs.setString('cached_translations_\$langCode', jsonEncode(translations));
        return translations;
      }
    }
  } catch (e) {
    debugPrint('Error fetching translations: \$e');
  }

  // 2. Fallback to cache if API fails
  final cached = prefs.getString('cached_translations_\$langCode');
  if (cached != null) {
    final Map<String, dynamic> rawCached = jsonDecode(cached);
    return rawCached.map((k, v) => MapEntry(k, v.toString()));
  }

  // 3. Fallback to empty map
  return {};
});
