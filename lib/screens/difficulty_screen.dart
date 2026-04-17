import 'package:flutter/material.dart';
import '../const.dart';
import 'game_instructions_screen.dart';
import 'minigame3_screen.dart';

class DifficultyScreen extends StatefulWidget {
  final int gameId;

  const DifficultyScreen({super.key, required this.gameId});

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
            ? Minigame3Screen(difficulty: selectedLevel == 1 ? "Makkelijk" : "Gemiddeld")
            : GameInstructionsScreen(
                difficulty: selectedLevel == 1 ? "Makkelijk" : "Gemiddeld",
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
          "Biologische geneesmiddelen worden gemaakt met behulp van levende cellen of organismen en richten zich vaak op zeer specifieke targets in het lichaam.\n\n"
              "Kenmerken:\n"
              "- Complexe geneesmiddelen\n"
              "- Zeer specifiek werkingsmechanisme\n"
              "- Moeilijk en complex productieproces\n\n"
              "Chemische geneesmiddelen bestaan uit synthetisch ontworpen moleculen die volledig in het laboratorium worden gemaakt.\n\n"
              "Kenmerken:\n"
              "- Volledig gesynthetiseerd in het lab\n"
              "- Goed reproduceerbaar en schaalbaar\n"
              "- Gericht ontworpen om precies in te grijpen op ziekteprocessen in het lichaam\n\n"
              "Alternatieve geneesmiddelen zijn natuurlijke of traditionele middelen die vaak niet of beperkt wetenschappelijk zijn onderzocht.\n\n"
              "Kenmerken:\n"
              "- Vaak gebaseerd op natuurlijke producten of traditionele kennis\n"
              "- Effect is niet altijd wetenschappelijk bewezen\n"
              "- Werken vaak vooral symptomatisch (klachten verlichten)",
          "image": "lib/images/pill.png",
        };
      case 2:
        return {
          "title": "Ontwikkelingsproces",
          "subtitle": "Van medicijn tot werking",
          "description":
          "Ontdek hoe een medicijn zich door het lichaam ontwikkelt!",
          "explanation": "Hier komt uitleg voor game 2...",
          "image": "lib/images/pill.png",
        };
      case 3:
        return {
          "title": "Route door het lichaam",
          "subtitle": "Volg het pad van het medicijn",
          "description":
          "Beantwoord vragen en begeleid het medicijn door het lichaam van opname tot uitscheiding.",
          "explanation":
          "In deze game volg je stap voor stap wat er met een medicijn gebeurt in het lichaam.\n\n"

              "Je begint bij de opname van het medicijn:\n\n"

              "Vervolgens wordt het medicijn vervoerd:\n\n"

              "Daarna komt de afbraak:\n\n"

              "Tot slot wordt het medicijn uitgescheiden\n\n"

              "Beantwoord de vragen goed om het medicijn succesvol door het lichaam te begeleiden!",
          "image": "lib/images/tablet.png",
        };
      default:
        return {
          "title": "Onbekende game",
          "subtitle": "",
          "description": "",
          "explanation": "Geen uitleg beschikbaar.",
          "image": "lib/images/pill.png",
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
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'lib/images/img_1.png',
          height: 40,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                "Van Ziekte tot Zalf - Workshop StudieSTAP",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // 🔥 MAIN CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Image.asset(
                    gameData["image"]!,
                    height: 80,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    gameData["title"]!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 15),
                  const Divider(color: Colors.white, height: 1),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Text(
                          gameData["subtitle"]!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          gameData["description"]!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 20),

                        Text(
                          gameData["explanation"] ?? "",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // LEVEL SELECTIE
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _levelButton(1, 'lib/images/img_2.png'),
                const SizedBox(width: 20),
                _levelButton(2, 'lib/images/img_3.png'),
              ],
            ),

            const SizedBox(height: 20),

            // NOTICE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.report_problem,
                      color: Colors.orange, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Let op! Level 2 gaat dieper in op de stof!",
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // START BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: secondaryColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Start Minigame",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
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
    bool isSelected = selectedLevel == level;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLevel = level;
        });
      },
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color:
          isSelected ? primaryColor : primaryColor.withOpacity(0.7),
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
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              imagePath,
              height: 25,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}
