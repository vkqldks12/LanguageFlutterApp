class Idiom {
  final int id;
  final String characters;
  final String readingKr;
  final String meaningKr;
  final String meaningSimple;
  final String? exampleSentence;
  final List<String> characterList;

  const Idiom({
    required this.id,
    required this.characters,
    required this.readingKr,
    required this.meaningKr,
    required this.meaningSimple,
    this.exampleSentence,
    required this.characterList,
  });

  factory Idiom.fromMap(Map<String, dynamic> map) {
    final chars = map['characters'] as String;
    return Idiom(
      id: map['id'] as int,
      characters: chars,
      readingKr: map['reading_kr'] as String,
      meaningKr: map['meaning_kr'] as String,
      meaningSimple: map['meaning_simple'] as String,
      exampleSentence: map['example_sentence'] as String?,
      characterList: chars.split(''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'characters': characters,
      'reading_kr': readingKr,
      'meaning_kr': meaningKr,
      'meaning_simple': meaningSimple,
      'example_sentence': exampleSentence,
    };
  }
}
