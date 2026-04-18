import 'package:flutter/material.dart';
import '../const.dart';
import 'minigame1/game_instructions_screen.dart';
import 'minigame3/minigame3_screen.dart';

class DifficultyScreen extends StatefulWidget {
  final int gameId;
  final String? roomId;

  const DifficultyScreen({
    super.key,
    required this.gameId,
    this.roomId,
  });

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  int selectedLevel = 1;

  void _startGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => widget.gameId == 3
            ? Minigame3Screen(
          difficulty:
          selectedLevel == 1 ? "Makkelijk" : "Gemiddeld",
        )
            : GameInstructionsScreen(
          difficulty:
          selectedLevel == 1 ? "Makkelijk" : "Gemiddeld",
          gameId: widget.gameId,
        ),
      ),
    );
  }

  Map<String, String> getGameData(int gameId) {
    switch (gameId) {
      case 1:
        return {
          "title": "Medicijn Match",
          "subtitle": "Sorteer het juiste geneesmiddel",
          "description":
          "Sleep elk medicijn naar de juiste categorie: biologisch, chemisch of alternatief.",
          "explanation":
          "Biologische geneesmiddelen worden gemaakt met behulp van levende cellen.\n\n"
              "Chemische geneesmiddelen worden volledig in het lab gemaakt.\n\n"
              "Alternatieve middelen zijn vaak natuurlijk en minder onderzocht.",
          "image": "assets/images/pill.png",
        };
      case 2:
        return {
          "title": "Ontwikkelingsproces",
          "subtitle": "Van medicijn tot werking",
          "description":
          "Ontdek hoe een medicijn zich ontwikkelt!",
          "explanation": "Hier komt uitleg voor game 2...",
          "image": "assets/images/pill.png",
        };
      case 3:
        return {
          "title": "Route door het lichaam",
          "subtitle": "Volg het pad",
          "description":
          "Volg de route die een medicijn aflegt door het lichaam!",
          "explanation":
          "Begeleid het medicijn door opname, transport en uitscheiding.",
          "image": "assets/images/tablet.png",
        };
      default:
        return {
          "title": "Onbekende game",
          "subtitle": "",
          "description": "",
          "explanation": "Geen uitleg beschikbaar.",
          "image": "assets/images/pill.png",
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameData = getGameData(widget.gameId);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        leading: IconButton(
          icon:
          const Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'assets/images/header_logo.png',
          height: 40,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            /// 🔥 MAIN CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Image.asset(gameData["image"]!, height: 80),

                  const SizedBox(height: 10),

                  Text(
                    gameData["title"]!,
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const Divider(color: Colors.white),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          gameData["subtitle"]!,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          gameData["description"]!,
                          style: const TextStyle(color: textColor, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          gameData["explanation"]!,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// LEVEL SELECTIE
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _levelButton(1, 'assets/images/niveau1_voetjes.png'),
                const SizedBox(width: 20),
                _levelButton(2, 'assets/images/niveau2_voetjes.png'),
              ],
            ),

            const SizedBox(height: 30),

            /// START BUTTON
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 50),
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  minimumSize:
                  const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Start Minigame",
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _levelButton(int level, String imagePath) {
    final isSelected = selectedLevel == level;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLevel = level;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor
              : primaryColor.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(
              "Level $level",
              style: const TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(imagePath, height: 25),
          ],
        ),
      ),
    );
  }
}
