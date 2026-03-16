import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_helper.dart';
import '../../../data/database/hanja_dao.dart';
import '../../../data/models/hanja_character.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

final hanjaDaoProvider = Provider<HanjaDao>((ref) {
  return HanjaDao(ref.watch(databaseHelperProvider));
});

/// 급수별 한자 목록
final characterListProvider =
    FutureProvider.family<List<HanjaCharacter>, int>((ref, gradeLevel) async {
  final dao = ref.watch(hanjaDaoProvider);
  return dao.getByGradeLevel(gradeLevel);
});

/// 전체 한자 목록
final allCharactersProvider =
    FutureProvider<List<HanjaCharacter>>((ref) async {
  final dao = ref.watch(hanjaDaoProvider);
  return dao.getAll();
});

/// 현재 선택된 급수
final selectedGradeProvider = StateProvider<int>((ref) => 8);
