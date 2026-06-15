import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/i18n/app_state.dart';
import '../../widgets/modals/login_modal.dart';
import '../../widgets/modals/phone_login_modal.dart';
import 'package:tayai/core/constants/api_constants.dart';
import 'package:flutter/gestures.dart';
import '../../widgets/policy_modal.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoadingProviders = true;
  Map<String, bool> _providers = {
    'email': false,
    'google': false,
    'apple': false,
    'phone': false,
  };

  @override
  void initState() {
    super.initState();
    _fetchProviders();
  }

  Future<void> _fetchProviders() async {
    try {
      final response = await http.get(Uri.parse('${ApiConstants.apiUrl}/auth/providers'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _providers['email'] = data['email'] ?? false;
            _providers['google'] = data['google'] ?? false;
            _providers['apple'] = data['apple'] ?? false;
            _providers['phone'] = data['phone'] ?? false;
            _isLoadingProviders = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingProviders = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingProviders = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: const Color(0xFF070709),
      body: Stack(
        children: [
          // ─── Glowing Horizon Background ───
          Positioned(
            left: -200, right: -200, bottom: -300,
            child: Container(
              height: 700,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3B82F6).withOpacity(0.5),
                    const Color(0xFF1D4ED8).withOpacity(0.2),
                    const Color(0xFF070709).withOpacity(0.0),
                  ],
                  stops: const [0.2, 0.5, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: -50, right: -100,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF60A5FA).withOpacity(0.15),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF60A5FA).withOpacity(0.2), blurRadius: 100, spreadRadius: 50)
                ],
              ),
            ),
          ),
          // ─── Main Content ───
          SafeArea(
            child: Stack(
              children: [
                // ─── Simple Close Button ───
                Positioned(
                  top: 10, left: 10,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                    onPressed: () => context.read<AppState>().setActiveTab('dashboard'),
                  ),
                ),
                
                Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          // Logo & Branding
                          Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.02)],
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
                          boxShadow: [
                            BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.3), blurRadius: 40, spreadRadius: -10)
                          ]
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 44),
                      ),
                      const SizedBox(height: 36),
                      
                      Text(
                        app.t('Welcome to TayAI'),
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontFamily: 'Outfit',
                          letterSpacing: -1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        app.t('Your ultra-premium AI assistant awaits.'),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.6),
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 54),

                      if (_isLoadingProviders)
                        const Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
                        )
                      else ...[
                        if (_providers['google']!) ...[
                          _LoginButton(
                            svgIcon: 'assets/icons/google.svg',
                            label: app.t('Continue with Google'),
                            onTap: () async {
                              final baseUrl = Uri.base.toString(); 
                              final redirectUrl = baseUrl.split('?')[0]; 
                              final authUrl = Uri.parse('${ApiConstants.apiUrl}/auth/google/redirect?redirect_url=$redirectUrl');
                              if (await canLaunchUrl(authUrl)) {
                                await launchUrl(authUrl, webOnlyWindowName: '_self');
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (_providers['phone']!) ...[
                          _LoginButton(
                            icon: Icons.phone_iphone_rounded,
                            label: app.t('Continue with Phone'),
                            onTap: () => showPhoneLoginModal(context),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (_providers['apple']!) ...[
                          _LoginButton(
                            svgIcon: 'assets/icons/apple_white.svg',
                            label: app.t('Continue with Apple'),
                            onTap: () {},
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (_providers['email']!) ...[
                          _LoginButton(
                            icon: Icons.email_outlined,
                            label: app.t('Continue with Email'),
                            onTap: () => showLoginModal(context),
                          ),
                        ],
                        if (!_providers.values.any((e) => e))
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              app.t('Login is currently disabled by administrator.'),
                              style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                            ),
                          ),
                      ],
                      
                      const SizedBox(height: 54),
                      // Privacy & Terms
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4), height: 1.5),
                          children: [
                            TextSpan(text: app.t('By continuing, you agree to our ') + ' '),
                            TextSpan(
                              text: app.t('Terms of Service'),
                              style: const TextStyle(color: Color(0xFF60A5FA), decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()..onTap = () => PolicyModal.show(context, PolicyType.terms),
                            ),
                            TextSpan(text: ' ${app.t('and')} '),
                            TextSpan(
                              text: app.t('Privacy Policy'),
                              style: const TextStyle(color: Color(0xFF60A5FA), decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()..onTap = () => PolicyModal.show(context, PolicyType.privacy),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginButton extends StatefulWidget {
  final IconData? icon;
  final String? svgIcon;
  final String label;
  final VoidCallback onTap;

  const _LoginButton({
    this.icon,
    this.svgIcon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTapDown: (_) {
              setState(() => _isPressed = true);
              _controller.forward();
            },
            onTapUp: (_) {
              setState(() => _isPressed = false);
              _controller.reverse();
              widget.onTap();
            },
            onTapCancel: () {
              setState(() => _isPressed = false);
              _controller.reverse();
            },
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isHovered || _isPressed 
                        ? [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.04)]
                        : [Colors.white.withOpacity(0.05), Colors.white.withOpacity(0.02)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isHovered ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.08), 
                    width: 1.5,
                  ),
                  boxShadow: _isHovered
                      ? [BoxShadow(color: const Color(0xFF60A5FA).withOpacity(0.15), blurRadius: 20, spreadRadius: 2)]
                      : [],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.svgIcon != null ? Colors.transparent : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: widget.svgIcon != null 
                        ? SvgPicture.asset(widget.svgIcon!, width: 24, height: 24)
                        : Icon(widget.icon, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        widget.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white.withOpacity(_isHovered ? 0.8 : 0.2),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

