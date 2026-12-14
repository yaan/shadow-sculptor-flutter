import 'package:flutter_test/flutter_test.dart';
import 'package:shadow_sculptor/model/levels.dart';
import 'package:shadow_sculptor/model/models.dart';
import 'package:shadow_sculptor/model/shadow_projector.dart';

void main() {
  test('solutions stay on the wall', () {
    for (final level in Levels.all) {
      for (final s in ShadowProjector.projectAll(level, level.solution)) {
        for (final v in s.polygon) {
          expect(v.x, inInclusiveRange(0.0, 1.0), reason: '${level.title}: $v');
          expect(v.y, inInclusiveRange(0.0, 1.0), reason: '${level.title}: $v');
        }
      }
    }
  });

  test('every solution block exists and level has a solid block', () {
    for (final level in Levels.all) {
      final ids = level.blocks.map((b) => b.id).toSet();
      for (final p in level.solution) {
        expect(ids.contains(p.blockId), isTrue, reason: level.title);
        expect(p.trackIndex, inInclusiveRange(0, level.tracks.length - 1));
      }
      expect(
        level.blocks.any((b) => b.blockType != BlockType.cutoutMask),
        isTrue,
        reason: level.title,
      );
    }
  });

  test('chapters cover all levels in order', () {
    final covered = Levels.chapters.expand((c) => c.levelIds).toList();
    expect(covered, Levels.all.map((l) => l.id).toList());
  });
}
