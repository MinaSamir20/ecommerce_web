import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_web/main.dart';

void main() {
  testWidgets('E-commerce app shell smoke test', (WidgetTester tester) async {
    // Set a desktop screen size to ensure the desktop AppBar with text links is rendered
    await tester.binding.setSurfaceSize(const Size(1200, 800));

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title 'INDIGO MARKET' exists
    expect(find.text('INDIGO MARKET'), findsOneWidget);

    // Verify that the navigation links are present
    expect(find.text('Shop Catalog'), findsOneWidget);
    expect(find.text('Shopping Cart'), findsOneWidget);
    expect(find.text('My Orders'), findsOneWidget);

    // Verify that default catalog items are rendered
    expect(find.text('Chrono-Classic Smart Watch'), findsOneWidget);

    // Reset surface size
    await tester.binding.setSurfaceSize(null);
  });
}
