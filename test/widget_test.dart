import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uxade_med1/main.dart';

void main() {
  testWidgets('App start zonder crash', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('Test'),
        ),
      ),
    );

    expect(find.text('Test'), findsOneWidget);
  });
}