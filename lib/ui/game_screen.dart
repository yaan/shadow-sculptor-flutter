import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../game/game_controller.dart';
import '../model/models.dart';
import '../model/shadow_projector.dart';
import 'theme.dart';
import 'turntable_dial.dart';

class GameScreen extends StatelessWidget {
  final GameController controller;
  final VoidCallback? onBackToScrapbook;

  const GameScreen({
    super.key,
    required this.controller,
    this.onBackToScrapbook,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Workshop.night,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      flex: 45,
                      child: _ProjectionWall(vm: controller),
                    ),
                    Expanded(
                      flex: 55,
                      child: Container(
                        color: Workshop.night,
                        child: Column(
                          children: [
                            Expanded(
                              child: _Tabletop(
                                vm: controller,
                                onBackToScrapbook: onBackToScrapbook,
                              ),
                            ),
                            _BlockTray(vm: controller),
                            _DialBar(vm: controller),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (controller.completed)
                  _CompleteOverlay(
                    vm: controller,
                    onBackToScrapbook: onBackToScrapbook,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Wall

Path _wallPath(List<Vec> poly, double left, double top, double side) {
  final p = Path();
  for (var i = 0; i < poly.length; i++) {
    final x = left + poly[i].x * side;
    final y = top + poly[i].y * side;
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  p.close();
  return p;
}

Path _dashedPath(Path source, double dashLen, double gapLen) {
  final dest = Path();
  for (final metric in source.computeMetrics()) {
    var dist = 0.0;
    while (dist < metric.length) {
      final next = math.min(dist + dashLen, metric.length);
      dest.addPath(metric.extractPath(dist, next), Offset.zero);
      dist = next + gapLen;
    }
  }
  return dest;
}

class _ProjectionWall extends StatefulWidget {
  final GameController vm;
  const _ProjectionWall({required this.vm});

  @override
  State<_ProjectionWall> createState() => _ProjectionWallState();
}

class _ProjectionWallState extends State<_ProjectionWall>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _dustController;
  late final List<_DustMote> _motes;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _dustController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    final rng = math.Random(42);
    _motes = List.generate(
      20,
      (_) => _DustMote(
        x: 0.12 + rng.nextDouble() * 0.76,
        yOffset: rng.nextDouble(),
        speed: 0.6 + rng.nextDouble() * 0.8,
        swayAmp: 0.015 + rng.nextDouble() * 0.025,
        swayFreq: 1.0 + rng.nextDouble() * 2.0,
        phase: rng.nextDouble() * math.pi * 2.0,
        radius: 1.2 + rng.nextDouble() * 1.8,
        alpha: 0.16 + rng.nextDouble() * 0.28,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _dustController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return Stack(
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_pulseController, _dustController]),
          builder: (context, _) {
            final pulse = 0.85 + 0.15 * _pulseController.value;
            return CustomPaint(
              painter: _ProjectionWallPainter(
                targetShapes: vm.targetShapes,
                liveShapes: vm.liveShapes,
                selectedId: vm.selectedId,
                completed: vm.completed,
                pulse: pulse,
                dustPhase: _dustController.value,
                motes: _motes,
              ),
              size: Size.infinite,
            );
          },
        ),
        Positioned(
          top: 12,
          left: 14,
          child: Text(
            '${vm.levelIndex + 1}. ${vm.level.title}',
            style: TextStyle(
              color: Workshop.night.withValues(alpha: 0.85),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 12,
          child: SizedBox(
            width: 60,
            height: 60,
            child: _MatchRing(
              score: vm.result.score,
              hold: vm.holdProgress,
              done: vm.completed,
            ),
          ),
        ),
      ],
    );
  }
}

class _DustMote {
  final double x;
  final double yOffset;
  final double speed;
  final double swayAmp;
  final double swayFreq;
  final double phase;
  final double radius;
  final double alpha;

  const _DustMote({
    required this.x,
    required this.yOffset,
    required this.speed,
    required this.swayAmp,
    required this.swayFreq,
    required this.phase,
    required this.radius,
    required this.alpha,
  });
}

class _ProjectionWallPainter extends CustomPainter {
  final List<ShadowShape> targetShapes;
  final List<ShadowShape> liveShapes;
  final String? selectedId;
  final bool completed;
  final double pulse;
  final double dustPhase;
  final List<_DustMote> motes;

  const _ProjectionWallPainter({
    required this.targetShapes,
    required this.liveShapes,
    required this.selectedId,
    required this.completed,
    required this.pulse,
    required this.dustPhase,
    required this.motes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Plaster wall lit by the lantern from below
    final wallCenter = Offset(size.width / 2.0, size.height * 1.05);
    final wallRadius = size.height * 1.5;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Workshop.lantern.withValues(alpha: 0.95),
            Workshop.plaster,
            const Color(0xFF4A3322),
            Workshop.night,
          ],
        ).createShader(Rect.fromCircle(center: wallCenter, radius: wallRadius)),
    );

    final side = math.min(size.width, size.height) * 0.92;
    final left = (size.width - side) / 2.0;
    final top = (size.height - side) / 2.0;

    // Chalk target (solid silhouettes with cutouts punched out, plus stained-glass target zones)
    final tSolids =
        targetShapes.where((s) => s.blockType == BlockType.solid).toList();
    final tCuts =
        targetShapes.where((s) => s.blockType == BlockType.cutoutMask).toList();
    final tGlass =
        targetShapes.where((s) => s.blockType == BlockType.stainedGlass).toList();

    final chalkFill = Paint()..color = Workshop.chalk.withValues(alpha: 0.22);
    final chalkStroke = Paint()
      ..color = Workshop.chalk.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.saveLayer(Offset.zero & size, Paint());
    for (final s in tSolids) {
      final path = _wallPath(s.polygon, left, top, side);
      canvas.drawPath(path, chalkFill);
      canvas.drawPath(_dashedPath(path, 9.0, 6.0), chalkStroke);
    }
    for (final c in tCuts) {
      canvas.drawPath(
        _wallPath(c.polygon, left, top, side),
        Paint()..blendMode = BlendMode.clear,
      );
    }
    for (final c in tCuts) {
      final cp = _dashedPath(_wallPath(c.polygon, left, top, side), 9.0, 6.0);
      for (final s in tSolids) {
        canvas.save();
        canvas.clipPath(_wallPath(s.polygon, left, top, side));
        canvas.drawPath(cp, chalkStroke);
        canvas.restore();
      }
    }
    canvas.restore();

    for (final g in tGlass) {
      final tint = Color(g.glassColor?.argb ?? Workshop.lantern.toARGB32());
      final path = _wallPath(g.polygon, left, top, side);
      canvas.drawPath(path, Paint()..color = tint.withValues(alpha: 0.16));
      canvas.drawPath(
        _dashedPath(path, 9.0, 6.0),
        Paint()
          ..color = tint.withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Live cast shadows (solids first with cutouts punched out, then stained-glass beams)
    final lSolids =
        liveShapes.where((s) => s.blockType == BlockType.solid).toList();
    final lCuts =
        liveShapes.where((s) => s.blockType == BlockType.cutoutMask).toList();
    final lGlass =
        liveShapes.where((s) => s.blockType == BlockType.stainedGlass).toList();
    final shadowPaint = Paint()..color = Workshop.shadow.withValues(alpha: 0.93);

    if (lCuts.isEmpty) {
      for (final s in lSolids) {
        canvas.drawPath(_wallPath(s.polygon, left, top, side), shadowPaint);
      }
    } else {
      canvas.saveLayer(Offset.zero & size, Paint());
      for (final s in lSolids) {
        canvas.drawPath(_wallPath(s.polygon, left, top, side), shadowPaint);
      }
      for (final c in lCuts) {
        canvas.drawPath(
          _wallPath(c.polygon, left, top, side),
          Paint()..blendMode = BlendMode.clear,
        );
      }
      canvas.restore();
    }

    for (final g in lGlass) {
      final tint = Color(g.glassColor?.argb ?? Workshop.lantern.toARGB32());
      final path = _wallPath(g.polygon, left, top, side);
      canvas.drawPath(
        path,
        Paint()
          ..color = tint.withValues(alpha: 0.50)
          ..blendMode = BlendMode.plus,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = tint.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Faint outline where unselected cutout masks sit
    final faintCutPaint = Paint()
      ..color = Workshop.night.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final c in lCuts) {
      if (c.blockId != selectedId) {
        canvas.drawPath(
          _dashedPath(_wallPath(c.polygon, left, top, side), 4.0, 4.0),
          faintCutPaint,
        );
      }
    }

    // Dark-green highlight around the currently selected block's cast shape
    if (selectedId != null) {
      for (final s in liveShapes) {
        if (s.blockId == selectedId) {
          canvas.drawPath(
            _wallPath(s.polygon, left, top, side),
            Paint()
              ..color = Workshop.selectionGreen
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round,
          );
          break;
        }
      }
    }

    // Floating dust motes drifting inside the lantern light cone
    for (final m in motes) {
      final yNorm = 1.0 - ((m.yOffset + dustPhase * m.speed) % 1.0);
      final xNorm = m.x +
          math.sin(dustPhase * math.pi * 2.0 * m.swayFreq + m.phase) * m.swayAmp;
      final fade = math.sin(yNorm * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(xNorm * size.width, yNorm * size.height),
        m.radius,
        Paint()..color = Workshop.chalk.withValues(alpha: m.alpha * fade),
      );
    }

    // Completion glow
    if (completed) {
      final glowCenter = Offset(size.width / 2.0, size.height / 2.0);
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFD54F).withValues(alpha: 0.55 * pulse),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: glowCenter, radius: size.width * 0.8),
          ),
      );
      final goldStroke = Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2;
      for (final s in targetShapes) {
        canvas.drawPath(_wallPath(s.polygon, left, top, side), goldStroke);
      }
    }
  }

  @override
  bool shouldRepaint(_ProjectionWallPainter old) => true;
}

class _MatchRing extends StatelessWidget {
  final double score;
  final double hold;
  final bool done;

  const _MatchRing({
    required this.score,
    required this.hold,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          painter: _MatchRingPainter(score: score, hold: hold, done: done),
          size: Size.infinite,
        ),
        Text(
          '${(score * 100).toInt()}%',
          style: const TextStyle(
            color: Workshop.chalk,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _MatchRingPainter extends CustomPainter {
  final double score;
  final double hold;
  final bool done;

  const _MatchRingPainter({
    required this.score,
    required this.hold,
    required this.done,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const w = 6.0;
    const inset = w / 2.0;
    final rect = Rect.fromLTWH(inset, inset, size.width - w, size.height - w);
    final c = Offset(size.width / 2.0, size.height / 2.0);

    canvas.drawCircle(
      c,
      size.width / 2.0,
      Paint()..color = Workshop.night.withValues(alpha: 0.55),
    );
    canvas.drawArc(
      rect,
      0.0,
      2.0 * math.pi,
      false,
      Paint()
        ..color = Workshop.chalk.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2.0,
      2.0 * math.pi * score,
      false,
      Paint()
        ..color = (done || hold > 0.0)
            ? const Color(0xFFFFD54F)
            : Workshop.lantern
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round,
    );
    if (hold > 0.0 && !done) {
      final innerRect = Rect.fromLTWH(
        inset + w,
        inset + w,
        rect.width - 2.0 * w,
        rect.height - 2.0 * w,
      );
      canvas.drawArc(
        innerRect,
        -math.pi / 2.0,
        2.0 * math.pi * hold,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w / 2.0,
      );
    }
  }

  @override
  bool shouldRepaint(_MatchRingPainter old) =>
      old.score != score || old.hold != hold || old.done != done;
}

// ---------------------------------------------------------------- Tabletop

class _TableGeo {
  final double w;
  final double h;
  late final double lx = w / 2.0;
  late final double ly = h * 0.93;
  late final double len = h * 0.82;
  late final double blockUnit = w * 0.9;

  _TableGeo(this.w, this.h);

  double _rad(double deg) => deg * math.pi / 180.0;
  double dirX(double deg) => math.sin(_rad(deg));
  double dirY(double deg) => -math.cos(_rad(deg));
  Offset pos(double deg, double depth) =>
      Offset(lx + dirX(deg) * len * depth, ly + dirY(deg) * len * depth);
}

class _Tabletop extends StatefulWidget {
  final GameController vm;
  final VoidCallback? onBackToScrapbook;
  const _Tabletop({required this.vm, this.onBackToScrapbook});

  @override
  State<_Tabletop> createState() => _TabletopState();
}

class _TabletopState extends State<_Tabletop> {
  String? _dragId;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return LayoutBuilder(
      builder: (context, constraints) {
        final geo = _TableGeo(constraints.maxWidth, constraints.maxHeight);
        return Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) {
                final sel = vm.selectedId;
                _dragId = (sel != null && vm.placed.containsKey(sel)) ? sel : null;
              },
              onPanUpdate: (details) {
                final id = _dragId;
                if (id == null) return;
                final pb = vm.placed[id];
                if (pb == null) return;
                final deg = vm.level.tracks[pb.trackIndex].angleDegrees;
                final deltaDepth = (details.delta.dx * geo.dirX(deg) +
                        details.delta.dy * geo.dirY(deg)) /
                    geo.len;
                vm.setDepth(id, pb.depth + deltaDepth);
              },
              onPanEnd: (_) => _dragId = null,
              onPanCancel: () => _dragId = null,
              child: CustomPaint(
                painter: _TabletopPainter(vm: vm, geo: geo),
                size: Size.infinite,
              ),
            ),
            Positioned(
              top: 4,
              left: 4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.onBackToScrapbook != null)
                    TextButton(
                      onPressed: widget.onBackToScrapbook,
                      child: const Text('Scrapbook',
                          style: TextStyle(color: Workshop.brass)),
                    ),
                  TextButton(
                    onPressed: vm.resetLevel,
                    child: const Text('Reset',
                        style: TextStyle(color: Workshop.brass)),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              left: 80,
              child: Text(
                vm.level.hint,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: Workshop.chalk.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ),
            if (vm.level.tracks.length > 1) ...[
              Positioned(
                left: 16,
                bottom: 12,
                child: _TrackShiftButton(
                  dir: -1,
                  enabled: vm.canShift(-1),
                  onPressed: () => vm.shiftSelected(-1),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 12,
                child: _TrackShiftButton(
                  dir: 1,
                  enabled: vm.canShift(1),
                  onPressed: () => vm.shiftSelected(1),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TabletopPainter extends CustomPainter {
  final GameController vm;
  final _TableGeo geo;

  const _TabletopPainter({required this.vm, required this.geo});

  @override
  void paint(Canvas canvas, Size size) {
    // Walnut tabletop
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A1A0F), Workshop.walnut, Color(0xFF2E1D11)],
        ).createShader(Offset.zero & size),
    );

    final grainPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;
    for (var i = 1; i <= 14; i++) {
      final y = size.height * i / 15.0;
      canvas.drawLine(
        Offset(0.0, y),
        Offset(size.width, y + 3.0 * math.sin(i * 1.7)),
        grainPaint,
      );
    }

    // Lantern glow
    final lc = Offset(geo.lx, geo.ly);
    final glowRadius = geo.len * 0.9;
    canvas.drawCircle(
      lc,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Workshop.lantern.withValues(alpha: 0.55),
            Workshop.lantern.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: lc, radius: glowRadius)),
    );

    // Brass tracks
    for (var i = 0; i < vm.level.tracks.length; i++) {
      final t = vm.level.tracks[i];
      final active = i == vm.activeTrack;
      final a = geo.pos(t.angleDegrees, 0.12);
      final b = geo.pos(t.angleDegrees, 1.0);
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.7)
          ..strokeWidth = 9.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color =
              active ? Workshop.lantern : Workshop.brass.withValues(alpha: 0.8)
          ..strokeWidth = active ? 3.5 : 2.5
          ..strokeCap = StrokeCap.round,
      );
      for (var k = 0; k <= 4; k++) {
        final d = 0.2 + 0.2 * k;
        canvas.drawCircle(
          geo.pos(t.angleDegrees, d),
          2.5,
          Paint()..color = Workshop.brassDark,
        );
      }
    }

    // Placed blocks
    final sel = vm.selectedId;
    for (final pb in vm.placed.values) {
      Block? block;
      for (final b in vm.level.blocks) {
        if (b.id == pb.blockId) {
          block = b;
          break;
        }
      }
      if (block == null) continue;
      final track = vm.level.tracks[pb.trackIndex];
      final c = geo.pos(track.angleDegrees, pb.depth);
      final path = Path();
      for (var i = 0; i < block.polygon.length; i++) {
        final r = ShadowProjector.rotate(block.polygon[i], pb.rotationDegrees);
        final x = c.dx + r.x * geo.blockUnit;
        final y = c.dy + r.y * geo.blockUnit;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();

      if (block.blockType == BlockType.cutoutMask) {
        canvas.drawPath(
          path,
          Paint()..color = Color(block.woodColor).withValues(alpha: 0.45),
        );
        canvas.drawPath(
          _dashedPath(path, 5.0, 4.0),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      } else if (block.blockType == BlockType.stainedGlass) {
        final tint = Color(block.glassColor?.argb ?? block.woodColor);
        canvas.drawPath(
          path,
          Paint()..color = tint.withValues(alpha: 0.65),
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = tint.withValues(alpha: 0.95)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..color = Colors.black.withValues(alpha: 0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.0,
        );
        canvas.drawPath(path, Paint()..color = Color(block.woodColor));
        canvas.drawPath(
          path,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.18)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      if (pb.blockId == sel) {
        canvas.drawPath(
          path,
          Paint()
            ..color = Workshop.lantern
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }

    // Lantern icon
    canvas.drawCircle(lc, 17.0, Paint()..color = Workshop.brassDark);
    canvas.drawCircle(lc, 14.0, Paint()..color = Workshop.brass);
    canvas.drawCircle(
      lc,
      11.0,
      Paint()
        ..shader = const RadialGradient(
          colors: [Colors.white, Workshop.lantern, Workshop.lanternDeep],
        ).createShader(Rect.fromCircle(center: lc, radius: 11.0)),
    );
  }

  @override
  bool shouldRepaint(_TabletopPainter old) => true;
}

class _TrackShiftButton extends StatelessWidget {
  final int dir;
  final bool enabled;
  final VoidCallback onPressed;

  const _TrackShiftButton({
    required this.dir,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final alpha = enabled ? 1.0 : 0.35;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onPressed();
              }
            : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Workshop.walnutLight.withValues(alpha: alpha * 0.9),
            border: Border.all(
              color: Workshop.brass.withValues(alpha: alpha),
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            dir < 0 ? '◀' : '▶',
            style: TextStyle(
              color: Workshop.lantern.withValues(alpha: alpha),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Tray + dial

class _BlockTray extends StatelessWidget {
  final GameController vm;
  const _BlockTray({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      width: double.infinity,
      color: const Color(0xFF241509),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: ListView.separated(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: vm.level.blocks.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final block = vm.level.blocks[index];
            final onTable = vm.placed.containsKey(block.id);
            final selected = vm.selectedId == block.id;
            return GestureDetector(
              onTap: () => vm.onTrayTap(block.id),
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Workshop.walnutLight
                      .withValues(alpha: onTable ? 0.45 : 1.0),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? Workshop.lantern : Workshop.brassDark,
                    width: selected ? 3 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CustomPaint(
                    painter: _TrayBlockPainter(block: block, onTable: onTable),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrayBlockPainter extends CustomPainter {
  final Block block;
  final bool onTable;

  const _TrayBlockPainter({required this.block, required this.onTable});

  @override
  void paint(Canvas canvas, Size size) {
    if (block.polygon.isEmpty) return;
    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final v in block.polygon) {
      if (v.x < minX) minX = v.x;
      if (v.x > maxX) maxX = v.x;
      if (v.y < minY) minY = v.y;
      if (v.y > maxY) maxY = v.y;
    }
    final s = math.min(
          size.width / math.max(maxX - minX, 1e-3),
          size.height / math.max(maxY - minY, 1e-3),
        ) *
        0.9;
    final ox = size.width / 2.0 - (minX + maxX) / 2.0 * s;
    final oy = size.height / 2.0 - (minY + maxY) / 2.0 * s;

    final path = Path();
    for (var i = 0; i < block.polygon.length; i++) {
      final x = ox + block.polygon[i].x * s;
      final y = oy + block.polygon[i].y * s;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    if (block.blockType == BlockType.cutoutMask) {
      canvas.drawPath(
        path,
        Paint()
          ..color = Color(block.woodColor).withValues(alpha: onTable ? 0.25 : 0.5),
      );
      canvas.drawPath(
        _dashedPath(path, 3.5, 3.0),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    } else if (block.blockType == BlockType.stainedGlass) {
      final tint = Color(block.glassColor?.argb ?? block.woodColor);
      canvas.drawPath(
        path,
        Paint()..color = tint.withValues(alpha: onTable ? 0.35 : 0.72),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = tint.withValues(alpha: 0.95)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = Color(block.woodColor).withValues(alpha: onTable ? 0.5 : 1.0),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_TrayBlockPainter old) =>
      old.block != block || old.onTable != onTable;
}

class _DialBar extends StatelessWidget {
  final GameController vm;
  const _DialBar({required this.vm});

  @override
  Widget build(BuildContext context) {
    final sel = vm.selectedId;
    final pb = sel != null ? vm.placed[sel] : null;
    final angle = pb?.rotationDegrees ?? 0.0;

    return Container(
      width: double.infinity,
      color: const Color(0xFF160E07),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 96,
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '15° snap',
                  style: TextStyle(
                    color: Workshop.chalk.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
                SizedBox(
                  height: 32,
                  child: Switch(
                    value: vm.snapEnabled,
                    onChanged: (v) => vm.snapEnabled = v,
                    activeTrackColor: Workshop.brass,
                    activeThumbColor: Workshop.chalk,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 116,
            height: 116,
            child: TurntableDial(
              angle: angle,
              enabled: pb != null,
              snapEnabled: vm.snapEnabled,
              onAngleChange: (a) {
                if (sel != null) vm.setRotation(sel, a);
              },
              onDetentTick: () => vm.sound?.playDialTick(),
            ),
          ),
          SizedBox(
            width: 96,
            child: Text(
              '${angle.toInt()}°',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Workshop.lantern,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Overlay

class _CompleteOverlay extends StatelessWidget {
  final GameController vm;
  final VoidCallback? onBackToScrapbook;
  const _CompleteOverlay({required this.vm, this.onBackToScrapbook});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 28),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Workshop.walnut,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Workshop.brass, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'The lantern glows!',
              style: TextStyle(
                color: Color(0xFFFFD54F),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${vm.level.title} • ${(vm.result.score * 100).toInt()}% match',
              style: const TextStyle(color: Workshop.chalk),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: vm.nextLevel,
              style: ElevatedButton.styleFrom(
                backgroundColor: Workshop.brass,
                foregroundColor: Workshop.night,
              ),
              child: Text(
                vm.levelIndex == vm.levels.length - 1
                    ? 'Back to first level'
                    : 'Next level',
              ),
            ),
            TextButton(
              onPressed: vm.resetLevel,
              child: const Text('Replay', style: TextStyle(color: Workshop.brass)),
            ),
            if (onBackToScrapbook != null)
              TextButton(
                onPressed: onBackToScrapbook,
                child: const Text('Scrapbook',
                    style: TextStyle(color: Workshop.brass)),
              ),
          ],
        ),
      ),
    );
  }
}
