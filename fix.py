import os

path = r"d:\React Apps\tayai_flutter\lib\screens\pro\pro_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    content = f.read()

prefix = """import 'dart:convert';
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
"""

# replace everything from start up to "  String _billingCycle = 'Monthly'; // 'Monthly' or 'Annually'"
idx = content.find("  String _billingCycle = 'Monthly'; // 'Monthly' or 'Annually'")

if idx != -1:
    new_content = prefix + content[idx:]
    with open(path, "w", encoding="utf-8") as f:
        f.write(new_content)
    print("Fixed!")
else:
    print("Not found")
