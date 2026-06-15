// ═══════════════════════════════════════════════════════════════════════════════
//  TayAI — AI Avatar Widget (Ultra Premium Glassmorphism)
// ═══════════════════════════════════════════════════════════════════════════════

import 'dart:math' as math;
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/i18n/app_state.dart';

class TayAIAvatar extends StatefulWidget {
  final double size;
  final bool isAnimated;
  final bool forceDefault;

  const TayAIAvatar({
    super.key,
    this.size = 40.0,
    this.isAnimated = true,
    this.forceDefault = false,
  });

  @override
  State<TayAIAvatar> createState() => _TayAIAvatarState();
}

class _TayAIAvatarState extends State<TayAIAvatar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _glowAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.3, end: 0.8).chain(CurveTween(curve: Curves.easeInOut)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 0.3).chain(CurveTween(curve: Curves.easeInOut)), weight: 50),
    ]).animate(_controller);

    if (widget.isAnimated) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(TayAIAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimated != oldWidget.isAnimated) {
      if (widget.isAnimated) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final avatarUrl = widget.forceDefault ? null : app.mobileConfig['branding']?['avatar_url'];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: widget.isAnimated
                ? [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(_glowAnimation.value),
                      blurRadius: widget.size * 0.5,
                      spreadRadius: widget.size * 0.05,
                    ),
                  ]
                : [],
          ),
          child: ClipOval(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Glassmorphism Blue Gradient Background
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF3B82F6).withOpacity(0.65), // Blue
                        const Color(0xFF4F46E5).withOpacity(0.85), // Indigo
                      ],
                    ),
                  ),
                ),
                // Blur filter for glass effect
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: Colors.transparent),
                ),
                // Glossy Border reflection
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: widget.size * 0.025,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.5),
                        Colors.white.withOpacity(0.0),
                        Colors.white.withOpacity(0.0),
                        Colors.white.withOpacity(0.2),
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ),
                  ),
                ),
                // Content (Network Image or Default Animated Logo)
                if (avatarUrl != null && avatarUrl.toString().isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: avatarUrl.toString(),
                    fit: BoxFit.cover,
                    placeholder: (_, __) => _buildAnimatedLogo(),
                    errorWidget: (_, __, ___) => _buildAnimatedLogo(),
                  )
                else
                  _buildAnimatedLogo(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedLogo() {
    return CustomPaint(
      painter: TayAILogoPainter(
        animationValue: widget.isAnimated ? _controller.value : 0.0,
      ),
    );
  }
}

class TayAILogoPainter extends CustomPainter {
  final double animationValue;

  TayAILogoPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Save layer for the blending mode (Punching a hole)
    canvas.saveLayer(Offset.zero & size, Paint());

    // 2. Draw beautifully curved 'T' using Nunito Font
    final textStyle = GoogleFonts.nunito(
      color: Colors.white,
      fontSize: size.width * 0.7,
      fontWeight: FontWeight.w900,
    );
    final textSpan = TextSpan(text: 'T', style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    // Calculate position (No floating animation, perfectly static)
    // We fine-tune the offset because fonts have invisible padding, and we want perfect visual centering
    // The star on the right adds visual weight, so we shift slightly LEFT to balance it.
    // Fonts also have padding below for descenders, so we shift DOWN to compensate.
    final textOffset = Offset(
      (size.width - textPainter.width) / 2 - (size.width * 0.02), // Shift LEFT slightly
      (size.height - textPainter.height) / 2 + (size.height * 0.05), // Shift DOWN
    );

    // Draw the T
    textPainter.paint(canvas, textOffset);

    // 3. Punch a hole in the 'T' to create the "Cut" (motaqati3 - bite)
    final cutPaint = Paint()..blendMode = BlendMode.clear;
    
    // Position the hole pushed in slightly from the extreme right edge.
    // Almost in the middle of the right arm, but closer to the right!
    final holeX = textOffset.dx + textPainter.width * 0.82; 
    final holeY = textOffset.dy + textPainter.height * 0.22; // Vertical center of the crossbar
    final holeRadius = size.width * 0.075; // Small precise hole
    
    canvas.drawCircle(Offset(holeX, holeY), holeRadius, cutPaint);

    // End save layer (everything outside the hole remains, the hole becomes fully transparent to the glass background)
    canvas.restore();

    // 4. Draw the Magical AI Star spinning exactly inside the cutout hole!
    final starPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);

    canvas.save();
    canvas.translate(holeX, holeY); // Move to the center of the cutout
    canvas.rotate(animationValue * 4 * math.pi); // Spin continuously like a wheel

    final starRadius = holeRadius * 0.85; // Star fits perfectly inside the bite
    
    final starPath = Path();
    starPath.moveTo(0, -starRadius);
    starPath.quadraticBezierTo(starRadius * 0.15, -starRadius * 0.15, starRadius, 0);
    starPath.quadraticBezierTo(starRadius * 0.15, starRadius * 0.15, 0, starRadius);
    starPath.quadraticBezierTo(-starRadius * 0.15, starRadius * 0.15, -starRadius, 0);
    starPath.quadraticBezierTo(-starRadius * 0.15, -starRadius * 0.15, 0, -starRadius);
    starPath.close();

    canvas.drawPath(starPath, starPaint);
    
    // Draw secondary orbital star rotating inside the cutout
    final tinyRadius = starRadius * 0.35;
    final orbitDist = starRadius * 1.5;
    canvas.translate(math.cos(animationValue * -6 * math.pi) * orbitDist, math.sin(animationValue * -6 * math.pi) * orbitDist);
    canvas.rotate(animationValue * -8 * math.pi);
    
    final tinyPath = Path();
    tinyPath.moveTo(0, -tinyRadius);
    tinyPath.quadraticBezierTo(tinyRadius * 0.2, -tinyRadius * 0.2, tinyRadius, 0);
    tinyPath.quadraticBezierTo(tinyRadius * 0.2, tinyRadius * 0.2, 0, tinyRadius);
    tinyPath.quadraticBezierTo(-tinyRadius * 0.2, tinyRadius * 0.2, -tinyRadius, 0);
    tinyPath.quadraticBezierTo(-tinyRadius * 0.2, -tinyRadius * 0.2, 0, -tinyRadius);
    tinyPath.close();

    canvas.drawPath(tinyPath, Paint()..color = Colors.white.withOpacity(0.9));

    canvas.restore();
  }

  @override
  bool shouldRepaint(TayAILogoPainter oldDelegate) => oldDelegate.animationValue != animationValue;
}
