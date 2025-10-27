import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:homepage/main.dart'; // تأكد أن هذا المسار صحيح لمشروعك

void main() {
  testWidgets('App builds and shows splash (and then home title after settle)', (WidgetTester tester) async {
    // مرر الباراميتر المطلوب
    await tester.pumpWidget(const MyApp(initialDarkMode: false));

    // انتظر أي رسوم/تأخيرات صغيرة
    await tester.pumpAndSettle();

    // تحقق من عرض عنوان التطبيق في الـ AppBar (ممكن يظهر بعد التنقل من الـ Splash)
    expect(find.text('مؤشر جودة الهواء'), findsOneWidget);
  });
}
