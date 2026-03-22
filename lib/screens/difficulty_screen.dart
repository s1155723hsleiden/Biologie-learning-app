import 'package:flutter/material.dart';
import 'package:uxade_med1/const.dart';
import 'package:uxade_med1/screens/minigame1.dart';

class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({super.key});

  void selectDifficulty(BuildContext context, String level) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(difficulty: '',),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                color: secondaryColor,
                padding: const EdgeInsets.all(10),
                child: const Text(
                  "STUDIESTAP",
                  style: TextStyle(color: Colors.white, fontSize: 22),
                ),
              ),

              const SizedBox(height: 20),

              const Text("Kies een niveau:"),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [

                  _difficultyButton(context, "Easy", Colors.blue),
                  _difficultyButton(context, "Medium", Colors.yellow),
                  _difficultyButton(context, "Hard", Colors.red),

                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _difficultyButton(BuildContext context, String label, Color color) {
    return GestureDetector(
      onTap: () => selectDifficulty(context, label),
      child: Column(
        children: [
          CircleAvatar(radius: 30, backgroundColor: color),
          const SizedBox(height: 5),
          Text(label),
        ],
      ),
    );
  }
}