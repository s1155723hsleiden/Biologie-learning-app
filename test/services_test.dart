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
    fakeAuth = MockFirebaseAuth(signedIn: true);
    
    // We gebruiken Dependency Injection via de constructor (indien aangepast)
    // Voor nu simuleren we de services door de firestore instance te mocken
    roomService = RoomService(); // Stel voor dat we dit via een setter of constructor doen
  });

  group('RoomService Tests', () {
    test('Genereert een room code van 6 karakters', () async {
      // Test logica voor _generateRoomCode (indien public of via createRoom)
      final roomId = await roomService.createRoom();
      expect(roomId.length, 6);
    });

    test('Room joinen faalt als de room niet bestaat', () async {
      expect(
        () async => await roomService.joinRoom('NONEXIST', 'Tester'),
        throwsException,
      );
    });
  });

  group('LeaderboardService Tests', () {
    test('Highscore wordt niet overschreven door een lagere score', () async {
      // 1. Sla een score van 100 op
      // 2. Probeer een score van 50 op te slaan
      // 3. Check of de score in de database nog steeds 100 is
    });
  });
}
