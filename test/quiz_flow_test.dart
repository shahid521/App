import 'package:flutter/material.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import 'package:kankor_pro/main.dart';

void main() {
  testWidgets('a learner can answer and continue through a quiz', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KankorApp());
    await tester.tap(find.text('Start practicing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();

    expect(find.text('QUESTION 1/3 · ALGEBRA'), findsOneWidget);
    await tester.tap(find.text('2 and 3'));
    await tester.pumpAndSettle();

    expect(find.text('Well done!'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('QUESTION 2/3 · NUMBERS'), findsOneWidget);
  });
}
