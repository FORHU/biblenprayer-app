import 'package:biblenprayer/app/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('praying for someone on the prayer wall', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Healing for my 6-year-old daughter');
    expect(find.text('Pray for them'), findsOneWidget);

    await recordFor(tester, const Duration(seconds: 5));
    await tapText(tester, 'Send my prayer');
    expect(find.text('Prayer sent'), findsOneWidget);

    await tapText(tester, 'Done');
    expect(find.text('You prayed'), findsOneWidget);
    expect(find.text('24 prayed'), findsOneWidget);
  });

  testWidgets('asking for prayer posts a request at the top of the wall', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');
    expect(find.text('What can we pray for?'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Healing for my mother');
    await recordFor(tester, const Duration(seconds: 3));
    await tapText(tester, 'Post request');
    expect(find.text('Request posted'), findsOneWidget);

    await tapText(tester, 'Done');
    expect(find.text('Healing for my mother'), findsOneWidget);
    expect(find.text('6 open requests'), findsOneWidget);
  });

  testWidgets('a request needs a title and a recording before it can be posted', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'Ask for prayer');

    await recordFor(tester, const Duration(seconds: 3));
    await tapText(tester, 'Post request');

    expect(find.text('Request posted'), findsNothing);
  });

  testWidgets('a love gift is split among everyone who prayed for you', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    expect(find.text('Voices praying for you'), findsOneWidget);

    await tapText(tester, 'Love gift');
    expect(find.text('Thank the 23 people who prayed'), findsOneWidget);
    expect(find.text('≈ 13 points'), findsOneWidget);

    await tapText(tester, 'Send 300 points');
    expect(find.text('Thank you sent'), findsOneWidget);
    expect(services.points.balance, 940);

    await tapText(tester, 'Done');
    expect(find.text('Gift sent'), findsOneWidget);
  });

  testWidgets('choosing a different gift amount updates the split', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, 'Love gift');

    await tapKey(tester, 'gift-1000');

    expect(find.text('≈ 43 points'), findsOneWidget);
    expect(find.text('Send 1000 points'), findsOneWidget);
  });
}
