import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late LeaderboardService service;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth(signedIn: true);
    service = LeaderboardService(firestore: fakeFirestore, auth: mockAuth);
  });

  group('LeaderboardService Tests', () {
    test('saveHighScore maakt nieuw record aan voor nieuwe gebruiker', () async {
      await service.saveHighScore(500, game: 'Medicijn Match');
      
      final doc = await fakeFirestore.collection('leaderboard').doc(mockAuth.currentUser!.uid).get();
      expect(doc.exists, true);
      expect(doc.data()!['score'], 500);
      expect(doc.data()!['scores']['Medicijn Match'], 500);
    });

    test('saveHighScore update alleen als score hoger is', () async {
      await service.saveHighScore(1000);
      await service.saveHighScore(500); // Lagere score
      
      final doc = await fakeFirestore.collection('leaderboard').doc(mockAuth.currentUser!.uid).get();
      expect(doc.data()!['score'], 1000);
    });

    test('saveHighScore slaat per-game score correct op', () async {
      await service.saveHighScore(300, game: 'Ontwikkeling');
      
      final doc = await fakeFirestore.collection('leaderboard').doc(mockAuth.currentUser!.uid).get();
      expect(doc.data()!['scores']['Ontwikkeling'], 300);
    });
  });
}
