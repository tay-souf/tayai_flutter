// ═══════════════════════════════════════════
//  TayAI Flutter — App Root
//  بديل App.tsx + routing
// ═══════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/i18n/app_state.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/splash/onboarding_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/studio/studio_screen.dart';
import 'screens/pro/pro_screen.dart';
import 'widgets/layout/app_layout.dart';
import 'screens/auth/login_screen.dart';
import 'screens/license/license_gate_screen.dart';

class TayAIApp extends StatelessWidget {
  const TayAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: Consumer<AppState>(
        builder: (_, app, __) => MaterialApp(
          title: 'TayAI',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: app.themeMode,
          builder: (context, child) {
            return Directionality(
              textDirection: app.textDirection,
              child: child!,
            );
          },
          home: const _AppRoot(),
        ),
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  String? _pendingChatQuery;
  String _chatAgent = 'general';
  String? _chatSessionId;
  int _chatSessionKey = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUrlForToken();
    });
  }

  void _checkUrlForToken() {
    try {
      final uri = Uri.base;
      if (uri.queryParameters.containsKey('token')) {
        final token = uri.queryParameters['token']!;
        // Handle token - usually you'd save this to AuthService and SharedPreferences
        // For now, we simulate login and navigate to dashboard
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logged in successfully!')));
        context.read<AppState>().setActiveTab('dashboard');
        
        // In a real app we'd also clear the token from the URL to prevent sharing it
      }
    } catch (e) {
      debugPrint("Error parsing initial URL: $e");
    }
  }

  void _navigate(String path) {
    final app = context.read<AppState>();

    String route = path;
    if (route.startsWith('/')) {
      route = route.substring(1);
    }

    String? query;
    if (route.contains('?')) {
      final parts = route.split('?');
      route = parts[0];
      final uri = Uri.parse('http://dummy.com/$path'); // Safe parsing for query params
      query = uri.queryParameters['q'];
    }

    if (route.isEmpty || route == 'dashboard') {
      app.setActiveTab('dashboard');
      return;
    }

    if (route.startsWith('chat')) {
      final parts = route.split('/');
      final agent = parts.length > 1 ? parts[1] : 'general';
      setState(() {
        _chatAgent = agent;
        _pendingChatQuery = query;
        if (path.contains('?')) {
          final uri = Uri.parse('http://dummy.com/$path');
          _chatSessionId = uri.queryParameters['session_id'];
        } else {
          _chatSessionId = null;
        }
        _chatSessionKey++;
      });
      app.setActiveTab('chat/$agent');
      return;
    }

    app.setActiveTab(route);
  }

  void _handleNewChat() {
    setState(() {
      _chatSessionKey++;
      _pendingChatQuery = null;
      _chatAgent = 'general';
    });
    context.read<AppState>().setActiveTab('dashboard');
  }

  Widget _buildContent(AppState app) {
    final tab = app.activeTab;
    final isChat = tab.startsWith('chat');

    if (isChat) {
      final parts = tab.split('/');
      final agent = parts.length > 1 ? parts[1] : 'general';
      return ChatScreen(
        key: ValueKey('chat-$_chatSessionKey-$agent'),
        initialQuery: _pendingChatQuery,
        agent: agent,
        sessionId: _chatSessionId,
      );
    }

    if (tab == 'login') {
      return const LoginScreen(key: ValueKey('login'));
    }

    switch (tab) {
      case 'settings':
        return const SettingsScreen(key: ValueKey('settings'));
      case 'studio':
        return const StudioScreen(key: ValueKey('studio'));
      case 'plans':
        return const ProScreen(key: ValueKey('plans'));
      default:
        return DashboardScreen(
          key: const ValueKey('dashboard'),
          onNavigate: _navigate,
          activeTab: tab,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    // Show splash until complete
    if (app.showSplash) {
      return const SplashScreen(key: ValueKey('splash'));
    }

    // License gate — wait for check to complete
    if (!app.licenseChecked) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A0F),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF6366F1))),
      );
    }

    // Show license gate if not activated
    if (!app.isLicenseActivated) {
      return LicenseGateScreen(
        key: const ValueKey('license'),
        onActivated: () {
          context.read<AppState>().setLicenseActivated(true);
        },
      );
    }

    if (app.showOnboarding) {
      return const OnboardingScreen(key: ValueKey('onboard'));
    }

    final isChat = app.activeTab.startsWith('chat');
    
    // Login Screen doesn't need the AppLayout sidebar/header
    if (app.activeTab == 'login') {
      return _buildContent(app);
    }

    return AppLayout(
      isChat: isChat,
      onNavigate: _navigate,
      child: _buildContent(app),
    );
  }
}
