import 'dart:ui';

class StrokeData {
  final int characterId;
  final int strokeIndex;
  final String svgPath;
  final Offset startPoint;

  const StrokeData({
    required this.characterId,
    required this.strokeIndex,
    required this.svgPath,
    required this.startPoint,
  });

  factory StrokeData.fromMap(Map<String, dynamic> map) {
    return StrokeData(
      characterId: map['character_id'] as int,
      strokeIndex: map['stroke_index'] as int,
      svgPath: map['svg_path'] as String,
      startPoint: Offset(
        (map['start_x'] as num).toDouble(),
        (map['start_y'] as num).toDouble(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'character_id': characterId,
      'stroke_index': strokeIndex,
      'svg_path': svgPath,
      'start_x': startPoint.dx,
      'start_y': startPoint.dy,
    };
  }
}
