import 'package:flutter/material.dart';
import '../../const.dart';
import 'development_game_screen.dart';
import 'development_explanation_screen.dart';

class DevelopmentDifficultyScreen extends StatefulWidget {
  final int gameId;
  final String? roomId;

  const DevelopmentDifficultyScreen({super.key, required this.gameId, this.roomId});

  @override
  State<DevelopmentDifficultyScreen> createState() => _DevelopmentDifficultyScreenState();
}

class _DevelopmentDifficultyScreenState extends State<DevelopmentDifficultyScreen> {
  int selectedLevel = 1;

  void _startGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DevelopmentGameScreen(
          difficulty: selectedLevel == 1 ? "Makkelijk" : "Gemiddeld",
          roomId: widget.roomId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Notebook Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildNotebookLine("Tijdens deze minigame gaan we het hebben"),
                    _buildNotebookLine("over het ontwikkelingsproces van een"),
                    _buildNotebookLine("geneesmiddel, dit gebeurt erg zorgvuldig!"),
                    _buildNotebookLine("Veel succes!"),
                    const SizedBox(height: 5),
                  ],
                ),
                // Red vertical line
                Positioned(
                  left: 40,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    color: accentColor.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          
          // Zigzag effect
          Container(
            height: 15,
            width: double.infinity,
            color: Colors.grey[200],
            child: CustomPaint(
              painter: ZigZagPainter(color: backgroundColor),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Level Selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _levelButton(1, 'assets/images/niveau1_voetjes.png'),
                      const SizedBox(width: 15),
                      _levelButton(2, 'assets/images/niveau2_voetjes.png'),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // NOTICE (Disclaimer)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.report_problem,
                            color: Colors.orange, size: 14),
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

                  // Start Game Button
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
                        elevation: 3,
                      ),
                      child: const Text(
                        "Start Game",
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Extra Explanation Section
                  const Text(
                    "Nog extra uitleg nodig?",
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                      color: headingColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DevelopmentExplanationScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 3,
                      ),
                      child: const Text(
                        "Klik hier!",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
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
      height: 35,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: contrastColor, width: 2),
        ),
      ),
      padding: const EdgeInsets.only(left: 50, right: 15, bottom: 5),
      alignment: Alignment.bottomLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: headingColor,
          ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              imagePath,
              height: 18,
              fit: BoxFit.contain,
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
    Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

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
