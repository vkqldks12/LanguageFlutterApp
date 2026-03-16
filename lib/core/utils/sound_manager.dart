import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SoundManager {
  final AudioPlayer _player = AudioPlayer();
  bool _enabled = true;

  bool get enabled => _enabled;

  void toggle() => _enabled = !_enabled;

  Future<void> playPop() => _play('sounds/pop.mp3');
  Future<void> playChime() => _play('sounds/chime.mp3');
  Future<void> playTap() => _play('sounds/tap.mp3');

  Future<void> _play(String asset) async {
    if (!_enabled) return;
    try {
      await _player.play(AssetSource(asset));
    } catch (_) {
      // 사운드 파일이 없어도 앱이 크래시하지 않도록
    }
  }

  void dispose() {
    _player.dispose();
  }
}

final soundManagerProvider = Provider<SoundManager>((ref) {
  final manager = SoundManager();
  ref.onDispose(() => manager.dispose());
  return manager;
});
