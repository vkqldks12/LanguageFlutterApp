import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/hanja_character.dart';

enum WritingEntrySource { characterList, dailySelection }

class WritingArguments {
  final HanjaCharacter character;
  final WritingEntrySource source;

  const WritingArguments({required this.character, required this.source});
}

class WritingState {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final bool isGuideVisible;
  final HanjaCharacter? targetCharacter;
  final WritingEntrySource? entrySource;

  const WritingState({
    this.strokes = const [],
    this.currentStroke = const [],
    this.isGuideVisible = true,
    this.targetCharacter,
    this.entrySource,
  });

  WritingState copyWith({
    List<List<Offset>>? strokes,
    List<Offset>? currentStroke,
    bool? isGuideVisible,
    HanjaCharacter? targetCharacter,
    WritingEntrySource? entrySource,
    bool clearTarget = false,
  }) {
    return WritingState(
      strokes: strokes ?? this.strokes,
      currentStroke: currentStroke ?? this.currentStroke,
      isGuideVisible: isGuideVisible ?? this.isGuideVisible,
      targetCharacter:
          clearTarget ? null : (targetCharacter ?? this.targetCharacter),
      entrySource: entrySource ?? this.entrySource,
    );
  }
}

class WritingNotifier extends StateNotifier<WritingState> {
  WritingNotifier() : super(const WritingState());

  void startStroke(Offset point) {
    state = state.copyWith(currentStroke: [point]);
  }

  void addPoint(Offset point) {
    state = state.copyWith(
      currentStroke: [...state.currentStroke, point],
    );
  }

  void endStroke() {
    if (state.currentStroke.isEmpty) return;
    state = state.copyWith(
      strokes: [...state.strokes, List.of(state.currentStroke)],
      currentStroke: [],
    );
  }

  void undo() {
    if (state.strokes.isEmpty) return;
    state = state.copyWith(
      strokes: state.strokes.sublist(0, state.strokes.length - 1),
    );
  }

  void clear() {
    state = state.copyWith(
      strokes: [],
      currentStroke: [],
    );
  }

  void toggleGuide() {
    state = state.copyWith(isGuideVisible: !state.isGuideVisible);
  }

  void setTargetCharacter(HanjaCharacter? character, WritingEntrySource source) {
    state = WritingState(
      targetCharacter: character,
      isGuideVisible: true,
      entrySource: source,
    );
  }

  bool get hasStrokes => state.strokes.isNotEmpty;
}

final writingProvider =
    StateNotifierProvider<WritingNotifier, WritingState>((ref) {
  return WritingNotifier();
});
