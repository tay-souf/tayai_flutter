import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';

import '../../widgets/common/tay_background_glow.dart';
import 'package:tayai/core/constants/api_constants.dart';

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  List<dynamic> _languages = [];
  bool _isLoadingLangs = true;

  @override
  void initState() {
    super.initState();
    _fetchLanguages();
  }

  Future<void> _fetchLanguages() async {
    try {
      final baseUrl = kIsWeb ? ApiConstants.apiUrl : ApiConstants.apiUrl;
      final response = await http.get(Uri.parse('$baseUrl/languages'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _languages = data['languages'];
            _isLoadingLangs = false;
          });
        }
      } else {
        setState(() => _isLoadingLangs = false);
      }
    } catch (e) {
      setState(() => _isLoadingLangs = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          app.t('Language'),
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: TayBackgroundGlow(
        child: _isLoadingLangs
          ? const Center(child: CircularProgressIndicator(color: Colors.blue))
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Material(
                  color: const Color(0xFF1C1C1E),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _languages.asMap().entries.map((entry) {
                      final index = entry.key;
                      final lang = entry.value;
                      final isSelected = app.lang == lang['code'];

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              app.setLang(lang['code']);
                              // We don't pop immediately so they can see the checkmark change,
                              // but we can pop if we want. Let's not pop immediately for better UX.
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      lang['native_name'] ?? lang['name'] ?? '',
                                      style: const TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(Icons.check, color: Colors.blue, size: 20),
                                ],
                              ),
                            ),
                          ),
                          if (index < _languages.length - 1)
                            const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 16),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
