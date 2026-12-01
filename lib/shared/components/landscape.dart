import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../scene.dart';

export '../scene.dart';

/// Port of the prototype's `rnd(seed)`, so every drawn landscape matches the prototype's.
class SeededRandom {
  SeededRandom(int seed) : _s = seed * 9301 + 49297;

  int _s;

  double next() {
    _s = (_s * 9301 + 49297) % 233280;
    return _s / 233280;
  }
}

class _Palette {
  const _Palette({required this.sky, required this.far, required this.mid, required this.near, this.water, this.sun});

  final List<Color> sky;
  final Color far;
  final Color mid;
  final Color near;
  final List<Color>? water;
  final Color? sun;
}

const _palettes = <Scene, _Palette>{
  Scene.lake: _Palette(
    sky: [Color(0xFFC9D8DD), Color(0xFFEEE8DE)],
    far: Color(0xFFA6B6B8),
    mid: Color(0xFF56705A),
    near: Color(0xFF2E4331),
    water: [Color(0xFF9AB0B5), Color(0xFF6F888D)],
  ),
  Scene.dawn: _Palette(
    sky: [Color(0xFFF3C9A2), Color(0xFFF7E6D2)],
    far: Color(0xFFC99A80),
    mid: Color(0xFF8D5B45),
    near: Color(0xFF4A2F25),
    water: [Color(0xFFE3B696), Color(0xFFA87660)],
    sun: Color(0xFFFFF3E2),
  ),
  Scene.meadow: _Palette(
    sky: [Color(0xFFD5E3EA), Color(0xFFF5F2EA)],
    far: Color(0xFFB5C3A6),
    mid: Color(0xFF7F9566),
    near: Color(0xFF4F6640),
    sun: Color(0xFFFFFBEF),
  ),
  Scene.dusk: _Palette(
    sky: [Color(0xFF58607A), Color(0xFFD6A28B)],
    far: Color(0xFF6E6A7C),
    mid: Color(0xFF45435A),
    near: Color(0xFF2A2838),
    water: [Color(0xFF8E7D8A), Color(0xFF4B4659)],
    sun: Color(0xFFFBD9B9),
  ),
  Scene.olive: _Palette(
    sky: [Color(0xFFE8DCC4), Color(0xFFF7F1E6)],
    far: Color(0xFFCDBB98),
    mid: Color(0xFF9A8B5E),
    near: Color(0xFF5D5636),
    sun: Color(0xFFFFF8EA),
  ),
};

/// One filled or stroked shape of a scene, in the prototype's 400×300 coordinate space.
class SceneShape {
  const SceneShape({required this.path, required this.paint});

  final Path path;
  final Paint paint;
}

class SceneGeometry {
  const SceneGeometry({
    required this.sky,
    required this.sun,
    required this.sunColor,
    required this.shapes,
    required this.hasWater,
  });

  static const size = Size(400, 300);

  final List<Color> sky;
  final Offset? sun;
  final Color? sunColor;
  final List<SceneShape> shapes;
  final bool hasWater;
}

/// Builds a scene exactly as the prototype's `scene(kind, seed)` does: a far ridge, then either
/// tree rows over water (with a reflection and ripples) or rolling hills, then the sun.
/// The order of random draws matters, because it decides every shape.
SceneGeometry buildScene(Scene scene, int seed) {
  final p = _palettes[scene]!;
  final r = SeededRandom(seed);
  const w = 400.0;
  const h = 300.0;
  final water = p.water;
  final hz = water != null ? 190.0 : 205.0;
  final shapes = <SceneShape>[];

  Paint fill(Color c, [double opacity = 1]) => Paint()..color = c.withValues(alpha: opacity);

  // A row of triangular trees standing on [base].
  Path row(double base, double hMin, double hMax, double step) {
    final path = Path();
    var x = -10.0;
    while (x < w + 10) {
      final th = hMin + r.next() * (hMax - hMin);
      final tw = th * .42;
      path
        ..moveTo(x, base)
        ..lineTo(x + tw / 2, base - th)
        ..lineTo(x + tw, base)
        ..close();
      x += tw * step + r.next() * 6;
    }
    return path;
  }

  // A jagged ridge line at about [y], filled down to the bottom.
  Path ridge(double y, double amp) {
    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, y);
    for (var x = 0; x <= w; x += 25) {
      path.lineTo(x.toDouble(), y - r.next() * amp);
    }
    return path
      ..lineTo(w, h)
      ..close();
  }

  shapes.add(SceneShape(path: ridge(hz - 40, 40), paint: fill(p.far)));
  if (water != null) {
    shapes
      ..add(SceneShape(path: row(hz, 26, 58, .55), paint: fill(p.mid)))
      ..add(SceneShape(path: row(hz + 2, 18, 40, .7), paint: fill(p.near)));
  } else {
    shapes.add(SceneShape(path: ridge(hz - 6, 18), paint: fill(p.mid)));
    final hill = Path()
      ..moveTo(0, h)
      ..lineTo(0, hz + 20)
      ..quadraticBezierTo(120, hz - 6, 220, hz + 16)
      // SVG "T": the control point mirrors (120, hz - 6) about (220, hz + 16).
      ..quadraticBezierTo(320, hz + 38, 400, hz + 6)
      ..lineTo(400, h)
      ..close();
    shapes
      ..add(SceneShape(path: hill, paint: fill(p.near)))
      ..add(SceneShape(path: row(hz + 18, 20, 44, 1.8), paint: fill(p.near)));
  }

  if (water != null) {
    final rect = Rect.fromLTWH(0, hz, w, h - hz);
    shapes.add(
      SceneShape(
        path: Path()..addRect(rect),
        paint: Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: water,
          ).createShader(rect),
      ),
    );
    // The reflection: another tree row, flipped about the horizon.
    final mirror = Float64List.fromList([1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 2 * hz, 0, 1]);
    shapes.add(SceneShape(path: row(hz, 26, 58, .55).transform(mirror), paint: fill(p.mid, .28)));
    final ripples = Path();
    for (var i = 0; i < 5; i++) {
      final x1 = r.next() * 300;
      final x2 = r.next() * 300 + 60;
      final y = hz + 20 + i * 16;
      ripples
        ..moveTo(x1, y)
        ..lineTo(x2, y);
    }
    shapes.add(
      SceneShape(
        path: ripples,
        paint: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0x59FFFFFF),
      ),
    );
  }

  final sun = p.sun == null ? null : Offset(260 + r.next() * 80, 70 + r.next() * 30);
  return SceneGeometry(sky: p.sky, sun: sun, sunColor: p.sun, shapes: shapes, hasWater: water != null);
}

final _cache = <(Scene, int), SceneGeometry>{};

/// [buildScene], cached: the same card is drawn many times as screens rebuild.
SceneGeometry sceneGeometry(Scene scene, int seed) => _cache.putIfAbsent((scene, seed), () => buildScene(scene, seed));

/// Paints a scene so it covers its box (like SVG's `xMidYMid slice`).
class LandscapePainter extends CustomPainter {
  LandscapePainter(this.scene, this.seed) : _g = sceneGeometry(scene, seed);

  final Scene scene;
  final int seed;
  final SceneGeometry _g;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const s = SceneGeometry.size;
    final scale = math.max(size.width / s.width, size.height / s.height);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate((size.width - s.width * scale) / 2, (size.height - s.height * scale) / 2)
      ..scale(scale);
    final sky = Offset.zero & s;
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _g.sky,
        ).createShader(sky),
    );
    final sun = _g.sun;
    if (sun != null) {
      canvas.drawCircle(sun, 26, Paint()..color = _g.sunColor!.withValues(alpha: .9));
    }
    for (final shape in _g.shapes) {
      canvas.drawPath(shape.path, shape.paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) => oldDelegate.scene != scene || oldDelegate.seed != seed;
}

/// A drawn landscape that fills its parent.
class Landscape extends StatelessWidget {
  const Landscape({super.key, required this.scene, this.seed = 3});

  final Scene scene;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(painter: LandscapePainter(scene, seed), child: const SizedBox.expand()),
    );
  }
}
