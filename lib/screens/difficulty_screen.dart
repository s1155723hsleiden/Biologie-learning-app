import 'package:flutter/material.dart';
import '../const.dart';
import 'minigame1/game_instructions_screen.dart';
import 'minigame1/home_page.dart';
import 'minigame2/development_game_screen.dart';
import 'minigame3/minigame3_screen.dart';

class DifficultyScreen extends StatefulWidget {
  final int gameId;
  final String? roomId;
  final int? forcedLevel;

  const DifficultyScreen({
    super.key,
    required this.gameId,
    this.roomId,
    this.forcedLevel,
  });

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  late int selectedLevel;

  @override
  void initState() {
    super.initState();
    selectedLevel = widget.forcedLevel ?? 1;
  }

  void _startGame() {
    final String difficultyStr = selectedLevel == 1 ? "Makkelijk" : "Gemiddeld";

    if (widget.gameId == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GameInstructionsScreen(
            difficulty: difficultyStr,
            gameId: widget.gameId,
            roomId: widget.roomId,
          ),
        ),
      );
    } else if (widget.gameId == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DevelopmentGameScreen(
            difficulty: difficultyStr,
            roomId: widget.roomId,
          ),
        ),
      );
    } else if (widget.gameId == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Minigame3Screen(
            difficulty: difficultyStr,
            roomId: widget.roomId,
          ),
        ),
      );
    }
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
          "image": "assets/images/minigame1/pill.png",
        };
      case 2:
        return {
          "title": "Ontwikkelingsproces",
          "subtitle": "Van medicijn tot werking",
          "description": "Ontdek hoe een medicijn zich ontwikkelt!",
          "explanation": "Ontdek alle stappen van het proces, van het vinden van een doelwit tot het klinisch onderzoek bij patiënten.",
          "image": "assets/images/minigame1/pill.png",
        };
      case 3:
        return {
          "title": "Route door het lichaam",
          "subtitle": "Volg het pad",
          "description": "Volg de route die een medicijn aflegt door het lichaam!",
          "explanation": "Begeleid het medicijn door opname, transport en uitscheiding.",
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
          icon: const Icon(Icons.arrow_back_ios, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'assets/images/header_logo.png',
          height: 35,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 15),

                  Image.asset(gameData["image"]!, height: 70),

                  const SizedBox(height: 10),

                  Text(
                    gameData["title"]!,
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const Divider(color: Colors.white),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    child: Column(
                      children: [
                        Text(
                          gameData["subtitle"]!,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          gameData["description"]!,
                          style: const TextStyle(color: textColor, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          gameData["explanation"]!,
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _levelButton(1, 'assets/images/niveau1_voetjes.png'),
                const SizedBox(width: 15),
                _levelButton(2, 'assets/images/niveau2_voetjes.png'),
              ],
            ),

            const SizedBox(height: 15),

            if (widget.roomId != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.report_problem, color: Colors.orange, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Let op! Level 2 gaat dieper in op de stof!",
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  minimumSize: const Size(double.infinity, 50),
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
    final isLocked = widget.forcedLevel != null && widget.forcedLevel != level;

    return GestureDetector(
      onTap: isLocked ? null : () {
        setState(() {
          selectedLevel = level;
        });
      },
      child: Opacity(
        opacity: isLocked ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : primaryColor.withOpacity(0.7),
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
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Image.asset(imagePath, height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
