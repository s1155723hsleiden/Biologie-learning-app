import 'package:flutter/material.dart';
import '../const.dart';
import '../main_layout.dart';
import 'game_screen.dart';

class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({super.key});

  void selectDifficulty(BuildContext context, String level) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(difficulty: level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // We use a Scaffold here because this screen is "pushed" on top of the main layout
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "STUDIESTAP",
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Kies een niveau:",
                style: TextStyle(
                  color: headingColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _difficultyButton(context, "Makkelijk", Colors.blue),
                  _difficultyButton(context, "Gemiddeld", Colors.yellow),
                  _difficultyButton(context, "Moeilijk", Colors.red),
                ],
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: 2, // Highlight the "Games" tab
        onDestinationSelected: (index) {
          // If the user clicks a tab, go back to the main layout and switch tab
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => MainLayout(initialIndex: index)),
            (route) => false,
          );
        },
      ),
    );
  }

  Widget _difficultyButton(BuildContext context, String label, Color color) {
    return GestureDetector(
      onTap: () => selectDifficulty(context, label),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: color,
            child: const Icon(Icons.star, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: headingColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
