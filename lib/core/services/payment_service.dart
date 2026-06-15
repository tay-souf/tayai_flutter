import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tayai/core/constants/api_constants.dart';

class PaymentService {
  final Dio _dio = Dio();
  // Using 10.0.2.2 for Android emulator to access localhost. 
  // Change to your server IP or domain for physical device.
  final String _baseUrl = kIsWeb ? ApiConstants.apiUrl : ApiConstants.apiUrl;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Initiates the checkout process with the Laravel backend.
  Future<String?> checkout({
    required int planId,
    required String gateway,
    String billingCycle = 'monthly',
  }) async {
    try {
      final token = await _getToken();
      if (token == null) throw Exception('User not authenticated');


      final response = await _dio.post(
        '$_baseUrl/checkout',
        data: {
          'plan_id': planId,
          'gateway': gateway,
          'billing_cycle': billingCycle,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (status) => true,
        ),
      );


      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data;
        
        // If Stripe, handle native payment sheet or web checkout
        if (gateway == 'stripe') {
          if (kIsWeb) {
            if (data['checkout_url'] != null) {
              await _launchWebView(data['checkout_url']);
              return data['session_id'];
            } else {
              throw Exception('Checkout URL is required for Stripe on Web.');
            }
          } else {
            if (data['client_secret'] != null) {
              await _handleStripeNative(data['client_secret']);
              return null; // Native handles it directly
            } else if (data['checkout_url'] != null) {
              // Fallback to web checkout for Stripe if no client_secret
              await _launchWebView(data['checkout_url']);
              return data['session_id'];
            }
          }
        }
        // For PayPal, Checkout.com, etc. open the WebView URL
        else {
          if (data['checkout_url'] != null) {
            await _launchWebView(data['checkout_url']);
            return data['session_id'];
          } else {
            throw Exception('No checkout URL provided by gateway');
          }
        }
        return null;
      } else {
        throw Exception(response.data['message'] ?? 'Checkout failed');
      }
    } catch (e) {
      print('Checkout Error: $e');
      rethrow;
    }
  }

  Future<void> _handleStripeNative(String clientSecret) async {
    try {
      // 1. Initialize the payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'TayAI',
          // applePay: const PaymentSheetApplePay(merchantCountryCode: 'US'),
          // googlePay: const PaymentSheetGooglePay(merchantCountryCode: 'US', testEnv: true),
        ),
      );
      
      // 2. Present the payment sheet
      await Stripe.instance.presentPaymentSheet();
      
      // 3. Payment succeeded
      print('Payment completed successfully!');
    } catch (e) {
      if (e is StripeException) {
        print('Error from Stripe: ${e.error.localizedMessage}');
      } else {
        print('Unforeseen error: $e');
      }
      rethrow;
    }
  }

  Future<void> _launchWebView(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      // mode: LaunchMode.inAppWebView opens a nice in-app browser overlay
      await launchUrl(uri, mode: LaunchMode.inAppWebView);
    } else {
      throw Exception('Could not launch payment URL');
    }
  }

  Future<bool> verifySession(String sessionId, String gateway) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) return false;

      final response = await _dio.post(
        '$_baseUrl/payment/verify',
        data: {
          'session_id': sessionId,
          'gateway': gateway,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return true;
      } else {
        throw Exception(response.data['message'] ?? 'Payment verification failed');
      }
    } catch (e) {
      print('Verification error: $e');
      rethrow;
    }
  }
}
