class Vec {
  final double x;
  final double y;
  const Vec(this.x, this.y);

  @override
  String toString() => 'Vec($x, $y)';
}

enum BlockType { solid, cutoutMask, stainedGlass }

/// Tint channels for [BlockType.stainedGlass] prism blocks.
enum GlassColor {
  amber(0xFFFFB300, 1 << 1, 'Amber'),
  cyan(0xFF26C6DA, 1 << 2, 'Cyan'),
  crimson(0xFFE53935, 1 << 3, 'Crimson');

  final int argb;
  final int maskBit;
  final String label;
  const GlassColor(this.argb, this.maskBit, this.label);
}

/// A wooden or stained-glass block. [polygon] is the base profile in "wall units at depth 1.0"
/// (the wall is a 1x1 square, so a half-size of 0.1 is 10% of the wall).
/// [heightOffset] is the block's fixed height above/below the lantern axis (y-down).
class Block {
  final String id;
  final String name;
  final List<Vec> polygon;
  final BlockType blockType;
  final double heightOffset;
  final int woodColor;
  final GlassColor? glassColor;

  const Block({
    required this.id,
    required this.name,
    required this.polygon,
    this.blockType = BlockType.solid,
    this.heightOffset = 0.0,
    this.woodColor = 0xFF8D5A2B,
    this.glassColor,
  });
}

class PlacedBlock {
  final String blockId;
  final int trackIndex;
  final double depth; // 0.2 (near lantern) .. 1.0 (near wall)
  final double rotationDegrees; // 0..360

  const PlacedBlock({
    required this.blockId,
    required this.trackIndex,
    required this.depth,
    required this.rotationDegrees,
  });

  PlacedBlock copyWith({
    String? blockId,
    int? trackIndex,
    double? depth,
    double? rotationDegrees,
  }) {
    return PlacedBlock(
      blockId: blockId ?? this.blockId,
      trackIndex: trackIndex ?? this.trackIndex,
      depth: depth ?? this.depth,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
    );
  }
}

/// A brass track radiating from the lantern; angle 0 = straight at the wall, + = to the right.
class Track {
  final double angleDegrees;
  const Track(this.angleDegrees);
}

class LevelDefinition {
  final int id;
  final String title;
  final String hint;
  final List<Track> tracks;
  final List<Block> blocks;

  /// A known-good arrangement; the chalk target is the shadow of this arrangement.
  final List<PlacedBlock> solution;

  const LevelDefinition({
    required this.id,
    required this.title,
    required this.hint,
    required this.tracks,
    required this.blocks,
    required this.solution,
  });
}

class StoryChapter {
  final int id;
  final String title;
  final String subtitle;
  final List<int> levelIds;

  const StoryChapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.levelIds,
  });
}

/// A projected polygon in wall space (0..1 square, y down).
class ShadowShape {
  final List<Vec> polygon;
  final BlockType blockType;
  final String blockId;
  final GlassColor? glassColor;

  const ShadowShape({
    required this.polygon,
    required this.blockType,
    this.blockId = '',
    this.glassColor,
  });
}
