import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('creating an account on the welcome screen opens Home', (tester) async {
    await startApp(tester, signedIn: false);
    expect(find.text('Read the Word together'), findsOneWidget);

    await tapText(tester, 'Create new account');

    expect(find.text('Today’s journey'), findsOneWidget);
    expect(find.text('The Lord is my shepherd; I shall not want.'), findsOneWidget);
    expect(find.text('Faithful Reader'), findsOneWidget);
    expect(find.text('Onnuri Church, Seoul'), findsOneWidget);
  });

  testWidgets('the bottom bar switches between the four tabs', (tester) async {
    await startApp(tester);

    await tapKey(tester, 'nav-bible');
    expect(find.text('The Bible, read by all of us'), findsOneWidget);

    await tapKey(tester, 'nav-prayers');
    expect(find.text('Someone needs your voice'), findsOneWidget);

    await tapKey(tester, 'nav-points');
    expect(find.text('Add points'), findsOneWidget);

    await tapKey(tester, 'nav-home');
    expect(find.text('Today’s journey'), findsOneWidget);
  });

  testWidgets('photo pills show their whole label when there is room', (tester) async {
    await startApp(tester);
    final label = tester.renderObject<RenderParagraph>(find.text('Verse of the day'));
    expect(label.didExceedMaxLines, isFalse);
  });

  testWidgets('the "Prayers for you" tile on Home opens For me', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Prayers for you');
    expect(find.text('Voices praying for you'), findsOneWidget);
  });
}
