// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cook_app/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CookApp());

    // Verify initial page is Dashboard.
    expect(find.text('Dashboard'), findsOneWidget);

    // Tap the 'Menu' bottom navigation icon and wait for animations.
    await tester.tap(find.byIcon(Icons.restaurant_menu));
    await tester.pumpAndSettle();

    // Verify the AppBar title updated to 'Menu'.
    expect(find.text('Menu'), findsOneWidget);
  });
}
