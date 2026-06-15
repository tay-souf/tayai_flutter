// ═══════════════════════════════════════════
//  TayAI Flutter — Login Modal (Email/Password)
// ═══════════════════════════════════════════

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../core/services/auth_service.dart';

void showLoginModal(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (ctx) => const _LoginModal(),
    ),
  );
}

class _LoginModal extends StatefulWidget {
  const _LoginModal();

  @override
  State<_LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<_LoginModal> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); // Only for register
  bool _isRegister = false;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();

    bool success = false;
    if (_isRegister) {
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        setState(() {
          _errorMsg = 'All fields are required';
          _isLoading = false;
        });
        return;
      }
      success = await AuthService.register(name, email, password);
    } else {
      if (email.isEmpty || password.isEmpty) {
        setState(() {
          _errorMsg = 'Email and password required';
          _isLoading = false;
        });
        return;
      }
      success = await AuthService.login(email, password);
    }

    if (success) {
      final user = await AuthService.getMe();
      if (mounted) {
        context.read<AppState>().setLoggedIn(true, user);
        context.read<AppState>().setActiveTab('dashboard');
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        setState(() {
          _errorMsg = _isRegister ? 'Registration failed. Email might be taken.' : 'Invalid email or password.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070709),
      body: Stack(
        children: [
          // ─── Glowing Horizon Background (Matched with LoginScreen) ───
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
                // ─── Simple Back Button ───
                Positioned(
                  top: 10, left: 10,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                        // Header
                        Text(
                          _isRegister ? 'Create Account' : 'Welcome Back',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            fontFamily: 'Outfit',
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isRegister ? 'Sign up to continue to TayAI' : 'Log in to continue to TayAI',
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 16),
                        ),
                        const SizedBox(height: 48),

                        if (_errorMsg != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
                                const SizedBox(width: 12),
                                Expanded(child: Text(_errorMsg!, style: const TextStyle(color: Colors.redAccent, fontSize: 14))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        if (_isRegister) ...[
                          _TextInputField(controller: _nameController, hint: 'Full Name', icon: Icons.person_outline),
                          const SizedBox(height: 16),
                        ],

                        _TextInputField(controller: _emailController, hint: 'Email Address', icon: Icons.email_outlined),
                        const SizedBox(height: 16),

                        _TextInputField(controller: _passwordController, hint: 'Password', icon: Icons.lock_outline, isPassword: true),
                        const SizedBox(height: 40),

                        // Login/Register button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3B82F6), // Vibrant blue
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 8,
                              shadowColor: const Color(0xFF3B82F6).withOpacity(0.5),
                            ),
                            child: _isLoading
                                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text(_isRegister ? 'Sign Up' : 'Log In', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                          ),
                        ),

                        const SizedBox(height: 32),
                        
                        Center(
                          child: GestureDetector(
                            onTap: () => setState(() => _isRegister = !_isRegister),
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 15, color: Color(0xFF888888)),
                                children: [
                                  TextSpan(text: _isRegister ? 'Already have an account? ' : "Don't have an account? "),
                                  TextSpan(
                                    text: _isRegister ? 'Log in' : 'Sign up',
                                    style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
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

class _TextInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;

  const _TextInputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF333333)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Icon(icon, color: const Color(0xFF666666), size: 20),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: isPassword,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Color(0xFF666666)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.only(right: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermsText extends StatelessWidget {
  const _TermsText();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        const Text('Agree to', style: TextStyle(color: Color(0xFF888888), fontSize: 11)),
        GestureDetector(
          onTap: () {},
          child: const Text('Terms of Service', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 11)),
        ),
        const Text('and', style: TextStyle(color: Color(0xFF888888), fontSize: 11)),
        GestureDetector(
          onTap: () {},
          child: const Text('Privacy Policy', style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 11)),
        ),
      ],
    );
  }
}
