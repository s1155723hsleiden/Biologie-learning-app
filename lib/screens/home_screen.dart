import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../const.dart';
import 'join_room_screen.dart';
import 'lobby_screen.dart';
import '../services/room_service.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onGoToGames;
  final VoidCallback? onRoomStatusChanged;
  final RoomService? roomService;

  const HomeScreen({super.key, this.onGoToGames, this.onRoomStatusChanged, this.roomService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final RoomService _roomService;
  String? _currentRoomId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _roomService = widget.roomService ?? RoomService();
    _checkCurrentRoom();
  }

  Future<void> _checkCurrentRoom() async {
    final prefs = await SharedPreferences.getInstance();
    final roomId = prefs.getString('current_room_id');
    setState(() {
      _currentRoomId = roomId;
      _isLoading = false;
    });
    if (widget.onRoomStatusChanged != null) {
      widget.onRoomStatusChanged!();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentRoomId != null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: LobbyContent(
          roomId: _currentRoomId!,
          roomService: _roomService,
          onLeave: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('current_room_id');
            setState(() {
              _currentRoomId = null;
            });
            if (widget.onRoomStatusChanged != null) {
              widget.onRoomStatusChanged!();
            }
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Welkom bij StudieSTAP",
                style: TextStyle(
                  fontSize: 26,
                  color: headingColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "Welkom bij de workshop van ziekte tot zalf. Hieronder kan je kiezen om samen tegen elkaar te spelen voor de beste highscore of alleen!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: headingColor),
                ),
              ),
              const SizedBox(height: 30),

              _buildHomeButton(
                context,
                "Speel Alleen",
                primaryColor,
                widget.onGoToGames,
              ),

              const SizedBox(height: 15),

              _buildHomeButton(
                context,
                "Join een Room",
                highlightColor,
                    () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const JoinRoomScreen()),
                  );
                  _checkCurrentRoom();
                },
                textColor: Colors.black,
              ),

              const SizedBox(height: 15),

              _buildHomeButton(
                context,
                "Host een Room",
                contrastColor,
                    () async {
                  final roomId = await _roomService.createRoom();
                  final cleanId = roomId.toUpperCase();

                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('current_room_id', cleanId);

                  if (!mounted) return;
                  // First update local state to show LobbyContent
                  await _checkCurrentRoom();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeButton(BuildContext context, String text, Color color, VoidCallback? onPressed, {Color textColor = Colors.white}) {
    return SizedBox(
      width: 250,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 18,
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
