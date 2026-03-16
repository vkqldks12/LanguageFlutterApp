import 'package:sqflite/sqflite.dart';

import '../models/writing_record.dart';

class WritingRecordDao {
  final Database db;

  WritingRecordDao(this.db);

  Future<void> insert(WritingRecord record) async {
    await db.insert('writing_records', record.toMap());
  }

  Future<List<WritingRecord>> getTodayRecords() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).toIso8601String();
    final end =
        DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();

    final maps = await db.query(
      'writing_records',
      where: 'written_at >= ? AND written_at <= ?',
      whereArgs: [start, end],
      orderBy: 'written_at DESC',
    );
    return maps.map(WritingRecord.fromMap).toList();
  }
}
