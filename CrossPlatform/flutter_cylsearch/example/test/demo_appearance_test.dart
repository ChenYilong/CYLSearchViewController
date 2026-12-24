// The example's look (docs/instructions/example-demos.md rules 11-14).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_cylsearch_example/demo_appearance.dart';

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  tearDown(() {
    cylDemoFlatStyle.value = false;
    messenger.setMockMethodCallHandler(cylDemoAppearanceChannel, null);
  });

  test('one switch makes the tab bar and the tag lists flat and back, and keeps the choice', () async {
    final store = <String, bool>{};
    messenger.setMockMethodCallHandler(cylDemoAppearanceChannel, (MethodCall call) async {
      if (call.method == 'get') return store[call.arguments as String] ?? false;
      final arguments = call.arguments as Map<Object?, Object?>;
      store[arguments['key']! as String] = arguments['value']! as bool;
      return null;
    });
    await cylLoadDemoLook();
    expect(<String>[cylDemoTagListStyle, cylDemoTabBarStyle], <String>['liquidGlass', 'liquidGlass']);

    await cylSetDemoFlatStyle(true);
    expect(<String>[cylDemoTagListStyle, cylDemoTabBarStyle], <String>['flat', 'flatDesign']);
    expect(store[cylDemoFlatStyleKey], isTrue);

    // The next start reads the kept choice.
    cylDemoFlatStyle.value = false;
    await cylLoadDemoLook();
    expect(cylDemoFlatStyle.value, isTrue);
  });

  test('a host that answers late is applied, unless a style was chosen meanwhile', () async {
    var answer = Completer<bool>();
    messenger.setMockMethodCallHandler(cylDemoAppearanceChannel,
        (MethodCall call) => call.method == 'get' ? answer.future : Future<Object?>.value());
    await cylLoadDemoLook(limit: Duration.zero);
    expect(cylDemoFlatStyle.value, isFalse);
    answer.complete(true);
    await pumpEventQueue();
    expect(cylDemoFlatStyle.value, isTrue);

    answer = Completer<bool>();
    await cylLoadDemoLook(limit: Duration.zero);
    await cylSetDemoFlatStyle(false);
    answer.complete(true);
    await pumpEventQueue();
    expect(cylDemoFlatStyle.value, isFalse);
  });

  test('without a host channel the look is Liquid Glass and the switch still works', () async {
    await cylLoadDemoLook();
    expect(cylDemoTagListStyle, 'liquidGlass');
    await cylSetDemoFlatStyle(true);
    expect(cylDemoTabBarStyle, 'flatDesign');
  });

  test('the colors and the two waves of rules 13 and 14', () {
    expect(cylDemoGradientColors(Brightness.light), const <Color>[Color(0xFFA6FFE8), Color(0xFFB8B8C9)]);
    expect(cylDemoGradientColors(Brightness.dark), const <Color>[Color(0xFF00033F), Color(0xFF005B6B)]);
    expect(cylDemoWaves.map((wave) => (wave.baseline, wave.amplitude, wave.period.inSeconds, wave.movesLeft)),
        <(double, double, int, bool)>[(0.60, 22, 9, true), (0.72, 28, 14, false)]);
    const size = Size(400, 800);
    for (final wave in cylDemoWaves) {
      // One view width long, so a move by one length repeats without a jump.
      expect(wave.y(0, size), closeTo(wave.y(size.width, size), 0.001));
      expect((wave.shift(1, size.width) - wave.shift(0, size.width)).abs(), size.width);
    }
    expect(cylDemoWaves[0].shift(0.5, 400), lessThan(cylDemoWaves[0].shift(0, 400)));
    expect(cylDemoWaves[1].shift(0.5, 400), greaterThan(cylDemoWaves[1].shift(0, 400)));
  });

  testWidgets('the waves move, and stand still with reduce motion', (WidgetTester tester) async {
    CYLDemoBackdropState state() => tester.state(find.byType(CYLDemoBackdrop));
    await tester.pumpWidget(const MaterialApp(home: CYLDemoBackdrop(moves: true, child: SizedBox())));
    await tester.pump(const Duration(seconds: 1));
    expect(state().isMoving, isTrue);

    await tester.pumpWidget(const MaterialApp(home: CYLDemoBackdrop(moves: false, child: SizedBox())));
    expect(state().isMoving, isFalse);

    // In a test the default is still, so pumpAndSettle ends.
    await tester.pumpWidget(const MaterialApp(home: CYLDemoBackdrop(child: SizedBox())));
    await tester.pumpAndSettle();
    expect(state().isMoving, isFalse);
  });
}
