import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uxade_med1/const.dart';

class HomePage extends StatefulWidget {
  final String difficulty;

  const HomePage({super.key, required this.difficulty});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    // Adjust difficulty
    if (widget.difficulty == "Easy") {
      velocity = 4;
    } else if (widget.difficulty == "Medium") {
      velocity = 6;
    } else {
      velocity = 8;
    }
  }

  // Player (bacteria) position and size
  double bacteriaX = -0.5;
  double bacteriaY = 1;
  double bacteriaWidth = 0.2;
  double bacteriaHeight = 0.4;

  // Barrier position and size
  double barrierX = 1;
  double barrierY = 1;
  double barrierWidth = 0.1;
  double barrierHeight = 0.4;

  // Physics variables
  double time = 0;
  double gravity = 9.8;
  double velocity = 5;

  // Game state
  bool gameHasStarted = false;
  bool midJump = false;
  bool gameOver = false;
  int score = 0;
  int highscore = 0;

  Timer? gameTimer;

  /// Starts the game loop
  void startGame() {
    gameTimer?.cancel();

    setState(() {
      gameHasStarted = true;
      gameOver = false;
      score = 0;
    });

    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {

      // Check collision
      if (detectCollision()) {
        timer.cancel();
        setState(() {
          gameOver = true;
          if (score > highscore) highscore = score;
        });
        return;
      }

      loopBarriers();
      updateScore();

      setState(() {
        barrierX -= 0.02;
      });
    });
  }

  /// Detects collision between player and barrier
  bool detectCollision() {
    return (bacteriaX + bacteriaWidth > barrierX &&
        bacteriaX < barrierX + barrierWidth &&
        bacteriaY + bacteriaHeight > barrierY);
  }

  /// Handles jump logic with simple physics
  void jump() {
    if (midJump) return; // Prevent double jump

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

  /// Resets barrier position
  void loopBarriers() {
    if (barrierX < -1.2) {
      barrierX = 1.2;
    }
  }

  /// Updates score over time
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
      backgroundColor: primaryColor, // 60%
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

              /// Game area
              Container(
                color: primaryColor,
              ),

              /// Score display
              Positioned(
                top: 20,
                left: 20,
                child: Semantics(
                  label: "Current score $score",
                  child: Text(
                    "Score: $score",
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              /// Game over overlay
              if (gameOver)
                Center(
                  child: Semantics(
                    label: "Game Over. Jouw score is $score. Highscore is $highscore",
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      color: secondaryColor, // 30%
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

                          /// Accessible restart button
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor, // 10%
                            ),
                            onPressed: startGame,
                            child: const Text("Herstart"),
                          )
                        ],
                      ),
                    ),
                  ),
                ),

              /// Start screen
              if (!gameHasStarted)
                const Center(
                  child: Text(
                    "Klik om te beginnen",
                    style: TextStyle(
                      fontSize: 26,
                      color: Colors.white,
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