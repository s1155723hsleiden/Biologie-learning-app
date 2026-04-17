import 'package:flutter/material.dart';
import '../const.dart';
import '../services/leaderboard_service.dart';
import '../services/room_service.dart';

class DevelopmentStep {
  final String title;
  final String description;
  final int correctOrder;

  DevelopmentStep({
    required this.title,
    required this.description,
    required this.correctOrder,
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

  late List<DevelopmentStep> steps;
  
  // Level 1 state
  late List<DevelopmentStep> currentSteps;
  
  // Level 2 state
  int currentQuestionIndex = 0;
  late List<DevelopmentStep> level2Questions;
  late List<String> currentOptions;

  bool isFinished = false;
  int score = 0;
  Stopwatch stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _initializeSteps();
    _initializeGame();
  }

  void _initializeSteps() {
    steps = [
      DevelopmentStep(
        title: "Doelwit vinden",
        description: "Het opsporen van de biologische \"fout\" in het lichaam (zoals een gen of eiwit) die de ziekte veroorzaakt en aangepakt moet worden.",
        correctOrder: 1,
      ),
      DevelopmentStep(
        title: "Werkzame stof vinden",
        description: "Het ontwerpen of selecteren van een molecuul dat precies op het gevonden doelwit past om de werking ervan te beïnvloeden.",
        correctOrder: 2,
      ),
      DevelopmentStep(
        title: "Laboratorium onderzoek",
        description: "De eerste biologische tests buiten een levend organisme, uitgevoerd op losse cellen of weefsels in een gecontroleerde omgeving.",
        correctOrder: 3,
      ),
      DevelopmentStep(
        title: "(Pre) klinisch onderzoek",
        description: "Het testen van het medicijn op levende organismen of complexe modellen om te zien hoe een volledig lichaam met organen reageert.",
        correctOrder: 4,
      ),
      DevelopmentStep(
        title: "Klinisch onderzoek",
        description: "De laatste fase waarbij het medicijn onder strikte controle wordt getest op menselijke vrijwilligers en patiënten voor de uiteindelijke goedkeuring.",
        correctOrder: 5,
      ),
    ];
  }

  void _initializeGame() {
    setState(() {
      isFinished = false;
      if (widget.difficulty == "Makkelijk") {
        currentSteps = List.from(steps)..shuffle();
      } else {
        currentQuestionIndex = 0;
        level2Questions = List.from(steps)..shuffle();
        _prepareLevel2Options();
      }
      stopwatch.reset();
      stopwatch.start();
    });
  }

  void _prepareLevel2Options() {
    final correctStep = level2Questions[currentQuestionIndex];
    List<String> options = [correctStep.description];
    
    // Voeg 2 willekeurige foute opties toe
    List<String> otherDescriptions = steps
        .where((s) => s.correctOrder != correctStep.correctOrder)
        .map((s) => s.description)
        .toList();
    otherDescriptions.shuffle();
    options.addAll(otherDescriptions.take(2));
    options.shuffle();
    
    currentOptions = options;
  }

  void _checkOrder() {
    stopwatch.stop();
    bool isCorrect = true;
    for (int i = 0; i < currentSteps.length; i++) {
      if (currentSteps[i].correctOrder != i + 1) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect) {
      int timeTaken = stopwatch.elapsedMilliseconds;
      int speedBonus = (2000 - (timeTaken / 10).clamp(0, 2000)).toInt();
      score += 1000 + speedBonus;
      _saveScore();
      setState(() {
        isFinished = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nog niet de juiste volgorde, probeer het nog eens!"),
          backgroundColor: Colors.red,
        ),
      );
      stopwatch.start();
    }
  }

  void _handleLevel2Choice(String selectedDescription) {
    final correctStep = level2Questions[currentQuestionIndex];
    
    if (selectedDescription == correctStep.description) {
      score += 500;
      if (currentQuestionIndex < level2Questions.length - 1) {
        setState(() {
          currentQuestionIndex++;
          _prepareLevel2Options();
        });
      } else {
        stopwatch.stop();
        int timeTaken = stopwatch.elapsedMilliseconds;
        int speedBonus = (2000 - (timeTaken / 20).clamp(0, 2000)).toInt();
        score += speedBonus;
        _saveScore();
        setState(() {
          isFinished = true;
        });
      }
    } else {
      score = (score - 100).clamp(0, 99999);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Helaas, dat is niet de juiste omschrijving!"),
          backgroundColor: Colors.red,
          duration: Duration(milliseconds: 500),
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
      body: widget.difficulty == "Makkelijk" ? _buildLevel1() : _buildLevel2(),
    );
  }

  Widget _buildLevel1() {
    return Column(
      children: [
        // Notebook Header
        Container(
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.grey[200]),
          child: Stack(
            children: [
              Column(
                children: [
                  _buildNotebookLine("Zet de fases van het ontwikkelingsproces van"),
                  _buildNotebookLine("een geneesmiddel in de juiste volgorde!"),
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

        Expanded(
          child: ReorderableListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                  key: ValueKey(currentSteps[i].correctOrder),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: primaryColor, width: 2),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Center(
                          child: Text(
                            "${i + 1}",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(color: primaryColor, width: 2),
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            currentSteps[i].title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: headingColor,
                            ),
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
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text(
              "Controleer volgorde",
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLevel2() {
    final currentStep = level2Questions[currentQuestionIndex];
    return Column(
      children: [
        // Notebook Header
        Container(
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.grey[200]),
          child: Stack(
            children: [
              Column(
                children: [
                  _buildNotebookLine("Kies de juiste omschrijving bij de fase:"),
                  _buildNotebookLine("${currentStep.correctOrder}. ${currentStep.title}"),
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

        const SizedBox(height: 30),
        
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            itemCount: currentOptions.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ElevatedButton(
                  onPressed: () => _handleLevel2Choice(currentOptions[index]),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: primaryColor, width: 2),
                    padding: const EdgeInsets.all(20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    currentOptions[index],
                    style: const TextStyle(
                      color: headingColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            "Vraag ${currentQuestionIndex + 1} van ${level2Questions.length}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ),
      ],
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
        style: const TextStyle(fontSize: 16, color: headingColor),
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
            const Icon(Icons.stars, color: Colors.orange, size: 100),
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
            
            // Volgende knop (alleen bij Makkelijk)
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
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.difficulty == "Makkelijk" ? Colors.grey : primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text(
                "Terug naar het menu",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
