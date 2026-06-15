import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import '../../../../core/i18n/app_state.dart';
import '../../../../core/services/payment_service.dart';
import '../../../../core/localization/string_extension.dart';
import '../../../../core/localization/translation_provider.dart';
import '../../domain/plan_model.dart';
import '../providers/plans_provider.dart';
import '../providers/gateways_provider.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  final PaymentService _paymentService = PaymentService();
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showPaymentModal(Plan plan, bool isRtl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111113),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Consumer(
              builder: (context, ref, child) {
                final gatewaysAsync = ref.watch(paymentGatewaysProvider);
                
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Payment Method'.tr(ref),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${'You selected plan'.tr(ref)} ${plan.name}",
                      style: const TextStyle(fontSize: 14, color: Colors.white54),
                    ),
                    const SizedBox(height: 24),
                    
                    gatewaysAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, stack) => Text('Error loading gateways', style: TextStyle(color: Colors.red)),
                      data: (gateways) {
                        if (gateways.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: Text('No payment methods available', style: TextStyle(color: Colors.white54))),
                          );
                        }
                        
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (gateways.contains('stripe')) ...[
                              _buildPaymentOption(
                                icon: Icons.credit_card,
                                title: 'Credit Card (Stripe)',
                                color: Colors.indigoAccent,
                                onTap: () => _initiateCheckout(plan.id, 'stripe'),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (gateways.contains('paypal')) ...[
                              _buildPaymentOption(
                                icon: Icons.paypal,
                                title: 'PayPal',
                                color: Colors.blueAccent,
                                onTap: () => _initiateCheckout(plan.id, 'paypal'),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (gateways.contains('checkout') || gateways.contains('checkout.com')) ...[
                              _buildPaymentOption(
                                icon: Icons.shopping_cart,
                                title: 'Checkout.com',
                                color: Colors.greenAccent,
                                onTap: () => _initiateCheckout(plan.id, 'checkout'),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (gateways.contains('2checkout')) ...[
                              _buildPaymentOption(
                                icon: Icons.shopping_bag,
                                title: '2Checkout',
                                color: Colors.orangeAccent,
                                onTap: () => _initiateCheckout(plan.id, '2checkout'),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (gateways.contains('network') || gateways.contains('network international')) ...[
                              _buildPaymentOption(
                                icon: Icons.language,
                                title: 'Network Int.',
                                color: Colors.purpleAccent,
                                onTap: () => _initiateCheckout(plan.id, 'network'),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              }
            ),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _initiateCheckout(int planId, String gateway) async {
    Navigator.pop(context); // Close modal
    
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator())
    );

    try {
      await _paymentService.checkout(planId: planId, gateway: gateway);
      
      // Refresh user data so the sidebar updates instantly
      // We must check if mounted since we use context
      if (!mounted) return;
      await Provider.of<AppState>(context, listen: false).checkAuth();
      
      Navigator.pop(context); // Close loader
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment Successful'.tr(ref))),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loader
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${'Error'.tr(ref)}: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildArrowButton({required IconData icon, required VoidCallback onTap}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Icon(icon, color: Colors.white, size: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Temporary fallback for isRtl using Riverpod if AppState is removed later
    final isRtl = ref.watch(currentLanguageProvider) == 'ar';
    final plansAsync = ref.watch(plansProvider);

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        color: const Color(0xFF0A0A0B),
        child: Stack(
          children: [
            // Ambient Background
            Positioned(
              top: -100,
              left: MediaQuery.of(context).size.width / 2 - 200,
              child: Container(
                width: 400,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4F46E5).withOpacity(0.06),
                ),
              ),
            ),
            
            Column(
              children: [
                const SizedBox(height: 16),
                // Header text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose the Perfect Plan'.tr(ref),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Simple, transparent pricing for advanced intelligence.'.tr(ref),
                        style: const TextStyle(fontSize: 15, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Plans List
                Expanded(
                  child: plansAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text("${'plans.error'.tr(ref)}: $err", style: const TextStyle(color: Colors.white))),
                    data: (plans) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          PageView.builder(
                            controller: _pageController,
                            itemCount: plans.length,
                            itemBuilder: (context, index) {
                              final plan = plans[index];
                              final isPopular = plan.badge?.toLowerCase().contains('popular') ?? false;
                              return AnimatedBuilder(
                                animation: _pageController,
                                builder: (context, child) {
                                  double value = 1.0;
                                  if (_pageController.position.haveDimensions) {
                                    value = _pageController.page! - index;
                                    value = (1 - (value.abs() * 0.15)).clamp(0.0, 1.0);
                                  }
                                  return Center(
                                    child: Transform.scale(
                                      scale: value,
                                      child: Opacity(
                                        opacity: value.clamp(0.5, 1.0),
                                        child: child,
                                      ),
                                    ),
                                  );
                                },
                                child: PlanCardWidget(
                                  plan: plan, 
                                  isPopular: isPopular, 
                                  onSelect: () => _showPaymentModal(plan, isRtl),
                                ),
                              );
                            },
                          ),
                          // Left Arrow
                          Positioned(
                            left: 20,
                            child: _buildArrowButton(
                              icon: Icons.arrow_back_rounded,
                              onTap: () {
                                if (_pageController.position.haveDimensions && _pageController.page! > 0) {
                                  _pageController.previousPage(duration: const Duration(milliseconds: 500), curve: Curves.fastOutSlowIn);
                                }
                              },
                            ),
                          ),
                          // Right Arrow
                          Positioned(
                            right: 8,
                            child: _buildArrowButton(
                              icon: Icons.arrow_forward_rounded,
                              onTap: () {
                                if (_pageController.position.haveDimensions && _pageController.page! < plans.length - 1) {
                                  _pageController.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.fastOutSlowIn);
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    }
                  ),
                ),
                
                const SizedBox(height: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PlanCardWidget extends ConsumerStatefulWidget {
  final Plan plan;
  final bool isPopular;
  final VoidCallback onSelect;

  const PlanCardWidget({super.key, required this.plan, required this.isPopular, required this.onSelect});

  @override
  ConsumerState<PlanCardWidget> createState() => _PlanCardWidgetState();
}

class _PlanCardWidgetState extends ConsumerState<PlanCardWidget> {
  Timer? _timer;
  Duration _timeLeft = Duration.zero;

  @override
  void initState() {
    super.initState();
    if (widget.plan.isDiscountActive && widget.plan.discountEndsAt != null) {
      _calculateTimeLeft();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _calculateTimeLeft();
      });
    }
  }

  void _calculateTimeLeft() {
    final now = DateTime.now();
    if (widget.plan.discountEndsAt!.isAfter(now)) {
      setState(() {
        _timeLeft = widget.plan.discountEndsAt!.difference(now);
      });
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectivePrice = widget.plan.isDiscountActive && widget.plan.discountedPrice != null
        ? widget.plan.discountedPrice!
        : widget.plan.price;
    final isFree = effectivePrice == 0;

    return Container(
      decoration: BoxDecoration(
        color: widget.isPopular ? const Color(0xFF161528) : const Color(0xFF111116),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: widget.isPopular ? const Color(0xFF6366F1).withOpacity(0.6) : Colors.white.withOpacity(0.08),
          width: 1.5,
        ),
        boxShadow: widget.isPopular ? [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.2),
            blurRadius: 50,
            spreadRadius: -5,
          )
        ] : [],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (widget.plan.isDiscountActive && widget.plan.discountPercentage != null)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${widget.plan.discountPercentage}% ' + 'OFF'.tr(ref),
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.plan.badge != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.isPopular ? const Color(0xFF6366F1).withOpacity(0.3) : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: widget.isPopular ? const Color(0xFF6366F1).withOpacity(0.4) : Colors.white.withOpacity(0.1),
                      )
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 12, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          widget.plan.badge!,
                          style: TextStyle(
                            color: widget.isPopular ? const Color(0xFFA5B4FC) : Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                Text(
                  widget.plan.name,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                
                const SizedBox(height: 12),
                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    if (widget.plan.isDiscountActive && widget.plan.discountedPrice != null && widget.plan.discountedPrice != widget.plan.price) ...[
                      Text(
                        '\$${widget.plan.price}',
                        style: const TextStyle(color: Colors.white54, fontSize: 16, decoration: TextDecoration.lineThrough),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      isFree ? 'Free'.tr(ref) : '\$$effectivePrice',
                      style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                
                if (!isFree)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      "/ ${widget.plan.durationInDays == 30 ? 'monthly'.tr(ref) : '${widget.plan.durationInDays} ${'days'.tr(ref)}'}",
                      style: const TextStyle(color: Colors.white54, fontSize: 14),
                    ),
                  ),
                  
                if (widget.plan.isDiscountActive && widget.plan.discountEndsAt != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      border: Border.all(color: Colors.red.withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Offer ends in'.tr(ref),
                          style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildTimeBlock('${_timeLeft.inDays}', 'd'.tr(ref)),
                            const Text(':', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            _buildTimeBlock('${_timeLeft.inHours.remainder(24)}'.padLeft(2, '0'), 'h'.tr(ref)),
                            const Text(':', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            _buildTimeBlock('${_timeLeft.inMinutes.remainder(60)}'.padLeft(2, '0'), 'm'.tr(ref)),
                            const Text(':', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            _buildTimeBlock('${_timeLeft.inSeconds.remainder(60)}'.padLeft(2, '0'), 's'.tr(ref)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Divider(color: Colors.white10),
                ),
                
                Expanded(
                  child: ListView.separated(
                    itemCount: widget.plan.features.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final feature = widget.plan.features[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: widget.isPopular ? const Color(0xFF6366F1).withOpacity(0.3) : Colors.green.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.check, size: 12, color: widget.isPopular ? const Color(0xFFA5B4FC) : Colors.greenAccent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                                children: [
                                  TextSpan(text: feature.name),
                                  if (feature.value.isNotEmpty && feature.value != 'true')
                                    TextSpan(
                                      text: ' ${feature.value}',
                                      style: TextStyle(
                                        color: widget.isPopular ? const Color(0xFFA5B4FC) : Colors.white54,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 20),
                
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: widget.onSelect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isPopular ? const Color(0xFF6366F1) : const Color(0xFF2A2A35),
                      foregroundColor: Colors.white,
                      elevation: widget.isPopular ? 8 : 0,
                      shadowColor: widget.isPopular ? const Color(0xFF6366F1).withOpacity(0.5) : Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isFree 
                          ? 'Start Free'.tr(ref) 
                          : (widget.plan.freeTrialDays != null && widget.plan.freeTrialDays! > 0)
                              ? "${'Start'.tr(ref)} ${widget.plan.freeTrialDays} ${'days free trial'.tr(ref)}"
                              : 'Subscribe Now'.tr(ref),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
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

  Widget _buildTimeBlock(String value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: const TextStyle(color: Colors.redAccent, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.redAccent, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
