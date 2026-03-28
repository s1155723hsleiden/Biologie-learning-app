import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class RoomService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'uxademed1',
  );
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> createRoom() async {
    final user = _auth.currentUser!;
    final doc = _firestore.collection('rooms').doc();

    await doc.set({
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(hours: 2)),
      ),
      'hostId': user.uid,
      'status': 'active',
      'gameState': 'lobby',
    });

    return doc.id;
  }

  Future<void> joinRoom(String roomId, String nickname) async {
    final user = _auth.currentUser!;
    final roomRef = _firestore.collection('rooms').doc(roomId);

    final room = await roomRef.get();

    if (!room.exists) throw Exception("Room bestaat niet");

    final data = room.data() as Map<String, dynamic>;
    if ((data['expiresAt'] as Timestamp).toDate().isBefore(DateTime.now())) {
      throw Exception("Room is verlopen");
    }

    await roomRef.collection('players').doc(user.uid).set({
      'nickname': nickname,
      'score': 0,
      'joinedAt': FieldValue.serverTimestamp(),
      'uid': user.uid,
    });
  }

  Stream<QuerySnapshot> playersStream(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .orderBy('score', descending: true)
        .snapshots();
  }

  Future<void> startGame(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'gameState': 'playing',
      'status': 'playing',
      'startedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateScore(String roomId, int score) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .doc(user.uid)
        .update({
      'score': score,
    });
  }

  Stream<DocumentSnapshot> roomStream(String roomId) {
    return _firestore.collection('rooms').doc(roomId).snapshots();
  }
}
