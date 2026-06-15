<?php
$path = "d:/React Apps/tayai_flutter/lib/screens/pro/pro_screen.dart";
$content = file_get_contents($path);

$prefix = <<<EOD
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import '../../core/i18n/app_state.dart';
import '../../core/services/payment_service.dart';
import 'package:tayai/core/constants/api_constants.dart';
import '../../widgets/policy_modal.dart';

class ProScreen extends StatefulWidget {
  final int? initialPlanId;
  const ProScreen({super.key, this.initialPlanId});

  @override
  State<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends State<ProScreen> {
  bool _isLoading = true;
  List<dynamic> _plans = [];
  List<String> _gateways = [];
  int _selectedPlanIndex = 0;
EOD;

$idx = strpos($content, "  String _billingCycle = 'Monthly';");
if ($idx !== false) {
    $new_content = $prefix . "\n" . substr($content, $idx);
    file_put_contents($path, $new_content);
    echo "Fixed!\n";
} else {
    echo "Not found\n";
}
