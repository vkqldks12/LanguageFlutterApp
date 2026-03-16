import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/idiom.dart';

class IdiomDetailScreen extends StatelessWidget {
  const IdiomDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final idiom = ModalRoute.of(context)?.settings.arguments as Idiom?;

    if (idiom == null) {
      return const Scaffold(
        body: Center(child: Text('사자성어 정보가 없어요')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textDark,
            ),
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppConstants.routeHome,
              (route) => false,
            ),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.bgWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.home_rounded,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),

            // 한자 4글자 크게 표시
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: idiom.characterList.map((char) {
                return Container(
                  width: 72,
                  height: 72,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.bgWhite,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      char,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // 읽기
            Text(
              idiom.readingKr,
              style: AppTextStyles.headlineLarge.copyWith(
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 32),

            // 쉬운 설명 카드
            _InfoCard(
              icon: Icons.child_care_rounded,
              iconColor: AppColors.accent,
              title: '쉬운 뜻',
              content: idiom.meaningSimple,
            ),

            const SizedBox(height: 16),

            // 원래 뜻 카드
            _InfoCard(
              icon: Icons.menu_book_rounded,
              iconColor: AppColors.secondary,
              title: '자세한 뜻',
              content: idiom.meaningKr,
            ),

            // 예문 카드
            if (idiom.exampleSentence != null) ...[
              const SizedBox(height: 16),
              _InfoCard(
                icon: Icons.format_quote_rounded,
                iconColor: AppColors.strokeActive,
                title: '이렇게 써요',
                content: idiom.exampleSentence!,
              ),
            ],

            const SizedBox(height: 32),

            // 한자 개별 설명
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '글자 하나씩 알아보기',
                style: AppTextStyles.titleLarge,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: idiom.characterList.asMap().entries.map((entry) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: entry.key < idiom.characterList.length - 1
                          ? 8
                          : 0,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bgWhite,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${entry.key + 1}번째',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String content;

  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Text(title, style: AppTextStyles.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: AppTextStyles.bodyLarge.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
