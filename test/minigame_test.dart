import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uxade_med1/screens/home_page.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';
import 'package:uxade_med1/services/room_service.dart';

class MockLeaderboardService extends Mock implements LeaderboardService {}
class MockRoomService extends Mock implements RoomService {}

void main() {
  late MockLeaderboardService mockLeaderboardService;
  late MockRoomService mockRoomService;
  //test

  setUp(() {
    mockLeaderboardService = MockLeaderboardService();
    mockRoomService = MockRoomService();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: HomePage(
        difficulty: 'Easy',
        leaderboardService: mockLeaderboardService,
        roomService: mockRoomService,
      ),
    );
  }

  group('HomePage Widget Tests', () {
    testWidgets('renders initial UI correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      // Assert
      expect(find.text('Ibuprofen'), findsOneWidget);
      expect(find.text('Biologisch'), findsOneWidget);
      expect(find.text('Chemisch'), findsOneWidget);
      expect(find.text('Alternatief'), findsOneWidget);
    });

    testWidgets('pause menu opens and closes correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      // Open pauzemenu
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();

      expect(find.text('Pauzemenu'), findsOneWidget);
      expect(find.text('Ga verder'), findsOneWidget);

      // Sluit pauzemenu
      await tester.tap(find.text('Ga verder'));
      await tester.pump();

      expect(find.text('Pauzemenu'), findsNothing);
    });

    testWidgets('saves highscore when a choice is made', (WidgetTester tester) async {
      // Arrange
      when(() => mockLeaderboardService.saveHighScore(any()))
          .thenAnswer((_) async => {});

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();
  });
  });
}
