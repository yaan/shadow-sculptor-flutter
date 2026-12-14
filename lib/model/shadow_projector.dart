import 'dart:math' as math;
import 'models.dart';

class ShadowProjector {
  static const double minDepth = 0.2;
  static const double maxDepth = 1.0;
  static const double _maxScale = 5.0;
  static const double _trackDrift = 0.9;
  static const double _deg2Rad = math.pi / 180.0;

  static double clampDepth(double d) => d.clamp(minDepth, maxDepth).toDouble();

  /// shadowScale = 1 / depth, clamped to sensible bounds.
  static double shadowScale(double depth) =>
      (1.0 / clampDepth(depth)).clamp(1.0, _maxScale).toDouble();

  /// Horizontal centre of the shadow on the wall, linear in track angle's sine and depth.
  static double wallCenterX(double trackAngleDeg, double depth) =>
      0.5 + math.sin(trackAngleDeg * _deg2Rad) * clampDepth(depth) * _trackDrift;

  static Vec rotate(Vec v, double degrees) {
    final r = degrees * _deg2Rad;
    final c = math.cos(r);
    final s = math.sin(r);
    return Vec(v.x * c - v.y * s, v.x * s + v.y * c);
  }

  static ShadowShape project(
      Block block, PlacedBlock placed, double trackAngleDeg) {
    final scale = shadowScale(placed.depth);
    final cx = wallCenterX(trackAngleDeg, placed.depth);
    final poly = block.polygon.map((v) {
      final r = rotate(v, placed.rotationDegrees);
      return Vec(cx + r.x * scale, 0.5 + (r.y + block.heightOffset) * scale);
    }).toList(growable: false);
    return ShadowShape(
      polygon: poly,
      blockType: block.blockType,
      blockId: block.id,
      glassColor: block.glassColor,
    );
  }

  static List<ShadowShape> projectAll(
      LevelDefinition level, Iterable<PlacedBlock> placed) {
    final shapes = <ShadowShape>[];
    for (final p in placed) {
      Block? block;
      for (final b in level.blocks) {
        if (b.id == p.blockId) {
          block = b;
          break;
        }
      }
      if (block == null) continue;
      if (p.trackIndex < 0 || p.trackIndex >= level.tracks.length) continue;
      shapes.add(project(block, p, level.tracks[p.trackIndex].angleDegrees));
    }
    return shapes;
  }
}
