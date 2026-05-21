import 'package:flutter/material.dart';
import '../../const.dart';
import '../../services/leaderboard_service.dart';
import '../../services/room_service.dart';
import '../lobby_screen.dart';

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
  final LeaderboardService? leaderboardService;
  final RoomService? roomService;

  const DevelopmentGameScreen({
    super.key,
    required this.difficulty,
    this.roomId,
    this.leaderboardService,
    this.roomService,
  });

  @override
  State<DevelopmentGameScreen> createState() => _DevelopmentGameScreenState();
}

class _DevelopmentGameScreenState extends State<DevelopmentGameScreen> {
  late final LeaderboardService _leaderboardService;
  late final RoomService _roomService;

  late List<DevelopmentQuestion> questions;
  int currentQuestionIndex = 0;
  late List<DevelopmentStep> currentSteps;
  
  bool isFinished = false;
  bool isPaused = false;
  int score = 0;
  Stopwatch stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _leaderboardService = widget.leaderboardService ?? LeaderboardService();
    _roomService = widget.roomService ?? RoomService();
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
              title: "Cel testen: De werkzame stof toevoegen aan losse cellen in kweekschaaltjes om te zien of het de ziekte stop.",
              correctOrder: 1,
            ),
            DevelopmentStep(
              title: "Stofwisseling checken: Controleren of het middel de normale chemische reacties in de cel niet in de war schopt.",
              correctOrder: 2,
            ),
            DevelopmentStep(
              title: "Giftigheid: Vaststellen of de cellen blijven leven of dat de stof direct dodelijk is voor de celstructuur.",
              correctOrder: 3,
            ),
          ],
        ),
        DevelopmentQuestion(
          header1: "Welke stappen gebeuren er tijdens de viererde fase:",
          header2: "(Pre) klinisch onderzoek?",
          steps: [
            DevelopmentStep(
              title: "Complex testen: Het medicijn testen op proefdieren of geavanceerde orgaanmodellen om te zien hoe een heel lichaam reageert.",
              correctOrder: 1,
            ),
            DevelopmentStep(
              title: "Transport volgen: Onderzoeken of de stof via de bloedsomloop de juiste plek in het lichaam bereikt.",
              correctOrder: 2,
            ),
            DevelopmentStep(
              title: "Orgaan-check: Controleren of organen zoals de lever of nieren de stof veilig kunnen afbreken en uitscheiden.",
              correctOrder: 3,
            ),
          ],
        ),
        DevelopmentQuestion(
          header1: "Welke stappen gebeuren er tijdens de vijfde fase:",
          header2: "Klinisch onderzoek?",
          steps: [
            DevelopmentStep(
              title: "Veiligheid testen: Het middel voor het eerst geven aan een kleine groep gezonde vrijwilligers om te kijken naar bijwerkingen.",
              correctOrder: 1,
            ),
            DevelopmentStep(
              title: "Effectiviteit bewijzen: Het middel testen op een grote groep patiënten om te zien of de symptomen van de ziekte echt verminderen.",
              correctOrder: 2,
            ),
            DevelopmentStep(
              title: "Registratie: Alle wetenschappelijke argumenten verzamelen om te bewijzen dat het medicijn veilig en beter is dan wat we al hebben.",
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
            content: Text("Goed zo! Op naar de volgende ronde.", style: TextStyle(fontSize: 12)),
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
        int speedBonus = (3000 - (timeTaken / 20).clamp(0, 3000)).toInt();
        score = baseScore + speedBonus;
        _saveScore();
        setState(() {
          isFinished = true;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nog niet de juiste volgorde, probeer het nog eens!", style: TextStyle(fontSize: 12)),
          backgroundColor: accentColor,
        ),
      );
    }
  }

  void _saveScore() async {
    if (score > 0) {
      await _leaderboardService.saveHighScore(score, game: "Ontwikkeling");
      if (widget.roomId != null) {
        int completedLevel = widget.difficulty == "Makkelijk" ? 1 : 2;
        await _roomService.updateScore(widget.roomId!, score, gameId: 2, level: completedLevel);
      }
    }
  }

  void _togglePause() {
    setState(() {
      isPaused = !isPaused;
      if (isPaused) {
        stopwatch.stop();
      } else {
        stopwatch.start();
      }
    });
  }

  void _goBackToLobby() {
    if (widget.roomId != null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => RoomLobbyScreen(roomId: widget.roomId!),
        ),
        (route) => route.isFirst,
      );
    } else {
      Navigator.pop(context);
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
        title: Image.asset('assets/images/header_logo.png', height: 35),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.pause, size: 25, color: textColor),
            onPressed: _togglePause,
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Stack(
        children: [
          Column(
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
                        const SizedBox(height: 5),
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
                height: 15,
                width: double.infinity,
                color: Colors.grey[200],
                child: CustomPaint(painter: ZigZagPainter(color: backgroundColor)),
              ),

              if (widget.difficulty == "Gemiddeld")
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    "Ronde ${currentQuestionIndex + 1} van ${questions.length}",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 13),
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
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                border: Border.all(color: primaryColor, width: 2),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Center(
                                child: Text(
                                  "${i + 1}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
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
                                    fontSize: 13,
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
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 3,
                  ),
                  child: const Text(
                    "Controleer volgorde",
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          
          if (isPaused) _buildPauseMenu(),
        ],
      ),
    );
  }

  Widget _buildPauseMenu() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: contrastColor, width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Pauzemenu",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: headingColor),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: _togglePause,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text(
                  "Ga verder",
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _goBackToLobby,
                style: ElevatedButton.styleFrom(
                  backgroundColor: contrastColor,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  widget.roomId != null ? "Terug naar lobby" : "Terug naar minigames",
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotebookLine(String text) {
    return Container(
      width: double.infinity,
      height: 38,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: contrastColor, width: 2)),
      ),
      padding: const EdgeInsets.only(left: 50, right: 10, bottom: 5),
      alignment: Alignment.bottomLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, color: headingColor, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildFinishScreen() {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        title: Image.asset('assets/images/header_logo.png', height: 35),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Notebook Header also on finish screen
          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey[200]),
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildNotebookLine("Gefeliciteerd!"),
                    _buildNotebookLine("Je hebt $score punten behaald, echt super"),
                    _buildNotebookLine("goed! Nu weet je hoe het ontwikkelproces van"),
                    _buildNotebookLine("een geneesmiddel eruit ziet."),
                    const SizedBox(height: 5),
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
            height: 15,
            width: double.infinity,
            color: Colors.grey[200],
            child: CustomPaint(painter: ZigZagPainter(color: backgroundColor)),
          ),

          const Spacer(),
          
          // Volgende knop (alleen bij Makkelijk)
          if (widget.difficulty == "Makkelijk")
            Padding(
              padding: const EdgeInsets.only(bottom: 15, left: 50, right: 50),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DevelopmentGameScreen(
                        difficulty: "Gemiddeld",
                        roomId: widget.roomId,
                        leaderboardService: _leaderboardService,
                        roomService: _roomService,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text(
                  "Volgende (Level 2)",
                  style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: ElevatedButton(
              onPressed: _goBackToLobby,
              style: ElevatedButton.styleFrom(
                backgroundColor: contrastColor, // Blauwe knop
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(
                widget.roomId != null ? "Terug naar lobby" : "Terug naar minigames",
                style: const TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const Spacer(),
        ],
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
