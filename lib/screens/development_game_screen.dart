import 'package:flutter/material.dart';
import '../const.dart';
import '../services/leaderboard_service.dart';
import '../services/room_service.dart';

class DevelopmentStep {
  final String title;
  final int correctOrder;

  DevelopmentStep({required this.title, required this.correctOrder});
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
  bool isFinished = false;
  int score = 0;
  Stopwatch stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    steps = [
      DevelopmentStep(title: "Doelwit vinden", correctOrder: 1),
      DevelopmentStep(title: "Werkzame stof vinden", correctOrder: 2),
      DevelopmentStep(title: "Laboratorium onderzoek", correctOrder: 3),
      DevelopmentStep(title: "(Pre) klinisch onderzoek", correctOrder: 4),
      DevelopmentStep(title: "Klinisch onderzoek", correctOrder: 5),
    ];
    steps.shuffle();
    stopwatch.start();
  }

  void _checkOrder() {
    stopwatch.stop();
    bool isCorrect = true;
    for (int i = 0; i < steps.length; i++) {
      if (steps[i].correctOrder != i + 1) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect) {
      int timeTaken = stopwatch.elapsedMilliseconds;
      int speedBonus = (2000 - (timeTaken / 10).clamp(0, 2000)).toInt();
      score = 1000 + speedBonus;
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        title: Image.asset('assets/images/img_1.png', height: 40),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Notebook Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(color: Color(0xFFF0F0F0)),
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
                  child: Container(width: 2, color: Colors.red.withOpacity(0.5)),
                ),
              ],
            ),
          ),
          Container(
            height: 20,
            width: double.infinity,
            color: const Color(0xFFF0F0F0),
            child: CustomPaint(painter: ZigZagPainter()),
          ),

          Expanded(
            child: ReorderableListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final step = steps.removeAt(oldIndex);
                  steps.insert(newIndex, step);
                });
              },
              children: [
                for (int i = 0; i < steps.length; i++)
                  Padding(
                    key: ValueKey(steps[i].correctOrder),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF00C853), width: 2),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Center(
                            child: Text(
                              "${i + 1}",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00C853),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFF00C853), width: 2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              steps[i].title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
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
                backgroundColor: const Color(0xFF00C853),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text(
                "Controleer volgorde",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
        border: Border(bottom: BorderSide(color: Color(0xFF1D49A6), width: 2)),
      ),
      padding: const EdgeInsets.only(left: 50, bottom: 5),
      alignment: Alignment.bottomLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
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
              "Je hebt de juiste volgorde gevonden!\nScore: $score",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, color: headingColor),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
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
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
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
