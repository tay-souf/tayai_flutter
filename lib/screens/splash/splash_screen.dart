import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../widgets/tayai_avatar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  final List<String> _loadingPhrasesEn = [
    'Initializing TayAI Engine...',
    'Loading Neural Networks...',
    'Preparing Premium Experience...',
    'Almost Ready...',
  ];
  
  final List<String> _loadingPhrasesAr = [
    'جاري تهيئة محرك TayAI...',
    'يتم تحميل الشبكات العصبية...',
    'تجهيز التجربة الفاخرة...',
    'جاهز تقريباً...',
  ];
  
  int _currentPhraseIndex = 0;
  Timer? _timer;
  late AnimationController _progressCtrl;

  @override
  void initState() {
    super.initState();
    _startPhraseRotation();
    
    // Smooth 6.5s progress bar animation
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6500),
    )..forward().then((_) {
      if (mounted) {
        context.read<AppState>().completeSplash();
      }
    });
  }

  void _startPhraseRotation() {
    _timer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (mounted) {
        setState(() {
          _currentPhraseIndex = (_currentPhraseIndex + 1) % _loadingPhrasesEn.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isRtl = app.isRtl;
    final phrases = isRtl ? _loadingPhrasesAr : _loadingPhrasesEn;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0C0D14), Color(0xFF000000)],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // AI Stars Background Animation
              AnimatedBuilder(
                animation: _progressCtrl,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _StarsPainter(_progressCtrl.value),
                  );
                },
              ),
              
              // Main Content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const TayAIAvatar(size: 130, isAnimated: true, forceDefault: true),
                    const SizedBox(height: 56),
                    
                    // Elegant Loading Text
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        phrases[_currentPhraseIndex],
                        key: ValueKey<int>(_currentPhraseIndex),
                        style: TextStyle(
                          color: const Color(0xFFB0B0B0),
                          fontSize: 16,
                          fontFamily: isRtl ? 'Tajawal' : 'Outfit',
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // World-class Horizontal Loading Bar
                    Container(
                      width: 220,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.white12,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: AnimatedBuilder(
                          animation: _progressCtrl,
                          builder: (context, child) {
                            return LinearProgressIndicator(
                              value: _progressCtrl.value,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF60A5FA)),
                              backgroundColor: Colors.transparent,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  final double animationValue;

  _StarsPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final random = math.Random(42); // Fixed seed for consistent star positions

    for (int i = 0; i < 25; i++) {
      // Random position
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      
      // Random size
      final starSize = random.nextDouble() * 10 + 4;
      
      // Twinkle & Float effect based on animationValue
      final offset = math.sin((animationValue * math.pi * 4) + i) * 15;
      
      // Opacity peaks at 0.3 as requested by user
      final opacity = ((math.sin((animationValue * math.pi * 8) + i) + 1) / 2) * 0.3;
      
      paint.color = Colors.white.withOpacity(opacity);

      canvas.save();
      // Slowly float upwards while wobbling gently
      canvas.translate(x, y - (animationValue * 100) + offset); 
      
      // Draw TayAI 4-point star shape
      final path = Path();
      path.moveTo(0, -starSize);
      path.quadraticBezierTo(0, 0, starSize, 0);
      path.quadraticBezierTo(0, 0, 0, starSize);
      path.quadraticBezierTo(0, 0, -starSize, 0);
      path.quadraticBezierTo(0, 0, 0, -starSize);
      path.close();

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
