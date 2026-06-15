import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:country_picker/country_picker.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';

void showPhoneLoginModal(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (ctx) => const _PhoneLoginModal(),
    ),
  );
}

class _PhoneLoginModal extends StatefulWidget {
  const _PhoneLoginModal();

  @override
  State<_PhoneLoginModal> createState() => _PhoneLoginModalState();
}

class _PhoneLoginModalState extends State<_PhoneLoginModal> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isOtpStep = false;
  bool _isLoading = false;
  String? _errorMsg;

  // Selected Country
  Country _selectedCountry = CountryParser.parseCountryCode('SA'); // Default Saudi Arabia

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      countryListTheme: CountryListThemeData(
        flagSize: 25,
        backgroundColor: const Color(0xFF16161A),
        textStyle: const TextStyle(fontSize: 16, color: Colors.white),
        bottomSheetHeight: 600, 
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Start typing to search',
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.white.withOpacity(0.1),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.white.withOpacity(0.1),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          labelStyle: const TextStyle(color: Colors.white54),
          hintStyle: const TextStyle(color: Colors.white24),
        ),
      ),
      onSelect: (Country country) {
        setState(() {
          _selectedCountry = country;
        });
      },
    );
  }

  Future<void> _sendCode() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() => _errorMsg = 'Please enter your phone number');
      return;
    }
    
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    // TODO: Connect to Firebase/Twilio Backend
    // Mock simulation
    await Future.delayed(const Duration(seconds: 2));
    
    print("MOCK OTP CODE FOR TESTING: 123456");

    if (mounted) {
      setState(() {
        _isLoading = false;
        _isOtpStep = true;
      });
    }
  }

  Future<void> _verifyCode() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty || otp.length < 4) {
      setState(() => _errorMsg = 'Please enter a valid code');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    // TODO: Verify Firebase/Twilio OTP from Backend
    // Mock simulation
    await Future.delayed(const Duration(seconds: 2));

    if (otp == '123456') {
      if (mounted) {
        // context.read<AppState>().setLoggedIn(true, user);
        context.read<AppState>().setActiveTab('dashboard');
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Phone login successful!')));
      }
    } else {
      if (mounted) {
        setState(() {
          _errorMsg = 'Invalid verification code';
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
                    onPressed: () {
                      if (_isOtpStep) {
                        setState(() => _isOtpStep = false);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
                
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeIn,
                        child: _isOtpStep ? _buildOtpStep() : _buildPhoneStep(),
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

  Widget _buildPhoneStep() {
    return Column(
      key: const ValueKey('phone_step'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Continue with Phone',
          style: TextStyle(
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
          'Enter your mobile number to sign in or create an account securely.',
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 48),

        if (_errorMsg != null) _buildError(),

        // Ultra-Premium Phone Input Field
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          ),
          child: Row(
            children: [
              // Country Selector
              GestureDetector(
                onTap: _showCountryPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border(right: BorderSide(color: Colors.white.withOpacity(0.1))),
                  ),
                  child: Row(
                    children: [
                      Text(_selectedCountry.flagEmoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        '+${_selectedCountry.phoneCode}', 
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54, size: 20),
                    ],
                  ),
                ),
              ),
              // Phone Input
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 1.5, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: '000 000 0000',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), letterSpacing: 1.5),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _sendCode,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1), // Indigo accent
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 10,
              shadowColor: const Color(0xFF6366F1).withOpacity(0.4),
            ),
            child: _isLoading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Send Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      key: const ValueKey('otp_step'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verify Code',
          style: TextStyle(
            fontSize: 32, 
            fontWeight: FontWeight.w900, 
            color: Colors.white, 
            fontFamily: 'Outfit', 
            letterSpacing: -0.5, 
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 16, height: 1.4),
            children: [
              const TextSpan(text: 'Enter the secure verification code sent to\n'),
              TextSpan(
                text: '+${_selectedCountry.phoneCode} ${_phoneController.text}', 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),

        if (_errorMsg != null) _buildError(),

        // Premium OTP Input
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          ),
          child: Center(
            child: TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 26, letterSpacing: 16, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: '• • • • • •',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), letterSpacing: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              maxLength: 6,
              buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
            ),
          ),
        ),

        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _verifyCode,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1), // Indigo accent
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 10,
              shadowColor: const Color(0xFF6366F1).withOpacity(0.4),
            ),
            child: _isLoading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Verify and Proceed', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.1),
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
    );
  }
}
