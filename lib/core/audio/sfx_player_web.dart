import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

/// Browser playback with Web Audio, which works reliably in iPhone Safari.
class SfxPlayer {
  web.AudioContext? _context;
  final Map<String, web.AudioBuffer> _buffers = {};

  void unlock() {
    try {
      final context = _context;
      if (context != null) {
        context.resume();
        return;
      }
      final created = _context = web.AudioContext();
      created.resume();
      for (final name in const [
        'tap',
        'swap',
        'nomatch',
        'merge1',
        'merge2',
        'merge3',
        'win',
        'lose',
        'wow',
        'sweet',
        'amazing',
        'awesome',
        'marvelous',
        'fantastic',
      ]) {
        _load(created, name);
      }
    } catch (_) {}
  }

  Future<void> _load(web.AudioContext context, String name) async {
    try {
      final data = await rootBundle.load('assets/sounds/$name.wav');
      final bytes = Uint8List.fromList(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
      _buffers[name] = await context.decodeAudioData(bytes.buffer.toJS).toDart;
    } catch (_) {}
  }

  void play(String name) {
    final context = _context, buffer = _buffers[name];
    if (context == null || buffer == null) return;
    try {
      context.createBufferSource()
        ..buffer = buffer
        ..connect(context.destination)
        ..start();
    } catch (_) {}
  }
}
