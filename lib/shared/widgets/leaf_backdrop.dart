import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class LeafBackdrop extends StatelessWidget {
  const LeafBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -48,
          right: -38,
          child: _LeafBlob(size: 180, opacity: 0.26),
        ),
        Positioned(
          top: 120,
          left: -84,
          child: _LeafBlob(size: 210, opacity: 0.18),
        ),
        Positioned(
          bottom: 96,
          right: -84,
          child: _LeafBlob(size: 220, opacity: 0.16),
        ),
        child,
      ],
    );
  }
}

class _LeafBlob extends StatelessWidget {
  const _LeafBlob({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.55,
      child: Icon(
        Icons.eco,
        size: size,
        color: AppColors.green.withValues(alpha: opacity),
      ),
    );
  }
}
