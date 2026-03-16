import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_helper.dart';
import '../../../data/database/writing_record_dao.dart';
import '../../../data/models/writing_record.dart';

final writingRecordDaoProvider = FutureProvider<WritingRecordDao>((ref) async {
  final db = await DatabaseHelper().database;
  return WritingRecordDao(db);
});

// autoDispose: 화면을 나갈 때 캐시 해제 → 재방문 시 항상 최신 데이터 fetch
final todayRecordsProvider =
    FutureProvider.autoDispose<List<WritingRecord>>((ref) async {
  final dao = await ref.read(writingRecordDaoProvider.future);
  return dao.getTodayRecords();
});
