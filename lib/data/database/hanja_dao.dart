import '../models/hanja_character.dart';
import 'database_helper.dart';

class HanjaDao {
  final DatabaseHelper _dbHelper;

  HanjaDao(this._dbHelper);

  Future<List<HanjaCharacter>> getByGradeLevel(int gradeLevel) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'hanja_characters',
      where: 'grade_level = ?',
      whereArgs: [gradeLevel],
      orderBy: 'stroke_count ASC, meaning_kr ASC',
    );
    return maps.map((m) => HanjaCharacter.fromMap(m)).toList();
  }

  Future<HanjaCharacter?> getByCharacter(String character) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'hanja_characters',
      where: 'character = ?',
      whereArgs: [character],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return HanjaCharacter.fromMap(maps.first);
  }

  Future<List<HanjaCharacter>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'hanja_characters',
      orderBy: 'grade_level DESC, stroke_count ASC',
    );
    return maps.map((m) => HanjaCharacter.fromMap(m)).toList();
  }

  Future<List<int>> getAvailableGradeLevels() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT DISTINCT grade_level FROM hanja_characters ORDER BY grade_level DESC',
    );
    return result.map((m) => m['grade_level'] as int).toList();
  }
}
