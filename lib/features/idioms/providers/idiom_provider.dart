import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_helper.dart';
import '../../../data/database/idiom_dao.dart';
import '../../../data/models/idiom.dart';
import '../../../data/repositories/idiom_repository.dart';

/// 데이터베이스 헬퍼 (싱글톤)
final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

/// IdiomDao
final idiomDaoProvider = Provider<IdiomDao>((ref) {
  return IdiomDao(ref.watch(databaseProvider));
});

/// IdiomRepository
final idiomRepositoryProvider = Provider<IdiomRepository>((ref) {
  return IdiomRepository(ref.watch(idiomDaoProvider));
});

/// 특정 한자로 사자성어 검색
final idiomsForCharacterProvider =
    FutureProvider.family<List<Idiom>, String>((ref, character) async {
  final repo = ref.watch(idiomRepositoryProvider);
  return repo.findByCharacter(character);
});
