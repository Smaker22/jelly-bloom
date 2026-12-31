import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/audio/sfx.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  Sfx.enabled = true;
  runApp(
    Listener(
      onPointerDown: (_) => Sfx.unlock(),
      child: const JellyBloomApp(),
    ),
  );
}
