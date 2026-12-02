import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hilva/app/app.dart';
import 'package:hilva/core/storage/storage_repository.dart';
import 'package:hilva/features/details/test_details_screen.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(800, 900),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  await tester.pumpWidget(HilvaApp(repository: MemoryStorage()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App boots to timeline with seeded sample data', (tester) async {
    await pumpApp(tester);

    expect(find.text('تاریخچه آزمایش‌ها'), findsOneWidget);
    expect(find.text('سارا محمدی'), findsWidgets);
    expect(find.text('آزمایش قند خون'), findsWidgets);
    expect(find.text('آزمایش خون کامل'), findsWidgets);
    expect(find.text('HILVA'), findsWidgets);
  });

  testWidgets('Record card opens details screen', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('آزمایش خون کامل').first);
    await tester.pumpAndSettle();

    expect(find.byType(TestDetailsScreen), findsOneWidget);
    expect(find.text('نتایج آزمایش'), findsOneWidget);
    expect(find.text('مستند اصلی'), findsOneWidget);
  });

  testWidgets('Switching family member updates the visible timeline', (
    tester,
  ) async {
    await pumpApp(tester);

    // Open the family selector from the active-member chip.
    await tester.tap(find.text('سارا محمدی').first);
    await tester.pumpAndSettle();

    // Select a different member.
    await tester.tap(find.text('امیر حسینی'));
    await tester.pumpAndSettle();

    // Sara's record is gone; Amir's kidney record sits in the Summer season,
    // which starts collapsed — expand it to reveal his tests.
    expect(find.text('آزمایش قند خون'), findsNothing);

    await tester.tap(find.text('تابستان').first);
    await tester.pumpAndSettle();

    expect(find.text('آزمایش عملکرد کلیه'), findsWidgets);
  });

  testWidgets('Records screen searches and filters real data', (tester) async {
    await pumpApp(tester);

    // Go to the Records tab.
    await tester.tap(find.text('بایگانی'));
    await tester.pumpAndSettle();

    expect(find.text('بایگانی آزمایش‌ها'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'قند');
    await tester.pumpAndSettle();

    expect(find.text('۱ آزمایش یافت شد'), findsOneWidget);
    expect(find.text('آزمایش قند خون'), findsWidgets);
    expect(find.text('آزمایش چربی خون'), findsNothing);
  });

  testWidgets('Add Test sheet presents all four input methods', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('افزودن آزمایش'), findsOneWidget);
    expect(find.text('عکس گرفتن'), findsOneWidget);
    expect(find.text('انتخاب عکس'), findsOneWidget);
    expect(find.text('انتخاب PDF'), findsOneWidget);
    expect(find.text('افزودن پیوند آزمایش'), findsOneWidget);
  });
}
