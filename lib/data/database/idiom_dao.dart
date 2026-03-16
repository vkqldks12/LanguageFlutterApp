import '../models/idiom.dart';
import 'database_helper.dart';

class IdiomDao {
  final DatabaseHelper _dbHelper;

  IdiomDao(this._dbHelper);

  Future<List<Idiom>> findByCharacter(String character) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT DISTINCT i.* FROM idioms i
      JOIN idiom_characters ic ON i.id = ic.idiom_id
      WHERE ic.character = ?
      ORDER BY i.reading_kr
    ''', [character]);
    return maps.map((m) => Idiom.fromMap(m)).toList();
  }

  Future<Idiom?> getById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'idioms',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Idiom.fromMap(maps.first);
  }

  Future<List<Idiom>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('idioms', orderBy: 'reading_kr');
    return maps.map((m) => Idiom.fromMap(m)).toList();
  }
}
