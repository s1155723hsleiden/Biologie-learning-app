import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoomService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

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
    });

    return doc.id;
  }

  Future<void> joinRoom(String roomId, String nickname) async {
    final user = _auth.currentUser!;
    final roomRef = _firestore.collection('rooms').doc(roomId);

    final room = await roomRef.get();

    if (!room.exists) throw Exception("Room bestaat niet");

    if (room['expiresAt'].toDate().isBefore(DateTime.now())) {
      throw Exception("Room verlopen");
    }

    await roomRef.collection('players').doc(user.uid).set({
      'nickname': nickname,
      'score': 0,
      'joinedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> playersStream(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .snapshots();
  }

  Future<void> startGame(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'gameState': 'playing',
      'startedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateScore(String roomId, int score) async {
    final uid = _auth.currentUser!.uid;

    await _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .doc(uid)
        .update({
      'score': score,
    });
  }

  Stream<DocumentSnapshot> roomStream(String roomId) {
    return _firestore.collection('rooms').doc(roomId).snapshots();
  }


}