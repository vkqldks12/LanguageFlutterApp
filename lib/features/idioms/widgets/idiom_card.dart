import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/idiom.dart';

class IdiomCard extends StatelessWidget {
  final Idiom idiom;
  final String? highlightCharacter;
  final VoidCallback onTap;

  const IdiomCard({
    super.key,
    required this.idiom,
    this.highlightCharacter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 사자성어 4글자
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 한자 4글자 (해당 글자 하이라이트)
                  Row(
                    children: idiom.characterList.map((char) {
                      final isHighlight = char == highlightCharacter;
                      return Container(
                        width: 44,
                        height: 44,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: isHighlight
                              ? AppColors.accent.withValues(alpha: 0.25)
                              : AppColors.bgCream,
                          borderRadius: BorderRadius.circular(10),
                          border: isHighlight
                              ? Border.all(
                                  color: AppColors.accent,
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            char,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: isHighlight
                                  ? AppColors.textDark
                                  : AppColors.textMedium,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  // 읽기
                  Text(
                    idiom.readingKr,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // 쉬운 뜻
                  Text(
                    idiom.meaningSimple,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textLight,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
