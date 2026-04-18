import 'package:flutter/material.dart';
import '../const.dart';
import '../services/leaderboard_service.dart';
import '../services/room_service.dart';

class DevelopmentStep {
  final String title;
  final int correctOrder;

  DevelopmentStep({
    required this.title,
    required this.correctOrder,
  });
}

class DevelopmentQuestion {
  final String header1;
  final String header2;
  final List<DevelopmentStep> steps;

  DevelopmentQuestion({
    required this.header1,
    required this.header2,
    required this.steps,
  });
}

class DevelopmentGameScreen extends StatefulWidget {
  final String difficulty;
  final String? roomId;

  const DevelopmentGameScreen({
    super.key,
    required this.difficulty,
    this.roomId,
  });

  @override
  State<DevelopmentGameScreen> createState() => _DevelopmentGameScreenState();
}

class _DevelopmentGameScreenState extends State<DevelopmentGameScreen> {
  final LeaderboardService _leaderboardService = LeaderboardService();
  final RoomService _roomService = RoomService();

  late List<DevelopmentQuestion> questions;
  int currentQuestionIndex = 0;
  late List<DevelopmentStep> currentSteps;
  
  bool isFinished = false;
  int score = 0;
  Stopwatch stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    if (widget.difficulty == "Makkelijk") {
      questions = [
        DevelopmentQuestion(
          header1: "Zet de fases van het ontwikkelingsproces van",
          header2: "een geneesmiddel in de juiste volgorde!",
          steps: [
            DevelopmentStep(title: "Doelwit vinden", correctOrder: 1),
            DevelopmentStep(title: "Werkzame stof vinden", correctOrder: 2),
            DevelopmentStep(title: "Laboratorium onderzoek", correctOrder: 3),
            DevelopmentStep(title: "(Pre) klinisch onderzoek", correctOrder: 4),
            DevelopmentStep(title: "Klinisch onderzoek", correctOrder: 5),
          ],
        )
      ];
    } else {
      questions = [
        DevelopmentQuestion(
          header1: "Welke stappen gebeuren er tijdens de eerste 2 fasen:",
          header2: "Doelwit en werkzame stof vinden?",
          steps: [
            DevelopmentStep(
              title: "Begrijpen: Onderzoeken welk eiwit, gen of enzym de ziekte veroorzaakt.",
              correctOrder: 1,
            ),
            DevelopmentStep(
              title: "Doel kiezen: Een specifiek doelwit in het lichaam aanwijzen waar het medicijn op moet gaan werken (zoals een receptor).",
              correctOrder: 2,
            ),
            DevelopmentStep(
              title: "Match zoeken: In de computer of het lab een molecuul vinden dat bij dit doelwit past.",
              correctOrder: 3,
            ),
          ],
        ),
        DevelopmentQuestion(
          header1: "Welke stappen gebeuren er tijdens de derde fase:",
          header2: "Laboratorium onderzoek?",
          steps: [
            DevelopmentStep(
              title: "Giftigheid: Vaststellen of de cellen blijven leven of dat de stof direct dodelijk is voor de celstructuur.",
              correctOrder: 1,
            ),
            DevelopmentStep(
              title: "Stofwisseling checken: Controleren of het middel de normale chemische reacties in de cel niet in de war schopt.",
              correctOrder: 2,
            ),
            DevelopmentStep(
              title: "Cel testen: De werkzame stof toevoegen aan losse cellen in kweekschaaltjes om te zien of het de ziekte stop.",
              correctOrder: 3,
            ),
          ],
        ),
      ];
    }
    
    currentQuestionIndex = 0;
    _loadQuestion();
    stopwatch.start();
  }

  void _loadQuestion() {
    setState(() {
      currentSteps = List.from(questions[currentQuestionIndex].steps)..shuffle();
    });
  }

  void _checkOrder() {
    bool isCorrect = true;
    for (int i = 0; i < currentSteps.length; i++) {
      if (currentSteps[i].correctOrder != i + 1) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect) {
      if (currentQuestionIndex < questions.length - 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Goed zo! Op naar de volgende ronde."),
            backgroundColor: primaryColor,
            duration: Duration(seconds: 1),
          ),
        );
        setState(() {
          currentQuestionIndex++;
          _loadQuestion();
        });
      } else {
        stopwatch.stop();
        int timeTaken = stopwatch.elapsedMilliseconds;
        int baseScore = widget.difficulty == "Makkelijk" ? 1000 : 2000;
        int speedBonus = (2000 - (timeTaken / 20).clamp(0, 2000)).toInt();
        score = baseScore + speedBonus;
        _saveScore();
        setState(() {
          isFinished = true;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nog niet de juiste volgorde, probeer het nog eens!"),
          backgroundColor: accentColor,
        ),
      );
    }
  }

  void _saveScore() async {
    if (score > 0) {
      await _leaderboardService.saveHighScore(score);
      if (widget.roomId != null) {
        await _roomService.updateScore(widget.roomId!, score);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isFinished) return _buildFinishScreen();

    final currentQuestion = questions[currentQuestionIndex];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        title: Image.asset('assets/images/img_1.png', height: 40),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Notebook Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey[200]),
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildNotebookLine(currentQuestion.header1),
                    _buildNotebookLine(currentQuestion.header2),
                    const SizedBox(height: 10),
                  ],
                ),
                Positioned(
                  left: 40,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 2, color: accentColor.withOpacity(0.5)),
                ),
              ],
            ),
          ),
          Container(
            height: 20,
            width: double.infinity,
            color: Colors.grey[200],
            child: CustomPaint(painter: ZigZagPainter(color: backgroundColor)),
          ),

          if (widget.difficulty == "Gemiddeld")
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                "Ronde ${currentQuestionIndex + 1} van ${questions.length}",
                style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
              ),
            ),

          Expanded(
            child: ReorderableListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final step = currentSteps.removeAt(oldIndex);
                  currentSteps.insert(newIndex, step);
                });
              },
              children: [
                for (int i = 0; i < currentSteps.length; i++)
                  Padding(
                    key: ValueKey(currentSteps[i].title),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 35,
                          height: 35,
                          decoration: BoxDecoration(
                            border: Border.all(color: primaryColor, width: 2),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Center(
                            child: Text(
                              "${i + 1}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: primaryColor, width: 2),
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              currentSteps[i].title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: headingColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton(
              onPressed: _checkOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 3,
              ),
              child: const Text(
                "Controleer volgorde",
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotebookLine(String text) {
    return Container(
      width: double.infinity,
      height: 45,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: contrastColor, width: 2)),
      ),
      padding: const EdgeInsets.only(left: 50, bottom: 5),
      alignment: Alignment.bottomLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: headingColor, fontWeight: FontWeight.w500),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildFinishScreen() {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars, color: highlightColor, size: 100),
            const SizedBox(height: 20),
            const Text(
              "Goed gedaan!",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: headingColor),
            ),
            const SizedBox(height: 10),
            Text(
              "Je hebt het level voltooid!\nScore: $score",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, color: headingColor),
            ),
            const SizedBox(height: 40),
            
            if (widget.difficulty == "Makkelijk")
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DevelopmentGameScreen(
                          difficulty: "Gemiddeld",
                          roomId: widget.roomId,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text(
                    "Volgende (Level 2)",
                    style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: contrastColor, // Blauwe knop
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text(
                "Terug naar het menu",
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ZigZagPainter extends CustomPainter {
  final Color color;
  ZigZagPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = color..style = PaintingStyle.fill;
    Path path = Path();
    path.moveTo(0, size.height);
    double x = 0;
    double y = size.height;
    double step = 20;
    while (x < size.width) {
      x += step;
      y = (y == size.height) ? 0 : size.height;
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
