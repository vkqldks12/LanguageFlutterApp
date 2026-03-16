import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/hanja_character.dart';
import '../../character_list/providers/character_list_provider.dart';

/// 오늘의 추천 한자 4개를 반환하는 Provider.
///
/// 알고리즘:
/// 1. 전체 한자 목록을 (연도 × 1000 + 해당연도 주차)를 시드로 결정론적 셔플
/// 2. 셔플된 목록을 7등분(요일별 4개씩)
/// 3. 오늘 요일(weekday 1=월~7=일)에 해당하는 슬롯 반환
/// → 같은 날 앱을 여러 번 열어도 동일한 4개, 날짜가 바뀌면 자동으로 다른 한자
final dailyHanjaProvider = FutureProvider<List<HanjaCharacter>>((ref) async {
  final all = await ref.watch(allCharactersProvider.future);
  if (all.isEmpty) return [];

  final today = DateTime.now();
  final startOfYear = DateTime(today.year, 1, 1);
  final weekOfYear = today.difference(startOfYear).inDays ~/ 7;
  final seed = today.year * 1000 + weekOfYear;

  // 28개(4개 × 7일) 슬롯을 채울 가상 풀 생성 (한자 수가 부족하면 순환)
  const totalSlots = 28;
  final pool = <HanjaCharacter>[];
  while (pool.length < totalSlots) {
    pool.addAll(all);
  }

  // 결정론적 셔플
  final rng = Random(seed);
  pool.shuffle(rng);

  // 요일 슬롯에서 4개 추출 (weekday: 1=월, 7=일)
  final dayIndex = today.weekday - 1; // 0~6
  final start = dayIndex * 4;

  // 같은 날 4개 중 중복 제거
  final seen = <String>{};
  final result = <HanjaCharacter>[];
  for (int i = start; i < pool.length && result.length < 4; i++) {
    if (seen.add(pool[i].character)) {
      result.add(pool[i]);
    }
  }

  return result;
});
