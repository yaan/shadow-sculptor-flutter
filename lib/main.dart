import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'audio/sound_service.dart';
import 'game/game_controller.dart';
import 'game/progress_store.dart';
import 'ui/game_screen.dart';
import 'ui/scrapbook_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final progress = ProgressStore();
  await progress.load();
  final sound = SoundService(muted: progress.muted);
  await sound.init();
  runApp(SilhouetteSculptorApp(progress: progress, sound: sound));
}

class SilhouetteSculptorApp extends StatefulWidget {
  final ProgressStore progress;
  final SoundService sound;

  const SilhouetteSculptorApp({
    super.key,
    required this.progress,
    required this.sound,
  });

  @override
  State<SilhouetteSculptorApp> createState() => _SilhouetteSculptorAppState();
}

class _SilhouetteSculptorAppState extends State<SilhouetteSculptorApp> {
  late final GameController _controller;
  bool _inGame = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      progress: widget.progress,
      sound: widget.sound,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.sound.dispose();
    widget.progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Silhouette Sculptor',
      debugShowCheckedModeBanner: false,
      theme: shadowSculptorTheme(),
      home: _inGame
          ? GameScreen(
              controller: _controller,
              onBackToScrapbook: () => setState(() => _inGame = false),
            )
          : ScrapbookScreen(
              progress: widget.progress,
              sound: widget.sound,
              onSelectLevel: (levelIndex) {
                _controller.loadLevel(levelIndex);
                setState(() => _inGame = true);
              },
            ),
    );
  }
}
