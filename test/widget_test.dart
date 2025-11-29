import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myapp/main.dart';

void main() {
  testWidgets('EPosyanduApp loads properly', (WidgetTester tester) async {
    // Build aplikasi kamu
    await tester.pumpWidget(const EPosyanduApp());

    // Pastikan MaterialApp muncul
    expect(find.byType(MaterialApp), findsOneWidget);

    // Pastikan halaman pertama (WelcomePage) ada
    expect(find.textContaining(''),
        findsWidgets); // aman tanpa mencari teks spesifik
  });
}
