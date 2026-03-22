import 'package:flutter/material.dart';
import '../const.dart';
import 'difficulty_screen.dart';

class GameMenuScreen extends StatelessWidget {
  const GameMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        backgroundColor: secondaryColor,
        title: const Text("Minigames"),
      ),

      body: Column(
        children: [

          const SizedBox(height: 20),
          const Text("Choose a minigame"),

          const SizedBox(height: 20),

          _gameCard(context, "Minigame 1"),
          _gameCard(context, "Minigame 2"),
          _gameCard(context, "Minigame 3")

        ],
      ),
    );
  }

  Widget _gameCard(BuildContext context, String title) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DifficultyScreen(),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.all(20),
        color: primaryColor,
        child: Text(title, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}