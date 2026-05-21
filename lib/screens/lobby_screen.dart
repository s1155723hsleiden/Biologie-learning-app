import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/room_service.dart';
import '../const.dart';
import 'difficulty_screen.dart';
import 'profile_screen.dart';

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
        iconTheme: const IconThemeData(color: textColor),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: textColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: backgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: secondaryColor,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/header_logo.png', height: 40),
                  const SizedBox(height: 10),
                  const Text(
                    "Menu",
                    style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person, color: headingColor),
              title: const Text("Mijn Profiel", style: TextStyle(color: headingColor)),
              onTap: () {
                Navigator.pop(context); // Sluit drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
          ],
        ),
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

  void _navigateToGame(int gameId, int level) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DifficultyScreen(
          gameId: gameId,
          roomId: widget.roomId,
          forcedLevel: level,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _service.auth.currentUser;

    return Column(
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
                        'assets/images/profiel/profile${data['photoId'] ?? 1}.png',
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
          builder: (context, roomSnapshot) {
            if (!roomSnapshot.hasData || !roomSnapshot.data!.exists) return const SizedBox();
            final roomData = roomSnapshot.data!.data() as Map<String, dynamic>;
            final isHost = roomData['hostId'] == currentUser?.uid;
            final gameState = roomData['gameState'];

            return StreamBuilder<DocumentSnapshot>(
              stream: _service.playerStream(widget.roomId),
              builder: (context, playerSnapshot) {
                int lastGame = 0;
                int lastLevel = 0;
                if (playerSnapshot.hasData && playerSnapshot.data!.exists) {
                  final playerData = playerSnapshot.data!.data() as Map<String, dynamic>;
                  lastGame = playerData['lastCompletedGameId'] ?? 0;
                  lastLevel = playerData['lastCompletedLevel'] ?? 0;
                }

                int nextGameId;
                int nextLevel;

                if (lastGame == 0) {
                  nextGameId = 1;
                  nextLevel = 1;
                } else if (lastLevel == 1) {
                  nextGameId = lastGame;
                  nextLevel = 2;
                } else {
                  nextGameId = lastGame + 1;
                  nextLevel = 1;
                }

                return Padding(
                  padding: EdgeInsets.fromLTRB(20.0, 10.0, 20.0, widget.isEmbedded ? 20.0 : 40.0),
                  child: Column(
                    children: [
                      if (gameState == 'playing')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            nextGameId > 3 
                              ? "Je hebt alle games voltooid!" 
                              : "Game is momenteel bezig...",
                            style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                          ),
                        ),

                      if (isHost) ...[
                        if (gameState != 'playing')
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
                            },
                            child: const Text(
                              "START GAME VOOR IEDEREEN",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ] else ...[
                        if (gameState == 'playing')
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: nextGameId > 3 ? Colors.grey : primaryColor,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: nextGameId <= 3 ? () => _navigateToGame(nextGameId, nextLevel) : null,
                            child: Text(
                              nextGameId > 3 ? "KLAAR MET GAMES" : "SPEEL GAME $nextGameId - LEVEL $nextLevel",
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],

                      const SizedBox(height: 10),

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
              }
            );
          },
        ),
      ],
    );
  }
}
