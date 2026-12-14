import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/levels.dart';

class ProgressStore extends ChangeNotifier {
  static const _completedKey = 'completed_levels';
  static const _mutedKey = 'sound_muted';
  static const _scorePrefix = 'best_score_';

  final Map<int, double> _bestScores = {};
  final Set<int> _completedIds = {};
  bool _muted = false;

  bool get muted => _muted;
  int get completedCount => _completedIds.length;

  double? bestScore(int levelId) => _bestScores[levelId];
  bool isCompleted(int levelId) => _completedIds.contains(levelId);

  bool isUnlocked(int levelIndex) {
    if (levelIndex <= 0) return true;
    final prevId = Levels.all[levelIndex - 1].id;
    return _completedIds.contains(prevId);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _muted = prefs.getBool(_mutedKey) ?? false;
    final completed = prefs.getStringList(_completedKey) ?? const [];
    _completedIds
      ..clear()
      ..addAll(completed.map(int.tryParse).whereType<int>());
    _bestScores.clear();
    for (final level in Levels.all) {
      final s = prefs.getDouble('$_scorePrefix${level.id}');
      if (s != null) _bestScores[level.id] = s;
    }
    notifyListeners();
  }

  Future<void> recordCompletion(int levelId, double score) async {
    _completedIds.add(levelId);
    final prev = _bestScores[levelId] ?? 0.0;
    if (score > prev) _bestScores[levelId] = score;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _completedKey,
      _completedIds.map((e) => e.toString()).toList(),
    );
    await prefs.setDouble('$_scorePrefix$levelId', _bestScores[levelId]!);
  }

  Future<void> setMuted(bool value) async {
    if (_muted == value) return;
    _muted = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mutedKey, value);
  }
}
