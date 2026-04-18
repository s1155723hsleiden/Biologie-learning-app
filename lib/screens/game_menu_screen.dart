import 'package:flutter/material.dart';
import '../const.dart';
import 'difficulty_screen.dart';
import 'development_difficulty_screen.dart';

class GameMenuScreen extends StatelessWidget {
  const GameMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Text(
            "Onze minigames!",
            style: TextStyle(
              color: headingColor,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),

          _gameCard(
            context,
            "Verschil tussen chemische, biologische en alternatieve geneesmiddelen",
            "assets/images/Adobe Express - file.png",
            1,
          ),

          _gameCard(
            context,
            "Ontwikkelingsproces van een medicijn",
            "assets/images/ld_2.png",
            2,
          ),

          _gameCard(
            context,
            "Route door het lichaam",
            "assets/images/ld_3.png",
            3,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _gameCard(BuildContext context, String title, String imagePath, int gameId) {
    return GestureDetector(
      onTap: () {
        if (gameId == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DevelopmentDifficultyScreen(gameId: gameId),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DifficultyScreen(gameId: gameId),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
              width: double.infinity,
              color: primaryColor,
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}