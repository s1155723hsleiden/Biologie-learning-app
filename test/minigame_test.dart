import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uxade_med1/screens/minigame2/development_game_screen.dart';
import 'package:uxade_med1/screens/minigame3/minigame3_screen.dart';
import 'package:uxade_med1/screens/minigame1/home_page.dart';

void main() {
  group('Minigame UI Tests', () {
    testWidgets('Medicijn Match (Minigame 1) rendert correct', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: HomePage(difficulty: 'Makkelijk'),
      ));

      expect(find.text('Biologisch'), findsOneWidget);
      expect(find.text('Chemisch'), findsOneWidget);
      expect(find.text('Alternatief'), findsOneWidget);
    });

    testWidgets('Ontwikkeling (Minigame 2) rendert correct', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: DevelopmentGameScreen(difficulty: 'Makkelijk'),
      ));

      expect(find.text('Controleer volgorde'), findsOneWidget);
      expect(find.byType(ReorderableListView), findsOneWidget);
    });

    testWidgets('Route (Minigame 3) rendert correct', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Minigame3Screen(difficulty: 'Makkelijk'),
      ));

      expect(find.text('Absorbtie'), findsOneWidget);
      expect(find.text('Ga verder'), findsOneWidget);
    });
  });
}
