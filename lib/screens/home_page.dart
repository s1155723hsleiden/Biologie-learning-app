import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uxade_med1/const.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';
import 'package:uxade_med1/services/room_service.dart';

class HomePage extends StatefulWidget {
  final String difficulty;
  final String? roomId;

  const HomePage({super.key, required this.difficulty, this.roomId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final LeaderboardService _leaderboardService = LeaderboardService();
  final RoomService _roomService = RoomService();
  String? _username;

  // ✅ Const waardes (performance)
  static const double bacteriaWidth = 0.2;
  static const double bacteriaHeight = 0.4;
  static const double barrierWidth = 0.1;
  static const double barrierHeight = 0.4;
  static const double gravity = 9.8;

  // Variabelen
  double bacteriaX = -0.5;
  double bacteriaY = 1;
  double barrierX = 1;
  double barrierY = 1;
  double time = 0;
  double velocity = 5;

  // Game state
  bool gameHasStarted = false;
  bool midJump = false;
  bool gameOver = false;
  int score = 0;
  int highscore = 0;

  Timer? gameTimer;

  @override
  void initState() {
    super.initState();
    _loadUsername();

    // ✅ Difficulty bepaalt snelheid
    if (widget.difficulty == "Easy" || widget.difficulty == "Makkelijk") {
      velocity = 4;
    } else if (widget.difficulty == "Medium" || widget.difficulty == "Gemiddeld") {
      velocity = 6;
    } else {
      velocity = 8;
    }
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username');
    });
  }

  /// Start game
  void startGame() {
    gameTimer?.cancel();

    setState(() {
      gameHasStarted = true;
      gameOver = false;
      score = 0;
      barrierX = 1; // reset positie
      bacteriaY = 1;
    });

    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (detectCollision()) {
        timer.cancel();
        _onGameOver();
        return;
      }

      loopBarriers();
      updateScore();

      setState(() {
        barrierX -= 0.02;
      });
    });
  }

  void _onGameOver() async {
    setState(() {
      gameOver = true;
      if (score > highscore) highscore = score;
    });

    if (score > 0) {
      await _leaderboardService.saveHighScore(score);
      // Update room-specific score if playing in a room
      if (widget.roomId != null) {
        await _roomService.updateScore(widget.roomId!, score);
      }
    }
  }

  /// Collision detectie
  bool detectCollision() {
    return (bacteriaX + bacteriaWidth > barrierX &&
        bacteriaX < barrierX + barrierWidth &&
        bacteriaY + bacteriaHeight > barrierY);
  }

  /// Jump physics
  void jump() {
    if (midJump || gameOver) return;

    midJump = true;
    time = 0;

    Timer.periodic(const Duration(milliseconds: 10), (timer) {
      double height = -gravity / 2 * time * time + velocity * time;

      setState(() {
        if (1 - height > 1) {
          bacteriaY = 1;
          midJump = false;
          timer.cancel();
        } else {
          bacteriaY = 1 - height;
        }
      });

      if (gameOver) timer.cancel();

      time += 0.02;
    });
  }

  void loopBarriers() {
    if (barrierX < -1.2) {
      barrierX = 1.2;
    }
  }

  void updateScore() {
    score++;
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            if (!gameHasStarted) {
              startGame();
            } else {
              jump();
            }
          },
          child: Stack(
            children: [
              // ✅ Sneller dan Container
              const ColoredBox(
                color: primaryColor,
                child: SizedBox.expand(),
              ),

              Positioned(
                top: 20,
                left: 20,
                child: Text(
                  "Speler: ${_username ?? 'Gast'}\nScore: $score",
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (gameOver)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: secondaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "GAME OVER",
                          style: TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Score: $score\nHighscore: $highscore",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              onPressed: startGame,
                              child: const Text("Herstart"),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () {
                                // Close the game screen and go back
                                Navigator.pop(context);
                              },
                              child: const Text("Menu"),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),

              if (!gameHasStarted)
                const Center(
                  child: Text(
                    "Klik om te beginnen",
                    style: TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
