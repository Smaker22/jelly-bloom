import 'sfx_player_io.dart' if (dart.library.js_interop) 'sfx_player_web.dart';

enum Sound {
  tap,
  swap,
  nomatch,
  merge1,
  merge2,
  merge3,
  win,
  lose,

  // Spoken cheers.
  wow,
  sweet,
  amazing,
  awesome,
  marvelous,
  fantastic,
}

/// Sound effects. Off until main() turns them on, so tests stay silent.
abstract final class Sfx {
  static bool enabled = false;
  static bool muted = false;
  static final SfxPlayer _player = SfxPlayer();

  /// Call from a touch: iPhone browsers only allow sound after one.
  static void unlock() {
    if (enabled) _player.unlock();
  }

  static void play(Sound sound) {
    if (enabled && !muted) _player.play(sound.name);
  }
}
