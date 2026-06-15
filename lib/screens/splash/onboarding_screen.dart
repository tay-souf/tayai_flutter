// ═══════════════════════════════════════════
//  TayAI Flutter — Splash Screen
//  ترجمة Splash.tsx بالضبط
// ═══════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  int _step = 0;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  List<Map<String, String>> _getSlides(AppState app) {
    if (app.mobileConfig.containsKey('onboarding') && app.mobileConfig['onboarding'].isNotEmpty) {
      final List dynamicSlides = app.mobileConfig['onboarding'];
      return dynamicSlides.map((slide) => {
        'title': slide['title']?.toString() ?? '',
        'desc': slide['description']?.toString() ?? '',
        'element': slide['highlight_text']?.toString() ?? 'TAY',
      }).toList();
    }
    
    // Default fallback
    if (app.lang == 'ar') {
      return [
        {
          'title': 'محرك TayAI',
          'desc': 'طبقة ذكاء اصطناعي فاخرة، مُصممة بدقة متناهية لرفع مستوى الإنتاج والابداع.',
          'element': 'طَيْ',
        },
        {
          'title': 'إمكانيات بلا حدود',
          'desc': 'صمم أكوادك ببراعة، ابنِ الهياكل البرمجية المعقدة، وولّد المحادثات بسلاسة لامثيل لها.',
          'element': 'A.I',
        },
      ];
    }
    return [
      {
        'title': 'TayAI Engine',
        'desc': 'An ultra-premium intelligence layer designed perfectly for high-performance creativity.',
        'element': 'TAY',
      },
      {
        'title': 'Limitless Potential',
        'desc': 'Produce perfect syntax, generate architectural structures, and design visually in sheer elegance.',
        'element': 'A.I',
      },
    ];
  }

  void _handleNext(AppState app) {
    final slides = _getSlides(app);
    if (_step < slides.length - 1) {
      _animCtrl.forward(from: 0);
      setState(() => _step++);
    } else {
      app.completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final slides = _getSlides(app);
    final slide = slides[_step];
    final isRtl = app.isRtl;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── Logo Circle ────────────────────────
                    Container(
                      width: 128,
                      height: 128,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.15),
                            blurRadius: 48,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(0.1),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: Text(
                              slide['element']!,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                fontFamily: isRtl ? 'Tajawal' : 'Outfit',
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // ── Title + Description (Animated) ─────
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: Column(
                          children: [
                            Text(
                              slide['title']!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.w300,
                                fontFamily: isRtl ? 'Tajawal' : 'Outfit',
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide['desc']!,
                              style: TextStyle(
                                color: const Color(0xFFA3A3A3),
                                fontSize: 16,
                                fontFamily: isRtl ? 'Tajawal' : 'Outfit',
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 64),

                    // ── Dot Indicators ────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        slides.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOut,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _step ? 40 : 8,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _step
                                ? Colors.white
                                : const Color(0xFF333333),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // ── Continue Button ───────────────────
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: () => _handleNext(app),
                        child: AnimatedScale(
                          scale: 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.15),
                                  blurRadius: 32,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _step == slides.length - 1
                                      ? app.t('common.start')
                                      : app.t('common.continue'),
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: isRtl ? 'Tajawal' : 'Outfit',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isRtl
                                      ? Icons.arrow_back_rounded
                                      : Icons.arrow_forward_rounded,
                                  color: Colors.black,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
