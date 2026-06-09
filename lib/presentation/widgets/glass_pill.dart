import 'dart:ui';

import 'package:flutter/material.dart';

/// Frosted-glass pill used for badges that float over recipe images.
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.child,
    this.tint = Colors.white,
    this.opacity = 0.22,
  });

  final Widget child;
  final Color tint;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: tint.withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: child,
        ),
      ),
    );
  }
}
