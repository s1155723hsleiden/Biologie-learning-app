import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uxade_med1/services/room_service.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth fakeAuth;
  late RoomService roomService;
  late LeaderboardService leaderboardService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();

    fakeAuth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'test_user'),
    );

    roomService = RoomService(
      firestore: fakeFirestore,
      auth: fakeAuth,
    );

    leaderboardService = LeaderboardService(
      firestore: fakeFirestore,
      auth: fakeAuth,
    );
  });

  group('RoomService Tests', () {
    test('Genereert een room code van 6 karakters', () async {
      final roomId = await roomService.createRoom();

      expect(roomId.length, 6);
    });

    test('Room joinen faalt als de room niet bestaat', () async {
      expect(
            () => roomService.joinRoom('NONEXIST', 'Tester'),
        throwsException,
      );
    });

    test('Room joinen faalt als room verlopen is', () async {
      final roomId = 'ABC123';

      await fakeFirestore.collection('rooms').doc(roomId).set({
        'expiresAt': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(hours: 3)),
        ),
        'status': 'active',
      });

      expect(
            () => roomService.joinRoom(roomId, 'Tester'),
        throwsException,
      );
    });

    test('Room join werkt als room geldig is', () async {
      final roomId = 'ABC123';

      await fakeFirestore.collection('rooms').doc(roomId).set({
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(hours: 2)),
        ),
        'status': 'active',
      });

      await roomService.joinRoom(roomId, 'Tester');

      final players = await fakeFirestore
          .collection('rooms')
          .doc(roomId)
          .collection('players')
          .get();

      expect(players.docs.length, 1);
    });
  });

  group('LeaderboardService Tests', () {
    test('Highscore wordt niet overschreven door lagere score', () async {
      await leaderboardService.saveHighScore(100);
      await leaderboardService.saveHighScore(50);

      final doc = await fakeFirestore
          .collection('leaderboard')
          .doc('test_user')
          .get();

      expect(doc['score'], 100);
    });

    test('Highscore wordt geüpdatet bij hogere score', () async {
      await leaderboardService.saveHighScore(100);
      await leaderboardService.saveHighScore(150);

      final doc = await fakeFirestore
          .collection('leaderboard')
          .doc('test_user')
          .get();

      expect(doc['score'], 150);
    });
  });
}