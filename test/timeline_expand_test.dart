import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hilva/app/app.dart';
import 'package:hilva/core/storage/storage_repository.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(800, 1400),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  await tester.pumpWidget(HilvaApp(repository: MemoryStorage()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'current (autumn) season is expanded by default; others collapsed',
    (tester) async {
      await pumpApp(tester);

      // Current season = autumn (پاییز) hosts Sara's 4 records → visibly expanded.
      expect(find.text('آزمایش قند خون').hitTestable(), findsOneWidget);

      // Non-current seasons host no records → their empty states must NOT be
      // visually present (hitTestable filters out the zero-size hidden child).
      expect(
        find.text('در فصل بهار آزمایشی ثبت نشده است').hitTestable(),
        findsNothing,
      );
      expect(
        find.text('در فصل تابستان آزمایشی ثبت نشده است').hitTestable(),
        findsNothing,
      );
      expect(
        find.text('در فصل زمستان آزمایشی ثبت نشده است').hitTestable(),
        findsNothing,
      );
    },
  );

  testWidgets('tapping a non-current header expands it', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('تابستان').hitTestable().first);
    await tester.pumpAndSettle();
    expect(
      find.text('در فصل تابستان آزمایشی ثبت نشده است').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('multiple seasons can be expanded simultaneously', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('تابستان').hitTestable().first);
    await tester.tap(find.text('زمستان').hitTestable().first);
    await tester.pumpAndSettle();
    expect(
      find.text('در فصل تابستان آزمایشی ثبت نشده است').hitTestable(),
      findsOneWidget,
    );
    expect(
      find.text('در فصل زمستان آزمایشی ثبت نشده است').hitTestable(),
      findsOneWidget,
    );
    // Autumn stays expanded.
    expect(find.text('آزمایش قند خون').hitTestable(), findsOneWidget);
  });
}
