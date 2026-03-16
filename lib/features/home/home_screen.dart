import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/feature_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // 인사말 영역
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text(
                        '漢',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '한자 나라',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        '오늘도 한자를 배워볼까요?',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 48),

              // 메인 기능 버튼들
              FeatureButton(
                title: '한자 쓰기',
                subtitle: '손으로 직접 한자를 써보아요',
                icon: Icons.edit_rounded,
                color: AppColors.primary,
                onTap: () {
                  Navigator.pushNamed(context, AppConstants.routeDailySelection);
                },
              ),

              const SizedBox(height: 20),

              FeatureButton(
                title: '한자 목록',
                subtitle: '배울 수 있는 한자를 살펴보아요',
                icon: Icons.grid_view_rounded,
                color: AppColors.secondary,
                onTap: () {
                  Navigator.pushNamed(
                      context, AppConstants.routeCharacterList);
                },
              ),

              const SizedBox(height: 20),

              FeatureButton(
                title: '일일 정리',
                subtitle: '오늘 쓴 한자를 확인해보아요',
                icon: Icons.bar_chart_rounded,
                color: AppColors.strokeActive,
                onTap: () {
                  Navigator.pushNamed(context, AppConstants.routeDailySummary);
                },
              ),

              const Spacer(),

              // 하단 학습 현황 카드
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.secondary,
                      AppColors.secondary.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.accent,
                      size: 36,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '8급 한자 도전 중!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.bgWhite,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '기초 한자 50자를 배워보아요',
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

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
