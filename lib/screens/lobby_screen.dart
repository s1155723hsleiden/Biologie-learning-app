import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/room_service.dart';
import '../const.dart';
import 'home_page.dart';

class RoomLobbyScreen extends StatefulWidget {
  final String roomId;

  const RoomLobbyScreen({super.key, required this.roomId});

  @override
  State<RoomLobbyScreen> createState() => _RoomLobbyScreenState();
}

class _RoomLobbyScreenState extends State<RoomLobbyScreen> {
  final RoomService _service = RoomService();
  bool _isNavigating = false;
  Timestamp? _lastGameStartedAt; // Houdt bij welke gamesessie we al zijn binnengegaan

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Image.asset(
          'lib/images/header.png',
          height: 40,
          fit: BoxFit.contain,
        ),
        backgroundColor: secondaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: _service.roomStream(widget.roomId),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final gameState = data['gameState'];
                final startedAt = data['startedAt'] as Timestamp?;

                if (gameState == 'playing' && 
                    !_isNavigating && 
                    startedAt != null && 
                    startedAt != _lastGameStartedAt) {
                  
                  _isNavigating = true;
                  _lastGameStartedAt = startedAt;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HomePage(
                            difficulty: "Medium",
                            roomId: widget.roomId,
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
                  size: 180,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              SelectableText(
                "Room code: ${widget.roomId}",
                style: const TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold, 
                  color: headingColor,
                ),
              ),
              const Divider(height: 30),
              const Text(
                "Spelers in de lobby:",
                style: TextStyle(
                  fontSize: 20, 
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
                              'lib/images/profile${data['photoId'] ?? 1}.png',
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
              // Host controls: Alleen de host ziet de startknop
              StreamBuilder<DocumentSnapshot>(
                stream: _service.roomStream(widget.roomId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox();
                  final roomData = snapshot.data!.data() as Map<String, dynamic>;
                  final isHost = roomData['hostId'] == currentUser?.uid;

                  if (isHost) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 70.0),
                      child: Column(
                        children: [
                          if (roomData['gameState'] == 'playing')
                            const Padding(
                              padding: EdgeInsets.only(bottom: 20),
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
                        ],
                      ),
                    );
                  }
                  return const Padding(
                    padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 200.0),
                    child: Text(
                      "Wacht tot de host de game start...",
                      style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
