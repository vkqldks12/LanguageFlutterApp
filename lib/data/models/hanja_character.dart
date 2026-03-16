class HanjaCharacter {
  final int id;
  final String character;
  final String meaningKr;
  final String? meaningEn;
  final int strokeCount;
  final int gradeLevel;
  final String strokeOrderSvg;

  const HanjaCharacter({
    required this.id,
    required this.character,
    required this.meaningKr,
    this.meaningEn,
    required this.strokeCount,
    required this.gradeLevel,
    required this.strokeOrderSvg,
  });

  factory HanjaCharacter.fromMap(Map<String, dynamic> map) {
    return HanjaCharacter(
      id: map['id'] as int,
      character: map['character'] as String,
      meaningKr: map['meaning_kr'] as String,
      meaningEn: map['meaning_en'] as String?,
      strokeCount: map['stroke_count'] as int,
      gradeLevel: map['grade_level'] as int,
      strokeOrderSvg: map['stroke_order_svg'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'character': character,
      'meaning_kr': meaningKr,
      'meaning_en': meaningEn,
      'stroke_count': strokeCount,
      'grade_level': gradeLevel,
      'stroke_order_svg': strokeOrderSvg,
    };
  }
}
