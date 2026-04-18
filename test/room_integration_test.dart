import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uxade_med1/services/room_service.dart';
import 'package:uxade_med1/screens/home_screen.dart';
import 'package:uxade_med1/screens/lobby_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Room Integration & Flow Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late MockFirebaseAuth fakeAuth;
    late RoomService roomService;

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      fakeAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'user_123', displayName: 'TestUser'),
      );

      // Maak een mock leaderboard entry voor de user
      await fakeFirestore.collection('leaderboard').doc('user_123').set({
        'username': 'TestUser',
        'photoId': 1,
      });

      roomService = RoomService(
        firestore: fakeFirestore,
        auth: fakeAuth,
      );

      SharedPreferences.setMockInitialValues({});
    });

    test('Volledige Room Cyclus: Create -> Verify -> Leave', () async {
      final prefs = await SharedPreferences.getInstance();

      // 1. Create Room
      final roomId = await roomService.createRoom();
      expect(roomId.length, 6);

      await prefs.setString('current_room_id', roomId);

      // 2. Verify Room in Firestore
      final roomDoc = await fakeFirestore.collection('rooms').doc(roomId).get();
      expect(roomDoc.exists, true);
      expect(roomDoc.data()?['hostId'], 'user_123');

      // 3. Join Room
      await roomService.joinRoom(roomId, 'TestUser');
      final players = await fakeFirestore
          .collection('rooms')
          .doc(roomId)
          .collection('players')
          .get();
      expect(players.docs.length, 1);

      // 4. Leave Room
      await roomService.leaveRoom(roomId);
      final playerAfterLeave = await fakeFirestore
          .collection('rooms')
          .doc(roomId)
          .collection('players')
          .doc('user_123')
          .get();
      expect(playerAfterLeave.exists, false);
      expect(prefs.getString('current_room_id'), isNull);
    });

    testWidgets('HomeScreen switcht naar Menu als er geen room is', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: HomeScreen(roomService: roomService)),
      ));
      
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Welkom bij StudieSTAP'), findsOneWidget);
      expect(find.text('Host een Room'), findsOneWidget);
    });

    testWidgets('HomeScreen opent LobbyScreen bij hosten', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(MaterialApp(
        home: HomeScreen(roomService: roomService),
      ));
      
      await tester.pump();

      await tester.tap(find.text('Host een Room'));
      
      // Wacht op de navigatie en UI updates
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(find.byType(RoomLobbyScreen), findsOneWidget);
      expect(find.textContaining('Room code:'), findsOneWidget);
    });

    test('Start Game wijzigt status in Firestore', () async {
      final roomId = await roomService.createRoom();

      await roomService.startGame(roomId);

      final roomDoc = await fakeFirestore.collection('rooms').doc(roomId).get();
      expect(roomDoc.data()?['gameState'], 'playing');
      expect(roomDoc.data()?['status'], 'playing');
      expect(roomDoc.data()?['startedAt'], isNotNull);
    });
  });
}
