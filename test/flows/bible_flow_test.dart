import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _openGenesis(WidgetTester tester) async {
  await tapKey(tester, 'nav-bible');
  await tapText(tester, 'Genesis');
}

void main() {
  testWidgets('Genesis 1 shows who read each verse and which still need a voice', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);

    expect(find.text('In the beginning'), findsOneWidget);
    expect(find.text('Maria Santos · Davao · 1 take'), findsOneWidget);
    expect(find.text('Needs a voice. Be the first.'), findsNWidgets(2));
  });

  testWidgets('recording the first take of Genesis 1:12 makes it yours', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);

    await tapText(tester, MockBibleData.genesis1[11]);
    expect(find.text('No one has read this verse yet.'), findsOneWidget);

    await recordFor(tester, const Duration(seconds: 4));
    await tapText(tester, 'Send my take');

    expect(find.text('Your take is in'), findsOneWidget);
    expect(find.textContaining('You are the voice of Genesis 1:12'), findsOneWidget);
    expect(services.bible.myTakes, 1);

    await tapText(tester, 'Done');
    expect(find.text('Needs a voice. Be the first.'), findsOneWidget);
    expect(find.text('You · Davao · 1 take'), findsOneWidget);
  });

  testWidgets('you cannot send a take before recording one', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);
    await tapText(tester, MockBibleData.genesis1[11]);

    await tapText(tester, 'Send my take');

    expect(find.text('Your take is in'), findsNothing);
    expect(services.bible.myTakes, 0);
  });

  testWidgets('liking a take adds a like', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);
    await tapText(tester, MockBibleData.genesis1[1]);
    expect(find.text('3 takes'), findsOneWidget);
    expect(find.text('34'), findsOneWidget);

    await tapKey(tester, 'like-v1t1');

    expect(find.text('35'), findsOneWidget);
  });

  testWidgets('choosing a language switches the edition', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    expect(find.text('English edition'), findsOneWidget);

    await tapText(tester, 'Tagalog');

    expect(find.text('Tagalog edition'), findsOneWidget);
    expect(find.text('Tagalog edition: same flow, its own 31,102 verses'), findsOneWidget);
  });

  testWidgets('books other than Genesis say they are not in the mock data yet', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');

    await tapText(tester, 'Exodus');

    expect(find.text('Only Genesis 1 is in the mock data for now'), findsOneWidget);
    expect(find.text('The Bible, read by all of us'), findsOneWidget);
  });
}
