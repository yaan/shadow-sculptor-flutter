import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final AudioPlayer _clackPlayer = AudioPlayer();
  final AudioPlayer _tickPlayer = AudioPlayer();
  final AudioPlayer _chimePlayer = AudioPlayer();

  bool muted;
  bool _initialized = false;

  SoundService({this.muted = false});

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _clackPlayer.setReleaseMode(ReleaseMode.stop);
      await _tickPlayer.setReleaseMode(ReleaseMode.stop);
      await _chimePlayer.setReleaseMode(ReleaseMode.stop);
    } catch (_) {
      // Ignore in headless/test environments without platform audio channels.
    }
  }

  Future<void> playWoodClack() => _play(_clackPlayer, 'audio/wood_clack.wav');

  Future<void> playDialTick() => _play(_tickPlayer, 'audio/dial_tick.wav');

  Future<void> playLanternChime() =>
      _play(_chimePlayer, 'audio/lantern_chime.wav');

  Future<void> _play(AudioPlayer player, String assetPath) async {
    if (muted) return;
    try {
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (_) {
      // Ignore audio errors in tests or unsupported environments.
    }
  }

  void dispose() {
    _clackPlayer.dispose();
    _tickPlayer.dispose();
    _chimePlayer.dispose();
  }
}
