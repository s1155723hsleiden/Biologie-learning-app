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

  Future<void> saveHighScore(int newScore, {String? game}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _db.collection('leaderboard').doc(user.uid);

    try {
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        final int currentTotalScore = data?['score'] ?? 0;
        
        Map<String, dynamic> updates = {};
        
        // Update globale score als de nieuwe score HOGER is
        if (newScore > currentTotalScore) {
          updates['score'] = newScore;
          updates['timestamp'] = FieldValue.serverTimestamp();
        }

        // Update per-game score
        if (game != null && game != 'Algemeen') {
          final Map<String, dynamic> gameScores = Map<String, dynamic>.from(data?['scores'] ?? {});
          final int currentGameScore = gameScores[game] ?? 0;
          
          if (newScore > currentGameScore) {
            updates['scores.$game'] = newScore;
          }
        }

        if (updates.isNotEmpty) {
          await docRef.update(updates);
        }
      } else {
        // Gebruiker bestaat nog niet, maak nieuw record aan
        Map<String, dynamic> initialData = {
          'username': user.displayName ?? "Anoniem",
          'score': newScore,
          'uid': user.uid,
          'timestamp': FieldValue.serverTimestamp(),
          'scores': {},
        };
        
        if (game != null && game != 'Algemeen') {
          initialData['scores'] = {game: newScore};
        }
        
        await docRef.set(initialData);
      }
    } catch (e, stack) {
      try {
        FirebaseCrashlytics.instance.recordError(e, stack, reason: 'Highscore opslaan mislukt');
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> saveScore(int score, {String? game}) async => saveHighScore(score, game: game);

  Stream<QuerySnapshot> getTopScores({String? game}) {
    if (game == null || game == 'Algemeen') {
      return _db
          .collection('leaderboard')
          .orderBy('score', descending: true)
          .limit(10)
          .snapshots();
    } else {
      return _db
          .collection('leaderboard')
          .orderBy('scores.$game', descending: true)
          .limit(10)
          .snapshots();
    }
  }
}
