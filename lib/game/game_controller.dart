import 'dart:async';
import 'package:flutter/foundation.dart';
import '../audio/sound_service.dart';
import '../model/levels.dart';
import '../model/models.dart';
import '../model/shadow_projector.dart';
import '../scoring/shadow_scorer.dart';
import 'progress_store.dart';

class GameController extends ChangeNotifier {
  static const double winScore = 0.95;
  static const double maxSpill = 0.10;
  static const int holdMs = 1500;

  final List<LevelDefinition> levels = Levels.all;
  final ShadowScorer _scorer = ShadowScorer();
  final ProgressStore? progress;
  final SoundService? sound;

  int _levelIndex = 0;
  int get levelIndex => _levelIndex;
  LevelDefinition get level => levels[_levelIndex];

  final Map<String, PlacedBlock> placed = {};
  String? _selectedId;
  String? get selectedId => _selectedId;

  int _activeTrack = 0;
  int get activeTrack => _activeTrack;

  bool _snapEnabled = true;
  bool get snapEnabled => _snapEnabled;
  set snapEnabled(bool value) {
    _snapEnabled = value;
    notifyListeners();
  }

  List<ShadowShape> _targetShapes = const [];
  List<ShadowShape> get targetShapes => _targetShapes;

  List<ShadowShape> _liveShapes = const [];
  List<ShadowShape> get liveShapes => _liveShapes;

  ScoreResult _result = ScoreResult.empty;
  ScoreResult get result => _result;

  double _holdProgress = 0.0;
  double get holdProgress => _holdProgress;

  bool _completed = false;
  bool get completed => _completed;

  Timer? _holdTimer;

  GameController({this.progress, this.sound, int initialLevelIndex = 0}) {
    loadLevel(initialLevelIndex);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  void loadLevel(int index) {
    _holdTimer?.cancel();
    _holdTimer = null;
    _levelIndex = index % levels.length;
    placed.clear();
    _selectedId = null;

    var bestTrack = 0;
    var bestAbs = double.infinity;
    for (var i = 0; i < level.tracks.length; i++) {
      final a = level.tracks[i].angleDegrees.abs();
      if (a < bestAbs) {
        bestAbs = a;
        bestTrack = i;
      }
    }
    _activeTrack = bestTrack;
    _completed = false;
    _holdProgress = 0.0;
    _targetShapes = ShadowProjector.projectAll(level, level.solution);
    _scorer.loadTarget(_targetShapes);
    _recompute();
  }

  void nextLevel() => loadLevel(_levelIndex + 1);
  void resetLevel() => loadLevel(_levelIndex);

  List<int> _tracksLeftToRight() {
    final indices = List<int>.generate(level.tracks.length, (i) => i);
    indices.sort((a, b) =>
        level.tracks[a].angleDegrees.compareTo(level.tracks[b].angleDegrees));
    return indices;
  }

  /// True when the selected block has a neighbouring track in direction [dir] (-1 left, +1 right).
  bool canShift(int dir) {
    if (_completed) return false;
    final id = _selectedId;
    if (id == null) return false;
    final p = placed[id];
    if (p == null) return false;
    final order = _tracksLeftToRight();
    final nextPos = order.indexOf(p.trackIndex) + dir;
    return nextPos >= 0 && nextPos < order.length;
  }

  /// Moves the selected block one track left (-1) or right (+1), keeping depth and rotation.
  void shiftSelected(int dir) {
    if (!canShift(dir)) return;
    final id = _selectedId!;
    final p = placed[id]!;
    final order = _tracksLeftToRight();
    final target = order[order.indexOf(p.trackIndex) + dir];
    placed[id] = p.copyWith(trackIndex: target);
    _activeTrack = target;
    sound?.playWoodClack();
    _recompute();
  }

  void onTrayTap(String blockId) {
    if (_completed) return;
    final p = placed[blockId];
    if (p == null) {
      placed[blockId] = PlacedBlock(
        blockId: blockId,
        trackIndex: _activeTrack,
        depth: 0.7,
        rotationDegrees: 0.0,
      );
      _selectedId = blockId;
    } else if (_selectedId != blockId) {
      _selectedId = blockId;
      _activeTrack = p.trackIndex;
    } else {
      placed.remove(blockId);
      _selectedId = null;
    }
    sound?.playWoodClack();
    _recompute();
  }

  void setDepth(String id, double depth) {
    if (_completed) return;
    final p = placed[id];
    if (p == null) return;
    placed[id] = p.copyWith(depth: ShadowProjector.clampDepth(depth));
    _recompute();
  }

  void setRotation(String id, double degrees) {
    if (_completed) return;
    final p = placed[id];
    if (p == null) return;
    placed[id] = p.copyWith(rotationDegrees: degrees);
    _recompute();
  }

  void _recompute() {
    _liveShapes = ShadowProjector.projectAll(level, placed.values);
    _result = _scorer.updateLive(_liveShapes);
    if (_completed) {
      notifyListeners();
      return;
    }
    final matching =
        _result.score >= winScore && _result.spillRatio <= maxSpill;
    if (matching) {
      _holdTimer ??= _startHold();
    } else {
      _holdTimer?.cancel();
      _holdTimer = null;
      _holdProgress = 0.0;
    }
    notifyListeners();
  }

  Timer _startHold() {
    const stepMs = 16;
    var elapsed = 0;
    return Timer.periodic(const Duration(milliseconds: stepMs), (timer) {
      elapsed += stepMs;
      _holdProgress = (elapsed / holdMs).clamp(0.0, 1.0);
      if (elapsed >= holdMs) {
        _completed = true;
        timer.cancel();
        _holdTimer = null;
        sound?.playLanternChime();
        progress?.recordCompletion(level.id, _result.score);
      }
      notifyListeners();
    });
  }
}
