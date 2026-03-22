import 'package:flutter/material.dart';
import '../const.dart';
import 'game_menu_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required String difficulty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              "Welkom bij StudieSTAP",
              style: TextStyle(fontSize: 26, color: Colors.white),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Welkom bij de workshop van ziekte tot zalf.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GameMenuScreen(),
                  ),
                );
              },
              child: const Text("Start"),
            ),
          ],
        ),
      ),
    );
  }
}