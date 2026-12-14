import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../audio/sound_service.dart';
import '../game/progress_store.dart';
import '../model/levels.dart';
import '../model/models.dart';
import '../model/shadow_projector.dart';
import '../services/update_service.dart';
import 'theme.dart';

class ScrapbookScreen extends StatefulWidget {
  final ProgressStore progress;
  final SoundService sound;
  final ValueChanged<int> onSelectLevel;

  const ScrapbookScreen({
    super.key,
    required this.progress,
    required this.sound,
    required this.onSelectLevel,
  });

  @override
  State<ScrapbookScreen> createState() => _ScrapbookScreenState();
}

class _ScrapbookScreenState extends State<ScrapbookScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) UpdateService.checkForUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.progress,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Workshop.night,
          body: SafeArea(
            child: Column(
              children: [
                _Header(progress: widget.progress, sound: widget.sound),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: Levels.chapters.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return _ChapterCard(
                        chapter: Levels.chapters[index],
                        progress: widget.progress,
                        onSelectLevel: widget.onSelectLevel,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final ProgressStore progress;
  final SoundService sound;

  const _Header({required this.progress, required this.sound});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
      decoration: const BoxDecoration(
        color: Workshop.night,
        border: Border(
          bottom: BorderSide(color: Workshop.brassDark, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Silhouette Sculptor',
                  style: TextStyle(
                    color: Workshop.lantern,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Workshop Scrapbook · ${progress.completedCount} / ${Levels.all.length} lit',
                  style: TextStyle(
                    color: Workshop.chalk.withValues(alpha: 0.75),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: progress.muted ? 'Unmute sound' : 'Mute sound',
            onPressed: () {
              final next = !progress.muted;
              sound.muted = next;
              progress.setMuted(next);
            },
            icon: Icon(
              progress.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: Workshop.brass,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  final StoryChapter chapter;
  final ProgressStore progress;
  final ValueChanged<int> onSelectLevel;

  const _ChapterCard({
    required this.chapter,
    required this.progress,
    required this.onSelectLevel,
  });

  @override
  Widget build(BuildContext context) {
    final chapterLevels = chapter.levelIds
        .map((id) => Levels.all.indexWhere((l) => l.id == id))
        .where((idx) => idx >= 0)
        .toList();

    final doneInChapter = chapterLevels
        .where((idx) => progress.isCompleted(Levels.all[idx].id))
        .length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Workshop.walnut.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Workshop.brassDark, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.title,
                      style: const TextStyle(
                        color: Workshop.brass,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chapter.subtitle,
                      style: TextStyle(
                        color: Workshop.chalk.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Workshop.night.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Workshop.brassDark),
                ),
                child: Text(
                  '$doneInChapter / ${chapterLevels.length}',
                  style: const TextStyle(
                    color: Workshop.lantern,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.84,
            ),
            itemCount: chapterLevels.length,
            itemBuilder: (context, i) {
              final levelIndex = chapterLevels[i];
              final level = Levels.all[levelIndex];
              return _LevelTile(
                level: level,
                unlocked: progress.isUnlocked(levelIndex),
                completed: progress.isCompleted(level.id),
                bestScore: progress.bestScore(level.id),
                onTap: () => onSelectLevel(levelIndex),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  final LevelDefinition level;
  final bool unlocked;
  final bool completed;
  final double? bestScore;
  final VoidCallback onTap;

  const _LevelTile({
    required this.level,
    required this.unlocked,
    required this.completed,
    required this.bestScore,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = completed
        ? Workshop.lantern
        : unlocked
            ? Workshop.brass
            : Workshop.brassDark.withValues(alpha: 0.45);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: unlocked ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: unlocked
                ? Workshop.night.withValues(alpha: 0.72)
                : Workshop.night.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: completed ? 2 : 1.2),
          ),
          child: Column(
            children: [
              Expanded(
                child: unlocked
                    ? CustomPaint(
                        painter: _LevelThumbnailPainter(level: level),
                        size: Size.infinite,
                      )
                    : Center(
                        child: Icon(
                          Icons.lock_outline_rounded,
                          color: Workshop.chalk.withValues(alpha: 0.35),
                          size: 24,
                        ),
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                '${level.id}. ${level.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: unlocked
                      ? Workshop.chalk
                      : Workshop.chalk.withValues(alpha: 0.4),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                completed
                    ? '★ ${((bestScore ?? 1.0) * 100).toInt()}%'
                    : unlocked
                        ? 'Play'
                        : 'Locked',
                style: TextStyle(
                  color: completed
                      ? Workshop.lantern
                      : unlocked
                          ? Workshop.brass
                          : Workshop.chalk.withValues(alpha: 0.35),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelThumbnailPainter extends CustomPainter {
  final LevelDefinition level;
  const _LevelThumbnailPainter({required this.level});

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final left = (size.width - side) / 2.0;
    final top = (size.height - side) / 2.0;

    final shapes = ShadowProjector.projectAll(level, level.solution);
    final solids =
        shapes.where((s) => s.blockType == BlockType.solid).toList();
    final cuts =
        shapes.where((s) => s.blockType == BlockType.cutoutMask).toList();
    final glass =
        shapes.where((s) => s.blockType == BlockType.stainedGlass).toList();

    canvas.saveLayer(Offset.zero & size, Paint());
    final fill = Paint()..color = Workshop.plaster.withValues(alpha: 0.85);
    for (final s in solids) {
      canvas.drawPath(_polyPath(s.polygon, left, top, side), fill);
    }
    for (final c in cuts) {
      canvas.drawPath(
        _polyPath(c.polygon, left, top, side),
        Paint()..blendMode = BlendMode.clear,
      );
    }
    canvas.restore();

    for (final g in glass) {
      final tint = Color(g.glassColor?.argb ?? Workshop.lantern.toARGB32());
      canvas.drawPath(
        _polyPath(g.polygon, left, top, side),
        Paint()
          ..color = tint.withValues(alpha: 0.65)
          ..blendMode = BlendMode.plus,
      );
    }
  }

  Path _polyPath(List<Vec> poly, double left, double top, double side) {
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

  @override
  bool shouldRepaint(_LevelThumbnailPainter old) => old.level.id != level.id;
}
