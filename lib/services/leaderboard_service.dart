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

  Future<void> saveHighScore(int score) async {
  final user = _auth.currentUser;
  if (user == null) return;

  // Verwijzing naar het document van de gebruiker
  final userDocRef = _db.collection('leaderboard').doc(user.uid);

  try {
    FirebaseCrashlytics.instance.log("User ${user.uid} probeert score op te slaan: $score");

    // Gebruik een transactie voor maximale veiligheid
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(userDocRef);

      if (!snapshot.exists) {
        // Gebruiker bestaat nog niet in de database, maak nieuw document aan
        transaction.set(userDocRef, {
          'username': user.displayName ?? "Anonieme Speler",
          'score': score,
          'uid': user.uid,
          'timestamp': FieldValue.serverTimestamp(),
          // photoId wordt hier weggelaten omdat LoginScreen deze al zet (of via merge)
        });
      } else {
        // Gebruiker bestaat al, haal de oude score op
        final oldScore = snapshot.data()?['score'] ?? 0;

        // Alleen updaten als de nieuwe score echt hoger is (Highscore logica)
        if (score > oldScore) {
          FirebaseCrashlytics.instance.log("Nieuwe highscore! Van $oldScore naar $score");
          transaction.update(userDocRef, {
            'score': score,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }
      }
    });
  } catch (e, stack) {
    FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Highscore opslaan via transactie mislukt');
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
