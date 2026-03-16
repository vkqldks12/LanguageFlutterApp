import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class HanjaCanvas extends StatelessWidget {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final String? guideCharacter;
  final void Function(Offset) onPanStart;
  final void Function(Offset) onPanUpdate;
  final VoidCallback onPanEnd;

  const HanjaCanvas({
    super.key,
    required this.strokes,
    required this.currentStroke,
    this.guideCharacter,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;

        return Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.bgCanvas,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.strokeGuide.withValues(alpha: 0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: GestureDetector(
                onPanStart: (details) =>
                    onPanStart(details.localPosition),
                onPanUpdate: (details) =>
                    onPanUpdate(details.localPosition),
                onPanEnd: (_) => onPanEnd(),
                child: CustomPaint(
                  size: Size(size, size),
                  painter: _HanjaCanvasPainter(
                    strokes: strokes,
                    currentStroke: currentStroke,
                    guideCharacter: guideCharacter,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HanjaCanvasPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final String? guideCharacter;

  _HanjaCanvasPainter({
    required this.strokes,
    required this.currentStroke,
    this.guideCharacter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);

    if (guideCharacter != null) {
      _drawGuideCharacter(canvas, size);
    }

    _drawStrokes(canvas, size);
  }

  /// 田 그리드 배경
  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.strokeGuide.withValues(alpha: 0.4)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final dashPaint = Paint()
      ..color = AppColors.strokeGuide.withValues(alpha: 0.3)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    // 외곽 테두리
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint,
    );

    // 가로 중심선 (점선)
    _drawDashedLine(
      canvas,
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      dashPaint,
    );

    // 세로 중심선 (점선)
    _drawDashedLine(
      canvas,
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      dashPaint,
    );

    // 대각선 (점선)
    _drawDashedLine(
      canvas,
      Offset.zero,
      Offset(size.width, size.height),
      dashPaint..color = AppColors.strokeGuide.withValues(alpha: 0.15),
    );
    _drawDashedLine(
      canvas,
      Offset(size.width, 0),
      Offset(0, size.height),
      dashPaint,
    );
  }

  void _drawDashedLine(
      Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashLength = 8.0;
    const gapLength = 5.0;
    final totalLength = (end - start).distance;
    final direction = (end - start) / totalLength;

    double drawn = 0;
    while (drawn < totalLength) {
      final segEnd =
          (drawn + dashLength).clamp(0.0, totalLength);
      canvas.drawLine(
        start + direction * drawn,
        start + direction * segEnd,
        paint,
      );
      drawn += dashLength + gapLength;
    }
  }

  /// 가이드 한자 (연한 회색으로 표시)
  void _drawGuideCharacter(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: guideCharacter,
        style: TextStyle(
          fontSize: size.width * 0.75,
          fontWeight: FontWeight.bold,
          color: AppColors.strokeGuide.withValues(alpha: 0.35),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );
  }

  /// 사용자가 그린 획
  void _drawStrokes(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.strokeUser
      ..strokeWidth = AppConstants.canvasStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // 완료된 획
    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    // 현재 그리고 있는 획
    if (currentStroke.length >= 2) {
      final path = Path()
        ..moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (int i = 1; i < currentStroke.length; i++) {
        path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HanjaCanvasPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.currentStroke != currentStroke ||
        oldDelegate.guideCharacter != guideCharacter;
  }
}
