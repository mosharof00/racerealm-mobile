import 'package:aarongonzales01/features/organizer/race timer/widgets/racer_grid_card.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<Finder> waitFor(WidgetTester tester, Finder target) async {
  for (var attempt = 0; attempt < 80; attempt++) {
    await tester.pump(const Duration(milliseconds: 200));
    if (target.evaluate().isNotEmpty) return target.first;
  }
  final labels = tester
      .widgetList<Text>(find.byType(Text))
      .map((item) => item.data)
      .whereType<String>()
      .take(35)
      .join(' · ');
  fail('Timed out waiting for $target. Visible labels: $labels');
}

Future<void> tapText(WidgetTester tester, String label) async {
  final target = await waitFor(tester, find.text(label));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Organizer can record an online finish on the selected device', (
    tester,
  ) async {
    const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
    expect(
      password,
      isNotEmpty,
      reason: 'Set the local demo fixture password.',
    );
    final eventTitle = defaultTargetPlatform == TargetPlatform.iOS
        ? 'Local iOS 5K'
        : 'Local Android 5K';
    application.main();
    final firstScreen = find.text('Welcome Back to RaceRealm').hitTestable();
    final home = find.text('Race Timer');
    for (
      var step = 0;
      step < 3 && firstScreen.evaluate().isEmpty && home.evaluate().isEmpty;
      step++
    ) {
      await waitFor(
        tester,
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is Text &&
                  {
                    'Skip',
                    'Get started',
                    'Welcome Back to RaceRealm',
                    'Race Timer',
                  }.contains(widget.data),
            )
            .hitTestable(),
      );
      if (firstScreen.evaluate().isNotEmpty || home.evaluate().isNotEmpty)
        break;
      if (find.text('Get started').hitTestable().evaluate().isNotEmpty) {
        await tapText(tester, 'Get started');
      } else {
        await tapText(tester, 'Skip');
      }
    }

    if (home.evaluate().isEmpty) {
      await waitFor(tester, find.byType(EditableText));
      await tester.enterText(
        find.byType(EditableText).at(0),
        'organizer@racerealm.test',
      );
      await tester.enterText(find.byType(EditableText).at(1), password);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 300));
      await tapText(tester, 'Login');
    }
    await waitFor(tester, find.text('Race Timer'));
    await tapText(tester, 'Race Timer');
    final dropdown = find.byWidgetPredicate(
      (widget) => widget is DropdownButton,
    );
    await tester.tap(await waitFor(tester, dropdown));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(
      (await waitFor(tester, find.text(eventTitle).hitTestable())),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tapText(tester, 'Next');
    await waitFor(tester, find.text('101').hitTestable());
    final allRacers = await waitFor(tester, find.byType(Checkbox));
    await tester.tap(allRacers);
    await tester.pump(const Duration(milliseconds: 400));
    await tapText(tester, 'Start race');
    final bib = find.byWidgetPredicate(
      (widget) => widget is RacerGridCard && widget.bib == '101',
    );
    final card = await waitFor(tester, bib);
    await tester.ensureVisible(card);
    await tester.tap(await waitFor(tester, bib.hitTestable()));
    await waitFor(tester, find.text('Bib: 101').hitTestable());
    final finishChoices = find.text('Finished').hitTestable();
    await waitFor(tester, finishChoices);
    expect(finishChoices, findsNWidgets(2));
    await tester.tap(finishChoices.first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(finishChoices.last);
    await tapText(tester, 'Finished (1)');
    await waitFor(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is RacerGridCard &&
            widget.bib == '101' &&
            widget.status == RacerStatus.finished,
      ),
    );
  });
}
