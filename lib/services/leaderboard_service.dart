import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class LeaderboardService {
  final _db = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'uxademed1'
  );

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveHighScore(int newScore) async {
    try {
      final user = _auth.currentUser;

      if (user != null) {
        final docRef = _db.collection('leaderboard').doc(user.uid);
        final doc = await docRef.get();
        
        int currentScore = 0;
        if (doc.exists) {
          final data = doc.data();
          currentScore = data?['score'] ?? 0;
        }

        if (newScore > currentScore) {
          FirebaseCrashlytics.instance.log("User ${user.uid} saving new highscore: $newScore");
          await docRef.set({
            'username': user.displayName ?? "Anonieme Speler",
            'score': newScore,
            'uid': user.uid,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Highscore opslaan mislukt');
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
