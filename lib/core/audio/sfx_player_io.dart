import 'package:audioplayers/audioplayers.dart';

/// Phone playback.
class SfxPlayer {
  final Map<String, AudioPlayer> _players = {};
  bool _ready = false;

  Future<void> unlock() async {
    if (_ready) return;
    _ready = true;
    try {
      // Let the player's own music keep playing.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
    } catch (_) {
      // Sound is a nicety; the game carries on without it.
    }
  }

  Future<void> play(String name) async {
    try {
      final player = _players.putIfAbsent(name, AudioPlayer.new);
      await player.stop();
      await player.play(AssetSource('sounds/$name.wav'));
    } catch (_) {}
  }
}
