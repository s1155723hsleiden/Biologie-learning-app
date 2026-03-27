import 'package:flutter/material.dart';

import '../services/room_service.dart';
import 'lobby_screen.dart';

class RoomEntryScreen extends StatefulWidget {
  const RoomEntryScreen({super.key});

  @override
  State<RoomEntryScreen> createState() => _RoomEntryScreenState();
}

class _RoomEntryScreenState extends State<RoomEntryScreen> {
  final RoomService _roomService = RoomService();
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();

  bool _loading = false;

  void _createRoom() async {
    setState(() => _loading = true);

    try {
      final roomId = await _roomService.createRoom();

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomLobbyScreen(roomId: roomId),
        ),
      );
    } catch (e) {
      _showError(e.toString());
    }

    setState(() => _loading = false);
  }

  void _joinRoom() async {
    final nickname = _nicknameController.text.trim();
    final roomId = _roomController.text.trim();

    if (nickname.isEmpty || roomId.isEmpty) {
      _showError("Vul alles in");
      return;
    }

    setState(() => _loading = true);

    try {
      await _roomService.joinRoom(roomId, nickname);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomLobbyScreen(roomId: roomId),
        ),
      );
    } catch (e) {
      _showError(e.toString());
    }

    setState(() => _loading = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Room")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nicknameController,
              decoration: const InputDecoration(labelText: "Nickname"),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loading ? null : _createRoom,
              child: const Text("Maak room"),
            ),

            const Divider(height: 40),

            TextField(
              controller: _roomController,
              decoration: const InputDecoration(labelText: "Room code"),
            ),

            ElevatedButton(
              onPressed: _loading ? null : _joinRoom,
              child: const Text("Join room"),
            ),
          ],
        ),
      ),
    );
  }
}