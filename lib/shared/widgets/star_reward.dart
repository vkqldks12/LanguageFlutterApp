import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// 정답 시 별 폭발 + 축하 오버레이 애니메이션
class StarReward extends StatefulWidget {
  final VoidCallback? onComplete;

  const StarReward({super.key, this.onComplete});

  /// 오버레이로 표시
  static void show(BuildContext context, {VoidCallback? onComplete}) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => StarReward(
        onComplete: () {
          entry.remove();
          onComplete?.call();
        },
      ),
    );

    overlay.insert(entry);
  }

  @override
  State<StarReward> createState() => _StarRewardState();
}

class _StarRewardState extends State<StarReward>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _rotateAnim;

  final _random = Random();
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();

    // 메인 별 애니메이션
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeOut,
    ));

    _fadeAnim = Tween(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    _rotateAnim = Tween(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: Curves.easeOut,
      ),
    );

    // 파티클 애니메이션
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _particles = List.generate(12, (_) => _Particle(_random));

    _mainController.forward();
    _particleController.forward();

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: Listenable.merge([_mainController, _particleController]),
          builder: (context, _) {
            return CustomPaint(
              size: size,
              painter: _StarRewardPainter(
                scale: _scaleAnim.value,
                fade: _fadeAnim.value,
                rotation: _rotateAnim.value,
                particleProgress: _particleController.value,
                particles: _particles,
                center: Offset(size.width / 2, size.height / 2),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final Color color;

  _Particle(Random random)
      : angle = random.nextDouble() * 2 * pi,
        speed = 80 + random.nextDouble() * 120,
        size = 4 + random.nextDouble() * 8,
        color = [
          AppColors.accent,
          AppColors.primary,
          AppColors.secondary,
          AppColors.strokeActive,
        ][random.nextInt(4)];
}

class _StarRewardPainter extends CustomPainter {
  final double scale;
  final double fade;
  final double rotation;
  final double particleProgress;
  final List<_Particle> particles;
  final Offset center;

  _StarRewardPainter({
    required this.scale,
    required this.fade,
    required this.rotation,
    required this.particleProgress,
    required this.particles,
    required this.center,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 파티클 그리기
    for (final p in particles) {
      final dx = cos(p.angle) * p.speed * particleProgress;
      final dy = sin(p.angle) * p.speed * particleProgress;
      final opacity = (1.0 - particleProgress).clamp(0.0, 1.0);

      canvas.drawCircle(
        center + Offset(dx, dy),
        p.size * (1.0 - particleProgress * 0.5),
        Paint()..color = p.color.withValues(alpha: opacity),
      );
    }

    // 메인 별 그리기
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * pi);
    canvas.scale(scale);

    _drawStar(canvas, 40, Paint()..color = AppColors.accent.withValues(alpha: fade));

    canvas.restore();
  }

  void _drawStar(Canvas canvas, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 72 - 90) * pi / 180;
      final innerAngle = ((i * 72) + 36 - 90) * pi / 180;
      final outerX = cos(outerAngle) * radius;
      final outerY = sin(outerAngle) * radius;
      final innerX = cos(innerAngle) * radius * 0.4;
      final innerY = sin(innerAngle) * radius * 0.4;

      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarRewardPainter oldDelegate) => true;
}
