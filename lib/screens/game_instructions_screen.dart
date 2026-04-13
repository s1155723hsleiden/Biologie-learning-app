import 'package:flutter/material.dart';
import '../const.dart';
import 'home_page.dart';

class GameInstructionsScreen extends StatelessWidget {
  final String difficulty;

  const GameInstructionsScreen({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(
                  'lib/images/img_1.png',
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            Positioned(
              top: 10,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  

                  Image.asset(
                    'lib/images/game_1/bio.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),

                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left Label: Chemisch (Image replacement)
                        Image.asset(
                          'lib/images/game_1/chem.png',
                          width: 80,
                          fit: BoxFit.contain,
                        ),

                        // Center Pill Image
                        Image.asset(
                          'lib/images/pill.png',
                          height: 120,
                        ),

                        // Right Label: Alternatief (Image replacement)
                        Image.asset(
                          'lib/images/game_1/alt.png',
                          width: 80,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),

                  // Bottom Instructions Text
                  const Text(
                    "In deze game ontdek je of een ontstekingsremmer uit een reageerbuis, een levende cel of direct uit de natuur komt.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Gebruik je biologische kennis over afweer en biotechnologie om elk middel naar de juiste categorie te swipen voordat de tijd op is!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14, 
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const SizedBox(height: 30),

                  // Begin Button
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HomePage(difficulty: difficulty),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: secondaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "Begin!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
