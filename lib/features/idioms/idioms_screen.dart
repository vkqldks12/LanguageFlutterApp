import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'providers/idiom_provider.dart';
import 'widgets/idiom_card.dart';

class IdiomsScreen extends ConsumerWidget {
  const IdiomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ModalRoute.of(context)?.settings.arguments as String?;

    if (character == null) {
      return const Scaffold(
        body: Center(child: Text('한자를 선택해주세요')),
      );
    }

    final idiomsAsync = ref.watch(idiomsForCharacterProvider(character));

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
        title: Text(
          '$character 사자성어',
          style: AppTextStyles.headlineMedium,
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
      body: idiomsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.primary),
              const SizedBox(height: 12),
              Text('오류가 발생했어요\n$error',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
        data: (idioms) {
          if (idioms.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        character,
                        style: AppTextStyles.hanjaMedium.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '아직 이 한자의 사자성어가 없어요',
                    style: AppTextStyles.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '다른 한자를 써보아요!',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppConstants.routeDailySelection,
                        (route) =>
                            route.settings.name == AppConstants.routeHome,
                      );
                    },
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('오늘의 한자 써보기'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.bgWhite,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // 상단 한자 뱃지
              Container(
                margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.bgWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          character,
                          style: AppTextStyles.hanjaSmall.copyWith(
                            color: AppColors.bgWhite,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${idioms.length}개의 사자성어를 찾았어요!',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.bgWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '눌러서 자세히 알아보아요',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 사자성어 리스트
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  itemCount: idioms.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final idiom = idioms[index];
                    return IdiomCard(
                      idiom: idiom,
                      highlightCharacter: character,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppConstants.routeIdiomDetail,
                          arguments: idiom,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
