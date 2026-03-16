import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart';

import '../../../data/models/recognition_result.dart';

/// ML Kit 모델 매니저 (다운로드 상태 관리)
final modelManagerProvider = FutureProvider<bool>((ref) async {
  final modelManager = DigitalInkRecognizerModelManager();
  const model = 'zh-Hani';
  if (!await modelManager.isModelDownloaded(model)) {
    await modelManager.downloadModel(model);
  }
  return true;
});

/// DigitalInkRecognizer 인스턴스
final inkRecognizerProvider = Provider<DigitalInkRecognizer>((ref) {
  final recognizer = DigitalInkRecognizer(languageCode: 'zh-Hani');
  ref.onDispose(() => recognizer.close());
  return recognizer;
});

/// 인식 상태
enum RecognitionStatus { idle, recognizing, done, error }

class RecognitionState {
  final RecognitionStatus status;
  final List<RecognitionResult> results;
  final String? errorMessage;

  const RecognitionState({
    this.status = RecognitionStatus.idle,
    this.results = const [],
    this.errorMessage,
  });

  RecognitionState copyWith({
    RecognitionStatus? status,
    List<RecognitionResult>? results,
    String? errorMessage,
  }) {
    return RecognitionState(
      status: status ?? this.status,
      results: results ?? this.results,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class RecognitionNotifier extends StateNotifier<RecognitionState> {
  final DigitalInkRecognizer _recognizer;

  RecognitionNotifier(this._recognizer) : super(const RecognitionState());

  /// 사용자가 그린 획 데이터를 ML Kit Ink 객체로 변환 후 인식
  Future<void> recognize(List<List<Offset>> strokes) async {
    if (strokes.isEmpty) return;

    state = state.copyWith(
      status: RecognitionStatus.recognizing,
      results: [],
      errorMessage: null,
    );

    try {
      final ink = _buildInk(strokes);
      final candidates = await _recognizer.recognize(ink);

      final results = candidates
          .take(5)
          .map((c) => RecognitionResult(
                character: c.text,
                confidence: c.score,
              ))
          .toList();

      state = state.copyWith(
        status: RecognitionStatus.done,
        results: results,
      );
    } catch (e) {
      state = state.copyWith(
        status: RecognitionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// 사용자 획 데이터를 ML Kit Ink 객체로 변환
  Ink _buildInk(List<List<Offset>> strokes) {
    final mlStrokes = <Stroke>[];
    int timestamp = 0;

    for (final stroke in strokes) {
      final points = <StrokePoint>[];
      for (final point in stroke) {
        points.add(StrokePoint(
          x: point.dx,
          y: point.dy,
          t: timestamp,
        ));
        // 각 포인트 사이 10ms 간격
        timestamp += 10;
      }
      mlStrokes.add(Stroke()..points = points);
      // 획 사이 100ms 간격
      timestamp += 100;
    }

    return Ink()..strokes = mlStrokes;
  }

  void reset() {
    state = const RecognitionState();
  }
}

final recognitionProvider =
    StateNotifierProvider<RecognitionNotifier, RecognitionState>((ref) {
  final recognizer = ref.watch(inkRecognizerProvider);
  return RecognitionNotifier(recognizer);
});
