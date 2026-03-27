import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../services/room_service.dart';

class RoomLobbyScreen extends StatelessWidget {
  final String roomId;

  const RoomLobbyScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context) {
    final service = RoomService();

    return Scaffold(
      appBar: AppBar(title: const Text("Lobby")),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // 🔳 QR code
          QrImageView(
            data: roomId,
            size: 150,
          ),

          const SizedBox(height: 10),
          Text("Room code: $roomId"),

          const Divider(),

          const Text("Spelers:", style: TextStyle(fontSize: 20)),

          Expanded(
            child: StreamBuilder(
              stream: service.playersStream(roomId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final players = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final data = players[index];

                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(data['nickname']),
                      trailing: Text("Score: ${data['score']}"),
                    );
                  },
                );
              },
            ),
          ),

          StreamBuilder(
            stream: service.roomStream(roomId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();

              final room = snapshot.data!;
              final isHost =
                  room['hostId'] == FirebaseAuth.instance.currentUser!.uid;

              return Column(
                children: [
                  if (isHost)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          service.startGame(roomId);
                        },
                        child: const Text("Start Game"),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
