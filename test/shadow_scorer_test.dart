import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadow_sculptor/model/levels.dart';
import 'package:shadow_sculptor/model/models.dart';
import 'package:shadow_sculptor/model/shadow_projector.dart';
import 'package:shadow_sculptor/scoring/shadow_scorer.dart';

void main() {
  Uint8List buf(List<int> on) {
    final a = Uint8List(ShadowScorer.size * ShadowScorer.size);
    for (final idx in on) {
      a[idx] = 1;
    }
    return a;
  }

  test('perfect match scores 1.0', () {
    final t = buf([0, 1, 2, 3]);
    expect(ShadowScorer.compare(t, t).score, closeTo(1.0, 1e-6));
  });

  test('spill is penalised at three quarters', () {
    final t = buf([0, 1, 2, 3]);
    final l = buf([0, 1, 2, 3, 10, 11]); // 4 matched, 2 spill -> (4 - 1.5) / 4
    expect(ShadowScorer.compare(t, l).score, closeTo(0.625, 1e-6));
  });

  test('empty target scores zero', () {
    expect(ShadowScorer.compare(buf([]), buf([5])).score, 0.0);
  });

  test('wrong stained-glass color does not match', () {
    final scorer = ShadowScorer();
    final square = [
      const Vec(0.25, 0.25),
      const Vec(0.75, 0.25),
      const Vec(0.75, 0.75),
      const Vec(0.25, 0.75),
    ];
    scorer.loadTarget([
      ShadowShape(
        polygon: square,
        blockType: BlockType.stainedGlass,
        glassColor: GlassColor.amber,
      ),
    ]);
    final res = scorer.updateLive([
      ShadowShape(
        polygon: square,
        blockType: BlockType.stainedGlass,
        glassColor: GlassColor.cyan,
      ),
    ]);
    expect(res.matchedPixels, 0);
    expect(res.score, 0.0);
  });

  test('every level solution scores 1.0 against its own target', () {
    final scorer = ShadowScorer();
    for (final level in Levels.all) {
      final shapes = ShadowProjector.projectAll(level, level.solution);
      scorer.loadTarget(shapes);
      final res = scorer.updateLive(shapes);
      expect(res.score, closeTo(1.0, 1e-6), reason: level.title);
    }
  });
}
