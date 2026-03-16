import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'hanja_app.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hanja_characters (
        id INTEGER PRIMARY KEY,
        character TEXT NOT NULL UNIQUE,
        meaning_kr TEXT NOT NULL,
        meaning_en TEXT,
        stroke_count INTEGER NOT NULL,
        grade_level INTEGER NOT NULL,
        stroke_order_svg TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE idioms (
        id INTEGER PRIMARY KEY,
        characters TEXT NOT NULL,
        reading_kr TEXT NOT NULL,
        meaning_kr TEXT NOT NULL,
        meaning_simple TEXT NOT NULL,
        example_sentence TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE idiom_characters (
        idiom_id INTEGER NOT NULL,
        character TEXT NOT NULL,
        position INTEGER NOT NULL,
        FOREIGN KEY (idiom_id) REFERENCES idioms(id)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_idiom_char ON idiom_characters(character)',
    );

    await _createWritingRecordsTable(db);
    await _seedData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createWritingRecordsTable(db);
    }
  }

  Future<void> _createWritingRecordsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS writing_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        character TEXT NOT NULL,
        meaning_kr TEXT NOT NULL,
        strokes_written INTEGER NOT NULL,
        total_strokes INTEGER NOT NULL,
        written_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedData(Database db) async {
    // 8급 기초 한자 시드 데이터
    final hanjaJson =
        await rootBundle.loadString('assets/stroke_data/hanja_seed.json');
    final hanjaList = jsonDecode(hanjaJson) as List;
    for (final item in hanjaList) {
      await db.insert('hanja_characters', item as Map<String, dynamic>);
    }

    // 사자성어 시드 데이터
    final idiomJson =
        await rootBundle.loadString('assets/stroke_data/idiom_seed.json');
    final idiomList = jsonDecode(idiomJson) as List;
    for (final item in idiomList) {
      final map = item as Map<String, dynamic>;
      final id = await db.insert('idioms', {
        'characters': map['characters'],
        'reading_kr': map['reading_kr'],
        'meaning_kr': map['meaning_kr'],
        'meaning_simple': map['meaning_simple'],
        'example_sentence': map['example_sentence'],
      });

      final chars = (map['characters'] as String).split('');
      for (int i = 0; i < chars.length; i++) {
        await db.insert('idiom_characters', {
          'idiom_id': id,
          'character': chars[i],
          'position': i,
        });
      }
    }
  }
}
