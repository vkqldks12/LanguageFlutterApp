import 'package:flutter/material.dart';

class WritingRecord {
  final int? id;
  final String character;
  final String meaningKr;
  final int strokesWritten;
  final int totalStrokes;
  final DateTime writtenAt;

  const WritingRecord({
    this.id,
    required this.character,
    required this.meaningKr,
    required this.strokesWritten,
    required this.totalStrokes,
    required this.writtenAt,
  });

  double get strokeRatio =>
      totalStrokes > 0 ? strokesWritten / totalStrokes : 0.0;

  Color get statusColor {
    if (strokeRatio > 1.0) return const Color(0xFF6C5CE7);  // 보라 (획수 초과)
    if (strokeRatio >= 1.0) return const Color(0xFF00B894); // 초록 (완성)
    if (strokeRatio >= 0.5) return const Color(0xFFFF9F43); // 주황 (절반 이상)
    return const Color(0xFFFF6B6B);                          // 빨강 (부족)
  }

  String get statusLabel {
    if (strokeRatio > 1.0) return '획수 초과';
    if (strokeRatio >= 1.0) return '완성!';
    if (strokeRatio >= 0.5) return '절반 이상';
    return '더 연습 필요';
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'character': character,
        'meaning_kr': meaningKr,
        'strokes_written': strokesWritten,
        'total_strokes': totalStrokes,
        'written_at': writtenAt.toIso8601String(),
      };

  factory WritingRecord.fromMap(Map<String, dynamic> map) => WritingRecord(
        id: map['id'] as int?,
        character: map['character'] as String,
        meaningKr: map['meaning_kr'] as String,
        strokesWritten: map['strokes_written'] as int,
        totalStrokes: map['total_strokes'] as int,
        writtenAt: DateTime.parse(map['written_at'] as String),
      );
}
