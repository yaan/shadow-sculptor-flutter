import 'dart:typed_data';
import '../model/models.dart';

class ScoreResult {
  final double score;
  final int matchedPixels;
  final int spillPixels;
  final int totalTargetPixels;

  const ScoreResult({
    required this.score,
    required this.matchedPixels,
    required this.spillPixels,
    required this.totalTargetPixels,
  });

  double get spillRatio =>
      totalTargetPixels == 0 ? 0.0 : spillPixels / totalTargetPixels;

  static const ScoreResult empty = ScoreResult(
    score: 0.0,
    matchedPixels: 0,
    spillPixels: 0,
    totalTargetPixels: 0,
  );
}

/// Synchronous 128x128 offscreen rasterizer and pixel-overlap scorer.
///
/// Each pixel stores a 4-bit bitmask:
/// - bit 0 (1): solid shadow (with cutout masks cleared)
/// - bits 1..3: Amber / Cyan / Crimson stained-glass light channels
///
/// Overlapping stained-glass beams OR their bits together so mixed color zones
/// are scored accurately alongside solid silhouettes.
class ShadowScorer {
  static const int size = 128;
  static const double spillPenalty = 0.75;
  static const int _solidBit = 1;

  final Uint8List _targetPixels = Uint8List(size * size);
  final Uint8List _livePixels = Uint8List(size * size);
  final List<double> _intersections = [];

  /// Draw once when the level loads.
  void loadTarget(List<ShadowShape> shapes) {
    _render(_targetPixels, shapes);
  }

  /// Redraw whenever a block moves or rotates.
  ScoreResult updateLive(List<ShadowShape> shapes) {
    _render(_livePixels, shapes);
    return compare(_targetPixels, _livePixels);
  }

  void _render(Uint8List buffer, List<ShadowShape> shapes) {
    buffer.fillRange(0, buffer.length, 0);
    // 1. Solid silhouettes
    for (final s in shapes) {
      if (s.blockType == BlockType.solid) {
        _fillPolygon(buffer, s.polygon, _solidBit, orBits: true);
      }
    }
    // 2. Cutout masks clear the solid shadow bit
    for (final s in shapes) {
      if (s.blockType == BlockType.cutoutMask) {
        _fillPolygon(buffer, s.polygon, ~_solidBit, andBits: true);
      }
    }
    // 3. Stained-glass beams OR their color channel bit
    for (final s in shapes) {
      if (s.blockType == BlockType.stainedGlass && s.glassColor != null) {
        _fillPolygon(buffer, s.polygon, s.glassColor!.maskBit, orBits: true);
      }
    }
  }

  void _fillPolygon(
    Uint8List buffer,
    List<Vec> poly,
    int mask, {
    bool orBits = false,
    bool andBits = false,
  }) {
    final n = poly.length;
    if (n < 3) return;

    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final v in poly) {
      final py = v.y * size;
      if (py < minY) minY = py;
      if (py > maxY) maxY = py;
    }

    final startY = (minY - 0.5).ceil().clamp(0, size - 1);
    final endY = (maxY - 0.5).floor().clamp(0, size - 1);
    if (startY > endY) return;

    for (var y = startY; y <= endY; y++) {
      final sy = y + 0.5;
      _intersections.clear();

      var j = n - 1;
      for (var i = 0; i < n; i++) {
        final y0 = poly[j].y * size;
        final y1 = poly[i].y * size;
        if ((y0 <= sy && y1 > sy) || (y1 <= sy && y0 > sy)) {
          final x0 = poly[j].x * size;
          final x1 = poly[i].x * size;
          _intersections.add(x0 + (sy - y0) * (x1 - x0) / (y1 - y0));
        }
        j = i;
      }

      if (_intersections.length < 2) continue;
      _intersections.sort();

      final rowOffset = y * size;
      for (var k = 0; k + 1 < _intersections.length; k += 2) {
        final xStart = (_intersections[k] - 0.5).ceil().clamp(0, size - 1);
        final xEnd = (_intersections[k + 1] - 0.5).floor().clamp(0, size - 1);
        for (var x = xStart; x <= xEnd; x++) {
          final idx = rowOffset + x;
          if (orBits) {
            buffer[idx] |= mask;
          } else if (andBits) {
            buffer[idx] &= mask;
          } else {
            buffer[idx] = mask;
          }
        }
      }
    }
  }

  static ScoreResult compare(Uint8List target, Uint8List live) {
    var matched = 0;
    var spill = 0;
    var total = 0;
    for (var i = 0; i < target.length; i++) {
      final t = target[i];
      final l = live[i];
      if (t != 0) total++;
      if (t != 0 && l == t) {
        matched++;
      } else if (l != 0) {
        spill++;
      }
    }
    if (total == 0) {
      return ScoreResult(
        score: 0.0,
        matchedPixels: matched,
        spillPixels: spill,
        totalTargetPixels: 0,
      );
    }
    final score =
        ((matched - spill * spillPenalty) / total).clamp(0.0, 1.0).toDouble();
    return ScoreResult(
      score: score,
      matchedPixels: matched,
      spillPixels: spill,
      totalTargetPixels: total,
    );
  }
}
