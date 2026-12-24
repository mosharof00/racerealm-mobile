import 'package:aarongonzales01/features/user/profile/presentation/daily_step_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<int?> pick(WidgetTester tester, Widget dialog, {double drag = 0}) async {
  int? result;
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<int>(
                  context: context,
                  builder: (_) => dialog,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  if (drag != 0) {
    await tester.drag(find.byType(ListWheelScrollView), Offset(0, drag));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(const Key('goal-ok')));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  test('goal options cover sensible ranges and keep a saved value', () {
    final steps = stepGoalOptions();
    expect(steps.first, 1000);
    expect(steps.last, 50000);
    expect(steps, contains(6000));

    final weights = targetWeightOptions();
    expect(weights.first, 50);
    expect(weights.last, 500);

    expect(optionsIncluding([1000, 2000], 1234), [1000, 1234, 2000]);
    expect(optionsIncluding([1000, 2000], 0), [1000, 2000]);
    expect(optionsIncluding([1000, 2000], null), [1000, 2000]);
  });

  testWidgets('the step picker starts at the saved goal', (tester) async {
    expect(await pick(tester, DailyStepScreen.steps(initialGoal: 8500)), 8500);
  });

  testWidgets('the step picker starts at 6000 when no goal is saved', (
    tester,
  ) async {
    expect(await pick(tester, DailyStepScreen.steps()), 6000);
  });

  testWidgets('the weight picker is its own picker, in pounds', (tester) async {
    final result = await pick(
      tester,
      DailyStepScreen.weight(initialWeight: 165.4),
    );
    expect(result, 165);
  });

  testWidgets('scrolling the wheel picks a different value', (tester) async {
    final value = await pick(tester, DailyStepScreen.weight(), drag: -200);
    expect(value, greaterThan(160));
  });
}
