import 'package:biblenprayer/shared/components/landscape.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SeededRandom', () {
    test('matches the prototype rnd(seed) sequence', () {
      final r = SeededRandom(3);
      // rnd(3): s = 3*9301 + 49297 = 77200, then s = (77200*9301 + 49297) % 233280 = 50657.
      expect(r.next(), 50657 / 233280);
      expect(r.next(), ((50657 * 9301 + 49297) % 233280) / 233280);
    });

    test('always returns a value from 0 up to 1', () {
      final r = SeededRandom(21);
      for (var i = 0; i < 500; i++) {
        expect(r.next(), inInclusiveRange(0, 1));
      }
    });
  });

  group('buildScene', () {
    test('is the same every time for the same scene and seed', () {
      final a = buildScene(Scene.dawn, 3);
      final b = buildScene(Scene.dawn, 3);
      expect(a.sun, b.sun);
      expect(a.shapes.length, b.shapes.length);
      expect(a.shapes.first.path.getBounds(), b.shapes.first.path.getBounds());
    });

    test('puts the sun in the upper right, like the prototype', () {
      final sun = buildScene(Scene.dawn, 3).sun!;
      expect(sun.dx, inInclusiveRange(260, 340));
      expect(sun.dy, inInclusiveRange(70, 100));
    });

    test('the lake has water and no sun', () {
      final lake = buildScene(Scene.lake, 7);
      expect(lake.sun, isNull);
      expect(lake.hasWater, isTrue);
    });

    test('the meadow has no water', () {
      expect(buildScene(Scene.meadow, 5).hasWater, isFalse);
    });

    test('different seeds draw different hills', () {
      expect(
        buildScene(Scene.meadow, 5).shapes.first.path.getBounds(),
        isNot(buildScene(Scene.meadow, 6).shapes.first.path.getBounds()),
      );
    });
  });
}
