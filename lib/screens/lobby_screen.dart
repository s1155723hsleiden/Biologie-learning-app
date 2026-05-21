import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/room_service.dart';
import '../const.dart';
import 'difficulty_screen.dart';
import 'profile_screen.dart';
import 'leaderboard_screen.dart';

class RoomLobbyScreen extends StatefulWidget {
  final String roomId;
  final RoomService? roomService;

  const RoomLobbyScreen({super.key, required this.roomId, this.roomService});

  @override
  State<RoomLobbyScreen> createState() => _RoomLobbyScreenState();
}

class _RoomLobbyScreenState extends State<RoomLobbyScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    // We starten standaard op de Lobby-tab (index 1 in de nieuwe volgorde)
    _selectedIndex = 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Image.asset('assets/images/header_logo.png', height: 35),
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const LeaderboardScreen(), // Scorebord teruggebracht
          LobbyContent(roomId: widget.roomId, roomService: widget.roomService),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: secondaryColor,
          indicatorColor: Colors.green, // Styling van het oude menu (MainLayout)
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              );
            }
            return const TextStyle(
              color: Colors.white,
              fontSize: 12,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: Colors.black);
            }
            return const IconThemeData(color: Colors.white);
          }),
        ),
        child: NavigationBar(
          height: 70,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.bar_chart),
              label: 'Scorebord',
            ),
            NavigationDestination(
              icon: Icon(Icons.home),
              label: 'Lobby',
            ),
            NavigationDestination(
              icon: Icon(Icons.person),
              label: 'Profiel',
            ),
          ],
        ),
      ),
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
  StreamSubscription<DocumentSnapshot>? _roomSubscription;

  @override
  void initState() {
    super.initState();
    _service = widget.roomService ?? RoomService();
    _startRoomListener();
  }

  void _startRoomListener() {
    // Luister of de kamer nog bestaat. Als de host de sessie beëindigt (kamer verwijdert),
    // worden alle spelers automatisch teruggestuurd.
    _roomSubscription = _service.roomStream(widget.roomId).listen((snapshot) {
      if (!snapshot.exists && mounted) {
        if (widget.onLeave != null) {
          widget.onLeave!();
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("De host heeft de sessie beëindigd.")),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    super.dispose();
  }

  Future<void> _handleExit(bool isHost) async {
    final String title = isHost ? "Sessie beëindigen?" : "Lobby verlaten?";
    final String content = isHost 
        ? "Weet je zeker dat je de sessie wilt beëindigen? Iedereen wordt uit de lobby verwijderd."
        : "Weet je zeker dat je deze lobby wilt verlaten?";
    final String confirmLabel = isHost ? "Eindig sessie" : "Verlaten";

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuleren"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (isHost) {
        await _service.deleteRoom(widget.roomId);
      } else {
        await _service.leaveRoom(widget.roomId);
      }
      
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
                        onPressed: () => _handleExit(isHost),
                        child: Text(
                          isHost ? "Eindig sessie" : "Lobby verlaten",
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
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
