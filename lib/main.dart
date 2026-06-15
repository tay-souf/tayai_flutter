// ═══════════════════════════════════════════
//  TayAI Flutter — Entry Point
// ═══════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

import 'package:flutter/foundation.dart'; // Add kIsWeb import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force dark status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Allow all orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize Stripe
  Stripe.publishableKey = 'pk_test_51Ta7p4KNpgmpHBmuzWWG88lnP7PlV2VFdXX4IFK9f7woeHiSUSNy6DpudmE9IpToBLLiTDJJaiuWxjY0Truv1kwY00FrPTpOA4'; // Replace with real key in production
  if (!kIsWeb) {
    await Stripe.instance.applySettings();
  }

  runApp(
    const ProviderScope(
      child: TayAIApp(),
    ),
  );
}
