import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/room_service.dart';
import '../const.dart';
import 'difficulty_screen.dart';

class RoomLobbyScreen extends StatelessWidget {
  final String roomId;
  final RoomService? roomService;

  const RoomLobbyScreen({super.key, required this.roomId, this.roomService});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Lobby", style: TextStyle(color: textColor)),
        backgroundColor: secondaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
      ),
      body: LobbyContent(roomId: roomId, roomService: roomService),
    );
  }
}

class LobbyContent extends StatefulWidget {
  final String roomId;
  final bool isEmbedded;
  final VoidCallback? onLeave;
  final RoomService? roomService;

  const LobbyContent({
    super.key,
    required this.roomId,
    this.isEmbedded = false,
    this.onLeave,
    this.roomService,
  });

  @override
  State<LobbyContent> createState() => _LobbyContentState();
}

class _LobbyContentState extends State<LobbyContent> {
  late final RoomService _service;
  bool _isNavigating = false;

  // Maak dit non-static om vervuiling tussen tests te voorkomen
  final Map<String, Timestamp> _playedGames = {};

  @override
  void initState() {
    super.initState();
    _service = widget.roomService ?? RoomService();
  }

  Future<void> _leaveRoom() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Lobby verlaten?"),
        content: const Text("Weet je zeker dat je deze lobby wilt verlaten?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuleren"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Verlaten", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _service.leaveRoom(widget.roomId);
      if (mounted) {
        if (widget.onLeave != null) {
          widget.onLeave!();
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _service.auth.currentUser;

    return Stack(
      children: [
        StreamBuilder<DocumentSnapshot>(
          stream: _service.roomStream(widget.roomId),
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>;
              final gameState = data['gameState'];
              final startedAt = data['startedAt'] as Timestamp?;
              final hostId = data['hostId'];

              final lastPlayedAt = _playedGames[widget.roomId];

              if (gameState == 'playing' &&
                  !_isNavigating &&
                  hostId != currentUser?.uid &&
                  startedAt != null &&
                  startedAt != lastPlayedAt) {

                _isNavigating = true;
                _playedGames[widget.roomId] = startedAt;

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DifficultyScreen(
                          gameId: 1,
                          roomId: widget.roomId, // ✅ roomId toegevoegd
                        ),
                      ),
                    ).then((_) {
                      if (mounted) {
                        setState(() {
                          _isNavigating = false;
                        });
                      }
                    });
                  }
                });
              }
            }
            return const SizedBox.shrink();
          },
        ),
        Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: QrImageView(
                data: widget.roomId,
                size: widget.isEmbedded ? 140 : 180,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            SelectableText(
              "Room code: ${widget.roomId}",
              style: TextStyle(
                fontSize: widget.isEmbedded ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const Divider(height: 30),
            const Text(
              "Spelers in de lobby:",
              style: TextStyle(
                fontSize: 18,
                color: headingColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _service.playersStream(widget.roomId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final players = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final data = players[index].data() as Map<String, dynamic>;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.transparent,
                          backgroundImage: AssetImage(
                            'assets/images/profile${data['photoId'] ?? 1}.png',
                          ),
                        ),
                        title: Text(
                          data['nickname'] ?? "Onbekend",
                          style: const TextStyle(
                              color: headingColor,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                        trailing: Text(
                          "Score: ${data['score'] ?? 0}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            StreamBuilder<DocumentSnapshot>(
              stream: _service.roomStream(widget.roomId),
              builder: (context, snapshot) {
                if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox();
                final roomData = snapshot.data!.data() as Map<String, dynamic>;
                final isHost = roomData['hostId'] == currentUser?.uid;

                return Padding(
                  padding: EdgeInsets.fromLTRB(20.0, 10.0, 20.0, widget.isEmbedded ? 20.0 : 40.0),
                  child: Column(
                    children: [
                      if (isHost) ...[
                        if (roomData['gameState'] == 'playing')
                          const Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: Text(
                              "Game is momenteel bezig...",
                              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                            ),
                          ),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            _service.startGame(widget.roomId);
                            // De host gaat ook naar het difficulty screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DifficultyScreen(
                                  gameId: 1,
                                  roomId: widget.roomId, // ✅ roomId toegevoegd
                                ),
                              ),
                            );
                          },
                          child: Text(
                            roomData['gameState'] == 'playing' ? "HERSTART GAME" : "START GAME VOOR IEDEREEN",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      TextButton(
                        onPressed: _leaveRoom,
                        child: const Text(
                          "Lobby verlaten",
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
