import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class LeaderboardService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  // Constructor die optionele injectie toestaat voor tests
  LeaderboardService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? _defaultFirestore(),
        _auth = auth ?? FirebaseAuth.instance;

  static FirebaseFirestore _defaultFirestore() {
    try {
      return FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'uxademed1');
    } catch (e) {
      return FirebaseFirestore.instance;
    }
  }

  Future<void> saveHighScore(int newScore) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _db.collection('leaderboard').doc(user.uid);

    try {
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        final int currentScore = data?['score'] ?? 0;
        // Alleen updaten als de nieuwe score HOGER is
        if (newScore > currentScore) {
          await docRef.update({
            'score': newScore,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }
      } else {
        // Gebruiker bestaat nog niet, maak nieuw record aan
        await docRef.set({
          'username': user.displayName ?? "Anoniem",
          'score': newScore,
          'uid': user.uid,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    } catch (e, stack) {
      try {
        FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Highscore opslaan mislukt');
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> saveScore(int score) async => saveHighScore(score);

  Stream<QuerySnapshot> getTopScores() {
    return _db
        .collection('leaderboard')
        .orderBy('score', descending: true)
        .limit(10)
        .snapshots();
  }
}
