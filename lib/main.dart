import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/character_list/character_list_screen.dart';
import 'features/home/home_screen.dart';
import 'features/idioms/idiom_detail_screen.dart';
import 'features/idioms/idioms_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/daily/daily_selection_screen.dart';
import 'features/daily_summary/daily_summary_screen.dart';
import 'features/writing/writing_screen.dart';
import 'shared/widgets/slide_page_route.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HanjaApp()));
}

class HanjaApp extends StatelessWidget {
  const HanjaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '한자 나라',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppConstants.routeSplash,
      onGenerateRoute: (settings) {
        final routes = <String, Widget Function()>{
          AppConstants.routeSplash: () => const SplashScreen(),
          AppConstants.routeHome: () => const HomeScreen(),
          AppConstants.routeWriting: () => const WritingScreen(),
          AppConstants.routeIdioms: () => const IdiomsScreen(),
          AppConstants.routeIdiomDetail: () => const IdiomDetailScreen(),
          AppConstants.routeCharacterList: () =>
              const CharacterListScreen(),
          AppConstants.routeDailySelection: () =>
              const DailySelectionScreen(),
          AppConstants.routeDailySummary: () => const DailySummaryScreen(),
        };

        final builder = routes[settings.name];
        if (builder == null) return null;

        final page = builder();

        // Splash와 Home은 기본 전환, 나머지는 슬라이드
        if (settings.name == AppConstants.routeSplash ||
            settings.name == AppConstants.routeHome) {
          return MaterialPageRoute(
            builder: (_) => page,
            settings: settings,
          );
        }

        return SlidePageRoute(page: page, settings: settings);
      },
    );
  }
}
