import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class LeaderboardService {
  // Gebruik de specifieke database 'uxademed1'
  final _db = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'uxademed1'
  );

  // Zorg dat FirebaseAuth correct wordt aangeroepen
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sla de highscore op gekoppeld aan de unieke User ID (veilig)
  Future<void> saveHighScore(int score) async {
    try {
      final user = _auth.currentUser;

      if (user != null) {
        FirebaseCrashlytics.instance.log("User ${user.uid} attempting to save highscore: $score");

        final userDocRef = _db.collection('leaderboard').doc(user.uid);

        // Gebruik een transactie om de score veilig te vergelijken en updaten
        await _db.runTransaction((transaction) async {
          final snapshot = await transaction.get(userDocRef);

          if (!snapshot.exists) {
            // Gebruiker bestaat nog niet in leaderboard, maak hem aan
            transaction.set(userDocRef, {
              'username': user.displayName ?? "Anonieme Speler",
              'score': score,
              'uid': user.uid,
              'timestamp': FieldValue.serverTimestamp(),
              // We voegen photoId hier niet toe omdat LoginScreen dat al doet,
              // maar SetOptions(merge: true) in de login voorkomt dat we dit overschrijven.
            });
          } else {
            // Gebruiker bestaat al, check of de nieuwe score hoger is
            final oldScore = snapshot.data()?['score'] ?? 0;

            if (score > oldScore) {
              transaction.update(userDocRef, {
                'score': score,
                'timestamp': FieldValue.serverTimestamp(),
              });
            }
          }
        });
      }
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Highscore vergelijken/opslaan mislukt');
      rethrow;
    }
  }

  // Alias voor compatibiliteit met andere bestanden
  Future<void> saveScore(int score) async => saveHighScore(score);

  // Haal de top scores op voor het leaderboard
  Stream<QuerySnapshot> getTopScores() {
    return _db
        .collection('leaderboard')
        .orderBy('score', descending: true)
        .limit(10)
        .snapshots();
  }
}