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
            // Header
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(
                  'lib/images/img_1.png', // This is header.png
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // Back Button
            Positioned(
              top: 10,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            Column(
              children: [
                const SizedBox(height: 80),
                
                // Top Label: Biologisch (Recreated as Widget for better compatibility)
                _buildBioHeader(),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // LEFT - Chemisch
                        Positioned(
                          left: 10,
                          top: 40,
                          bottom: 40,
                          child: _buildChemSide(),
                        ),

                        // RIGHT - Alternatief
                        Positioned(
                          right: 10,
                          top: 40,
                          bottom: 40,
                          child: _buildAltSide(),
                        ),

                        // CENTER - Pill
                        Center(
                          child: Image.asset(
                            'lib/images/pill.png',
                            height: 110,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Text and Button container
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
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
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBioHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        width: 260,
        height: 60,
        decoration: const BoxDecoration(
          color: Color(0xFF3FCB5F), // iets sterker groen zoals je image
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(35),
            bottomRight: Radius.circular(35),
          ),
        ),
        child: const Center(
          child: Text(
            "Biologisch",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChemSide() {
    return Container(
      width: 70,
      decoration: const BoxDecoration(
        color: Color(0xFF3F7DE8),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: const Center(
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(
            "Chemisch",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAltSide() {
    return Container(
      width: 70,
      decoration: const BoxDecoration(
        color: Color(0xFFE85D75),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(35),
          bottomLeft: Radius.circular(35),
        ),
      ),
      child: const Center(
        child: RotatedBox(
          quarterTurns: 1,
          child: Text(
            "Alternatief",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
