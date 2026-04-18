import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uxade_med1/screens/minigame2/development_game_screen.dart';
import 'package:uxade_med1/screens/minigame3/minigame3_screen.dart';
import 'package:uxade_med1/screens/minigame1/home_page.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';
import 'package:uxade_med1/services/room_service.dart';

class MockLeaderboardService extends Mock implements LeaderboardService {}
class MockRoomService extends Mock implements RoomService {}

void main() {
  late MockLeaderboardService mockLeaderboardService;
  late MockRoomService mockRoomService;

  setUp(() {
    mockLeaderboardService = MockLeaderboardService();
    mockRoomService = MockRoomService();
  });

  group('Minigame UI Tests', () {
    testWidgets('Medicijn Match (Minigame 1) rendert correct', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: HomePage(
          difficulty: 'Makkelijk',
          leaderboardService: mockLeaderboardService,
          roomService: mockRoomService,
        ),
      ));

      await tester.pump();

      expect(find.text('Biologisch'), findsOneWidget);
      expect(find.text('Chemisch'), findsOneWidget);
      expect(find.text('Alternatief'), findsOneWidget);
    });

    testWidgets('Ontwikkeling (Minigame 2) rendert correct', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: DevelopmentGameScreen(
          difficulty: 'Makkelijk',
          leaderboardService: mockLeaderboardService,
          roomService: mockRoomService,
        ),
      ));

      await tester.pump();

      // Er zijn 2 widgets met 'volgorde': de instructie en de knop.
      expect(find.textContaining('volgorde'), findsNWidgets(2));
      expect(find.byType(ReorderableListView), findsOneWidget);
    });

    testWidgets('Route (Minigame 3) rendert correct', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Minigame3Screen(
          difficulty: 'Makkelijk',
          leaderboardService: mockLeaderboardService,
          roomService: mockRoomService,
        ),
      ));

      await tester.pump();

      expect(find.text('Absorbtie'), findsOneWidget);
      expect(find.text('Ga verder'), findsOneWidget);
    });
  });
}
