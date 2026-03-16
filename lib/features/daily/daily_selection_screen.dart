import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../writing/providers/writing_provider.dart';
import 'providers/daily_hanja_provider.dart';
import 'widgets/daily_hanja_card.dart';

class DailySelectionScreen extends ConsumerWidget {
  const DailySelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(dailyHanjaProvider);

    final today = DateTime.now();
    final weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final dayLabel = weekdays[today.weekday - 1];
    final dateLabel =
        '${today.month}월 ${today.day}일 ($dayLabel)';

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
          '오늘의 한자',
          style: AppTextStyles.headlineMedium,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '오늘 연습할 한자를\n골라볼까요?',
                style: AppTextStyles.headlineLarge,
              ),
              const SizedBox(height: 28),
              Expanded(
                child: dailyAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Text('불러오기 실패: $e'),
                  ),
                  data: (characters) {
                    if (characters.isEmpty) {
                      return const Center(
                        child: Text('추천 한자가 없어요.'),
                      );
                    }
                    return ListView.separated(
                      itemCount: characters.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final character = characters[index];
                        return DailyHanjaCard(
                          character: character,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppConstants.routeWriting,
                              arguments: WritingArguments(
                                character: character,
                                source: WritingEntrySource.dailySelection,
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
