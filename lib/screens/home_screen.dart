import 'package:flutter/material.dart';
import '../const.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onGoToGames;
  const HomeScreen({super.key, this.onGoToGames});

  @override
  Widget build(BuildContext context) {
    return Center(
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
              "Welkom bij de workshop van ziekte tot zalf.",
              textAlign: TextAlign.center,
              style: TextStyle(color: headingColor),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: onGoToGames,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              "Ga naar Games",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}