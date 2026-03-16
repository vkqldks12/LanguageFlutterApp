import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/recognition_result.dart';

/// 인식 결과 바텀시트
class RecognitionResultSheet extends StatelessWidget {
  final List<RecognitionResult> results;
  final void Function(String character) onSelect;

  const RecognitionResultSheet({
    super.key,
    required this.results,
    required this.onSelect,
  });

  /// 바텀시트 표시 헬퍼
  static Future<String?> show(
    BuildContext context,
    List<RecognitionResult> results,
  ) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => RecognitionResultSheet(
        results: results,
        onSelect: (character) => Navigator.pop(context, character),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: const BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 핸들바
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.strokeGuide,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // 제목
          const Text(
            '어떤 한자를 쓴 건가요?',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '아래에서 쓴 한자를 골라주세요',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 24),

          // 후보 한자 목록
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: results.map((result) {
              return _CandidateButton(
                character: result.character,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onSelect(result.character);
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // 다시 쓰기 버튼
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '다시 써볼래요',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateButton extends StatefulWidget {
  final String character;
  final VoidCallback onTap;

  const _CandidateButton({
    required this.character,
    required this.onTap,
  });

  @override
  State<_CandidateButton> createState() => _CandidateButtonState();
}

class _CandidateButtonState extends State<_CandidateButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween(begin: 1.0, end: 0.9).animate(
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
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(
          scale: _scale.value,
          child: child,
        ),
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.bgCream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.strokeGuide,
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              widget.character,
              style: AppTextStyles.hanjaSmall,
            ),
          ),
        ),
      ),
    );
  }
}
