import 'dart:math' as math;
import 'models.dart';

class Levels {
  static List<Vec> _circle(double r, [int n = 28]) => List.generate(n, (i) {
        final a = 2.0 * math.pi * i / n;
        return Vec(r * math.cos(a), r * math.sin(a));
      });

  static List<Vec> _semicircle(double r, [int n = 16]) =>
      List.generate(n + 1, (i) {
        final a = math.pi + math.pi * i / n;
        return Vec(r * math.cos(a), r * math.sin(a));
      });

  static List<Vec> _rect(double hw, double hh) => [
        Vec(-hw, -hh),
        Vec(hw, -hh),
        Vec(hw, hh),
        Vec(-hw, hh),
      ];

  static List<Vec> _triangle(double hw, double top, double bottom) => [
        Vec(0.0, top),
        Vec(hw, bottom),
        Vec(-hw, bottom),
      ];

  /// Solid slab with a semicircular opening centred on the bottom edge.
  static List<Vec> _arch() {
    final pts = <Vec>[
      const Vec(-0.12, 0.08),
      const Vec(-0.12, -0.06),
      const Vec(0.12, -0.06),
      const Vec(0.12, 0.08),
    ];
    const r = 0.07;
    for (var deg = 0; deg <= 180; deg += 20) {
      final a = deg * math.pi / 180.0;
      pts.add(Vec(r * math.cos(a), 0.08 - r * math.sin(a)));
    }
    return pts;
  }

  static const int _glass = 0xFF9FB8C4;

  static Block _cutout(
    String id,
    String name,
    List<Vec> poly,
    double heightOffset,
  ) =>
      Block(
        id: id,
        name: name,
        polygon: poly,
        blockType: BlockType.cutoutMask,
        heightOffset: heightOffset,
        woodColor: _glass,
      );

  static final LevelDefinition _level1 = LevelDefinition(
    id: 1,
    title: 'Pine Tree',
    hint: 'Stack two triangles and a trunk. Slide along the track to scale each shadow.',
    tracks: const [Track(0.0)],
    blocks: [
      Block(
        id: 'tri_top',
        name: 'Small triangle',
        polygon: _triangle(0.08, -0.10, 0.06),
        heightOffset: -0.12,
        woodColor: 0xFF9C6B3A,
      ),
      Block(
        id: 'tri_base',
        name: 'Wide triangle',
        polygon: _triangle(0.12, -0.10, 0.06),
        heightOffset: 0.02,
        woodColor: 0xFF7E5230,
      ),
      Block(
        id: 'trunk',
        name: 'Trunk',
        polygon: _rect(0.025, 0.05),
        heightOffset: 0.13,
        woodColor: 0xFF5E3B20,
      ),
    ],
    solution: const [
      PlacedBlock(blockId: 'tri_top', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'tri_base', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'trunk', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level2 = LevelDefinition(
    id: 2,
    title: 'Sailboat at Moonrise',
    hint: 'The moon rides its own side track; hull and sail share the middle one.',
    tracks: const [Track(-25.0), Track(0.0), Track(25.0)],
    blocks: [
      Block(
        id: 'moon',
        name: 'Disc',
        polygon: _circle(0.07),
        heightOffset: -0.20,
        woodColor: 0xFFB07A44,
      ),
      const Block(
        id: 'hull',
        name: 'Wedge',
        polygon: [
          Vec(-0.12, -0.03),
          Vec(0.12, -0.03),
          Vec(0.08, 0.04),
          Vec(-0.08, 0.04),
        ],
        heightOffset: 0.12,
        woodColor: 0xFF6B4423,
      ),
      Block(
        id: 'sail',
        name: 'Sail wedge',
        polygon: _triangle(0.08, -0.12, 0.05),
        heightOffset: 0.03,
        woodColor: 0xFF8D5A2B,
      ),
    ],
    solution: const [
      PlacedBlock(blockId: 'moon', trackIndex: 2, depth: 0.6, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'hull', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'sail', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level3 = LevelDefinition(
    id: 3,
    title: 'Old Stone Bridge',
    hint: 'Turn the plank with the dial and lay it across the arch.',
    tracks: const [Track(0.0)],
    blocks: [
      Block(
        id: 'arch',
        name: 'Arch',
        polygon: _arch(),
        heightOffset: 0.04,
        woodColor: 0xFF7E5230,
      ),
      Block(
        id: 'plank',
        name: 'Plank',
        polygon: _rect(0.015, 0.13),
        heightOffset: -0.03,
        woodColor: 0xFFA87B4A,
      ),
    ],
    solution: const [
      PlacedBlock(blockId: 'arch', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'plank', trackIndex: 0, depth: 0.5, rotationDegrees: 90.0),
    ],
  );

  static final LevelDefinition _level4 = LevelDefinition(
    id: 4,
    title: 'Crescent Moon',
    hint: 'Place the cutout disc, then use the right arrow to shift it onto the right track and bite a crescent out of the moon.',
    tracks: const [Track(0.0), Track(12.0)],
    blocks: [
      Block(
        id: 'moon',
        name: 'Moon disc',
        polygon: _circle(0.10),
        woodColor: 0xFFB07A44,
      ),
      _cutout('bite', 'Cutout disc', _circle(0.09), 0.0),
    ],
    solution: const [
      PlacedBlock(blockId: 'moon', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'bite', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level5 = LevelDefinition(
    id: 5,
    title: 'Lit Windows',
    hint: 'House and roof on the middle track; one window cutout on each side track.',
    tracks: const [Track(-14.0), Track(0.0), Track(14.0)],
    blocks: [
      Block(
        id: 'body',
        name: 'House',
        polygon: _rect(0.09, 0.07),
        heightOffset: 0.06,
        woodColor: 0xFF7E5230,
      ),
      Block(
        id: 'roof',
        name: 'Roof',
        polygon: _triangle(0.11, -0.07, 0.03),
        heightOffset: -0.04,
        woodColor: 0xFF5E3B20,
      ),
      _cutout('win_l', 'Window', _rect(0.03, 0.03), 0.04),
      _cutout('win_r', 'Window', _rect(0.03, 0.03), 0.04),
    ],
    solution: const [
      PlacedBlock(blockId: 'body', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'roof', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'win_l', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'win_r', trackIndex: 2, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level6 = LevelDefinition(
    id: 6,
    title: 'Night Owl',
    hint: 'Carve two round eyes out of the body, then add the ear tufts.',
    tracks: const [Track(-14.0), Track(0.0), Track(14.0)],
    blocks: [
      Block(
        id: 'owl',
        name: 'Owl body',
        polygon: _circle(0.10),
        woodColor: 0xFF8D5A2B,
      ),
      Block(
        id: 'tuft_l',
        name: 'Ear tuft',
        polygon: _triangle(0.03, -0.03, 0.03),
        heightOffset: -0.11,
        woodColor: 0xFF6B4423,
      ),
      Block(
        id: 'tuft_r',
        name: 'Ear tuft',
        polygon: _triangle(0.03, -0.03, 0.03),
        heightOffset: -0.11,
        woodColor: 0xFF6B4423,
      ),
      _cutout('eye_l', 'Eye', _circle(0.03, 20), -0.03),
      _cutout('eye_r', 'Eye', _circle(0.03, 20), -0.03),
    ],
    solution: const [
      PlacedBlock(blockId: 'owl', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'tuft_l', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'tuft_r', trackIndex: 2, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'eye_l', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'eye_r', trackIndex: 2, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level7 = LevelDefinition(
    id: 7,
    title: 'Lighthouse',
    hint: 'Stack tower, lamp room and roof, then cut a door window and a lamp slot.',
    tracks: const [Track(0.0)],
    blocks: [
      const Block(
        id: 'tower',
        name: 'Tower',
        polygon: [
          Vec(-0.05, -0.10),
          Vec(0.05, -0.10),
          Vec(0.08, 0.10),
          Vec(-0.08, 0.10),
        ],
        heightOffset: 0.07,
        woodColor: 0xFF7E5230,
      ),
      Block(
        id: 'lamp',
        name: 'Lamp room',
        polygon: _rect(0.06, 0.03),
        heightOffset: -0.06,
        woodColor: 0xFF9C6B3A,
      ),
      Block(
        id: 'cap',
        name: 'Cap',
        polygon: _triangle(0.07, -0.05, 0.005),
        heightOffset: -0.09,
        woodColor: 0xFF5E3B20,
      ),
      _cutout('slot', 'Lamp slot', _rect(0.02, 0.012), -0.06),
      _cutout('door', 'Tower window', _rect(0.02, 0.03), 0.03),
    ],
    solution: const [
      PlacedBlock(blockId: 'tower', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'lamp', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'cap', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'slot', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'door', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level8 = LevelDefinition(
    id: 8,
    title: 'Toadstool',
    hint: 'Cap and stem, then punch three spots through the cap. Each cutout lives on its own track.',
    tracks: const [Track(-14.0), Track(0.0), Track(14.0)],
    blocks: [
      Block(
        id: 'cap',
        name: 'Cap',
        polygon: _semicircle(0.11),
        heightOffset: -0.03,
        woodColor: 0xFFA0522D,
      ),
      Block(
        id: 'stem',
        name: 'Stem',
        polygon: _rect(0.035, 0.06),
        heightOffset: 0.03,
        woodColor: 0xFFC8A06A,
      ),
      _cutout('dot1', 'Spot', _circle(0.02, 16), -0.06),
      _cutout('dot2', 'Spot', _circle(0.02, 16), -0.08),
      _cutout('dot3', 'Spot', _circle(0.02, 16), -0.06),
    ],
    solution: const [
      PlacedBlock(blockId: 'cap', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'stem', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'dot1', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'dot2', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'dot3', trackIndex: 2, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static Block _stainedGlass(
    String id,
    String name,
    List<Vec> poly,
    GlassColor color, {
    double heightOffset = 0.0,
  }) =>
      Block(
        id: id,
        name: name,
        polygon: poly,
        blockType: BlockType.stainedGlass,
        heightOffset: heightOffset,
        woodColor: color.argb,
        glassColor: color,
      );

  static final LevelDefinition _level9 = LevelDefinition(
    id: 9,
    title: 'Sunset Window',
    hint: 'Amber sun above, cyan sea below, divided by the dark horizon bar.',
    tracks: const [Track(-12.0), Track(0.0), Track(12.0)],
    blocks: [
      _stainedGlass('sun', 'Amber sun', _circle(0.07), GlassColor.amber, heightOffset: -0.075),
      Block(
        id: 'horizon',
        name: 'Horizon bar',
        polygon: _rect(0.13, 0.016),
        heightOffset: 0.0,
        woodColor: 0xFF5E3B20,
      ),
      _stainedGlass('sea', 'Cyan sea', _rect(0.11, 0.045), GlassColor.cyan, heightOffset: 0.068),
    ],
    solution: const [
      PlacedBlock(blockId: 'sun', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'horizon', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'sea', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level10 = LevelDefinition(
    id: 10,
    title: 'Prism Lantern',
    hint: 'Overlap Amber and Cyan on the side tracks to blend green in the centre, then crown it with Crimson.',
    tracks: const [Track(-12.0), Track(0.0), Track(12.0)],
    blocks: [
      _stainedGlass('amber_beam', 'Amber pane', _rect(0.065, 0.085), GlassColor.amber, heightOffset: 0.03),
      _stainedGlass('cyan_beam', 'Cyan pane', _rect(0.065, 0.085), GlassColor.cyan, heightOffset: 0.03),
      _stainedGlass('crimson_cap', 'Crimson peak', _triangle(0.10, -0.07, 0.02), GlassColor.crimson, heightOffset: -0.09),
    ],
    solution: const [
      PlacedBlock(blockId: 'amber_beam', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'cyan_beam', trackIndex: 2, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'crimson_cap', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final LevelDefinition _level11 = LevelDefinition(
    id: 11,
    title: 'Rose Window',
    hint: 'Carve the stone ring with the cutout disc, then turn the Amber glass bar 90° to cross the Crimson bar.',
    tracks: const [Track(0.0)],
    blocks: [
      Block(id: 'ring', name: 'Stone disc', polygon: _circle(0.125), woodColor: 0xFF6B4423),
      _cutout('hole', 'Window cutout', _circle(0.09), 0.0),
      _stainedGlass('bar_v', 'Crimson bar', _rect(0.025, 0.085), GlassColor.crimson),
      _stainedGlass('bar_h', 'Amber bar', _rect(0.025, 0.085), GlassColor.amber),
    ],
    solution: const [
      PlacedBlock(blockId: 'ring', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'hole', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'bar_v', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'bar_h', trackIndex: 0, depth: 0.5, rotationDegrees: 90.0),
    ],
  );

  static final LevelDefinition _level12 = LevelDefinition(
    id: 12,
    title: 'Harbour Beacon',
    hint: 'Place the tower on the centre track, then tilt the Amber and Crimson beams out on the side tracks.',
    tracks: const [Track(-14.0), Track(0.0), Track(14.0)],
    blocks: [
      const Block(
        id: 'tower',
        name: 'Beacon',
        polygon: [
          Vec(-0.04, -0.09),
          Vec(0.04, -0.09),
          Vec(0.07, 0.09),
          Vec(-0.07, 0.09),
        ],
        heightOffset: 0.07,
        woodColor: 0xFF7E5230,
      ),
      _stainedGlass('beam_l', 'Amber beam', _triangle(0.05, -0.09, 0.04), GlassColor.amber, heightOffset: -0.06),
      _stainedGlass('beam_r', 'Crimson beam', _triangle(0.05, -0.09, 0.04), GlassColor.crimson, heightOffset: -0.06),
    ],
    solution: const [
      PlacedBlock(blockId: 'tower', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'beam_l', trackIndex: 0, depth: 0.5, rotationDegrees: 285.0),
      PlacedBlock(blockId: 'beam_r', trackIndex: 2, depth: 0.5, rotationDegrees: 75.0),
    ],
  );

  static final LevelDefinition _level13 = LevelDefinition(
    id: 13,
    title: 'Night Owl',
    hint: 'Place the owl on the centre track, set its Amber eyes on the side tracks, turn the Crimson beak upside down, and add the Cyan chest.',
    tracks: const [Track(-10.0), Track(0.0), Track(10.0)],
    blocks: [
      const Block(
        id: 'owl_body',
        name: 'Owl',
        polygon: [
          Vec(0.0, -0.105),
          Vec(0.04, -0.115),
          Vec(0.075, -0.155),
          Vec(0.095, -0.075),
          Vec(0.115, 0.015),
          Vec(0.095, 0.095),
          Vec(0.045, 0.145),
          Vec(0.0, 0.16),
          Vec(-0.045, 0.145),
          Vec(-0.095, 0.095),
          Vec(-0.115, 0.015),
          Vec(-0.095, -0.075),
          Vec(-0.075, -0.155),
          Vec(-0.04, -0.115),
        ],
        heightOffset: 0.01,
        woodColor: 0xFF7E5230,
      ),
      _stainedGlass('eye_l', 'Amber eye', _circle(0.028), GlassColor.amber, heightOffset: -0.055),
      _stainedGlass('eye_r', 'Amber eye', _circle(0.028), GlassColor.amber, heightOffset: -0.055),
      _stainedGlass('beak', 'Crimson beak', _triangle(0.022, -0.025, 0.02), GlassColor.crimson, heightOffset: -0.02),
      _stainedGlass(
        'chest',
        'Cyan chest',
        const [
          Vec(0.0, -0.05),
          Vec(0.055, 0.0),
          Vec(0.035, 0.065),
          Vec(0.0, 0.08),
          Vec(-0.035, 0.065),
          Vec(-0.055, 0.0),
        ],
        GlassColor.cyan,
        heightOffset: 0.055,
      ),
    ],
    solution: const [
      PlacedBlock(blockId: 'owl_body', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'eye_l', trackIndex: 0, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'eye_r', trackIndex: 2, depth: 0.5, rotationDegrees: 0.0),
      PlacedBlock(blockId: 'beak', trackIndex: 1, depth: 0.5, rotationDegrees: 180.0),
      PlacedBlock(blockId: 'chest', trackIndex: 1, depth: 0.5, rotationDegrees: 0.0),
    ],
  );

  static final List<LevelDefinition> all = [
    _level1,
    _level2,
    _level3,
    _level4,
    _level5,
    _level6,
    _level7,
    _level8,
    _level9,
    _level10,
    _level11,
    _level12,
    _level13,
  ];

  static const List<StoryChapter> chapters = [
    StoryChapter(
      id: 1,
      title: 'Chapter I · Simple Silhouettes',
      subtitle: 'Depth tracks & the brass turntable',
      levelIds: [1, 2, 3],
    ),
    StoryChapter(
      id: 2,
      title: 'Chapter II · Negative Space',
      subtitle: 'Carving light with cutout masks',
      levelIds: [4, 5, 6, 7, 8],
    ),
    StoryChapter(
      id: 3,
      title: 'Chapter III · Stained Glass',
      subtitle: 'Blending amber, cyan & crimson beams',
      levelIds: [9, 10, 11, 12, 13],
    ),
  ];
}
