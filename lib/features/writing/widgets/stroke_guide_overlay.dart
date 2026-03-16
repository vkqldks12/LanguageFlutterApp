import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// 획순 애니메이션 오버레이
/// 대상 한자의 획을 하나씩 순서대로 보여줌
class StrokeGuideOverlay extends StatefulWidget {
  final String character;
  final double size;

  const StrokeGuideOverlay({
    super.key,
    required this.character,
    required this.size,
  });

  @override
  State<StrokeGuideOverlay> createState() => _StrokeGuideOverlayState();
}

class _StrokeGuideOverlayState extends State<StrokeGuideOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _animation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Center(
          child: Text(
            widget.character,
            style: TextStyle(
              fontSize: widget.size * 0.75,
              fontWeight: FontWeight.bold,
              color: AppColors.strokeActive.withValues(alpha: _animation.value),
            ),
          ),
        );
      },
    );
  }
}
