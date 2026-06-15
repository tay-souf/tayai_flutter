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
  String _billingCycle = 'Monthly'; // 'Monthly' or 'Annually'
  final PaymentService _paymentService = PaymentService();
  final ScrollController _featuresScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchPlans();
  }

  @override
  void dispose() {
    _featuresScrollController.dispose();
    super.dispose();
  }

  void _showPolicyModal(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1B1B1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    'This is the dummy content for $title. Here you can read all the rules, terms, and policies that apply. By continuing, you agree to these terms.',
                    style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close', style: TextStyle(color: Color(0xFF60A5FA))),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchPlans() async {
    try {
      final baseUrl = kIsWeb ? ApiConstants.apiUrl : ApiConstants.apiUrl;
      final response = await http.get(Uri.parse('$baseUrl/plans'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          if (!mounted) return;
          setState(() {
            _plans = data['plans'];
            if (widget.initialPlanId != null) {
              final index = _plans.indexWhere((p) => p['id'] == widget.initialPlanId);
              if (index != -1) {
                _selectedPlanIndex = index;
              }
            }
            if (data['gateways'] != null) {
              _gateways = List<String>.from(data['gateways']);
            }
            _isLoading = false;
          });
        }
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _handleSubscribe(dynamic plan, AppState app) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131315), // Very dark, elegant background
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                app.t('Select Payment Method'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                "${app.t('You selected plan')} ${plan['name']} - ${app.t(_billingCycle)}",
                style: const TextStyle(fontSize: 13, color: Colors.white54),
              ),
              const SizedBox(height: 24),
              
              if (_gateways.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No payment methods available.', style: TextStyle(color: Colors.white54)),
                  ),
                ),

              ..._gateways.map((gw) {
                IconData icon;
                String title;
                Color color;
                if (gw == 'stripe') {
                  icon = Icons.credit_card_rounded; title = 'Credit Card (Stripe)'; color = const Color(0xFF5A67D8);
                } else if (gw == 'paypal') {
                  icon = Icons.paypal_rounded; title = 'PayPal'; color = const Color(0xFF3B82F6);
                } else if (gw == '2checkout') {
                  icon = Icons.account_balance_wallet_rounded; title = '2Checkout'; color = const Color(0xFF10B981);
                } else {
                  icon = Icons.payment_rounded; title = gw.toUpperCase(); color = Colors.white54;
                }
                return Column(
                  children: [
                    _buildPaymentOption(
                      icon: icon, title: title, color: color,
                      onTap: () => _initiateCheckout(plan['id'], gw, app),
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              }).toList(),
            ],
          ),
        );
      }
    );
  }

  Widget _buildPaymentOption({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E24), // Subtle card background
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.3),
                ),
              ],
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _initiateCheckout(int planId, String gateway, AppState app) async {
    Navigator.pop(context); // Close modal
    
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator())
    );

    try {
      final sessionId = await _paymentService.checkout(
        planId: planId, 
        gateway: gateway,
        billingCycle: _billingCycle,
      );
      
      if (sessionId != null) {
        // Poll for payment success for up to 2 minutes
        bool verified = false;
        for (int i = 0; i < 40; i++) {
          try {
            verified = await _paymentService.verifySession(sessionId, gateway);
            if (verified) break;
          } catch (e) {
            // Not paid yet, wait and retry
          }
          await Future.delayed(const Duration(seconds: 3));
        }
        
        await app.checkAuth(); // Refresh user data
        
        Navigator.pop(context); // Close loader
        
        if (verified) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(app.t('Payment Successful'))),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(app.t('Payment verification timed out. If you paid, it will reflect shortly.')), backgroundColor: Colors.orange),
            );
          }
        }
      } else {
        Navigator.pop(context); // Close loader
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop(); // Close loader safely
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${app.t('Error')}: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }
  String _getButtonLabel(dynamic selectedPlan, AppState app) {
    if (app.user == null || app.user!['current_plan'] == null) {
      if (selectedPlan['trial_days'] != null && selectedPlan['trial_days'] > 0) {
        return app.t('Start ${selectedPlan['trial_days']}-Day Free Trial');
      }
      return app.t('Subscribe');
    }

    final currentPlanId = app.user!['current_plan']['id'];
    if (selectedPlan['id'] == currentPlanId) {
      return app.t('Current Plan');
    }

    double currentPrice = 0;
    try {
      final cp = _plans.firstWhere((p) => p['id'] == currentPlanId);
      currentPrice = double.parse(cp['monthly_price'].toString());
    } catch (e) {}

    double selectedPrice = 0;
    try {
      selectedPrice = double.parse(selectedPlan['monthly_price'].toString());
    } catch (e) {}

    if (selectedPrice > currentPrice) {
      return app.t('Upgrade');
    } else {
      return app.t('Downgrade');
    }
  }

  bool _isCurrentPlan(dynamic selectedPlan, AppState app) {
    if (app.user == null || app.user!['current_plan'] == null) return false;
    return selectedPlan['id'] == app.user!['current_plan']['id'];
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final selectedPlan = _plans.isNotEmpty && _selectedPlanIndex < _plans.length 
        ? _plans[_selectedPlanIndex] 
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF141416), // Match image exactly
      body: Stack(
        children: [
          // ─── Ambient Glow Background ───
          Positioned(
            top: -100,
            left: MediaQuery.of(context).size.width / 2 - 200,
            child: Container(
              width: 400,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF1E3A8A).withOpacity(0.15),
                    const Color(0xFF141416).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ─── AppBar ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFF202022),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF202022),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          app.t('Subscription'),
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ─── Title ───
                Text(
                  app.t('Your Plan Play From Here'),
                  style: GoogleFonts.ptSerif(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 24),

                // ─── Content ───
                if (_isLoading)
                  const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.blue)))
                else if (_plans.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        app.t('No plans available at the moment.'),
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ),
                  )
                else ...[
                  // ─── Small Tabs Segmented Control ───
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(_plans.length, (index) {
                          final plan = _plans[index];
                          final isSelected = _selectedPlanIndex == index;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedPlanIndex = index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF4A4A4A) : Colors.transparent,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                plan['name'],
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white54,
                                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 15),

                  if (selectedPlan != null && selectedPlan['trial_days'] != null && selectedPlan['trial_days'] > 0)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFF60A5FA), size: 16),
                            const SizedBox(width: 8),
                            Text(
                              app.t('Includes ${selectedPlan['trial_days']}-Day Free Trial'),
                              style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  // ─── Features Card ───
                  if (selectedPlan != null)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B1B1E),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  selectedPlan['name'],
                                  style: GoogleFonts.ptSerif(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Icon(Icons.auto_awesome_rounded, color: Colors.white54, size: 28),
                              ],
                            ),
                            const SizedBox(height: 24),
                            
                            // Feature List with Scroll
                            Expanded(
                              child: RawScrollbar(
                                controller: _featuresScrollController,
                                thumbVisibility: true,
                                trackVisibility: true,
                                thumbColor: Colors.white24,
                                trackColor: Colors.black12,
                                thickness: 4,
                                radius: const Radius.circular(10),
                                crossAxisMargin: 2,
                                padding: const EdgeInsets.only(right: 2),
                                child: SingleChildScrollView(
                                  controller: _featuresScrollController,
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.only(bottom: 140), // Added padding to clear bottom sheet overlap
                                  child: Column(
                                    children: (selectedPlan['features'] as List).map((featureRaw) {
                                      // Robust check for old string-based feature or new Map-based
                                      final isString = featureRaw is String;
                                      final text = isString ? featureRaw : (featureRaw['text']?.toString() ?? '');
                                      final highlight = isString ? null : featureRaw['highlight']?.toString();
                                      
                                      List<InlineSpan> spans = [];
                                      if (highlight != null && highlight.isNotEmpty && text.contains(highlight)) {
                                        final parts = text.split(highlight);
                                        for (int i = 0; i < parts.length; i++) {
                                          spans.add(TextSpan(text: parts[i], style: const TextStyle(color: Colors.white54)));
                                          if (i < parts.length - 1) {
                                            spans.add(TextSpan(
                                              text: highlight, 
                                              style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.w600)
                                            ));
                                          }
                                        }
                                      } else {
                                        spans.add(TextSpan(text: text, style: const TextStyle(color: Colors.white54)));
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 16), // Slightly more spacing for elegance
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Padding(
                                              padding: EdgeInsets.only(top: 2),
                                              child: Icon(
                                                Icons.check_rounded,
                                                size: 18,
                                                color: Colors.white54,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: RichText(
                                                text: TextSpan(
                                                  style: const TextStyle(fontSize: 15, height: 1.4, fontFamily: 'Outfit'),
                                                  children: spans,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 160), // Space for bottom sheet so card doesn't hide behind it
                ],
              ],
            ),
          ),

          // ─── Sticky Bottom Sheet ───
          if (!_isLoading && selectedPlan != null)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B1B1E),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // Monthly Box
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _billingCycle = 'Monthly'),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _billingCycle == 'Monthly' ? Colors.white : Colors.white24,
                                  width: _billingCycle == 'Monthly' ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app.t('Monthly'),
                                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '\$${(selectedPlan['trial_days'] != null && selectedPlan['trial_days'] > 0) ? '0' : (selectedPlan['monthly_discounted_price'] ?? selectedPlan['monthly_price'])}',
                                        style: TextStyle(
                                          color: Colors.white, 
                                          fontSize: 25, 
                                          fontWeight: FontWeight.w900, 
                                          fontFamily: 'Outfit',
                                          shadows: [
                                            Shadow(color: const Color(0xFF60A5FA).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 2)),
                                          ]
                                        ),
                                      ),
                                      if (selectedPlan['monthly_discounted_price'] != null) ...[
                                        const SizedBox(width: 6),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 3),
                                          child: Text(
                                            '\$${selectedPlan['monthly_price']}',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.3),
                                              fontSize: 15,
                                              decoration: TextDecoration.lineThrough,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ),
                                      ]
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Annually Box
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _billingCycle = 'Annually'),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _billingCycle == 'Annually' ? Colors.white : Colors.white24,
                                  width: _billingCycle == 'Annually' ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        app.t('Annually'),
                                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(width: 8),
                                      if (selectedPlan['annual_discount_percentage'] != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1E3A8A).withOpacity(0.5),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            '${selectedPlan['annual_discount_percentage']}% off',
                                            style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '\$${(selectedPlan['trial_days'] != null && selectedPlan['trial_days'] > 0) ? '0' : (selectedPlan['annual_discounted_price'] ?? selectedPlan['annual_price'])}',
                                        style: TextStyle(
                                          color: Colors.white, 
                                          fontSize: 25, 
                                          fontWeight: FontWeight.w900, 
                                          fontFamily: 'Outfit',
                                          shadows: [
                                            Shadow(color: const Color(0xFF60A5FA).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 2)),
                                          ]
                                        ),
                                      ),
                                      if (selectedPlan['annual_discounted_price'] != null) ...[
                                        const SizedBox(width: 6),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 3),
                                          child: Text(
                                            '\$${selectedPlan['annual_price']}',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.3),
                                              fontSize: 15,
                                              decoration: TextDecoration.lineThrough,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ),
                                      ]
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  
                  const SizedBox(height: 20),

                  // Subscribe Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isCurrentPlan(selectedPlan, app) ? null : () => _handleSubscribe(selectedPlan, app),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isCurrentPlan(selectedPlan, app) ? const Color(0xFF333333) : const Color(0xFFE5E5E5),
                        foregroundColor: _isCurrentPlan(selectedPlan, app) ? Colors.white54 : Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        _getButtonLabel(selectedPlan, app),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                    const SizedBox(height: 16),
                    // Footer Texts
                    const SizedBox(height: 8),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(color: Colors.white30, fontSize: 11),
                        children: [
                          TextSpan(text: app.t('By paying, you agree to the ')),
                          TextSpan(
                            text: app.t('Terms of Service'), 
                            style: const TextStyle(color: Colors.white70, decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () => PolicyModal.show(context, PolicyType.terms),
                          ),
                          TextSpan(text: app.t(' and ')),
                          TextSpan(
                            text: app.t('Privacy Policy'), 
                            style: const TextStyle(color: Colors.white70, decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () => PolicyModal.show(context, PolicyType.privacy),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
