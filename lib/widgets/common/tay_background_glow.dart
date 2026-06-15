import 'dart:ui';
import 'package:flutter/material.dart';

class TayBackgroundGlow extends StatelessWidget {
  final Widget child;

  const TayBackgroundGlow({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -MediaQuery.of(context).size.height * 0.1,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              height: MediaQuery.of(context).size.height * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1D4ED8).withOpacity(0.04),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 150, sigmaY: 150),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
