import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static const bodyLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.normal,
    color: AppColors.textDark,
  );

  static const bodyMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textMedium,
  );

  static const labelLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.bgWhite,
  );

  /// 한자 대형 표시용
  static const hanjaDisplay = TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  /// 한자 중형 표시용
  static const hanjaMedium = TextStyle(
    fontSize: 64,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  /// 한자 소형 표시용 (카드 등)
  static const hanjaSmall = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );
}
