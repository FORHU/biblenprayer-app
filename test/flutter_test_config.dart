import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file: loads the app's real fonts, so text is measured as on a phone
/// (the default test font draws every glyph as a square, about twice as wide as DM Sans).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFamily('DMSans', [
    for (final w in [400, 500, 600, 700, 800]) 'assets/fonts/DMSans-$w.ttf',
  ]);
  await _loadFamily('Newsreader', [
    for (final w in [400, 500]) 'assets/fonts/Newsreader-$w.ttf',
  ]);
  await testMain();
}

Future<void> _loadFamily(String family, List<String> assets) async {
  final loader = FontLoader(family);
  for (final asset in assets) {
    loader.addFont(rootBundle.load(asset));
  }
  await loader.load();
}
