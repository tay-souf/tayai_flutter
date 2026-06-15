import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'translations.dart';
import '../../core/theme/app_theme.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/app_integrity_service.dart';
import 'package:tayai/core/constants/api_constants.dart';

class AppState extends ChangeNotifier {
  String _lang = 'en';
  ThemeMode _themeMode = ThemeMode.dark;
  bool _isLoggedIn = false;
  Map<String, dynamic>? _user;
  String _activeTab = 'dashboard';
  bool _showSplash = true;
  bool _showOnboarding = false;
  bool _isLicenseActivated = false;
  bool _licenseChecked = false;
  Map<String, dynamic> _mobileConfig = {};
  String _selectedModel = 'K2.6 Instant';
  bool _isVoiceMuted = true;
  bool _isSpeaking = false;
  final FlutterTts _tts = FlutterTts();
  List<Map<String, dynamic>> _chatSessions = [];

  Map<String, dynamic> _dynamicTranslations = {};

  // ─── Getters ────────────────────────────
  String get lang => _lang;
  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get isRtl => _lang == 'ar';
  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic>? get user => _user;
  String get activeTab => _activeTab;
  bool get showSplash => _showSplash;
  bool get showOnboarding => _showOnboarding;
  bool get isLicenseActivated => _isLicenseActivated;
  bool get isHighestPlan => _user?['is_highest_plan'] == true;
  bool get licenseChecked => _licenseChecked;
  Map<String, dynamic> get mobileConfig => _mobileConfig;
  String get selectedModel => _selectedModel;
  bool get isVoiceMuted => _isVoiceMuted;
  bool get isSpeaking => _isSpeaking;
  FlutterTts get tts => _tts;
  List<Map<String, dynamic>> get chatSessions => _chatSessions;
  String get fontFamily => _lang == 'ar' ? 'Tajawal' : 'Outfit';
  TextDirection get textDirection =>
      _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr;

  // ─── Translation Helper ─────────────────
  String t(String key) {
    // Try to find the translation in the dynamic map first
    final parts = key.split('.');
    dynamic val = _dynamicTranslations;
    bool found = true;
    for (final p in parts) {
      if (val is Map && val.containsKey(p)) {
        val = val[p];
      } else {
        found = false;
        break;
      }
    }
    if (found && val != null && val is! Map) return val.toString();
    
    // Fallback to static
    return AppTranslations.get(_lang, key);
  }

  // ─── Init from SharedPreferences ────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString('lang') ?? 'en';
    final themeStr = prefs.getString('theme') ?? 'dark';
    _themeMode = themeStr == 'light' ? ThemeMode.light : ThemeMode.dark;
    
    final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    _showOnboarding = !hasSeenOnboarding;

    // Validate License (Hydra Security)
    _isLicenseActivated = await AppIntegrityService.validateOnStartup();
    _licenseChecked = true;

    await _fetchDynamicTranslations(_lang);
    await _fetchMobileSettings();

    // Check Authentication with Laravel API
    final userData = await AuthService.getMe();
    if (userData != null) {
      _isLoggedIn = true;
      _user = userData;
      if (_activeTab == 'login') {
        _activeTab = 'dashboard';
      }
      fetchChatSessions();
    } else {
      _isLoggedIn = false;
      _user = null;
    }

    // Init TTS Handlers
    _tts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
    _tts.setCancelHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
      notifyListeners();
    });
    await _tts.awaitSpeakCompletion(true);

    notifyListeners();
  }

  Future<void> checkAuth() async {
    final userData = await AuthService.getMe();
    if (userData != null) {
      _isLoggedIn = true;
      _user = userData;
    } else {
      _isLoggedIn = false;
      _user = null;
    }
    notifyListeners();
  }

  void setLicenseActivated(bool val) {
    _isLicenseActivated = val;
    AppIntegrityService.resetCache();
    notifyListeners();
  }

  Future<void> _fetchDynamicTranslations(String code) async {
    try {
      final baseUrl = const bool.fromEnvironment('dart.library.js_util') 
          ? ApiConstants.apiUrl 
          : ApiConstants.apiUrl;
      final response = await http.get(Uri.parse('$baseUrl/translations/$code'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['translations'] != null) {
          if (data['translations'] is List) {
            _dynamicTranslations = {
              for (var item in data['translations'])
                if (item is Map && item['key'] != null) item['key']: item['value']
            };
          } else if (data['translations'] is Map) {
            _dynamicTranslations = Map<String, dynamic>.from(data['translations']);
          } else {
            _dynamicTranslations = {};
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching translations: $e");
    }
  }

  Future<void> _fetchMobileSettings() async {
    try {
      final response = await http.get(Uri.parse('${ApiConstants.apiUrl}/mobile/settings'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _mobileConfig = data['data'] ?? {};
        }
      }
    } catch (e) {
      debugPrint("Error fetching mobile settings: $e");
    }
  }

  // ─── Setters ────────────────────────────
  Future<void> setLang(String lang) async {
    _lang = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', lang);
    await _fetchDynamicTranslations(lang);
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', mode == ThemeMode.light ? 'light' : 'dark');
    notifyListeners();
  }

  void toggleTheme() {
    setTheme(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  void setLoggedIn(bool val, [Map<String, dynamic>? userData]) {
    _isLoggedIn = val;
    _user = userData;
    if (val) {
      fetchChatSessions();
      if (_activeTab == 'login') {
        _activeTab = 'dashboard';
      }
    } else {
      _chatSessions = [];
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await AuthService.logout();
    _isLoggedIn = false;
    _user = null;
    notifyListeners();
  }

  void setActiveTab(String tab) {
    _activeTab = tab;
    notifyListeners();
  }

  void completeSplash() {
    _showSplash = false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _showOnboarding = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
    notifyListeners();
  }

  void setSelectedModel(String model) {
    _selectedModel = model;
    notifyListeners();
  }

  void toggleVoiceMuted() {
    _isVoiceMuted = !_isVoiceMuted;
    notifyListeners();
  }

  Future<void> fetchChatSessions() async {
    if (!_isLoggedIn) return;
    final sessions = await ChatService.getSessions();
    if (sessions != null) {
      _chatSessions = List<Map<String, dynamic>>.from(sessions);
      notifyListeners();
    }
  }

  Future<void> deleteChatSession(String id) async {
    final success = await ChatService.deleteSession(id);
    if (success) {
      _chatSessions.removeWhere((s) => s['id'].toString() == id);
      notifyListeners();
    }
  }
}
