import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_cylsearch_example/demo_appearance.dart';
import 'package:flutter_cylsearch_example/main.dart';

void main() {
  tearDown(() => cylDemoFlatStyle.value = false);

  testWidgets('the style button names the style after each switch', (tester) async {
    // A const button, as the pages place it: a parent's rebuild does not rebuild it.
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CYLDemoStyleButton())));
    await tester.pumpAndSettle();
    expect(find.text('Style: Liquid Glass'), findsOneWidget);

    cylDemoFlatStyle.value = true;
    await tester.pump();
    expect(find.text('Style: Flat'), findsOneWidget);

    cylDemoFlatStyle.value = false;
    await tester.pump();
    expect(find.text('Style: Liquid Glass'), findsOneWidget);
  });
}
