import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/plan_model.dart';
import 'package:tayai/core/constants/api_constants.dart';

final plansRepositoryProvider = Provider((ref) => PlansRepository());

class PlansRepository {
  Future<List<Plan>> fetchPlans() async {
    try {
      final String baseUrl = kIsWeb ? ApiConstants.baseUrl : ApiConstants.baseUrl;
      final response = await http.get(Uri.parse('$baseUrl/api/plans'));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['plans'] != null) {
          final List list = data['plans'];
          return list.map((item) => Plan.fromJson(item)).toList();
        }
      }
      throw Exception('Failed to load plans from API');
    } catch (e) {
      debugPrint('Error fetching plans: $e');
      throw Exception('Could not fetch plans. Please check your connection.');
    }
  }
}
