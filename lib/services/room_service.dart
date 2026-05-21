import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RoomService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  RoomService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? _defaultFirestore(),
        _auth = auth ?? _defaultAuth();

  static FirebaseFirestore _defaultFirestore() {
    try {
      return FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'uxademed1');
    } catch (e) {
      return FirebaseFirestore.instance;
    }
  }

  static FirebaseAuth _defaultAuth() {
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      return FirebaseAuth.instance;
    }
  }

  FirebaseAuth get auth => _auth;

  String _generateRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
        6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }

  Future<String> createRoom() async {
    final user = _auth.currentUser!;
    final String roomId = _generateRoomCode();
    final now = DateTime.now();

    final userDoc =
        await _firestore.collection('leaderboard').doc(user.uid).get();

    final int photoId = userDoc.data()?['photoId'] ?? 1;

    await _firestore.collection('rooms').doc(roomId).set({
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        now.add(const Duration(hours: 2)),
      ),
      'deleteAt': Timestamp.fromDate(
        now.add(const Duration(days: 1)),
      ),
      'hostId': user.uid,
      'hostPhotoId': photoId,
      'status': 'active',
      'gameState': 'lobby',
    });

    return roomId;
  }

  Future<void> joinRoom(String roomId, String nickname) async {
    final user = _auth.currentUser!;
    final normalizedId = roomId.trim().toUpperCase();
    final roomRef = _firestore.collection('rooms').doc(normalizedId);

    final room = await roomRef.get();
    if (!room.exists) throw Exception("Room $normalizedId bestaat niet");

    final data = room.data() as Map<String, dynamic>;
    if ((data['expiresAt'] as Timestamp).toDate().isBefore(DateTime.now())) {
      throw Exception("Room is verlopen");
    }

    final userDoc =
        await _firestore.collection('leaderboard').doc(user.uid).get();
    final int photoId = userDoc.data()?['photoId'] ?? 1;

    await roomRef.collection('players').doc(user.uid).set({
      'nickname': nickname,
      'score': 0,
      'joinedAt': FieldValue.serverTimestamp(),
      'uid': user.uid,
      'photoId': photoId,
      'lastCompletedGameId': 0,
      'lastCompletedLevel': 0,
    });
  }

  Future<void> leaveRoom(String roomId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final normalizedId = roomId.trim().toUpperCase();
    
    // Verwijder speler uit de subcollectie
    await _firestore
        .collection('rooms')
        .doc(normalizedId)
        .collection('players')
        .doc(user.uid)
        .delete();

    // Verwijder de kamer-ID uit SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_room_id');
  }

  Future<void> deleteRoom(String roomId) async {
    final normalizedId = roomId.trim().toUpperCase();
    await _firestore.collection('rooms').doc(normalizedId).delete();
    
    // Verwijder ook de kamer-ID uit SharedPreferences voor de host
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_room_id');
  }

  Stream<QuerySnapshot> playersStream(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId.trim().toUpperCase())
        .collection('players')
        .orderBy('score', descending: true)
        .snapshots();
  }

  Stream<DocumentSnapshot> playerStream(String roomId) {
    final user = _auth.currentUser;
    return _firestore
        .collection('rooms')
        .doc(roomId.trim().toUpperCase())
        .collection('players')
        .doc(user!.uid)
        .snapshots();
  }

  Future<void> startGame(String roomId) async {
    await _firestore
        .collection('rooms')
        .doc(roomId.trim().toUpperCase())
        .update({
      'gameState': 'playing',
      'status': 'playing',
      'startedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> endGame(String roomId) async {
    await _firestore
        .collection('rooms')
        .doc(roomId.trim().toUpperCase())
        .update({
      'gameState': 'lobby',
      'status': 'active',
    });
  }

  Future<void> updateScore(String roomId, int score, {int? gameId, int? level}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final Map<String, dynamic> updates = {
      'score': FieldValue.increment(score),
    };

    if (gameId != null) {
      updates['lastCompletedGameId'] = gameId;
    }
    if (level != null) {
      updates['lastCompletedLevel'] = level;
    }

    await _firestore
        .collection('rooms')
        .doc(roomId.trim().toUpperCase())
        .collection('players')
        .doc(user.uid)
        .update(updates);
  }

  Stream<DocumentSnapshot> roomStream(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId.trim().toUpperCase())
        .snapshots();
  }
}
