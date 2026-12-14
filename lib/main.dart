import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/game_controller.dart';
import 'ui/game_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ShadowSculptorApp());
}

class ShadowSculptorApp extends StatefulWidget {
  const ShadowSculptorApp({super.key});

  @override
  State<ShadowSculptorApp> createState() => _ShadowSculptorAppState();
}

class _ShadowSculptorAppState extends State<ShadowSculptorApp> {
  final GameController _controller = GameController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Silhouette Sculptor',
      debugShowCheckedModeBanner: false,
      theme: shadowSculptorTheme(),
      home: GameScreen(controller: _controller),
    );
  }
}
