import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/sound_manager.dart';
import '../../data/database/database_helper.dart';
import '../../data/database/writing_record_dao.dart';
import '../../data/models/hanja_character.dart';
import '../../data/models/writing_record.dart';
import '../../shared/widgets/star_reward.dart';
import '../recognition/recognition_result_sheet.dart';
import 'providers/recognition_provider.dart';
import 'providers/writing_provider.dart';
import 'widgets/hanja_canvas.dart';
import 'widgets/writing_toolbar.dart';

class WritingScreen extends ConsumerStatefulWidget {
  const WritingScreen({super.key});

  @override
  ConsumerState<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends ConsumerState<WritingScreen> {
  bool _modelReady = false;

  @override
  void initState() {
    super.initState();
    // ML Kit 모델 다운로드 시작
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkModel();
    });
  }

  Future<void> _checkModel() async {
    final modelAsync = ref.read(modelManagerProvider);
    modelAsync.when(
      data: (_) => setState(() => _modelReady = true),
      loading: () {},
      error: (e, st) {},
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is WritingArguments) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(writingProvider.notifier)
            .setTargetCharacter(args.character, args.source);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(writingProvider);
    final notifier = ref.read(writingProvider.notifier);
    final recognitionState = ref.watch(recognitionProvider);

    // 모델 다운로드 상태 감시
    ref.listen(modelManagerProvider, (_, next) {
      next.when(
        data: (_) => setState(() => _modelReady = true),
        loading: () {},
        error: (e, _) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('모델 다운로드 실패: $e')),
            );
          }
        },
      );
    });

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textDark,
            ),
          ),
        ),
        title: Text(
          state.targetCharacter != null
              ? '${state.targetCharacter!.character} 쓰기'
              : '한자 쓰기',
          style: AppTextStyles.headlineMedium,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 모델 다운로드 중 표시
            if (!_modelReady)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textMedium,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      '한자 인식 모델을 준비하고 있어요...',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
              ),

            // 대상 한자 정보 표시
            if (state.targetCharacter != null)
              _CharacterInfoBar(character: state.targetCharacter!),

            const SizedBox(height: 12),

            // 캔버스 영역
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: HanjaCanvas(
                  strokes: state.strokes,
                  currentStroke: state.currentStroke,
                  guideCharacter: state.isGuideVisible
                      ? state.targetCharacter?.character
                      : null,
                  onPanStart: notifier.startStroke,
                  onPanUpdate: notifier.addPoint,
                  onPanEnd: () {
                    notifier.endStroke();
                    ref.read(soundManagerProvider).playTap();
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 인식 중 표시
            if (recognitionState.status == RecognitionStatus.recognizing)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.secondary,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '한자를 알아보고 있어요...',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
              ),

            // 도구 바
            WritingToolbar(
              onClear: () {
                notifier.clear();
                ref.read(recognitionProvider.notifier).reset();
              },
              onUndo: notifier.undo,
              onToggleGuide: notifier.toggleGuide,
              onConfirm: () => _onConfirm(state).catchError((e) {
                _showSnackBar('저장 중 오류가 발생했어요: $e', AppColors.primary);
              }),
              isGuideVisible: state.isGuideVisible,
              hasStrokes: notifier.hasStrokes,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _onConfirm(WritingState state) async {
    if (!ref.read(writingProvider.notifier).hasStrokes) return;

    final sound = ref.read(soundManagerProvider);

    // 대상 한자가 지정되어 있으면 획수 확인 후 보상
    if (state.targetCharacter != null) {
      final written = state.strokes.length;
      final total = state.targetCharacter!.strokeCount;

      if (written < total) {
        final proceed = await _showStrokeWarningDialog(written, total);
        if (!proceed || !mounted) return;
      }

      await _saveRecord(state.targetCharacter!, written);
      if (!mounted) return;
      sound.playChime();
      StarReward.show(context, onComplete: () {
        if (mounted) {
          _showCompletionSheet(state.targetCharacter!.character);
        }
      });
      return;
    }

    // ML Kit으로 인식 시도
    if (!_modelReady) {
      _showSnackBar('모델을 아직 준비하고 있어요. 잠시만 기다려주세요!', AppColors.accent);
      return;
    }

    await ref
        .read(recognitionProvider.notifier)
        .recognize(state.strokes);

    if (!mounted) return;

    final recognitionState = ref.read(recognitionProvider);

    if (recognitionState.status == RecognitionStatus.error) {
      _showSnackBar('인식에 실패했어요. 다시 써볼까요?', AppColors.primary);
      return;
    }

    if (recognitionState.results.isEmpty) {
      _showSnackBar('한자를 인식하지 못했어요. 더 크게 써볼까요?', AppColors.primary);
      return;
    }

    // 인식 성공 사운드
    sound.playPop();

    // 결과 바텀시트 표시
    final selected = await RecognitionResultSheet.show(
      context,
      recognitionState.results,
    );

    if (selected != null && mounted) {
      sound.playChime();
      StarReward.show(context, onComplete: () {
        if (mounted) {
          _showCompletionSheet(selected);
        }
      });
    }
  }

  Future<bool> _showStrokeWarningDialog(int written, int total) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.bgWhite,
        title: const Text('획이 부족해요!', style: AppTextStyles.headlineMedium),
        content: Text(
          '$written / $total획을 썼어요.\n더 써볼까요?',
          style: AppTextStyles.bodyLarge.copyWith(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              '이대로 확인',
              style: TextStyle(color: AppColors.textMedium),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.bgWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('더 써볼게요'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _saveRecord(HanjaCharacter character, int strokesWritten) async {
    final db = await DatabaseHelper().database;
    final dao = WritingRecordDao(db);
    await dao.insert(WritingRecord(
      character: character.character,
      meaningKr: character.meaningKr,
      strokesWritten: strokesWritten,
      totalStrokes: character.strokeCount,
      writtenAt: DateTime.now(),
    ));
  }

  void _showCompletionSheet(String character) {
    final state = ref.read(writingProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CompletionSheet(
        character: character,
        onViewIdioms: () {
          Navigator.pop(ctx);
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppConstants.routeIdioms,
            (route) => route.settings.name == AppConstants.routeHome,
            arguments: character,
          );
        },
        onGoBack: () {
          Navigator.pop(ctx);
          Navigator.pop(context);
        },
        entrySource: state.entrySource,
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _CharacterInfoBar extends StatelessWidget {
  final HanjaCharacter character;

  const _CharacterInfoBar({required this.character});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                character.character,
                style: AppTextStyles.hanjaSmall,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  character.meaningKr,
                  style: AppTextStyles.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  '${character.strokeCount}획 · ${character.gradeLevel}급',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionSheet extends StatelessWidget {
  final String character;
  final VoidCallback onViewIdioms;
  final VoidCallback onGoBack;
  final WritingEntrySource? entrySource;

  const _CompletionSheet({
    required this.character,
    required this.onViewIdioms,
    required this.onGoBack,
    this.entrySource,
  });

  @override
  Widget build(BuildContext context) {
    final backLabel = entrySource == WritingEntrySource.characterList
        ? '한자 목록으로 돌아가기'
        : '오늘의 한자로 돌아가기';

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      decoration: const BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textLight.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '$character 쓰기 완료!',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '다음에 무엇을 할까요?',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onViewIdioms,
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('사자성어 보기'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.bgWhite,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onGoBack,
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(backLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textDark,
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(
                  color: AppColors.textLight.withValues(alpha: 0.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
