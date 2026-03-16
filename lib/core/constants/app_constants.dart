class AppConstants {
  AppConstants._();

  // 애니메이션 지속시간
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);
  static const Duration strokeAnimationDuration = Duration(milliseconds: 500);

  // 캔버스
  static const double canvasStrokeWidth = 4.0;
  static const double canvasMinSize = 300.0;

  // 터치 타겟 최소 크기 (아이용)
  static const double minTouchTarget = 48.0;

  // 라우트 이름
  static const String routeSplash = '/';
  static const String routeHome = '/home';
  static const String routeWriting = '/writing';
  static const String routeIdioms = '/idioms';
  static const String routeIdiomDetail = '/idiom-detail';
  static const String routeCharacterList = '/character-list';
  static const String routeDailySelection = '/daily-selection';
  static const String routeDailySummary = '/daily-summary';
}
