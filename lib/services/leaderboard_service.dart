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
        FirebaseCrashlytics.instance.log("User ${user.uid} saving highscore: $score");

        // Sla op onder de UID van de gebruiker om overschrijven door anderen te voorkomen
        await _db.collection('leaderboard').doc(user.uid).set({
          'username': user.displayName ?? "Anonieme Speler",
          'score': score,
          'uid': user.uid,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        FirebaseCrashlytics.instance.log("Waarschuwing: Geen ingelogde gebruiker gevonden bij opslaan score.");
      }
    } catch (e, stack) {
      // Dit is je automatische logboek voor de opdrachtgever:
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Highscore opslaan mislukt in database uxademed1');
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